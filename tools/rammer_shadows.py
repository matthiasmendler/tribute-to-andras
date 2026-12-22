"""Bake the Rammer's directional floor masks from the actual MD3 triangles.

Optional authoring dependencies: numpy, scipy, Pillow. Normal builds use the
checked-in pages, texture definitions and state table; no rasterizer required.
"""
import math
import re
import struct
from shadows import src, mappings, surfaces, png

MARKER = '// Directional Rammer atlas (tools/rammer_shadows.py)'
SIZE = 64
COLS = 16
PAGE = SIZE * COLS
# A separate overhead tile plus sixteen azimuths for each of five ray slopes.
# Scale is map units / pixel; the wider casts need a larger world-space tile.
DIRECTIONS = 16
TIERS = ((0.0, 1.65), (0.12, 1.85), (0.28, 2.15), (0.45, 2.5),
         (0.68, 3.0), (0.90, 3.5))
VARIANTS = ((0, 0),) + tuple((tier, direction) for tier in range(1, len(TIERS))
                            for direction in range(DIRECTIONS))


def groups(defs):
    return {sprite: poses for (actor, sprite), poses in mappings(defs).items()
            if actor == 'TAARammer'}


def sprite_code(group, variant):
    number = group * len(VARIANTS) + variant
    assert number < 1000, 'Directional atlas sprite-name namespace exhausted'
    return f'Q{number:03}'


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


def bindings(defs):
    """Deterministic texture and state tables; animation aliases reuse tiles."""
    poses = groups(defs)
    # Map (model path, frame, variant) to one packed cell.
    cells = {}
    textures = [MARKER]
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
            code = sprite_code(group, variant)
            cases.append(f'                case {variant}: return SetStateLabel("Atlas{code}");')
            states.append(f'    Atlas{code}: {code} {letters} -1; Stop;')
            for letter, (path, index) in frames.items():
                key = (path, index, variant)
                slot = cells.setdefault(key, len(cells))
                page, tile = divmod(slot, COLS**2)
                x, y = tile % COLS * SIZE, tile // COLS * SIZE
                textures.append(f'Sprite {code}{letter}0, {SIZE}, {SIZE} {{ Offset {SIZE//2}, {SIZE//2} '
                                f'Patch "graphics/taa/ra{page:02}.png", {-x}, {-y} }}')
        cases.extend(('            }', '        }'))
    script = MARKER + '''
class TAARammerAtlasShade : TAARammerBlendShade
{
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

    States
    {
''' + '\n'.join(states) + '''
    }
}
'''
    return cells, '\n'.join(textures)+'\n', script


def bake():
    import numpy as np
    defs = (src/'MODELDEF').read_text()
    cells, textures, script = bindings(defs)
    atlas = [np.zeros((PAGE, PAGE), 'uint8') for _ in range(math.ceil(len(cells)/COLS**2))]
    last_pose = None
    for (path, index, variant), slot in cells.items():
        pose = path, index
        if pose != last_pose:
            geometry = pose_geometry(path, index)
            last_pose = pose
        airborne = path.endswith('/dive.md3') and 4 <= index <= 10
        a = render(geometry, variant, airborne)
        page, tile = divmod(slot, COLS**2)
        x, y = tile % COLS * SIZE, tile // COLS * SIZE
        atlas[page][y:y+SIZE, x:x+SIZE] = a
        if slot % 250 == 0:
            print(f'{slot+1}/{len(cells)} masks', flush=True)
    dest = src/'graphics/taa'
    for page, a in enumerate(atlas):
        (dest/f'ra{page:02}.png').write_bytes(png(a))
    for stale in dest.glob('ra[0-9][0-9].png'):
        if int(stale.stem[2:]) >= len(atlas):
            stale.unlink()
    tex = src/'TEXTURES'
    tex.write_text(tex.read_text().split(MARKER)[0].rstrip()+'\n\n'+textures)
    (src/'actors/rammeratlas.zs').write_text(script)
    print(f'{len(cells)} masks, {len(atlas)} pages, {len(groups(defs))} sprite groups')


def check_atlas(archive):
    """No optional dependencies: validate all pose/light bindings and PNG pages."""
    defs = archive.read('MODELDEF').decode()
    cells, tex, code = bindings(defs)
    actual = archive.read('TEXTURES').decode()
    assert actual[actual.index(MARKER):] == tex
    assert archive.read('actors/rammeratlas.zs').decode() == code
    pages = math.ceil(len(cells)/COLS**2)
    assert {n for n in archive.namelist() if re.fullmatch(r'graphics/taa/ra\d+\.png',n)} == {
        f'graphics/taa/ra{page:02}.png' for page in range(pages)}
    for page in range(pages):
        raw = archive.read(f'graphics/taa/ra{page:02}.png')
        assert raw[:8] == b'\x89PNG\r\n\x1a\n'
        assert struct.unpack_from('>IIBB',raw,16) == (PAGE, PAGE, 8, 6)
    assert 'server int taa_rammer_shadow = 1;' in archive.read('CVARINFO').decode()
    assert 'actors/rammeratlas.zs' in archive.read('ZSCRIPT').decode()
    assert 'actors/atlasblend.zs' in archive.read('ZSCRIPT').decode()
    unique_poses = {pose for frames in groups(defs).values() for pose in frames.values()}
    assert len(VARIANTS) == 81 and len(cells) == len(unique_poses)*len(VARIANTS)
    assert '"TAARammerAtlasShade"' in archive.read('MAPINFO').decode()


if __name__ == '__main__':
    bake()
