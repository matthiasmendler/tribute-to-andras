"""Rebake MD3 shadows with NumPy and SciPy. Normal builds use the stored atlases."""
import re
import struct
import zlib
from pathlib import Path
from functools import lru_cache

src = Path(__file__).resolve().parents[1] / 'src'
marker = '// Baked floor shadows (tools/shadows.py)'
bodies = ('TAASwarmer', 'TAARioter', 'TAASorcerer', 'TAAPrism', 'TAARammer')
parts = ('S3GHead','S3GArm','S3GClaw','S3GShin','S3GRib','S3GHeap',
         'VJCrown','VJBracer','VJClaw','VJShin','VJHeel','VJChest')
size = 128
cols = 8


def mappings(defs):
    # Later MODELDEF entries override earlier ones (Prism's locked pose).
    groups = {}
    for actor, block in re.findall(r'Model (\w+)\s*\{([^}]+)\}',defs):
        if actor not in bodies+parts and not actor.startswith('TAAGib'):
            continue
        path = re.search(r'Path "([^"]+)"',block)[1]
        model = re.search(r'Model 0 "([^"]+)"',block)[1]
        for sprite,letter,index in re.findall(r'FrameIndex (\w+) (.) 0 (\d+)',block):
            groups.setdefault((actor,sprite),{})[letter]=(path+'/'+model,int(index))
    return groups


