"""Generate an animated MD3 for the refracted beam, using only the standard library."""
from math import sin, cos, pi, tau
from pathlib import Path
from struct import pack

def generate():
    frames, rings, sides = 16, 49, 12
    layers = (.91,1.26,1.63,2.1,2.8,3.8,5.1,7.3)
    faces, uv, xyz, bounds = [bytearray() for _ in range(4)]
    for layer in range(len(layers)):
        for j in range(rings):
            for i in range(sides):
                uv.extend(pack('<2f',(layer+.5)/8,.5))
                if j+1<rings:
                    a=(layer*rings+j)*sides+i
                    b=a-i+(i+1)%sides
                    faces.extend(pack('<6i',a+sides,b,a,a+sides,b+sides,b))
    for f in range(frames):
        bounds.extend(pack('<10f16s',-14,-14,0,14,14,64,0,0,32,70,('wave%d'%f).encode()))
        for radius in layers:
            for j in range(rings):
                u=j/(rings-1)
                phase=tau*(3*u-f/frames)
                fade=sin(pi*u)
                x=fade*(1.55*sin(phase)+.25*sin(2*phase))
                y=fade*.88*cos(phase)
                r=radius*(1+fade*(.22*cos(phase)+.09*cos(2*phase)))
                for i in range(sides):
                    a=tau*i/sides
                    xyz.extend(pack('<3h2B',round((x+r*cos(a))*64),round((y+r*sin(a))*64),round(u*4096),64,round(256*i/sides)))
    sf=108+len(bounds)
    st=108+len(faces)
    vt=st+len(uv)
    end=vt+len(xyz)
    return (pack('<4si64s9i',b'IDP3',15,b'ripple',0,frames,0,1,0,108,sf,sf,sf+end)+bounds+
            pack('<4s64s10i',b'IDP3',b'wave',0,frames,0,len(uv)//8,len(faces)//12,108,st,st,vt,end)+faces+uv+xyz)

if __name__=='__main__':
    (Path(__file__).resolve().parents[1]/'src/models/vesper/ripple.md3').write_bytes(generate())
