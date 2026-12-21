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
    ('RAMMER',   6,21,11,'BRICK7','FLOOR5_1',(255,62,29), (H,H),(R,R)),
    ('PRISM',    8,19, 9,'MARBLE1','FLOOR7_2',(255,192,87), (P,P),(P,P)),
    ('CROSSFIRE',8,20,10,'METAL2','FLAT5_4',(42,218,255), (S,V),(HIGH,V)),
    ('STAMPEDE', 7,22,12,'STONE3','FLOOR4_8',(255,74,45), (H,H),(P,HIGH)),
    ('FEEDBACK', 9,21,10,'TEKGREN2','FLOOR5_1',(173,79,255), (H,S),(V,P)),
    ('FUSION',  12,26, 9,'METAL2','FLOOR4_8',(68,206,255), (H,H),(V,P)),
    ('BLACKOUT',12,26, 9,'STONE2','FLAT5_4',(166,77,255), (H,H),(V,P)),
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
    def chunk(tag,data):
        return pack('>I',len(data))+tag+data+pack('>I',zlib.crc32(tag+data))
    raw=b''.join(b'\0'+bytes(c for rgb in line for c in rgb) for line in pixels)
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',pack('>IIBBBBB',256,128,8,2,0,0,0))+
            chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b''))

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
    portals={}
    panels={}
    doors={}
    def tile(x,y,z=0,top=320,flat='FLOOR4_8',ceil='CEIL3_5',level=110,
             wall='METAL2',tag=0,trim='SUPPORT3',group=0):
        key=(group,z,top,flat,ceil,level,tag)
        if key not in sectors:
            sectors[key]=emit('sector',heightfloor=z,heightceiling=top,texturefloor=flat,
                              textureceiling=ceil,lightlevel=level,id=tag)
        cells[x,y]=(sectors[key],wall,trim)
    def thing(t,x,y,z=0,a=270,**opts):
        emit('thing',type=t,x=round(x*128),y=round(y*128),height=z,angle=a,
             single=True,coop=True,dm=False,skill1=True,skill2=True,skill3=True,
             skill4=True,skill5=True,**opts)
    def lamp(x,y,z,color,size):
        thing(9800,x,y,z,0,arg0=color[0],arg1=color[1],arg2=color[2],arg3=size)
    def supply(y,i):
        for x in range(-3,3):
            for j in range(4):
                tile(x,y+j,top=128,level=142,wall='STARTAN3',group=-i,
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
    origin=-116
    for i,(name,w,h,mid,wall,flat,tint,pair,upper) in enumerate(ROOMS,1):
        supply(origin-5,i)
        dark=i==10
        arena=i>=9
        ambient=0 if dark else (158 if arena else 146)
        decks=[mid,mid+1]
        if arena: decks.extend([h-10,h-9])
        bridge=100+i
        trap=200+i
        # The catwalk surface is 128 above the main lane, with 104 underneath.
        tile(20,origin,104,128,'CEIL5_2','FLAT5_4',ambient,'METAL2',group=1000+i)
        controls[20,origin]=bridge
        for x in range(-w,w):
            dist=min(x+w,w-1-x)
            for y in range(h):
                row=origin+y
                edge=min(y,h-1-y)
                if edge<2 and dist<2-edge: continue
                z=0
                top=384 if arena else 320
                level=ambient
                surf=flat
                roof='CEIL3_5'
                side=wall
                fascia='SUPPORT3'
                # Offset buttresses leave the centre clear for full-length charges.
                if dist in (2,3) and y in (mid-3,h-5) and not arena and i not in (4,7):
                    if (x>0)==(i%2==0) or i in (3,5): continue
                if arena and dist in (3,4,7) and y in (5,6,h-7,h-6): continue
                if dist==2 and edge==3 and i in (2,3,6,8):
                    z=64
                    surf='CEIL5_2'
                onbridge=y in decks
                if arena and mid<y<h-9 and x in (-6,-5,4,5): onbridge=True
                # Staircases run up the outer walls. In arenas a second pair descends.
                if dist<2:
                    if y<=mid+1:
                        z=16*min(8,max(0,8+y-mid))
                    elif arena:
                        z=16*min(8,max(0,8+(h-9)-y))
                    else:
                        z=16*min(8,max(0,8+mid+1-y))
                    onbridge=False
                    surf='STEP1' if 0<z<128 else 'FLAT5_4'
                    fascia='STEP4'
                    side='METAL2' if y%3==0 else wall
                if dist==2 and y in decks and i in (3,5,8,9,10): side='SUPPORT3'
                if abs(x+.5)<1 and not onbridge: surf='FLOOR0_1'
                if dist in (1,2) and y%4==1 and not dark:
                    roof='TLITE6_5'
                    level+=38
                if dist>=2 and y%5==1 and not onbridge:
                    top-=40
                    roof='CEIL5_2'
                if not dark and dist>=2 and y in (1,h-2):
                    level+=16
                tile(x,row,z,top,surf,roof,level,side,bridge if onbridge else 0,fascia,i+100 if y==5 else i)
                if y==5:
                    actions[x,row]=trap
        # Two closed recesses behind the player open together on crossing row five.
        for sign in (-1,1):
            x=2 if sign==1 else -3
            tile(x,origin,top=160,level=ambient,wall=wall,group=500+i)
            tile(x,origin+1,top=0,wall='DOORTRAK',tag=trap,group=i)
            for adjacent in (x-1,x+1):
                cells.pop((adjacent,origin),None)
            thing(R,x+.5,origin+.5,0,90,ambush=True)
            # Arch lights and cool counterlight on each landing.
            if not dark:
                lamp(sign*2.5,origin+.55,115,tint,124)
                for j,y in enumerate(range(3,h-1,4)):
                    lamp(sign*(w-1.55),origin+y+.5,128,tint if j%2==0 else (119,137,205),230)
                for y in decks[::2]:
                    lamp(sign*(w-2.8),origin+y+1,188,tint,202)
                    lamp(sign*1.7,origin+y+1,76,tint,153)
                for y in (2,h-2):
                    lamp(sign*1.35,origin+y,142,(217,186,149),162)
                if arena:
                    for y in (5,13,21):
                        lamp(sign*6.25,origin+y,214,(187,88,255),244)
                    lamp(sign*2.6,origin+13,180,tint,255)
                for y in (mid-3,mid+4):
                    lamp(sign*1.95,origin+y+.5,166,(175,181,207),238)
                for y in decks[::2]:
                    lamp(sign*1.75,origin+y+.65,229,tint,199)
            thing(2012,sign*(w-1.5),origin+mid+.5)
            thing(17 if i%2 else 2049,sign*(w-.5),origin+mid+1.5)
            thing(2012,sign*1.45,origin+h-1.5)
            if i>=6:
                thing(2046,sign*2.5,origin+3.5)
        def enemy(t,x,y,z=0,a=270):
            assert (int(x//1),origin+int(y//1)) in cells,(i,t,x,y)
            thing(t,x,origin+y,z,a,ambush=True)
        for j,sign in enumerate((-1,1)):
            enemy(pair[j],sign*1.25,mid+2.7+j*1.5)
            enemy(upper[j],sign*2.25,mid+1,128)
            enemy(R,sign*(w-2.65),mid+.5,128)
            if i<=5:
                enemy(pair[j],sign*1.65,h-2.6)
            elif not arena:
                enemy(GROUND,sign*2.25,h-3.5)
                enemy(HIGH,sign*(w-1.2),mid+1.3)
                enemy(R,sign*3.1,h-2.2)
            else:
                enemy(P,sign*1.35,h-9,128)
                enemy(V,sign*5.5,13,128)
                enemy(S,sign*3.25,13)
                enemy(H,sign*1.55,16.75)
                enemy(R,sign*6.75,14.4)
                enemy(R,sign*3.85,h-9,128)
                enemy(S,sign*2.3,h-2.6)
                enemy(GROUND,sign*5.75,h-3.4)
                enemy(HIGH,sign*7.5,h-9.5,128)
                thing(2013,sign*8.4,origin+13)
                thing(17,sign*4.4,origin+12.4)
        origin+=h+5
    # Recessed exit switch beyond the blackout arena.
    for x in (-1,0):
        tile(x,origin-5,top=128,level=130,wall='EXITSTON',group=990)
        panels[x,origin-5]=True
    def vertex(pt):
        if pt not in verts: verts[pt]=emit('vertex',x=pt[0]*128,y=pt[1]*128)
        return verts[pt]
    def side(sec,mid='-',upper='-',lower='-',offset=0):
        return emit('sidedef',sector=sec,texturemiddle=mid,texturetop=upper,texturebottom=lower,offsetx=offset)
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
                mid=wall
                if pos in controls and k==0:
                    opts=dict(special=160,arg0=controls[pos],arg1=1,arg2=1,arg3=255,dontdraw=True)
                if pos in panels and k==1:
                    mid='SW1EXIT'
                    opts=dict(special=243,playeruse=True)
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
                                    sidefront=side(sec1,upper=f'VVGT{doors[door]:02}',offset=(x+1)*128),
                                    sideback=side(sec2,upper='BIGDOOR2'))
                if trigger:
                    opts.update(special=11,arg0=actions[adj],arg1=32,playercross=True)
                if 'sidefront' not in opts:
                    opts.update(sidefront=side(sec,upper=owall,lower=otrim),
                                sideback=side(other,upper=wall,lower=trim))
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
