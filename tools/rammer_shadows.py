"""Bake directional floor masks for all five monsters from real MD3 triangles.

Optional authoring dependencies: numpy, scipy, Pillow. Normal builds use the
checked-in pages, texture definitions and state table; no rasterizer required.
"""
import math
import re
import struct
import sys
from dataclasses import dataclass
from shadows import src, mappings, surfaces, png

@dataclass(frozen=True)
class AtlasSpec:
    actor: str
    slug: str
    carrier_prefix: str
    file_prefix: str
    extent: float = 1.0
    height: float = 1.2

    @property
    def marker(self):
        return f'// Directional {self.actor[3:]} atlas (tools/rammer_shadows.py)'

    @property
    def shader_marker(self):
        return f'// {self.actor[3:]} GPU atlas (tools/rammer_shadows.py)'

    @property
    def shade_class(self):
        return f'{self.actor}AtlasShade'

    @property
    def script(self):
        return f'actors/{self.slug}atlas.zs'

SPECS = (
    AtlasSpec('TAARammer','rammer','U','rs'),
    AtlasSpec('TAAPrism','prism','J','ps'),
    AtlasSpec('TAASwarmer','swarmer','K','sw',1.,1.),
    AtlasSpec('TAARioter','rioter','L','ri',1.16),
    AtlasSpec('TAASorcerer','sorcerer','N','so',1.34),
)

POSE_GRID = 9  # 9x9 directions/elevations in each pose
POSES_PER_SIDE = 3  # nine poses per GPU atlas page
SIZE = 64
GPU_PAGE = SIZE * POSE_GRID * POSES_PER_SIDE
# A separate overhead tile plus sixteen azimuths for each of five ray slopes.
# Scale is map units / pixel; the wider casts need a larger world-space tile.
DIRECTIONS = 16
TIERS = ((0.0, 1.65), (0.12, 1.85), (0.28, 2.15), (0.45, 2.5),
         (0.68, 3.0), (0.90, 3.5))
VARIANTS = ((0, 0),) + tuple((tier, direction) for tier in range(1, len(TIERS))
                            for direction in range(DIRECTIONS))


def groups(defs, spec):
    return {sprite: poses for (actor, sprite), poses in mappings(defs).items()
            if actor == spec.actor}


def pose_geometry(path, index, spec):
    # Bake in atlas space and restore the per-species extent at draw time.
    return [(f[index, :, :3].astype('f') / 64 * (1., 1., spec.height) / spec.extent, t)
            for f, t in surfaces(path)]


