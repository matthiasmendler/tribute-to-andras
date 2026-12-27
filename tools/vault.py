"""Generate TESTMAP and its numbered metal shutters. Run with Python 3.9+."""
from pathlib import Path
from struct import pack
import zlib

SRC = Path(__file__).resolve().parents[1] / 'src'
R, S, V, P, H = 3004, 3001, 9, 69, 3002
GROUND, HIGH = 30191, 30192
# name, half width, depth, deck row, wall, floor, accent, floor pair, bridge pair
ROOMS = [
    ('RIOTER',   6,17, 8,'STONE2','FLOOR4_8',(255,148,34), (R,R),(R,R)),
    ('SWARMER',  7,18, 9,'METAL2','FLAT5_4',(151,65,255), (S,S),(S,S)),
    ('SORCERER', 7,19,10,'TEKWALL4','FLOOR0_1',(40,255,164), (V,V),(V,V)),
    ('RAMMER',   6,21,11,'BRICK7','FLAT5_5',(255,62,29), (H,H),(R,R)),
    ('PRISM',    8,19, 9,'MARBLE1','FLOOR7_2',(255,192,87), (R,R),(P,P)),
    ('CROSSFIRE',8,20,10,'STARTAN3','FLOOR0_1',(42,218,255), (S,V),(HIGH,V)),
    ('STAMPEDE', 7,22,12,'ROCKRED1','RROCK01',(255,74,45), (H,H),(P,HIGH)),
    ('FEEDBACK', 9,21,10,'TEKGREN2','FLOOR5_1',(173,79,255), (H,S),(V,S)),
    ('FUSION',  12,26, 9,'SILVER1','FLOOR4_8',(68,206,255), (H,H),(V,S)),
    ('BLACKOUT',12,26, 9,'GSTONE1','FLAT5_4',(166,77,255), (H,H),(V,S)),
]

# Five-by-seven stencil on a 256-unit-wide door. No external fonts or images.
FONT = dict(zip('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',[
 '0e11111f111111','1e11111e11111e','0f10101010100f','1e11111111111e',
 '1f10101e10101f','1f10101e101010','0f10101711110f','1111111f111111',
 '1f04040404041f','0702020212120c','11121418141211','1010101010101f',
 '111b1515111111','11191513111111','0e11111111110e','1e11111e101010',
 '0e11111115120d','1e11111e141211','0f10100e01011e','1f040404040404',
 '1111111111110e','11111111110a04','11111115151b11','11110a040a1111',
 '11110a04040404','1f01020408101f','0e11131519110e','040c040404040e',
 '0e11010204081f','1e01010e01011e','02060a121f0202','1f10101e01011e',
 '0e10101e11110e','1f010204080808','0e11110e11110e','0e11110f01010e']))

def shutter(number, name, tint):
    pixels = []
    for y in range(128):
        row = []
        for x in range(256):
            u,v = min(x,255-x),min(y,127-y)
            level = 35 + (x*37+y*97+x*y*3)%10 + (y%16==0)*14 - (y%16==1)*16
            if u<9 or v<6 or u==127: level=15
            if 17<u<112 and 26<y<97: level=10+(y%3)*3
            col=(level, level+3, level+7)
            if (7<=v<=14 and u>8 and (u+y)%20<10) or (11<=u<=14 and 20<y<108):
                col=tint
            if (u-22)**2+(v-21)**2<6: col=(144,145,145)
            row.append(col)
        pixels.append(row)
    for label,top,size,color in [(f'VAULT  {number:02}',33,2,tint),(name,57,3,(242,238,218))]:
        for i,ch in enumerate(label):
            if ch==' ': continue
            for y,mask in enumerate(bytes.fromhex(FONT[ch])):
                for x in range(5):
                    if mask & (16>>x):
                        left=128-(len(label)*6-1)*size//2+(i*6+x)*size
                        for yy in range(size):
                            pixels[top+y*size+yy][left:left+size]=[color]*size
    return rgb_png(pixels)


def rgb_png(pixels):
    def chunk(tag,data):
        return pack('>I',len(data))+tag+data+pack('>I',zlib.crc32(tag+data))
    raw=b''.join(b'\0'+bytes(c for rgb in line for c in rgb) for line in pixels)
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',pack('>IIBBBBB',len(pixels[0]),len(pixels),8,2,0,0,0))+
            chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b''))


# Door headers viewed from the central hub. Short, readable labels rather
# than making testers remember bay numbers.
LAB_SIGNS = {
    'VVLB01': ('SWARMER', (255,225,182)),
    'VVLB02': ('RIOTER / SORCERER', (132,215,255)),
    'VVLB03': ('ALL FIVE', (255,158,105)),
    'VVLB04': ('RAMMER', (255,211,148)),
    'VVLB05': ('PRISM', (255,211,148)),
    'VVLB07': ('WALLS / RAMPS', (102,230,200)),
    'VVLB06': ('ARMORY', (193,206,255)),
}


