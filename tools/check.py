"""Offline resource, timing and damage checks. Does not execute ZScript."""
from pathlib import Path
from shadows import check_shadows
from rammer_shadows import check_atlas
from vault import generate, ROOMS, LAB_SIGNS, lab_sign
from check_vault import check_vault
import io, wave, math, struct, zipfile, re
root=Path(__file__).resolve().parents[1]
with zipfile.ZipFile(root/'dist/Tribute-to-Andras.pk3') as z:
    check_shadows(z)
    check_atlas(z)
    names=set(z.namelist())
    assert len(names)==len(z.infolist())==len(set(k.lower() for k in names))
    import sys
    sys.path.insert(0, str(root))
    from build import collect
    assert names == set(collect('full'))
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
    assert all(t in s for t in ['+NEVERTARGET','+NOINFIGHTING','who.bIsMonster','flightAge >= flightTicks','ArcPoint(flightAge+1)'])
    swarmer = re.sub(r'\s+', '', read('actors/swarmer.zs'))
    assert 'A_Explode(SinewDamageConfig.CollapseBaseDamage+extraPower,SinewDamageConfig.CollapseRadius,' in swarmer
    assert 'SinewDamageConfig.ResonanceBonusDamage*resonance+0.5' in swarmer
    assert 'double(exposure)/SinewDamageConfig.ResonanceMaxExposure' in swarmer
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
    assert z.read('models/rammer/ledge.png').startswith(b'\x89PNG\r\n\x1a\n')
    roll_tics = int(re.search(r'const LedgeRollTics = (\d+);', ram)[1])
    for sprite in ('RMRL', 'RMVR'):
        poses = re.findall(rf'{sprite} ([A-O]+) (-?\d+);', ram)
        assert ''.join(g for g, _ in poses) == 'ABCDEFGHIJKLMNO'
        assert poses[-1] == ('O', '-1')
        assert sum(len(g)*int(t) for g,t in poses[:-1]) + 1 == roll_tics
    for prefix,start,count,mesh,skin in [
        ('RMWA',4,16,'stride','hide'), ('RMWB',20,16,'stride','hide'),
        ('RMDV',0,11,'dive','hide'), ('RMVX',0,11,'dive','null'),
        ('RMUP',11,22,'dive','hide'),
        ('RMFL',0,15,'ledge','ledge'), ('RMVF',0,15,'ledge','null'),
        ('RMRL',15,15,'ledge','ledge'), ('RMVR',15,15,'ledge','null')]:
        blocks=re.findall(r'Model TAARammer\s*\{([^}]+)\}',read('MODELDEF'))
        block,=[b for b in blocks if 'FrameIndex '+prefix+' ' in b]
        assert f'Model 0 "{mesh}.md3"' in block and f'Skin 0 "{skin}.png"' in block
        for i in range(count):
            assert f'FrameIndex {prefix} {chr(65+i)} 0 {start+i}\n' in block
    assert 'TAARammer : Demon replaces Demon' in ram and 'RushSpeed*1.5' in ram
    assert 'A_Explode(int(SinewDamageConfig.CollapseBaseDamage*SinewDamageConfig.RamDamageMultiplier),' in swarmer
    assert 'int(SinewDamageConfig.CollapseRadius*SinewDamageConfig.RamRadiusMultiplier)' in swarmer
    assert "50,'RammerHorn'" in ram and 'TAA_AttackPrediction.Predict(' in ram
    assert 'if (abs(turn)>RushAbortAngle)' in ram and 'chargeSpeed-RushDeceleration' in ram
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
    assert 'MaxWaveTilt = 35.0' in prism and 'waveTilt = clamp(' in prism
    assert 'tan(waveTilt)' in prism and 'PRCS N 35 ' in prism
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
# Independent per-tic reference for the accelerating circular shot.
def intercept(p,v,sweep):
    factor=math.radians(sweep)/(2*math.sin(math.radians(sweep/2))) if sweep else 1
    distance=0
    for i in range(112):
        step=min(16+i,28)/factor
        rel=tuple(x+u*(6+i) for x,u in zip(p,v))
        a=sum(u*u for u in v)-step**2
        b=2*(sum(x*u for x,u in zip(rel,v))-distance*step)
        c=sum(x*x for x in rel)-distance**2
        disc=b*b-4*a*c
        roots=[] if disc<0 else ([-c/b] if not a and b else
              [(-b+s*math.sqrt(disc))/(2*a) for s in (-1,1)] if a else [])
        for f in sorted(roots):
            if 0<=f<=1:
                return i+f
        distance+=step
    return None

for x in (100,360,760,1100):
    for v in [(0,0,0),(0,12,0),(8,-7,0),(-8,0,0),(15,0,0),(0,0,4)]:
        for sweep in (0,60):
            p=(x,0,-20)
            t=intercept(p,v,sweep)
            assert t is not None
            expected=[y+u*(t+6) for y,u in zip(p,v)]
            n=int(t)
            travel=sum(min(16+j,28) for j in range(n))+(t-n)*min(16+n,28)
            assert abs(math.hypot(*expected)*(math.pi/3 if sweep else 1)-travel)<1e-6
            ticks=max(1,int(t+.5))
            for y,u,z in zip(p,v,expected):
                assert abs(z+u*(ticks-t)-y-u*(ticks+6))<1e-6
assert intercept((300,0,0),(30,0,0),60) is None
assert intercept((100,0,0),(0,0,0),0)<intercept((100,0,0),(0,0,0),60)
for t in range(113):
    n=min(t,12)
    assert 16*n+n*(n-1)/2+(t-n)*28==sum(min(16+j,28) for j in range(t))
def trip_ticks(distance):
    n=max(1,math.ceil(distance/28))
    while sum(min(16+j,28) for j in range(n))<distance:
        n+=1
    return n
# A fleeing target can outrun the blast, but the orb still reaches its mark.
mark=300+30*(trip_ticks(300)+6)
assert mark==900 and trip_ticks(mark)==35
assert mark<300+30*(trip_ticks(mark)+6)
def config_value(key):
    return int(float(re.search(r'const'+key+r'=([0-9.]+);', swarmer)[1]))

base = config_value('CollapseBaseDamage')
bonus = config_value('ResonanceBonusDamage')
limit = config_value('ResonanceMaxExposure')
assert base > 0 and limit > 0 and bonus > 0 and config_value('CollapseRadius') > 0
tiers = [base + int(bonus * e / limit + .5) for e in range(limit+1)]
assert tiers == sorted(tiers) and (tiers[0], tiers[-1]) == (base, base+bonus)
print(f'Prediction reference cases and all {len(tiers)} blast tiers passed')
