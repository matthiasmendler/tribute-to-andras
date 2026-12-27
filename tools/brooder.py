"""Rebuild from the original Sogni GLB. Requires NumPy and Pillow."""
import io
import json
import struct
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

src = Path(__file__).resolve().parents[1] / 'src'
out = src / 'models/brooder'
with open(sys.argv[1], 'rb') as f:
    f.seek(12)
    size, tag = struct.unpack('<II', f.read(8))
    gltf = json.loads(f.read(size))
    f.read(8)
    binary = f.read()

def view(index):
    desc = gltf['bufferViews'][index]
    offset = desc.get('byteOffset', 0)
    return binary[offset:offset+desc['byteLength']]

def xyz(index):
    a = np.frombuffer(view(index), '<f').reshape(-1, 3)
    return a[:, [2, 0, 1]].copy()

pos = xyz(0) * 78
pos[:, 2] += 28
normal = xyz(3)
uv = np.frombuffer(view(2), '<f').reshape(-1, 2)
tri = np.frombuffer(view(1), '<I').reshape(-1, 3)
assert len(pos) == len(normal) == len(uv) == 44184 and tri.max() < len(pos)
base, orm, bump = [Image.open(io.BytesIO(view(i))).convert('RGB') for i in (5,6,7)]
base.save(out/'skin.jpg', quality=94, subsampling=0)
bump.resize((1024,1024)).save(out/'normal.jpg', quality=95, subsampling=0)
for channel, name in enumerate(('ao','rough','metal')):
    orm.getchannel(channel).resize((1024,1024)).save(out/(name+'.png'))

# Top silhouette, centered on the actor's floor projection.
mask = Image.new('RGBA',(160,160))
draw = ImageDraw.Draw(mask)
points = np.rint(80-2*pos[:,[1,0]]).astype(int).tolist()
for a,b,c in tri:
    draw.polygon([tuple(points[i]) for i in (a,b,c)],fill=(0,0,0,255))
from shadows import png
(src/'sprites/BDSHA0.png').write_bytes(png(np.asarray(mask)[:,:,3], center=True))

# Feather both hinge seams and the neck. Use identical weights at UV splits.
x, _, z = pos.T
front = np.clip((x+10)/18,0,1)
jaw = np.clip((22-z)/6,0,1)*np.clip((x-6)/10,0,1)
rear = np.clip((25-z)/7,0,1)*np.clip((-x-13)/9,0,1)
weights = np.column_stack((front*(1-jaw),front*jaw,(1-front)*(1-rear),(1-front)*rear))
weights = np.rint(weights*255).astype(int)
weights[np.arange(len(pos)),weights.argmax(axis=1)] += 255-weights.sum(axis=1)
assert weights.min() >= 0 and weights.max() <= 255
indices = np.tile(np.array([1,2,3,4],dtype='u1'),(len(pos),1))

# IQM v2. Each clip is a pose, interpolated by MODELDEF.
joints = [('root',-1,(0,0,28)),('front',0,(0,0,0)),('front_jaw',1,(8,0,-9)),
          ('rear',0,(-9,0,1)),('rear_jaw',3,(-7,0,-7))]
clips = [('idle',0,0,0),('shout',1,12,0),('lay',1,12,-16)]
buf = bytearray(124)
def append(data):
    start = len(buf)
    buf.extend(data)
    buf.extend(bytes(-len(buf)%4))
    return start

def pack(fmt,*values):
    return struct.pack('<'+fmt,*values)

names = bytearray(b'\0')
def label(s):
    i = len(names)
    names.extend(s.encode()+b'\0')
    return i

mesh = append(pack('6I',label('body'),label('skin.jpg'),0,len(pos),0,len(tri)))
arrays = bytearray()
for kind,fmt,values in [(0,7,pos),(1,7,uv),(2,7,normal),(4,1,indices),(5,1,weights.astype('u1'))]:
    arrays.extend(pack('5I',kind,0,fmt,values.shape[1],append(values.tobytes())))
va = append(arrays)
faces = append(tri.tobytes())
adj = append(b'\xff'*tri.nbytes)
bones = bytearray()
poses = bytearray()
channels = []
for i,(name,parent,local) in enumerate(joints):
    bind = [*local,0,0,0,-1,1,1,1]
    bones.extend(pack('Ii10f',label(name),parent,*bind))
    frames = np.tile(np.array(bind,float),(len(clips),1))
    for j,(_,lift,opened,laid) in enumerate(clips):
        if i == 0:
            frames[j,2] += lift
        if i in (2,4):
            angle = np.radians(opened if i == 2 else laid)/2
            frames[j,[4,6]] = -np.sin(angle),-np.cos(angle)
    low = frames.min(axis=0)
    scale = np.ptp(frames,axis=0)/65535
    bits = 0
    for k in np.flatnonzero(scale):
        bits |= 1 << int(k)
        channels.append(np.rint((frames[:,k]-low[k])/scale[k]))
    poses.extend(pack('iI20f',parent,bits,*low,*scale))
jo = append(bones)
po = append(poses)
an = append(b''.join(pack('IIIfI',label(c[0]),i,1,10,0) for i,c in enumerate(clips)))
fr = append(np.column_stack(channels).astype('<u2').tobytes())
bounds = append(pack('8f',-41,-36,-8,41,36,60,55,80)*len(clips))
tx = append(names)
buf[:124] = pack('16s27I',b'INTERQUAKEMODEL',2,len(buf),0,len(names),tx,1,mesh,
                  5,len(pos),va,len(tri),faces,adj,len(joints),jo,len(joints),po,
                  len(clips),an,len(clips),len(channels),fr,bounds,0,0,0,0)
(out/'brooder.iqm').write_bytes(buf)