def lab_sign(label, tint):
    pixels = []
    for y in range(64):
        row=[]
        for x in range(128):
            v=min(y,63-y)
            u=min(x,127-x)
            value=20+(x*37+y*97)%7
            if u<4 or v<4: value=9
            row.append(tint if v in (6,7,56,57) and u>=6 else (value,value+4,value+8))
        pixels.append(row)
    labels=label.split(' / ')
    sy=2 if len(labels)>1 else 3
    for line,word in enumerate(labels):
        top=15+line*20 if len(labels)>1 else 21
        for i,ch in enumerate(word):
            if ch==' ': continue
            for y,mask in enumerate(bytes.fromhex(FONT[ch])):
                for x in range(5):
                    if mask & (16>>x):
                        left=64-(len(word)*6-1)+(i*6+x)*2
                        for yy in range(sy):
                            pixels[top+y*sy+yy][left:left+2]=[(242,238,218)]*2
    return rgb_png(pixels)

# Ceiling, pier, bridge face, deck, runner, tread, base light
# The flat names are stock Doom II so material packs can replace them.
THEMES = [
    ('CEIL5_2','STONE3','METAL','FLAT5_4','FLAT5_5','STEP1',148),
    ('CEIL3_5','PIPE2','SUPPORT3','CEIL5_2','FLAT5_4','STEP1',132),
    ('CEIL3_5','COMPBLUE','SUPPORT2','FLOOR4_8','FLAT14','STEP1',152),
    ('F_SKY1','BRICK6','METAL','FLAT5_5','RROCK09','FLAT5_4',182),
    ('DEM1_5','MARBLE3','METAL','FLOOR7_2','FLAT5_4','FLAT5_4',166),
    ('CEIL5_2','BROWN1','SUPPORT2','CEIL5_2','FLOOR4_8','STEP1',157),
    ('F_SKY1','STONE3','METAL','RROCK09','FLAT5_5','RROCK09',155),
    ('CEIL3_5','METAL2','SUPPORT3','FLAT14','CEIL5_2','STEP1',133),
    ('CEIL5_2','COMPBLUE','SUPPORT2','FLOOR0_1','FLAT14','STEP1',170),
    ('DEM1_5','MARBLE3','METAL','FLAT5_5','FLOOR7_2','FLAT5_5',0),
]

def gallery(i,r,sign):
    """Extra bays beyond the stairs, measured from the first bridge."""
    q=abs(r-.5)
    if i==1: return max(0,3-int(q))
    if i==2: return 3 if sign<0 and -2<=r<=2 else 0
    if i==3: return 2 if r in (-5,-4,0,1,5,6) else 0
    if i==4: return 2 if r in (-6,-5,4,5) else 0
    if i==5: return 5 if q<2 else (4 if q<3 else 0)
    if i==6: return 3 if (sign>0 and -5<=r<=1) or (sign<0 and 0<=r<=5) else 0
    if i==7: return 2 if abs(r+3*sign)<=1 else 0
    if i==8: return max(0,4-int(q))
    if i==9: return 3 if -1<=r<=2 or 7<=r<=10 else 0
    return 2 if r in (0,1,4,5,8,9) else 0


