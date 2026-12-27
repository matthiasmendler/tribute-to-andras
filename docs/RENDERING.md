# Rendering, lighting and performance

TTA combines model-based actors, PBR materials, dynamic lights, custom ground/wall shadows and screen-space optics. The manual scenarios below are for the maintainer. See [Architecture](ARCHITECTURE.md) for the module layout and [Roadmap](ROADMAP.md) for reported issues.

## Models and materials

- Monsters use game-ready MD3 models keyed to sprite/state names through `src/MODELDEF`. Rammer and Prism switch meshes between some poses; Swarmer, Rioter and Sorcerer primarily select different frames in their existing models. Frame counts and definition mappings matter for animation and the shadow bake.
- Bubbletron uses IQM animation clips. Resonator uses ZScript with sprite states and brightmaps. Check its flash, pulse and burst states separately from the lens pass.
- `src/GLDEFS` declares PBR materials and state-bound light emitters. The exact material maps differ by creature: normal, roughness, metallic, ambient occlusion and brightmaps where present. Keep the existing color/material conventions when replacing a mesh or texture. Brightmaps and actor dynamic lights serve different purposes; preserve both when required.
- Original authoring scenes are not the runtime meshes. Keep authoring exports outside the game-ready roots. Change model/frame mappings and rebake associated shadows together when silhouette or animation frames change. Validate on the intended engine before assuming an updated model is ready.

Rammer ledge clips use `models/rammer/ledge.md3` (RMFL/RMVF fall, RMRL/RMVR roll). The exporter `tools/rammer_ledge_animations.py` samples the supplied FBX clips and strips root movement because the actor owns its physics. Both FBXs contain the same base colour image. Use its opaque 2048px export `ledge.png` for normal poses and `null.png` for empowered ones. The running skin and its PBR maps have different UVs. The generated atlas marks fall poses airborne and roll poses grounded.

## Shared monster shadow system

### Source ownership

