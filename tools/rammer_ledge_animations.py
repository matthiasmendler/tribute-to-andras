"""Export the supplied Mixamo Rammer clips as in-place MD3 poses.

Run in Blender 4.x:
  blender -b -t 4 -P tools/rammer_ledge_animations.py -- Falling.fbx "Falling To Roll.fbx"
Both clips use their embedded texture_19.png UV layout. Keep ledge.png
as the normal skin for these poses. The rush model uses a different unwrap.
The actor handles gravity and translation. No FBX is needed at runtime.
"""
import math
import struct
import sys
from pathlib import Path
import bpy
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "src/models/rammer/ledge.md3"
# Match the existing Rammer's approximately 53-map-unit standing mesh,
# before MODELDEF's 1.2 vertical scaling.
SCALE = 6.35
FALL_FRAMES = list(range(1, 136, 9))
ROLL_FRAMES = list(np.linspace(5, 40, 15))

def clip(path, samples):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.fbx(filepath=str(path))
    scene = bpy.context.scene
    arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
    obj = next(o for o in bpy.data.objects if o.type == 'MESH')
    hip = next(b for b in arm.pose.bones if 'Hips' in b.name)
    bpy.context.view_layer.objects.active = obj
    # Decimate the rest shape before deformation, retaining skin weights and UVs.
    m = obj.modifiers.new('Runtime triangulated mesh', 'DECIMATE')
    m.ratio = 24000 / len(obj.data.polygons)
    m.use_collapse_triangulate = True
    bpy.ops.object.modifier_move_up(modifier=m.name)
    bpy.ops.object.modifier_apply(modifier=m.name)
    mesh = obj.data
    mesh.calc_loop_triangles()
    uv = mesh.uv_layers.active.data
    keys = {}
    verts, st, tris = [], [], []
    for tri in mesh.loop_triangles:
        ids = []
        for loop in tri.loops:
            idx = mesh.loops[loop].vertex_index
            u,v = uv[loop].uv
            key = (idx, round(float(u),7), round(float(v),7))
            if key not in keys:
                keys[key] = len(verts)
                verts.append(idx)
                st.append((u,1-v))
            ids.append(keys[key])
        tris.append(ids[::-1])  # MD3 front faces use the existing Rammer winding.
    verts = np.array(verts)
    st = np.array(st,dtype='<f4')
    tris = np.array(tris,dtype='<i4')
    poses = []
    scene.frame_set(1)
    first = arm.matrix_world @ hip.head
    for sample in samples:
        scene.frame_set(int(sample), subframe=float(sample)%1)
        ev = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
        me = ev.to_mesh()
        pos = np.array([ev.matrix_world @ v.co for v in me.vertices])
        normals = np.array([ev.matrix_world.to_3x3() @ v.normal for v in me.vertices])
        # Mixamo faces -Y, MD3 faces +X. Rotation retains handedness.
        h = arm.matrix_world @ hip.head
        pos[:,0] -= h.x - first.x
        pos[:,1] -= h.y
        # The falling pose is airborne; the landing roll stays on the floor.
        pos[:,2] -= pos[:,2].min()
        pos = np.column_stack((-pos[:,1],pos[:,0],pos[:,2])) * SCALE
        normals = np.column_stack((-normals[:,1],normals[:,0],normals[:,2]))
        normals /= np.maximum(1e-10,np.linalg.norm(normals,axis=1))[:,None]
        poses.append((pos[verts],normals[verts]))
        ev.to_mesh_clear()
    return st,tris,poses

def md3(s,t,poses):
    n,nv,nt=len(poses),len(s),len(t)
    head=struct.pack
    frames=b''
    xyz=b''
    for i,(p,norm) in enumerate(poses):
        mn,mx=p.min(0),p.max(0)
        center=(mn+mx)/2
        radius=np.linalg.norm(p-center,axis=1).max()
        frames+=head('<10f16s',*mn,*mx,*center,radius,('pose%d'%i).encode())
        q=np.rint(p*64)
        assert np.max(np.abs(q))<32767
        lat=(np.arctan2(norm[:,1],norm[:,0])%(2*math.pi))*255/(2*math.pi)
        lng=np.arccos(np.clip(norm[:,2],-1,1))*255/(2*math.pi)
        packed=np.rint(lat).astype('uint16')*256+np.rint(lng).astype('uint16')
        a=np.empty((nv,4),dtype='<i2')
        a[:,:3]=q
        a[:,3]=packed.view('int16')
        xyz+=a.tobytes()
    # Existing UZDoom models use a single high-vertex-count surface.
    otri=108
    ost=otri+t.nbytes
    ox=ost+s.nbytes
    end=ox+len(xyz)
    surf=head('<4s64s10i',b'IDP3',b'rammer',0,n,0,nv,nt,otri,ost,ost,ox,end)
    off=108+len(frames)
    return head('<4si64s9i',b'IDP3',15,b'ledge',0,n,0,1,0,108,off,off,off+end)+frames+surf+t.tobytes()+s.tobytes()+xyz

if __name__ == '__main__':
    f,r=sys.argv[sys.argv.index('--')+1:]
    st,tris,fall=clip(f,FALL_FRAMES)
    st2,tris2,roll=clip(r,ROLL_FRAMES)
    assert np.array_equal(tris,tris2) and np.allclose(st,st2), 'FBX meshes differ'
    OUT.parent.mkdir(parents=True,exist_ok=True)
    OUT.write_bytes(md3(st,tris,fall+roll))
    print(OUT, len(st),len(tris),len(fall),len(roll))