def architecture(i,w,h,mid,x,y,wall,flat):
    """Return one structural bay, or None for a solid or exterior bay."""
    roof,pier,rail,deck,runner,step,light=THEMES[i-1]
    u=abs(x+.5)
    d=w-u-.5
    e=min(y,h-1-y)
    r=y-mid
    z=0
    top=384
    face='SUPPORT3'
    is_stair=d<2
    lane=u<w-2
    bridge=r in (0,1)
    # Keep both central lanes clear and allow two-way traffic through each gate.
    if e<2 and d<2-e: return
    if y==0 and u<1:
        return 0,128,runner,'CEIL5_2',light,pier,False,face
    if y==h-1 and u<3:
        return 0,128,runner,'CEIL5_2',light,pier,False,face

    if i==1:  # Resonant stone nave, stepped vault and transverse ribs
        top=256+64*int(min(4,(w-u)//1.5))
        if y in (3,7,10,14):
            top-=64
            roof='FLAT5_5'
            wall=pier
        if d==2 and y in (4,12): return
        if u<1: flat=runner
        if u<2 and y in (5,6,10,11): flat='FLAT5_4'
        if u<1 and r in (-1,2): bridge=True
    elif i==2:  # Pump house, twin sunken channels beneath a dogleg catwalk
        if d in (2,3) and y in (4,h-4): return
        if d in (2,3) and 4<y<h-4:
            z=-16
            flat='NUKAGE1'
            face='METAL'
        if lane and 2<=y<h-2:
            bridge=(r==0 or (x<0 and r==-1) or (x>=0 and r==1))
        if u<1: flat=runner
        if u>=3:
            top=256
            roof='CEIL5_2'
        if d==0 and y%3==0: wall=pier
    elif i==3:  # Paired server aisles with a high, luminous central slot
        if u==2.5 and y in (4,7,h-5,h-3): return
        if u<2:
            top=448
            roof='TLITE6_5'
            flat=runner
        elif u>3:
            top=256
            roof='CEIL5_2'
        if u<1 and -3<=r<=3: bridge=True
        if d==0 and y%4 in (0,1): wall=pier
    elif i==4:  # Open parade yard with low crenellations and flanking bunkers
        top=256 if y%4<2 else 320
        if d==2 and y in (4,5,h-6,h-5): return
        if u<2: flat=runner
        if u>=w-2:
            roof='FLAT5_5'
            top=256
        if d==0 and y%4==0: wall=pier
        if lane and u<3: bridge=r==0
    elif i==5:  # Cruciform marble shrine, high apse and reflecting pools
        top=512 if u<3 or -2<=r<=3 else 320
        if u<1 or (r in (0,1) and u<5): flat=runner
        if d in (2,3) and y in (3,6,h-6,h-4): return
        if 2<u<5 and y in (4,5,h-5):
            z=-16
            flat='FWATER1'
        if u<2 and -2<=r<=3: bridge=True
        if d==0 and -2<=r<=3: wall=pier
        if u<2 and abs(r-.5)<2: roof='TLITE6_5'
    elif i==6:  # Staggered container stacks and a projecting observation deck
        if lane and u>=2 and y>=3:
            left=x<0
            if (left and y in (4,5,12,13)) or (not left and y in (6,7,14,15)):
                if 2<u<5:
                    z=128 if u<4 else 64
                    face='CRATE1' if z==128 else 'CRATINY'
                    flat='CRATOP1'
        if u<1: flat=runner
        if r in (-2,-1) and 1<x<5: bridge=True
        if y%5==2:
            roof='TLITE6_5'
            top=320
        if d==0 and y%5==2: wall=pier
    elif i==7:  # Lava cut with two long passing lanes and a narrow viaduct
        top=320
        if d in (2,3) and y in (4,8,h-7,h-4): return
        if d==2 and 3<=y<h-3:
            flat='LAVA1'
            z=-16
        if u<1 and 4<=y<h-4: flat=runner
        if u<4: bridge=r==0
        if d==0 and y%3==0: wall=pier
    elif i==8:  # Stepped concentric resonator, island piers and a split ring
        radius=max(u,abs(r-.5),.71*(u+abs(r-.5)))
        top=512 if radius<4 else (384 if radius<7 else 256)
        if 3<=radius<5 or 7<=radius<8: flat=runner
        if radius<3: roof='TLITE6_5'
        if u in (3.5,4.5) and r in (-4,-3,4,5): return
        if u<4 and r in (-2,3): bridge=True
        if u==3.5 and -2<=r<=3: bridge=True
        if u<2: bridge=r in (-2,3)
    elif i==9:  # Bright reactor, square elevated circuit and recessed turbine bed
        top=512 if u<6 and 7<=y<=18 else 320
        if u in (4.5,5.5,8.5) and y in (5,6,h-7,h-6): return
        bridge=bridge or y in (h-10,h-9) or (mid<y<h-9 and 4<u<6)
        if 10<y<16 and u<3:
            flat=runner
            roof='TLITE6_5'
            z=-16
        if 6<u<8: flat='CEIL5_2'
        if d==0 and y%4<2: wall=pier
    else:  # Blackout crypt, central spine and two projecting transepts
        top=448 if u<4 else 320
        if u in (4.5,7.5) and y in (4,7,h-8,h-5): return
        if u==7.5 and y in (12,13): return
        bridge=bridge or y in (h-10,h-9) or (mid<y<h-9 and u<1)
        if u<6 and y in (12,13): bridge=True
        if u<2 or y in (12,13): flat=runner
        if d==2 and y%4==0: wall=pier

    if is_stair:
        # In the final halls the high gallery continues to the second bridge.
        end=h-9 if i>=9 else mid+1
        z=16*min(8,max(0,8+min(y-mid,end-y)))
        flat=step if z<128 else deck
        bridge=False
        face='STEP4'
        if i in (2,3,6,8,9) and y%4==1:
            roof='TLITE6_5'
            light+=30
    if i!=10:
        if roof=='TLITE6_5': light+=18
        if bridge: light-=16
        if flat in ('LAVA1','NUKAGE1'): light+=42
    return z,top,flat,roof,light,wall,bridge,face


def generate():
    blocks=['namespace = "zdoom";']
    ids={}
    def emit(kind,**attrs):
        def val(v):
            return '"'+v+'"' if isinstance(v,str) else str(v).lower()
        n=ids.get(kind,0)
        ids[kind]=n+1
        blocks.append(kind+' { '+' '.join(f'{k} = {val(v)};' for k,v in attrs.items())+' }')
        return n

    cells,verts,sectors={}, {}, {}
    actions={}
    controls={}
    heights={}
    cuts={}
    walls={}
    frames={}
    panels={}
    doors={}
    lab_headers={}
    def tile(x,y,z=0,top=320,flat='FLOOR4_8',ceil='CEIL3_5',level=110,
             wall='METAL2',tag=0,trim='SUPPORT3',group=0,grade=0):
        key=(group,z,top,flat,ceil,level,tag,grade)
        if key not in sectors:
            # The engine normalizes the normal independently of D.
            unit=(1+grade*grade)**-.5
            sectors[key]=emit('sector',heightfloor=z,heightceiling=top,texturefloor=flat,
                              textureceiling=ceil,lightlevel=level,id=tag,
                              **(dict(floorplane_a=0.0,floorplane_b=-grade*unit,floorplane_c=unit,
                                      floorplane_d=-139*128*grade*unit) if grade else {}))
        cells[x,y]=(sectors[key],wall,trim)
        heights[sectors[key]]=z,top,tag
    def thing(t,x,y,z=0,a=270,**opts):
        emit('thing',type=t,x=round(x*128),y=round(y*128),height=z,angle=a,
             single=True,coop=True,dm=False,skill1=True,skill2=True,skill3=True,
             skill4=True,skill5=True,**opts)
    def lamp(x,y,z,color,size):
        thing(9800,x,y,z,0,arg0=color[0],arg1=color[1],arg2=color[2],arg3=size)
    def supply(y,i):
        for x in range(-3,3):
            for j in range(4):
                tile(x,y+j,top=128,level=142,wall=THEMES[i-1][1] if j in (0,3) else 'METAL2',group=-i,
                     flat='FLAT5_4' if x in (-1,0) else 'FLOOR0_1',
                     ceil='TLITE6_5' if j==1 else 'CEIL3_5')
        lamp(0,y+2,112,(193,206,255),188)
        lamp(0,y+(2.55 if i==10 else 3.6),88,ROOMS[i-1][6],118)
        supplies=[82,2002,2003,2004,2006,8,2019,2013] if i==1 else [2049,2046,17,2012,2048,2018]
        if i>=9: supplies=[2013,2019,17,17,2046,2049,2048,2046]
        for j,t in enumerate(supplies):
            thing(t,(-1 if j%2 else 1)*(1.2+0.85*(j//4)),y+1.25+(j//2%2)*1.25)
        if i==1:
            for j,(x,dy) in enumerate([(0,.5),(-1,.5),(1,.5),(0,1.3)]):
                thing(j+1,x,y+dy,0,90)
            for x,t in zip([-2,-1,0,1,2],[2048,2046,17,2049,2049]):
                thing(t,x,y+3.35)
        for x in (-1,0):
            tile(x,y+4,top=0,wall='DOORTRAK',tag=300+i,group=-i)
            doors[x,y+4]=i
    # Every lab has its own short, offset entrance from the same hub.
    # Preserve the individual test volumes, models, lights and relative
    # positions: a layout change should not invalidate the comparisons.
    def laboratory():
        hubs = range(-131,-123)
        for x in range(-3,3):
            for y in hubs:
                tile(x,y,0,192,'FLAT5_4' if x in (-1,0) else 'FLOOR0_1',
                     'TLITE6_5' if x in (-1,0) and y in (-130,-127,-124) else 'CEIL3_5',
                     146,'METAL2',group=1099)
                if x in (-3,2) and y in (-131,-128,-124):
                    frames[x,y]=('SUPPORT3',2)

        def passage(index, entry, route):
            # One tile wide, with turns that break the direct view into
            # neighboring rooms. The low lintel has a full-width nameplate.
            assert entry in cells
            lab_headers[frozenset((entry,route[0]))]=f'VVLB{index:02}'
            for x,y in route:
                assert (x,y) not in cells,(index,x,y)
                tile(x,y,0,128,'FLAT5_5','TLITE6_5',154,'METAL2',group=1110+index)

        bays=(
            (-9,-124,3,'METAL2','FLOOR0_1','FLAT5_4',124),
            (9,-124,3,'TEKWALL4','FLAT5_4','FLOOR4_8',105),
            (0,-138,4,'STONE2','FLOOR4_8','FLAT5_4',96),
            (-9,-131,3,'METAL4','FLOOR0_1','FLAT5_4',110),
            (9,-131,3,'METAL4','FLOOR0_1','FLAT5_4',110))
        for j,(cx,cy,w,wall,base,edge,light) in enumerate(bays):
            for dx in range(-w,w):
                for dy in range(-3,3):
                    x,y=cx+dx,cy+dy
                    assert (x,y) not in cells
                    rim = dx in (-w,w-1) or dy in (-3,2)
                    tile(x,y,0,256,edge if rim else base,
                         'CEIL5_2' if rim else 'CEIL3_5',
                         light-20 if rim else light,wall,group=1100+j)
                    if dx in (-w,w-1) and dy in (-2,1):
                        frames[x,y]=('SUPPORT3',2)

        passage(1,(-3,-125),[(-4,-125),(-5,-125),(-5,-124),(-6,-124)])
        passage(2,(2,-125),[(3,-125),(4,-125),(4,-124),(5,-124)])
        passage(3,(0,-131),[(0,-132),(0,-133),(-1,-133),(-1,-134),(-1,-135)])
        passage(4,(-3,-129),[(-4,-129),(-5,-129),(-5,-130),(-6,-130)])
        passage(5,(2,-129),[(3,-129),(4,-129),(4,-130),(5,-130)])
        passage(6,(-1,-124),[(-1,-123),(-1,-122)])

        passage(7,(-3,-131),[(-3,-132),(-4,-132),(-5,-132),(-5,-133),
                             (-5,-134),(-5,-135),(-6,-135),(-6,-136),(-6,-137)])
        # North end: two continuous ramps with flush landings. South end:
        # flat wall, return corner and low block for receiver edge cases.
        for x in range(-15,-6):
            for y in range(-144,-135):
                grade = .125 if x in (-14,-13) else .25 if x in (-10,-9) else 0
                ramp = grade if -139<=y<-137 else 0
                z = int(grade*256) if y==-137 else 0
                if (x,y)==(-9,-142): z=24
                assert (x,y) not in cells
                tile(x,y,z,256,'FLAT5_4' if ramp else 'FLOOR4_8' if z else 'FLOOR0_1',
                     'CEIL3_5',158,'SILVER1',group=1120,grade=ramp)
        for t,x,y,a in [(30204,-11.5,-143.75,90),(30205,-14.75,-143.75,45),
                        (30204,-13,-138,270),(30205,-9,-138,270),
                        (30204,-8.5,-142.22,270)]:
            thing(t,x,y,0,a)
        # Keep the moving bulbs on the playable side of the solid walls.
        for x,y,path in [(-11.5,-142.7,5),(-13.8,-142.8,6),(-13,-138,0),
                         (-9,-138,0),(-8.5,-143,5)]:
            thing(30206,x,y,115,0,arg0=255,arg1=220,arg2=175,arg3=190,arg4=path)

        # One orbit, a faster lateral pass, two opposed lights, then
        # two identical single-lamp bays for Rammer / Prism comparisons.
        for bay,path,color,power,z in (
                (0,0,(255,225,182),185,98),
                (1,1,(132,215,255),195,64),
                (2,2,(255,114,54),236,110),
                (2,3,(92,152,255),236,110),
                (3,4,(255,211,148),240,132),
                (4,4,(255,211,148),240,132)):
            cx,cy,*_=bays[bay]
            thing(30206,cx,cy,z,0,arg0=color[0],arg1=color[1],arg2=color[2],
                  arg3=power,arg4=path)
        def figure(bay,k,x=0,dy=0,a=90):
            cx,cy,*_=bays[bay]
            thing(30200+k,cx+x,cy+dy,24 if k==7 else 0,a)
        figure(0,1)
        figure(1,2,-1,-.5,60)
        figure(1,3,1,-.5,120)
        for k,x,dy,a in ((1,-2,0,45),(2,-1,-1,65),(4,0,-1.25,90),
                         (3,1,-1,115),(5,2,0,135)):
            figure(2,k,x,dy,a)
        figure(2,7,0,0.5,90)
        figure(3,5)
        figure(4,4)
    laboratory()
    origin=-116
    for i,(name,w,h,mid,wall,flat,tint,pair,upper) in enumerate(ROOMS,1):
        supply(origin-5,i)
        dark=i==10
        arena=i>=9
        _,pier,rail,deck,_,_,ambient=THEMES[i-1]
        decks=[mid,mid+1]
        if arena: decks.extend([h-10,h-9])
        bridge=100+i
        trap=200+i
        # The catwalk surface is 128 above the main lane, with 104 underneath.
        tile(20,origin,104,128,'CEIL5_2',deck,ambient,rail,group=1000+i)
        controls[20,origin]=bridge
        for x in range(-w,w):
            for y in range(h):
                row=origin+y
                bay=architecture(i,w,h,mid,x,y,wall,flat)
                if bay is None: continue
                z,top,surf,roof,level,side,onbridge,fascia=bay
                tile(x,row,z,top,surf,roof,level,side,bridge if onbridge else 0,fascia,i+100 if y==5 else i)
                # Chamfer exposed corners of the broad halls. Never bevel
                # a doorway, stair, ambush line or monster landing.
                if i in (1,4,5,7,8,9,10) and y in (2,h-3) and x in (-w,w-1):
                    cuts[x,row]=(0 if x<0 else 3) if y==2 else (1 if x<0 else 2)
                # A repeating structural bay is aligned to the room, not
                # restarted at every change of floor height.
                if x in (-w,w-1) and 2<y<h-3 and y%3==0:
                    frames[x,row]=(pier, i)
                walls[x,row]=(pier,i)
                if y==5:
                    actions[x,row]=trap
        # High side galleries change the outer silhouette and let players
        # duck out of the charge lanes. Their sills meet the adjoining stairs.
        for sign in (-1,1):
            for y in range(3,h-3):
                r=y-mid
                width=gallery(i,r,sign)
                if not width: continue
                row=origin+y
                edge=w-1 if sign>0 else -w
                z=heights[cells[edge,row][0]][0]
                for bay in range(1,width+1):
                    x=edge+sign*bay
                    cap=bay==width
                    roof='CEIL5_2' if i in (2,3,6,8,9) else THEMES[i-1][0]
                    ceiling=256 if i in (2,3,4,6,9,10) else 384
                    if i==5: ceiling=448 if bay<4 else 320
                    light=0 if dark else ambient+(22 if cap else -8)
                    tile(x,row,z,ceiling,deck if cap else flat,roof,light,
                         pier if cap else wall,trim='STEP4',group=i+100 if y==5 else i)
                    walls[x,row]=(pier,i)
                    if y==5: actions[x,row]=trap
                    if cap and r%2==0:
                        frames[x,row]=(wall,i)
                    if cap and not dark and (r%4==0 or width>=4 and r==1):
                        lamp(x+.5,row+.5,84,tint,186)
                # Fixtures stand in the outside bays, clear of the stair run.
                if not dark and (r in (-1,1,5,9) or (i==7 and r==-3)):
                    fixture=(35,85,86,46,35,2028,57,44,85)[i-1]
                    thing(fixture,edge+sign*width+.5,row+.5)
                if r==0 or (i>=9 and r==8):
                    thing(2046 if sign<0 else 17,edge+sign*width+.5,row+.5)
        # Two closed recesses behind the player open together on crossing row five.
        for sign in (-1,1):
            x=2 if sign==1 else -3
            tile(x,origin,top=160,level=ambient,wall=wall,group=500+i)
            tile(x,origin+1,top=0,wall='BIGDOOR2',tag=trap,group=i)
            for adjacent in (x-1,x+1):
                cells.pop((adjacent,origin),None)
            thing(R,x+.5,origin+.5,0,90,ambush=True)
            # Arch lights and cool counterlight on each landing.
            if not dark:
                lamp(sign*2.5,origin+.55,115,tint,124)
                for j,y in enumerate(range(3,h-1,4)):
                    lamp(sign*(w-1.55),origin+y+.5,108,tint if j%2==0 else (119,137,205),210)
                for y in decks[::2]:
                    lamp(sign*(w-2.8),origin+y+.5,200,tint,202)
                    lamp(sign*1.7,origin+y+.5,74,tint,153)
                for y in (2,h-2):
                    lamp(sign*1.35,origin+y,142,(217,186,149),162)
                if arena:
                    for y in (5,13,21):
                        lamp(sign*6.25,origin+y,214,(187,88,255),244)
                    lamp(sign*2.6,origin+13,180,tint,255)
                for y in (mid-3,mid+4):
                    lamp(sign*1.95,origin+y+.5,166,(175,181,207),238)
                for y in decks[::2]:
                    lamp(sign*1.75,origin+y+.65,212,tint,199)
                if i in (2,7):
                    for y in (mid-2,mid+2):
                        lamp(sign*(w-2.5),origin+y+.5,42,tint,145)
                if i==8:
                    for y in (mid-2,mid+3):
                        lamp(sign*1.4,origin+y+.5,186,tint,196)
            thing(2012,sign*(w-1.5),origin+mid+.5)
            thing(17 if i%2 else 2049,sign*(w-.5),origin+mid+1.5)
            thing(2012,sign*1.45,origin+h-1.5)
            if i>=6:
                thing(2046,sign*2.5,origin+3.5)
        def enemy(t,x,y,z=0,a=270):
            assert (int(x//1),origin+int(y//1)) in cells,(i,t,x,y)
            floor,ceiling,tag=heights[cells[int(x//1),origin+int(y//1)][0]]
            if z:
                assert tag==bridge,(i,x,y,'missing deck')
                z-=floor
            else:
                assert floor<=0 or (t==HIGH and floor==128),(i,x,y,floor)
            thing(t,x,origin+y,z,a,ambush=True)
        if i >= 6:
            enemy(71,0,h-4.5)
            enemy(3006,1.25,h-4.5)
        for j,sign in enumerate((-1,1)):
            enemy(pair[j],sign*1.25,mid+2.7+j*1.5)
            enemy(upper[j],sign*2.25,mid+.5,128)
            enemy(R,sign*(w-2.65),mid+.5,128)
            if i<=5:
                enemy(pair[j],sign*1.65,h-2.6)
            elif not arena:
                enemy(GROUND,sign*2.25,h-3.5)
                enemy(HIGH,sign*(w-1.2),mid+1.3)
                enemy(R,sign*3.1,h-2.2)
            else:
                enemy(P if j==0 else V,sign*1.35,h-9,128)
                enemy(V,sign*5.5,13,128)
                enemy(S,sign*3.25,13.4)
                enemy(H,sign*1.55,16.75)
                enemy(R,sign*6.75,14.4)
                enemy(R,sign*3.85,h-9,128)
                enemy(S,sign*2.3,h-2.6)
                enemy(GROUND,sign*5.75,h-3.4)
                enemy(HIGH,sign*7.5,h-9.5,128)
                thing(2013,sign*8.4,origin+13)
                thing(17,sign*4.4,origin+12.4)
        if i in (6,8):
            enemy(H,0,mid-3.5)
            enemy(R,0,h-2.1)
        if i in (7,9,10):
            for sign in (-1,1):
                enemy(H,sign*2.25,mid-2.5)
        origin+=h+5
    # Recessed exit switch beyond the blackout arena.
    for x in (-1,0):
        tile(x,origin-5,top=128,level=130,wall='EXITSTON',group=990)
        panels[x,origin-5]=True
    def vertex(pt):
        if pt not in verts: verts[pt]=emit('vertex',x=round(pt[0]*128),y=round(pt[1]*128))
        return verts[pt]
    def side(sec,mid='-',upper='-',lower='-',offset=0,**opts):
        return emit('sidedef',sector=sec,texturemiddle=mid,texturetop=upper,
                    texturebottom=lower,offsetx=offset,**opts)

    def facing(a,b):
        # The back sidedef reads in the opposite direction. Keep the
        # horizontal origin continuous, including across split sectors.
        if a[0]==b[0]: return round(a[1]*128)*(1 if b[1]>a[1] else -1)
        return round(a[0]*128)*(1 if b[0]>a[0] else -1)

    def transition(a,b,sec,other,upper,lower):
        floor,top,_=heights[sec]
        raised,soffit,tag=heights[other]
        # Draw one whole tread on a riser. Exposed stair flanks use a
        # full-height skirt, otherwise a 16-unit stair repeats eight times.
        if lower=='STEP4' and raised-floor>16: lower='METAL'
        if lower in ('CRATE1','CRATINY') and raised>floor and raised-floor<128:
            lower='CRATINY'
        opts={}
        if soffit<top and tag<200: opts['offsety_top']=(-soffit)%128
        if raised>floor and lower not in ('STEP4','CRATE1','CRATINY'):
            opts['offsety_bottom']=(-raised)%128
        return side(sec,upper=upper,lower=lower,offset=facing(a,b)%256,**opts)

    def solid(a,b,sec,texture,xoff):
        # Anchor masonry courses at world zero even under a stepped roof.
        offset=(-heights[sec][1])%128
        emit('linedef',v1=vertex(a),v2=vertex(b),blocking=True,
             sidefront=side(sec,texture,offset=xoff,offsety=offset))

    def framed(a,b,sec,trim,i):
        # 32 + 16 + 32 + 16 + 32 = one 128-unit structural module.
        # The strip lights have their own origin and never cross a corner.
        strip='LITE3' if i in (2,3,6,8,9) else 'SUPPORT3'
        for start,end,texture in ((0,32,trim),(32,48,strip),(48,80,'METAL'),
                                  (80,96,strip),(96,128,trim)):
            def point(n):
                return tuple(a[k]+(b[k]-a[k])*n/128 for k in (0,1))
            solid(point(start),point(end),sec,texture,start if texture==trim else 0)

    for (x,y),(sec,wall,trim) in sorted(cells.items()):
        pos=(x,y)
        # Clockwise boundaries keep the sector to the right of each front side.
        corners=[(x,y),(x,y+1),(x+1,y+1),(x+1,y)]
        for k,adj in enumerate([(x-1,y),(x,y+1),(x+1,y),(x,y-1)]):
            back=cells.get(adj)
            trigger=k==1 and adj in actions
            if back and (pos>adj or (sec==back[0] and not trigger)): continue
            a,b=corners[k],corners[(k+1)%4]
            opts={}
            if not back:
                cut=cuts.get(pos)
                if cut is not None:
                    if k==cut: continue
                    if k==(cut-1)%4:
                        b=corners[(cut+1)%4]
                        solid(a,b,sec,walls[pos][0],0)
                        continue
                if pos in doors:
                    emit('linedef',v1=vertex(a),v2=vertex(b),blocking=True,
                         dontpegbottom=True,sidefront=side(sec,'DOORTRAK'))
                    continue
                if pos in walls and k==1 and pos not in cuts:
                    pier,i=walls[pos]
                    if abs(x+.5) in (2.5,4.5,7.5) and i in (3,5,8,9,10):
                        framed(a,b,sec,pier,i)
                        continue
                if pos in frames and k in (0,2):
                    framed(a,b,sec,*frames[pos])
                    continue
                if pos in walls and k in (0,2) and (x+(k==2))!=0:
                    # Recessed pillar returns use a different facing from
                    # the long runs of masonry on the perimeter.
                    if (x<0 and k==2) or (x>=0 and k==0): wallface=walls[pos][0]
                    else: wallface=wall
                    solid(a,b,sec,wallface,facing(a,b)%256)
                    continue
                mid=wall
                if pos in controls and k==0:
                    opts=dict(special=160,arg0=controls[pos],arg1=1,arg2=1,arg3=255,dontdraw=True)
                if pos in panels and k==1:
                    # Each switch is one 64-wide panel between two metal jambs.
                    left,right=(x+.25,y+1),(x+.75,y+1)
                    solid(a,left,sec,'SUPPORT3',0)
                    solid(right,b,sec,'SUPPORT3',0)
                    a,b=left,right
                    mid='SW1EXIT'
                    opts=dict(special=243,playeruse=True)
                if not opts:
                    solid(a,b,sec,mid,facing(a,b)%256)
                    continue
                opts.update(blocking=True,sidefront=side(sec,mid))
            else:
                other,owall,otrim=back
                if adj in doors or pos in doors:
                    door=adj if adj in doors else pos
                    if k==1:
                        if door==pos: a,b=b,a; sec1,sec2=other,sec
                        else: sec1,sec2=sec,other
                        opts.update(special=11,arg0=300+doors[door],arg1=24,
                                    playeruse=True,repeatspecial=True,blocksound=True,blockmonsters=True,
                                    sidefront=side(sec1,upper=f'VVGT{doors[door]:02}',offset=(-x if door==pos else x+1)*128),
                                    sideback=side(sec2,upper='BIGDOOR2'))
                if trigger:
                    opts.update(special=11,arg0=actions[adj],arg1=32,playercross=True)
                if 'sidefront' not in opts:
                    header=lab_headers.get(frozenset((pos,adj)))
                    if header:
                        # Both sides use their normal floor transition. Only
                        # the tall hub's upper face gets the flush sign.
                        if heights[sec][1]>heights[other][1]:
                            opts.update(sidefront=side(sec,upper=header),
                                        sideback=transition(b,a,other,sec,wall,trim))
                        else:
                            opts.update(sidefront=transition(a,b,sec,other,owall,otrim),
                                        sideback=side(other,upper=header))
                    else:
                        opts.update(sidefront=transition(a,b,sec,other,owall,otrim),
                                    sideback=transition(b,a,other,sec,wall,trim))
                opts['twosided']=True
            emit('linedef',v1=vertex(a),v2=vertex(b),**opts)
    data=('\n'.join(blocks)+'\n').encode('ascii')
    offset=len(data)+12
    directory=b''.join(pack('<II8s',p,length,key) for p,length,key in
                        [(12,0,b'TESTMAP'),(12,len(data),b'TEXTMAP'),(offset,0,b'ENDMAP')])
    return pack('<4sII',b'PWAD',3,offset)+data+directory

if __name__=='__main__':
    (SRC/'maps/TESTMAP.wad').write_bytes(generate())
    (SRC/'textures').mkdir(exist_ok=True)
    for i,(name,*rest) in enumerate(ROOMS,1):
        (SRC/f'textures/VVGT{i:02}.png').write_bytes(shutter(i,name,rest[5]))
    for name,(label,tint) in LAB_SIGNS.items():
        (SRC/f'textures/{name}.png').write_bytes(lab_sign(label,tint))