| File | Role |
| --- | --- |
| [shadows.zs](../src/actors/shadows.zs) | TAAShadowHandler registers casters/emitters; TAAGroundShade manages distance quality, support alignment, light selection, blob fallback and airborne offsets. |
| [atlasblend.zs](../src/actors/atlasblend.zs) | TAAAtlasShade handles common GPU pose selection, two reusable pose sprites, wall/step projection, ledge clipping and encoded shader parameters. |
| src/actors/*atlas.zs | Generated species-specific pose/frame/page mappings for all five monsters. |
| [shadowframes.zs](../src/actors/shadowframes.zs) | Mask selection for supported actors, including fragment silhouettes. |
| src/shaders/rammershadow.fp | Common four-mask shader for all five species, with wall/step projection. |
| src/shaders/ledgeshadow.fp | Generated companion shader with encoded ledge clipping. |
| src/graphics/taa/ and GLDEFS/TEXTURES | Checked-in atlas pages, masks and material/sprite bindings. |
| [tools/rammer_shadows.py](../tools/rammer_shadows.py), [tools/shadows.py](../tools/shadows.py) | Atlas and fragment/blob generation; verification helpers. |

Despite the legacy name `rammershadow.fp`, the dynamic atlas path is shared across Swarmer, Rioter, Sorcerer, Rammer and Prism. Extend the shared path instead of restoring separate experimental per-monster algorithms casually.

### Runtime flow

1. The event handler records known dynamic emitters (map PointLights and selected effect actors) and attaches the appropriate shadow controller when a supported creature, fragment or Vault display spawns. It removes dead light references.
2. The body controller evaluates nearest player distance in 3D, current shadow quality, pose visibility and support. This is simulated actor state. It must remain consistent between co-op peers.
3. For detailed body shadows, choose the dominant visible light. The implementation scores candidate brightness/reach, retains the previous runner-up when it is within 82% of the strongest candidate, tries the two leading candidates against geometry, and falls back to an overhead cast if neither is valid. Sample the light direction every three tics (phased across controllers); smooth transitions between samples.
4. Sample the ground around the support plane; align the shadow to a continuous slope or solid 3D floor. A bounded airborne offset follows light direction, with decreasing opacity when the caster is far above the support.
5. The common atlas shader maps the current pose and local cast direction to silhouette masks. Wall, step and ledge handling can influence or clip that projection. The controller reuses the auxiliary sprites across transitions.
6. On hide/cull or destroy, release transient or subordinate shadow actors as appropriate. Far or inactive controllers avoid costly detail work.

### Atlas format and interpolation

- Each pose is baked from actual model triangles into a 9×9 set of 64-pixel alpha tiles: one overhead mask plus 16 azimuths at each of five ray-slope tiers (81 total). The generator uses slopes 0, 0.12, 0.28, 0.45, 0.68, 0.90 with per-tier world-space scale.
- Nine poses per page occupy a 3×3 page of those pose grids (1728×1728 pixels). A generated state selects the page and the shader selects its local pose index.
- Fullbright stencil RGB encodes heading, reach and pose (or receiver/clipping parameters). The shader reconstructs the values and emits a black translucent shadow. Do not tint these carriers or reinterpret encoded RGB as lighting color.
- Render-time blending uses up to four directional masks (two azimuths × two slopes), with explicit bilinear texel sampling inside tiles. Four masks are not four light sources. Per-slope world-space remapping avoids stretching the cast geometry.
- Pose transitions crossfade between two reusable shader sprites with a nominal two-tic fade. Wait until a slot has reached zero opacity before replacing its pose. The UZDoom INTERPOLATEALPHA/angle path interpolates between game tics, avoiding sudden changes at higher render rates. Older engines lacking interpolation may show tic-based fades and must be tested separately.

### Quality menu and distance limits

`src/CVARINFO` defines the server-scoped `taa_shadows` setting, default 2, and MENUDEF exposes it in Options → Tribute to Andras → Shadows.

| Mode | Value | Body shadows | Fragment shadows |
| --- | ---: | --- | --- |
| Off | 0 | All hidden | Hidden |
| Blob | 1 | Simple floor oval, distance fade | Hidden |
| Dynamic (default) | 2 | Detailed nearby; blends to blob from 512 to 640 units; fades from 1152 to 1408 | Single mask, fades from 512 to 640 |
| Full | 3 | Detailed without distance limit | Single mask without distance limit |

Dynamic and Full require hardware rendering with custom material shader support. Full can render expensive distant effects in populated maps even behind doors. Prefer Dynamic for normal play, especially mobile. Off and Blob are useful baselines and fallback options. The old per-creature experiment CVARs are historical.

### Floor, wall and ledge handling

A detailed cast is supported on common flat floors, continuous slopes and solid 3D floor decks. A single nearby wall or flat raised step can receive the projected silhouette (including a step's top when supported). The controller caches geometric probes and recomputes placement distances as the caster moves.

On flat support, `ClipLedge` detects a nearby drop with block-line/support checks. Encode the edge distance and normal for the ledge shader to clip the cast at the floor boundary, with final-pixel antialiasing. Keep the shader parameter encoding/decoding, atlas layout, and generated bindings synchronized.

Known approximation limits in the implementation:

- A single dominant visible light drives the cast; it does not produce physical multiple-light shadows.
- A single wall/step or one ledge is solved at a time; wall/step handling takes priority. Corners, narrow steps, successive steps, slope transitions and portals can show clipping, switching or spill.
- Ledge clipping does not reproject the missing shadow onto the lower floor. Blob mode intentionally keeps the simple oval.
- Pose and depth blending can reveal soft transitions as light moves. Validate the improvement against the extra sampling and actor overhead before increasing atlas resolution or receiver count.

## Screen-space effects

Screen postprocessing is separate from world-space simulation and collision.

| Pass | Source | Budget / behaviour |
| --- | --- | --- |
| CantorCompression | rioter.zs / CantorPressureFX; src/shaders/cqpressure.fp; src/GLDEFS | Per-player pressure distortion, up to 4 visible shared Swarmer/Rammer lens sources, and 4 separate Prism core bloom sources. |
| BubbletronLensing | modules/weapons/shared/actors/pulse_lens.zs / TTAPulseLensFX; shared/shaders/tta_pulse.fp | Up to 4 visible missile lenses; uses explicit Bubbletron lens radius. |
| ResonatorLensing | Same shared script/shader | Up to 4 visible Resonator pulse/burst lenses; scales from actor radius. |

The monster effect controller selects visible sources and writes uniforms for the local camera. Pressure strength is driven by actual hits and decays; Prism bloom uses radiance, not health/damage. The weapon passes keep separate slot budgets, share the shader and account for viewport, FOV, pitch and aspect. Exclude sources behind cover, outside the view or no longer active; deactivate empty passes and clear on world unload.

For a misplaced helmet reticle, trace `TTAFlightHelmet.DoEffect` (lead) and `TTAHelmetHUD.Project` / `RenderOverlay` (screen position) in [helmet.zs](../modules/weapons/shared/actors/helmet.zs). Compare a stationary target at different FOVs before changing the intercept solver. The overlay is independent of the missile lens shader.

Sorcerer teal effects additionally use a travelling ripple MD3 (16-frame loop) and dynamic effect lights. The visual mesh flexes while the damage traces stay straight. RammerField is a moving optical/light anchor; it does not own collision.

For screen-effects regressions, test on a patterned wall at several FOVs, screen sizes, pitches and HUD modes, then with many nearby sources. Check correct centring, no effect through walls, no stale lenses and no disconnection between the visible effect and actual gameplay. Check camera handling in co-op/spectator situations. Avoid deriving simulation decisions from client-only view state.

## Regenerating assets

Normal PK3 builds consume checked-in generated resources. Only rebake when a change requires it.

```sh
# Optional rebake dependencies (authoring environment): numpy, scipy, Pillow
python3 tools/rammer_shadows.py --monster sorcerer
# All five species, when changing the shared rasterizer or atlas format:
python3 tools/rammer_shadows.py
# Regenerate bindings without rasterizing:
python3 tools/rammer_shadows.py --bindings-only
# Fragment masks and blob:
python3 tools/shadows.py
# Sorcerer ripple mesh:
python3 tools/ripple.py
```

Review scope before regenerating binaries; use the targeted species option when possible. Atlas generation writes generated script/definition bindings as well as textures. A shared shader format change may need `--bindings-only` to recreate the ledge derivative. Commit affected generator, bindings and generated assets together. Run the normal full build and offline resource checks, then use an actual renderer.

## Test scenes and performance

Use `map TESTMAP`, turn around at spawn and enter the central shadow hub. Press Use on a frozen display to alternate idle/attack. These are non-combat figures designed for lighting comparisons.

| Lab bay | What to exercise |
| --- | --- |
| Swarmer | Warm rotating lamp; orb caster's standing/casting silhouette. |
| Rioter and Sorcerer | Cool sweep; posture and long-limb silhouette. |
| All five | Opposing lights and elevation changes; switching, crossfades and relative costs. |
| Rammer | Low/wide to high/close moving lamp; model switch and dive-related frames. |
| Prism | Identical comparable lamp cycle; glass/head pose and lighting. |
| Walls / Ramps | Wall, corner, raised block, 1:8 and 1:4 ramps; face/cap projection and support transitions. |

Also run the numbered combat rooms and bright/dark final arenas. Set shadow quality in each repeat to isolate cost. Include actual gibs, airborne charges, multiple Rioter interactions, fast light movement, and crossing 3D-floor edges. Compare a cold engine start (first pose or gib activation, first door open) against later repeats. Preserve MAPINFO precache coverage for game-ready models, fragments and associated effects rather than removing it just to shorten loading.

Suggested repeatable performance record: engine version, device/GPU, desktop backend or Android backend, resolution, quality/CVAR settings, loaded modules/map, repeat count, usual FPS or frame time and longest observed hitch. Measure under the same camera and fight/scene where possible. Record whether engine fallback changes the renderer. Inspect cost in terms of visible effects, active shadow controllers, geometry traces, active lights/particles and thinker iteration. Optimize the measured bottleneck rather than guessing.

Mobile playtest reports indicate much smoother performance with the shared shadow path and inconsistent screen-shader support on some Delta Touch configurations. This remains a platform verification item, not proof that all devices or renderer backends behave alike. Keep gameplay functional if a visual pass is unsupported. See [Roadmap](ROADMAP.md) for specific regression priorities.