def render(geometry, variant, airborne):
    import numpy as np
    from PIL import Image, ImageDraw
    from scipy.ndimage import gaussian_filter, maximum_filter

    tier, direction = VARIANTS[variant]
    cast, units = TIERS[tier]
    heading = math.tau * direction / DIRECTIONS
    dx, dy = cast * math.cos(heading), cast * math.sin(heading)
    high = SIZE * 2
    canvas = Image.new('L', (high, high))
    draw = ImageDraw.Draw(canvas)
    contact = np.zeros((SIZE, SIZE), 'f')

    for vertices, faces in geometry:
        x, y, z = vertices.T
        z = np.maximum(0, z)
        px = np.rint(high / 2 - .5 + (y + dy*z) * 2 / units).astype('int64')
        py = np.rint(high / 2 - .5 - (x + dx*z) * 2 / units).astype('int64')
        # Never silently crop geometry; leave room for penumbra/filtering.
        assert min(px.min(), py.min()) >= 5 and max(px.max(), py.max()) < high-5, (
            variant, px.min(), py.min(), px.max(), py.max())
        # Union the actual triangle footprints. Deduplicate quantized triangles
        # first (many MD3 faces land on the same tiny set of raster pixels).
        encoded = py * high + px
        tri = np.sort(encoded[faces], axis=1)
        packed = np.unique(tri[:, 0] + high**2 * (tri[:, 1] + high**2 * tri[:, 2]))
        a, b, c = packed % high**2, packed // high**2 % high**2, packed // high**4
        points = np.column_stack((a % high, a // high, b % high, b // high,
                                  c % high, c // high))
        for triangle in points.tolist():
            draw.polygon(triangle, fill=255)

        if not airborne:
            # Add the tight grounding lobe inside the same texture.
            u = np.rint(SIZE/2-.5 + y/units).astype(int)
            v = np.rint(SIZE/2-.5 - x/units).astype(int)
            near = (z < 8) & (u >= 0) & (u < SIZE) & (v >= 0) & (v < SIZE)
            np.maximum.at(contact, (v[near], u[near]), np.exp(-z[near]/3))

    silhouette = np.asarray(canvas.resize((SIZE, SIZE), Image.Resampling.BOX),
                            dtype='f') / 255
    assert silhouette.max() > .5
    core = gaussian_filter(silhouette, .58) * .66
    penumbra = gaussian_filter(silhouette, 1.35) * .20
    feet = gaussian_filter(maximum_filter(contact, 3), .75) * .46
    mask = 1 - (1-core)*(1-penumbra)*(1-feet)
    mask = np.rint(mask*255).astype('uint8')
    assert max(mask[[1,-2],:].max(), mask[:,[1,-2]].max()) < 16
    mask[:1] = mask[-1:] = mask[:,:1] = mask[:,-1:] = 0
    return mask


def gpu_cell(pose_id, variant):
    page, local = divmod(pose_id,POSES_PER_SIDE**2)
    x = (local%POSES_PER_SIDE*POSE_GRID+variant%POSE_GRID)*SIZE
    y = (local//POSES_PER_SIDE*POSE_GRID+variant//POSE_GRID)*SIZE
    return page,x,y


def bindings(defs, spec):
    """Each page has normal and ledge-clipped frames sharing the same masks.

    Pose indices are independent of sprite aliases and share the original baked
    masks. The carrier is deliberately nearly transparent if shaders are off.
    """
    poses = list(dict.fromkeys(pose for frames in groups(defs,spec).values() for pose in frames.values()))
    indexes = {pose: i for i, pose in enumerate(poses)}
    pages = math.ceil(len(poses)/(POSES_PER_SIDE**2))
    textures, materials, states, cases = [spec.marker], [spec.shader_marker], [], []
    for page in range(pages):
        code = f'{spec.carrier_prefix}{page:03}'
        for frame,shader in [('A','rammershadow'),('B','ledgeshadow')]:
            textures.append(f'Sprite {code}{frame}0, {SIZE}, {SIZE} {{ Offset {SIZE//2}, {SIZE//2} '
                            'Patch "graphics/taa/rsbase.png", 0, 0 }')
            materials.append(f'material sprite {code}{frame}0 {{ shader "shaders/{shader}.fp" '
                             f'texture taaShadowAtlas "graphics/taa/{spec.file_prefix}{page:02}.png" disablealphatest nomipmap }}')
        states.append(f'    ShaderPage{page}: {code} AB -1; Stop;')
    for sprite, frames in groups(defs, spec).items():
        cases.append(f"        if (master.sprite == GetSpriteIndex('{sprite}')) {{")
        cases.append('            switch (master.frame) {')
        for letter, pose in sorted(frames.items()):
            cases.append(f'                case {ord(letter)-65}: return {indexes[pose]};')
        cases.extend(('            }', '        }'))
    methods = ('    override int ShaderPoseIndex()\n    {\n' + '\n'.join(cases)
               + '\n        return -1;\n    }\n\n'
               '    override bool SelectShaderPage(int page)\n    {\n        switch (page) {\n'
               + '\n'.join(f'            case {page}: return SetStateLabel("ShaderPage{page}");' for page in range(pages))
               + '\n        }\n        return false;\n    }\n')
    script = (spec.marker + f'\nclass {spec.shade_class} : TAAAtlasShade\n{{\n'
              f'    override double AtlasExtent() {{ return {spec.extent}; }}\n'
              f'    override class<Actor> AtlasPeerClass() {{ return "{spec.shade_class}"; }}\n'
              + methods + '    States\n    {\n' + '\n'.join(states) + '\n    }\n}\n')
    return poses, '\n'.join(textures)+'\n', '\n'.join(materials)+'\n', script


def ledge_shader(base):
    # Reuse the normal atlas sampling and opacity curve. The B frame has
    # a separate RGB layout, so wall and step precision stays unchanged.
    return ("// Generated by tools/rammer_shadows.py --bindings-only\n"
            + base[:base.index('    float heading =')] + """
    int bits = int(encoded.r)*65536+int(encoded.g)*256+int(encoded.b);
    int pose = bits%9;
    bits /= 9;
    float heading = float(bits%64)*0.25;
    bits /= 64;
    float reach = float(bits%16)*0.06;
    bits /= 16;
    float theta = float(bits%32)*0.19634954085;
    float limit = float(bits/32)/112.0;
    vec2 localUV = vTexCoord.st-vec2(0.5);
    float inward = limit-dot(vec2(-localUV.y,localUV.x),vec2(cos(theta),sin(theta)));
    // Antialias only the final pixel at the cut. A fixed UV fade left a
    // bright strip several world units wide in close-up views.
    float pixelWidth = clamp(fwidth(inward),0.00001,0.004);
    if (inward<=0.0) return vec4(0.0);
    float wallFade = smoothstep(0.0,pixelWidth,inward);
""" + base[base.index('    int h0 ='):])


def write_bindings():
    defs = (src/'MODELDEF').read_text()
    (src/'shaders/ledgeshadow.fp').write_text(ledge_shader((src/'shaders/rammershadow.fp').read_text()))
    textures,materials = [],[]
    for spec in SPECS:
        _,tex,gl,script = bindings(defs,spec)
        textures.append(tex)
        materials.append(gl)
        (src/spec.script).write_text(script)
    for name,marker,sections in [('TEXTURES',SPECS[0].marker,textures),
                                 ('GLDEFS',SPECS[0].shader_marker,materials)]:
        path=src/name
        path.write_text(path.read_text().split(marker)[0].rstrip()+'\n\n'+'\n'.join(sections))


def bake(spec):
    import numpy as np
    poses,_,_,_ = bindings((src/'MODELDEF').read_text(),spec)
    pages = math.ceil(len(poses)/POSES_PER_SIDE**2)
    dest = src/'graphics/taa'
    for page in range(pages):
        image = np.zeros((GPU_PAGE,GPU_PAGE),'uint8')
        start = page*POSES_PER_SIDE**2
        for pose_id, (path,index) in enumerate(poses[start:start+POSES_PER_SIDE**2],start):
            geometry = pose_geometry(path,index,spec)
            airborne = ((path.endswith('/dive.md3') and 4 <= index <= 10)
                        or (path.endswith('/ledge.md3') and index < 15))
            for variant in range(len(VARIANTS)):
                _, x,y = gpu_cell(pose_id,variant)
                image[y:y+SIZE,x:x+SIZE] = render(geometry,variant,airborne)
        (dest/f'{spec.file_prefix}{page:02}.png').write_bytes(png(image))
        print(f'{min((page+1)*POSES_PER_SIDE**2,len(poses))}/{len(poses)} poses',flush=True)
    for stale in dest.glob(f'{spec.file_prefix}[0-9][0-9].png'):
        if int(stale.stem[2:]) >= pages:
            stale.unlink()
    # Alpha 1/255 keeps a full-sized quad but is effectively invisible with
    # material shaders disabled. No large colored carrier squares in fallback.
    (dest/'rsbase.png').write_bytes(png(np.ones((SIZE,SIZE),'uint8')))
    print(spec.actor,len(poses)*len(VARIANTS),'masks',pages,'pages')


def check_atlas(archive):
    defs=archive.read('MODELDEF').decode()
    for spec in SPECS:
        poses,tex,gl,script=bindings(defs,spec)
        assert poses and tex in archive.read('TEXTURES').decode()
        assert gl in archive.read('GLDEFS').decode()
        assert archive.read(spec.script).decode()==script
        assert spec.script in archive.read('ZSCRIPT').decode()
        assert f'"{spec.shade_class}"' in archive.read('MAPINFO').decode()
        pages=math.ceil(len(poses)/9)
        for page in range(pages):
            raw=archive.read(f'graphics/taa/{spec.file_prefix}{page:02}.png')
            assert raw[:8]==b'\x89PNG\r\n\x1a\n'
            assert struct.unpack_from('>IIBB',raw,16)==(GPU_PAGE,GPU_PAGE,8,6)
    assert archive.read('shaders/ledgeshadow.fp').decode()==ledge_shader(archive.read('shaders/rammershadow.fp').decode())
    assert struct.unpack_from('>IIBB',archive.read('graphics/taa/rsbase.png'),16)==(SIZE,SIZE,8,6)
    assert 'server int taa_shadows = 2;' in archive.read('CVARINFO').decode()
    assert 'taa_shadows' in archive.read('MENUDEF').decode()


if __name__ == '__main__':
    import argparse
    parser=argparse.ArgumentParser()
    parser.add_argument('--bindings-only',action='store_true')
    parser.add_argument('--monster',choices=[s.slug for s in SPECS])
    args=parser.parse_args()
    if not args.bindings_only:
        for spec in SPECS:
            if not args.monster or spec.slug==args.monster: bake(spec)
    write_bindings()
