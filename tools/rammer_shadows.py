"""Bake directional floor masks for Rammer or Prism from real MD3 triangles.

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
    sprite_prefix: str
    carrier_prefix: str
    file_prefix: str
    default_mode: int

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

    @property
    def cvar(self):
        return f'taa_{self.slug}_shadow'


RAMMER = AtlasSpec('TAARammer', 'rammer', 'Q', 'U', 'rs', 1)
PRISM = AtlasSpec('TAAPrism', 'prism', 'W', 'J', 'ps', 3)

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


def groups(defs, spec=RAMMER):
    return {sprite: poses for (actor, sprite), poses in mappings(defs).items()
            if actor == spec.actor}


def sprite_code(group, variant, spec=RAMMER):
    number = group * len(VARIANTS) + variant
    assert number < 1000, 'Directional atlas sprite-name namespace exhausted'
    return f'{spec.sprite_prefix}{number:03}'


def pose_geometry(path, index):
    import numpy as np
    # MODELDEF Scale 1 1 1.2; flat-sprite top is local +X, right is local +Y.
    return [(f[index, :, :3].astype('f') / 64 * (1., 1., 1.2), t)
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


def gpu_bindings(cells, defs, spec=RAMMER):
    """One little carrier sprite per packed GPU page, all using one shader.

    Pose indices are independent of sprite aliases and share the original baked
    masks. The carrier is deliberately nearly transparent if shaders are off.
    """
    poses = list(dict.fromkeys((path, index) for path, index, _ in cells))
    indexes = {pose: i for i, pose in enumerate(poses)}
    pages = math.ceil(len(poses)/(POSES_PER_SIDE**2))
    textures, materials, states, cases = [], [spec.shader_marker], [], []
    for page in range(pages):
        code = f'{spec.carrier_prefix}{page:03}'
        textures.append(f'Sprite {code}A0, {SIZE}, {SIZE} {{ Offset {SIZE//2}, {SIZE//2} '
                        'Patch "graphics/taa/rsbase.png", 0, 0 }')
        materials.append(f'material sprite {code}A0 {{ shader "shaders/rammershadow.fp" '
                         f'texture taaShadowAtlas "graphics/taa/{spec.file_prefix}{page:02}.png" disablealphatest nomipmap }}')
        states.append(f'    ShaderPage{page}: {code} A -1; Stop;')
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
    return poses, textures, '\n'.join(materials)+'\n', methods, states


def bindings(defs, spec=RAMMER):
    """Deterministic texture and state tables; animation aliases reuse tiles."""
    poses = groups(defs, spec)
    # Map (model path, frame, variant) to one packed cell.
    cells = {}
    textures = [spec.marker]
    tile_bindings = []
    cases = []
    states = []
    aliases = {}
    for sprite, frames in poses.items():
        key = tuple(sorted(frames.items()))
        aliases.setdefault(key, []).append(sprite)
    for group, (key, sprites) in enumerate(aliases.items()):
        frames = dict(key)
        letters = ''.join(sorted(frames))
        assert letters == ''.join(chr(65+n) for n in range(len(frames)))
        condition = ' || '.join(f"master.sprite == GetSpriteIndex('{sprite}')" for sprite in sprites)
        cases.append(f"        if ({condition}) {{")
        cases.append('            switch (variant) {')
        for variant in range(len(VARIANTS)):
            code = sprite_code(group, variant, spec)
            cases.append(f'                case {variant}: return SetStateLabel("Atlas{code}");')
            states.append(f'    Atlas{code}: {code} {letters} -1; Stop;')
            for letter, (path, index) in frames.items():
                key = (path, index, variant)
                cells.setdefault(key, len(cells))
                tile_bindings.append((code,letter,key))
        cases.extend(('            }', '        }'))
    unique, gpu_textures, _, gpu_methods, gpu_states = gpu_bindings(cells, defs, spec)
    indexes = {pose: i for i,pose in enumerate(unique)}
    # The fallback sprites and the GPU shader now share exactly the same masks
    # and PNG files, instead of keeping a second copy of the complete atlas.
    for code, letter, (path,index,variant) in tile_bindings:
        page,x,y = gpu_cell(indexes[path,index],variant)
        textures.append(f'Sprite {code}{letter}0, {SIZE}, {SIZE} {{ Offset {SIZE//2}, {SIZE//2} '
                        f'Patch "graphics/taa/{spec.file_prefix}{page:02}.png", {-x}, {-y} }}')
    textures.extend(gpu_textures)
    states.extend(gpu_states)
    script = spec.marker + f'\nclass {spec.shade_class} : TAARammerBlendShade\n{{\n' + (
        f'    override int AtlasMode() {{ return {spec.cvar}; }}\n'
        f'    override class<Actor> AtlasPeerClass() {{ return "{spec.shade_class}"; }}\n\n') + '''
    override double AtlasScale(int variant)
    {
''' + '\n'.join(f'        if (variant <= {tier*DIRECTIONS}) return {units};' for tier, (_, units) in enumerate(TIERS[:-1])) + f'\n        return {TIERS[-1][1]};\n' + '''    }

    override int AtlasDirections() { return ''' + str(DIRECTIONS) + '''; }
    override int AtlasElevations() { return ''' + str(len(TIERS)-1) + '''; }

    override double AtlasSlope(int tier)
    {
''' + '\n'.join(f'        if (tier == {tier}) return {slope};' for tier, (slope, _) in enumerate(TIERS[:-1])) + f'\n        return {TIERS[-1][0]};\n' + '''    }

    override bool SelectAtlas(int variant)
    {
''' + '\n'.join(cases) + '''
        return false;
    }

''' + gpu_methods + '''
    States
    {
''' + '\n'.join(states) + '''
    }
}
'''
    return cells, '\n'.join(textures)+'\n', script


def section(text, marker, next_marker):
    start = text.index(marker)
    end = text.find(next_marker,start+len(marker))
    return text[start:end if end >= 0 else len(text)].rstrip()+'\n'


def replace_section(text, marker, next_marker, content):
    if marker not in text:
        return text.rstrip()+'\n\n'+content
    start = text.index(marker)
    end = text.find(next_marker,start+len(marker))
    tail = text[end:] if end >= 0 else ''
    return text[:start].rstrip()+'\n\n'+content+('\n'+tail if tail else '')


def write_bindings(textures, script, gldefs, spec):
    other = PRISM if spec == RAMMER else RAMMER
    tex = src/'TEXTURES'
    tex.write_text(replace_section(tex.read_text(),spec.marker,other.marker,textures))
    (src/spec.script).write_text(script)
    gl = src/'GLDEFS'
    gl.write_text(replace_section(gl.read_text(),spec.shader_marker,other.shader_marker,gldefs))


def bake(spec=RAMMER):
    import numpy as np
    defs = (src/'MODELDEF').read_text()
    cells, textures, script = bindings(defs, spec)
    poses, _, gldefs, _, _ = gpu_bindings(cells,defs,spec)
    pages = math.ceil(len(poses)/POSES_PER_SIDE**2)
    dest = src/'graphics/taa'
    for page in range(pages):
        image = np.zeros((GPU_PAGE,GPU_PAGE),'uint8')
        start = page*POSES_PER_SIDE**2
        for pose_id, (path,index) in enumerate(poses[start:start+POSES_PER_SIDE**2],start):
            geometry = pose_geometry(path,index)
            airborne = path.endswith('/dive.md3') and 4 <= index <= 10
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
    write_bindings(textures,script,gldefs,spec)
    print(f'{len(cells)} masks, {pages} pages of {GPU_PAGE}x{GPU_PAGE}, {len(groups(defs,spec))} sprite groups')


def bindings_only(spec=RAMMER):
    defs = (src/'MODELDEF').read_text()
    cells, textures, script = bindings(defs, spec)
    _, _, gldefs, _, _ = gpu_bindings(cells,defs,spec)
    write_bindings(textures,script,gldefs,spec)


def check_atlas(archive,spec=RAMMER):
    """No optional dependencies: validate all pose/light bindings and PNG pages."""
    defs = archive.read('MODELDEF').decode()
    cells, tex, code = bindings(defs, spec)
    actual = archive.read('TEXTURES').decode()
    other = PRISM if spec == RAMMER else RAMMER
    assert section(actual,spec.marker,other.marker) == tex
    assert archive.read(spec.script).decode() == code
    assert not any(re.fullmatch(r'graphics/taa/ra\d+\.png',n) for n in archive.namelist())
    poses, _, gl, _, _ = gpu_bindings(cells, defs, spec)
    actual_gl = archive.read('GLDEFS').decode()
    assert section(actual_gl,spec.shader_marker,other.shader_marker) == gl
    gpu_pages = math.ceil(len(poses)/POSES_PER_SIDE**2)
    assert {n for n in archive.namelist() if re.fullmatch(rf'graphics/taa/{spec.file_prefix}\d+\.png',n)} == {
        f'graphics/taa/{spec.file_prefix}{page:02}.png' for page in range(gpu_pages)}
    for page in range(gpu_pages):
        raw = archive.read(f'graphics/taa/{spec.file_prefix}{page:02}.png')
        assert raw[:8] == b'\x89PNG\r\n\x1a\n'
        assert struct.unpack_from('>IIBB',raw,16) == (GPU_PAGE,GPU_PAGE,8,6)
    assert struct.unpack_from('>IIBB',archive.read('graphics/taa/rsbase.png'),16) == (SIZE,SIZE,8,6)
    assert 'shaders/rammershadow.fp' in archive.namelist()
    assert f'server int {spec.cvar} = {spec.default_mode};' in archive.read('CVARINFO').decode()
    assert spec.script in archive.read('ZSCRIPT').decode()
    assert 'actors/atlasblend.zs' in archive.read('ZSCRIPT').decode()
    unique_poses = {pose for frames in groups(defs,spec).values() for pose in frames.values()}
    assert len(VARIANTS) == 81 and len(cells) == len(unique_poses)*len(VARIANTS)
    assert f'"{spec.shade_class}"' in archive.read('MAPINFO').decode()


if __name__ == '__main__':
    spec = PRISM if '--prism' in sys.argv else RAMMER
    bindings_only(spec) if '--bindings-only' in sys.argv else bake(spec)
