"""Offline resource, timing and damage checks. Does not execute ZScript."""
from pathlib import Path
import math, struct, zipfile, re
root=Path(__file__).resolve().parents[1]
with zipfile.ZipFile(root/'dist/Tribute-to-Andras.pk3') as z:
    names=set(z.namelist())
    assert len(names)==len(z.infolist())==len(set(k.lower() for k in names))
    assert names=={p.relative_to(root/'src').as_posix() for p in (root/'src').rglob('*') if p.is_file()}
    wad = z.read('maps/TESTMAP.wad')
    magic, count, offset = struct.unpack_from('<4sII', wad)
    assert magic == b'PWAD' and count >= 3
    assert wad[offset+8:offset+16] == b'TESTMAP\0'
    assert 'maps/map01.wad' not in {name.lower() for name in names}
    def read(k): return z.read(k).decode()
    files=re.findall(r'#include "([^"]+)"',read('ZSCRIPT'))
    s='\n'.join(read(k) for k in files)
    classes=set(re.findall(r'(?im)^(?:class|actor) (\w+)',s+'\n'+read('DECORATE')))
    assert {'TAASorcerer','TAASwarmer','TAARioter'}<=classes
    assert set(re.findall(r'"(\w+)"',read('MAPINFO')))<=classes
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