def png(alpha, center=False):
    def chunk(tag,data):
        return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))
    h,w=alpha.shape
    import numpy as np
    rgba=np.zeros((h,w,4),'uint8')
    rgba[:,:,3]=alpha
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+
            (chunk(b'grAb',struct.pack('>ii',w//2,h//2)) if center else b'')+
            chunk(b'IDAT',zlib.compress(b''.join(b'\0'+row.tobytes() for row in rgba),9))+
            chunk(b'IEND',b''))


@lru_cache(maxsize=3)
def surfaces(path):
    import numpy as np
    buf=(src/path).read_bytes()
    n,_,count,_,_,_,offset,end=struct.unpack_from('<8i',buf,76)
    result=[]
    for _ in range(count):
        frames,_,nv,nt,tri,_,_,xyz,length=struct.unpack_from('<9i',buf,offset+72)
        assert frames==n
        t=np.frombuffer(buf,'<i4',nt*3,offset+tri).reshape(-1,3)
        v=np.frombuffer(buf,'<i2',n*nv*4,offset+xyz).reshape(n,nv,4)
        result.append((v,t))
        offset+=length
    assert offset==end==len(buf)
    return result


def render(path,index,small,air,band):
    import numpy as np
    from scipy.ndimage import gaussian_filter, binary_fill_holes, maximum_filter
    # Orthographic projection. At yaw zero the flat sprite's top is +X,
    # its right is +Y. High body parts cast a slightly longer, softer shadow.
    region=np.zeros((size,size),dtype='f')
    contact=np.zeros_like(region)
    for frames,t in surfaces(path):
        v=frames[index,:,:3].astype('f')/64
        p=v[t]
        # Include interior samples on broad triangles, especially the feet.
        points=np.vstack([v,p.mean(1)])
        wide=p[np.ptp(p,axis=1).max(1)>2]
        if len(wide):
            points=np.vstack([points,*[wide[:,i]*.5+wide[:,i-1]*.5 for i in range(3)]])
        x,y,z=points.T
        z=np.maximum(z,0)
        # Keep the outline inside the transparent gutter for texture filtering.
        if not small:
            # Low, middle and upper bands overlap at their seams. At runtime
            # these move by different amounts along one light vector.
            keep=(z>=max(0,20*band-3)) & (z<(100 if band==2 else 20*band+3))
            x,y,z=x[keep],y[keep],z[keep]
            x,y=x*.875,y*.875
        row=np.rint(63.5-x+(.32*z if small else 0)).astype(int)
        col=np.rint(63.5+y+(.07*z if small else 0)).astype(int)
        visible=(row>=0)&(row<size)&(col>=0)&(col<size)
        region[row[visible],col[visible]]=1
        if not air:
            row=np.rint(63.5-x).astype(int)
            col=np.rint(63.5+y).astype(int)
            near=(z<10)&(row>=0)&(row<size)&(col>=0)&(col<size)
            np.maximum.at(contact,(row[near],col[near]),np.exp(-z[near]/4))
    silhouette=binary_fill_holes(maximum_filter(region,3)).astype('f')
    broad=gaussian_filter(silhouette,1.15 if small else 1.65)*.34
    ambient=gaussian_filter(silhouette,2.4 if small else 4.1)*.12
    tight=gaussian_filter(maximum_filter(contact,3),.95 if small else 1.4)*.68
    if not small:
        broad*=.70
        ambient*=.70
    mask=1-(1-broad)*(1-ambient)*(1-tight)
    # Extra density through the penumbra, limited gain on dense foot contacts.
    mask=1-(1-mask)**1.28
    mask[:2]=mask[-2:]=mask[:,:2]=mask[:,-2:]=0
    return np.rint(mask*255).astype('uint8')


def blob_sprite():
    import numpy as np
    y,x=np.mgrid[-31.5:32,-31.5:32]
    r2=(x/26)**2+(y/21)**2
    mask=np.exp(-1.6*r2)*np.clip((1.36-r2)/.52,0,1)
    return png(np.rint(165*mask).astype('uint8'),center=True)


def bake():
    import numpy as np
    groups=mappings((src/'MODELDEF').read_text())
    textures=[marker]
    locations={}
    visible_poses=set()
    atlas=[]
    cases=[]
    states=[]
    kinds=list(dict.fromkeys(actor for actor,_ in groups))
    support=' ||\n            '.join(f"kind == '{actor}'" for actor in kinds)
    for number,((actor,sprite),poses) in enumerate(groups.items()):
        if actor in bodies: continue
        letters=''.join(sorted(poses))
        assert letters==''.join(chr(65+n) for n in range(len(poses)))
        cases.append(f"""        if (kind == '{actor}' && master.sprite == GetSpriteIndex('{sprite}'))
        {{""")
        for band,prefix in enumerate('ZYX' if actor in bodies else 'Z'):
            code=f'{prefix}{number:03}'
            cases.append(f'            if (band == {band}) return SetStateLabel("Mask{code}");')
            states.append(f'    Mask{code}: {code} {letters} -1; Stop;')
            for letter,(path,index) in poses.items():
                air=sprite in ('RMDV','RMVX') and letter>='E'
                key=path,index,air,band
                if key not in locations:
                    page,slot=divmod(len(locations),cols*cols)
                    if slot==0:
                        atlas.append(np.zeros((size*cols,size*cols),'uint8'))
                    x,y=slot%cols*size,slot//cols*size
                    locations[key]=(page,x,y)
                    mask=render(path,index,actor not in bodies,air,band)
                    assert (actor in bodies or mask.max()>0) and max(mask[[2,-3],:].max(),mask[:,[2,-3]].max())<40, key
                    if mask.any():
                        visible_poses.add(key[:3])
                    atlas[-1][y:y+size,x:x+size]=mask
                page,x,y=locations[key]
                textures.append(f'Sprite {code}{letter}0, 128, 128 {{ Offset 64, 64 Patch "graphics/taa/sh{page:02}.png", {-x}, {-y} }}')
        cases.append('        }')
    # A band can be empty (a fallen body, or a mid-air pose).
    assert visible_poses=={key[:3] for key in locations}
    dest=src/'graphics/taa'
    dest.mkdir(parents=True,exist_ok=True)
    for page,a in enumerate(atlas):
        (dest/f'sh{page:02}.png').write_bytes(png(a))
    for stale in dest.glob('sh[0-9][0-9].png'):
        if int(stale.stem[2:])>=len(atlas):
            stale.unlink()
    (src/'sprites').mkdir(exist_ok=True)
    (src/'sprites/TBLBA0.png').write_bytes(blob_sprite())
    tex=src/'TEXTURES'
    old = tex.read_text()
    directional = '// Directional Rammer atlas (tools/rammer_shadows.py)'
    suffix = ('\n'+directional+old.split(directional,1)[1]) if directional in old else ''
    tex.write_text(old.split(marker)[0].rstrip()+'\n\n'+'\n'.join(textures)+'\n'+suffix)
    code=marker+"""
class TAAShadowFrames : Actor
{
    static bool Supports(Name kind)
    {
        return """+support+""";
    }

    bool SelectMask(Name kind, int band)
    {
"""+'\n'.join(cases)+"""
        return false;
    }

    States
    {
    Spawn: TNT1 A -1; Stop;
"""+'\n'.join(states)+"""
    }
}
"""
    (src/'actors/shadowframes.zs').write_text(code)
    print(len(visible_poses),'poses,',len(locations),'band masks,',len(textures)-1,'bindings,',len(atlas),'pages')


if __name__=='__main__':
    bake()


def check_shadows(archive):
    def read(name):
        return archive.read(name).decode()
    groups=mappings(read('MODELDEF'))
    assert set(bodies)<=set(actor for actor,_ in groups)
    sprite=archive.read('sprites/TBLBA0.png')
    assert struct.unpack_from('>II',sprite,16)==(64,64)
    assert b'grAb'+struct.pack('>ii',32,32) in sprite
    assert 'TBLB A -1' in read('actors/shadows.zs')
    script=read('actors/shadowframes.zs')
    assert '"TAAShadowHandler"' in read('MAPINFO')
    assert 'actors/shadows.zs' in read('ZSCRIPT')
    tiles=re.findall(r'Sprite ([ZYX]\d{3}.)0, 128, 128 \{ Offset 64, 64 Patch "(graphics/taa/sh\d+.png)", (-?\d+), (-?\d+) \}',read('TEXTURES'))
    assert len(tiles)==sum(len(v) for (a,_),v in groups.items() if a not in bodies)
    expected=set()
    for number,((actor,sprite),poses) in enumerate(groups.items()):
        if actor in bodies: continue
        letters=''.join(sorted(poses))
        assert f"kind == '{actor}' && master.sprite == GetSpriteIndex('{sprite}')" in script
        for prefix in ('ZYX' if actor in bodies else 'Z'):
            code=f'{prefix}{number:03}'
            assert f'Mask{code}: {code} {letters} -1;' in script
            expected.update(f'{code}{letter}' for letter in letters)
    pages={}
    for name,page,x,y in tiles:
        expected.remove(name)
        if page not in pages:
            raw=archive.read(page)
            assert raw[:8]==b'\x89PNG\r\n\x1a\n'
            assert struct.unpack_from('>IIBB',raw,16)==(1024,1024,8,6)
            pages[page]=True
        assert all(-int(v) in range(0,1024,size) for v in (x,y))
    assert not expected
