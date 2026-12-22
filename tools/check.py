"""Offline resource, timing and damage checks. Does not execute ZScript."""
from pathlib import Path
from shadows import check_shadows
from rammer_shadows import check_atlas, PRISM
from vault import generate, ROOMS, LAB_SIGNS, lab_sign
from check_vault import check_vault
import io, wave, math, struct, zipfile, re
root=Path(__file__).resolve().parents[1]
with zipfile.ZipFile(root/'dist/Tribute-to-Andras.pk3') as z:
    check_shadows(z)
    check_atlas(z)
    check_atlas(z,PRISM)
    names=set(z.namelist())
    assert len(names)==len(z.infolist())==len(set(k.lower() for k in names))
    assert names=={p.relative_to(root/'src').as_posix() for p in (root/'src').rglob('*') if p.is_file()}
    wad = z.read('maps/TESTMAP.wad')
    magic, count, offset = struct.unpack_from('<4sII', wad)
    assert magic == b'PWAD' and count >= 3
    assert wad[offset+8:offset+16] == b'TESTMAP\0'
    check_vault(wad)
    assert wad == generate(), 'Regenerate TESTMAP with python3 tools/vault.py'
    for name,(label,tint) in LAB_SIGNS.items():
        assert z.read(f'textures/{name}.png') == lab_sign(label,tint)
    assert wad.count(b'special = 160;') == len(ROOMS) == 10
    for i in range(1,11):
        assert f'textures/VVGT{i:02}.png' in names
        assert f'special = 11; arg0 = {200+i};'.encode() in wad
        assert wad.count(f'special = 11; arg0 = {300+i};'.encode()) == 4
    assert 'maps/map01.wad' not in {name.lower() for name in names}
    def read(k): return z.read(k).decode()
    spawners=read('DECORATE').split('actor VaultGround')[1]
    assert 'TAAPrism' not in spawners and 'TAARammer' in spawners and 'TAARioter' in spawners
    files=re.findall(r'#include "([^"]+)"',read('ZSCRIPT'))
    s='\n'.join(read(k) for k in files)
    classes=set(re.findall(r'(?im)^(?:class|actor) (\w+)',s+'\n'+read('DECORATE')))
    assert {'TAASorcerer','TAASwarmer','TAARioter'}<=classes
    assert set(re.findall(r'"(\w+)"',read('MAPINFO').split('map TESTMAP')[0]))<=classes
    for f in files:
        assert read(f).count('{')==read(f).count('}')
    assert all(t in s for t in ['+NEVERTARGET','+NOINFIGHTING','who.bIsMonster','A_Explode(64+extraPower,340','32.0*exposure','flightAge >= flightTicks','ArcPoint(flightAge+1)'])
    for actor,block in re.findall(r'Model (\w+)\s*\{([^}]+)\}',read('MODELDEF')):
        assert actor in classes,actor
        path=re.search(r'Path "([^"]+)"',block)[1]
        for k in re.findall(r'(?:Model|Skin) \d+ "([^"]+)"',block):
            assert path+'/'+k in names,k
    b=z.read('models/vesper/ripple.md3')
    assert b[:4]==b'IDP3' and struct.unpack_from('<i',b,76)[0]==16 and struct.unpack_from('<i',b,104)[0]==len(b)
    for i,c in enumerate('ABCDEFGHIJKLMNOP'):
        assert 'sprites/VQTL'+c+'0.png' in names and f'FrameIndex VQTL {c} 0 {i}' in read('MODELDEF')
    # Each extreme death uses five individually animated pieces. Sorcerer
    # retains its own set, with the head sharing the new landing physics.
    for family in ('rioter','prism','rammer'):
        source=read('actors/'+family+'.zs')
        death=source.split('    XDeath:\n')[1].split('    Death:\n')[0]
        assert death.count('TAAFragment.Scatter(')==5 and 'A_NoBlocking()' in death
    fragments=re.findall(r'class (\w+) : TAAFragment\b', read('actors/fragments.zs'))
    assert len(set(fragments))==16 and 'VJCrown' in fragments
    assert 'models/gib/cut.png' in names
    for actor in fragments:
        assert '"'+actor+'"' in read('MAPINFO')
        block,=re.findall(r'Model '+actor+r'\s*\{([^}]+)\}',read('MODELDEF'))
        assert 'models/'+re.search(r'SurfaceSkin 0 0 "([^"]+)"',block)[1] in names
        assert 'SurfaceSkin 0 1 "gib/cut.png"' in block
        data=z.read('models/'+re.search(r'Model 0 "([^"]+)"',block)[1])
        assert data[:4]==b'IDP3' and struct.unpack_from('<i',data,104)[0]==len(data)
        assert struct.unpack_from('<3i',data,76)==(11,0,2)
        off=struct.unpack_from('<i',data,100)[0]
        for surface in range(2):
            assert data[off:off+4]==b'IDP3'
            count,_,nv,nt,_,_,_,xyz,size=struct.unpack_from('<9i',data,off+72)
            assert count==11 and nv>0 and nt>0 and xyz+8*nv*count==size
            if surface==0:
                ground=off+xyz+8*nv*8
                coords=list(struct.iter_unpack('<3h2x',data[ground:ground+8*nv]))
                assert min(p[2] for p in coords)==0
                if actor=='VJCrown':
                    assert max(p[2] for p in coords)<14*64
            off+=size
        assert off==len(data)
        frames=re.findall(r'FrameIndex (....) (.) 0 (\d+)',block)
        assert [int(f[2]) for f in frames]==list(range(11))
        for sprite,letter,_ in frames:
            name=sprite+letter+'0'
            assert 'sprites/'+name+'.png' in names or 'Sprite '+name+',' in read('TEXTURES')
    ram=read('actors/rammer.zs')
    assert 'S3DI ABCDC 7 A_FaceTarget' in ram and 'recoverUntil = level.time + 45' in ram
    assert 'Health 300;' in ram and 'SetStateLabel("GetUp")' in ram
    assert 'if (spent) { carrySpeed = 0; return; }' in ram
    for prefix,start,count,mesh,skin in [
        ('RMWA',4,16,'stride','hide'), ('RMWB',20,16,'stride','hide'),
        ('RMDV',0,11,'dive','hide'), ('RMVX',0,11,'dive','null'),
        ('RMUP',11,22,'dive','hide')]:
        blocks=re.findall(r'Model TAARammer\s*\{([^}]+)\}',read('MODELDEF'))
        block,=[b for b in blocks if 'FrameIndex '+prefix+' ' in b]
        assert f'Model 0 "{mesh}.md3"' in block and f'Skin 0 "{skin}.png"' in block
        for i in range(count):
            assert f'FrameIndex {prefix} {chr(65+i)} 0 {start+i}\n' in block
    assert 'TAARammer : Demon replaces Demon' in ram and 'RushSpeed*1.5' in ram
    assert 'A_Explode(128,680' in s and "50,'RammerHorn'" in ram and 'Runout = 256.0' in ram
    for block in re.findall(r'Model TAARammer\s*\{([^}]+)\}',read('MODELDEF')):
        mesh=re.search(r'Model 0 "([^"]+)"',block)[1]
        data=z.read('models/rammer/'+mesh)
        assert data[:4]==b'IDP3' and struct.unpack_from('<i',data,104)[0]==len(data)
        frames=struct.unpack_from('<i',data,76)[0]
        for sprite,letter,index in re.findall(r'FrameIndex (....) (.) 0 (\d+)',block):
            assert int(index)<frames
            name=sprite+letter+'0'
            rotations = all(f"sprites/{sprite}{letter}{k}.png" in names for k in range(1,9))
            assert rotations or "sprites/"+name+".png" in names or "Sprite "+name+"," in read("TEXTURES"),name
    # Verify both casting skins, every MD3 frame and the corresponding sprite names.
    prism=read('actors/prism.zs')
    assert 'TAAPrism : HellKnight replaces HellKnight' in prism
    assert re.findall(r'ReleaseGlass\((\d+)\)',prism)==['0','1','2']
    assert 'tan(6.0)' in prism and 'PRCS N 35 ' in prism
    assert prism.count('PRCS N 22 ') == 2 and '0.9*min(36.0,8.0+age*0.68)' in prism
    # The single-frame hold mesh cannot interpolate to cast.md3 frame 14.
    for letter in 'MN':
        block, = [b for b in re.findall(r'Model TAAPrism\s*\{([^}]+)\}',read('MODELDEF'))
                  if f'FrameIndex PRCS {letter} ' in b]
        assert 'NoInterpolation' in block
    for surface in ('Wall','Floor','Ceiling'):
        assert f'hit.HitType == FLineTraceData.TRACE_Hit{surface}' in prism
    assert 'chip.floorChip = groundHit && i<3;' in prism and 'floorChip && age<=16' in prism
    assert 'sliding && !LineTrace(' in prism and prism.count('SeekVictim();') == 1
    assert 'ring.tracer = target;' in prism and 'if (kind==1) SeekVictim();' in prism
    chant=read('actors/rioter.zs')
    for name in ('prGlowA','prGlowB','prGlowC','prGlowD'):
        assert f'Uniform vec4 {name}' in read('GLDEFS')
        assert f'SetUniform4f("CantorCompression","{name}"' in chant
        assert f'prismBloom(scenePoint,{name})' in read('shaders/cqpressure.fp')
    duration=sum(map(int,re.findall(r'CQVO [A-W] (\d+)',chant)))
    assert duration==104 and f'releaseAt = {duration};' in chant
    with wave.open(io.BytesIO(z.read('sounds/cqchoir.wav'))) as wav:
        assert abs(35*wav.getnframes()/wav.getframerate()-duration)<0.01
    assert '17*amounts[j]' in chant
    for block in re.findall(r'Model (?:TAAPrism|PrismPane|PrismDome|PrismCore)\s*\{([^}]+)\}',read('MODELDEF')):
        mesh=re.search(r'Model 0 "([^"]+)"',block)[1]
        data=z.read('models/prism/'+mesh)
        assert data[:4]==b'IDP3' and struct.unpack_from('<i',data,104)[0]==len(data)
        frames=struct.unpack_from('<i',data,76)[0]
        if mesh=='idle.md3':
            top=struct.unpack_from('<f',data,108+20)[0]
            assert abs(top-64)<1,top
        for sprite,letter,index in re.findall(r'FrameIndex (PR..) (.) 0 (\d+)',block):
            assert int(index)<frames and f'Sprite {sprite}{letter}0,' in read('TEXTURES')
    for resource in re.findall(r'"([^"]+/prism/[^"]+)"',read('GLDEFS')):
        assert resource in names,resource
    print(len(names),'archive entries checked')
for x in (100,360,760,1100):
    for vx,vy in [(0,0),(0,12),(8,-7),(-8,0),(15,0)]:
        via=max(3,min(64,round(math.hypot(x,26)/23)))
        ticks=via+3
        def end(t):
            a,b=x+vx*(t+6),vy*(t+6)
            d=math.hypot(a,b)
            return (a+48*a/d,b+48*b/d) if d else (48,0)
        for _ in range(10):
            a,b=end(ticks)
            ticks=via+max(3,min(48,round(math.sqrt((a-x)**2+b*b+25)/26)))
        a,b=end(ticks)
        assert abs(math.hypot(a-x-vx*(ticks+6),b-vy*(ticks+6))-48)<1e-6
        assert via<ticks<=112
for e in range(29):
    assert abs(64+int(32*e/28+.5)-(128+int(64*e/28+.5))/2)<=.5
print('Prediction reference cases and all 29 blast tiers passed')
