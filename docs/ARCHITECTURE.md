# TTA architecture

This is a developer orientation for Tribute to Andras, a modular UZDoom mod. It describes the repository's modular source layout as inspected at commit `33ac9a3` on `feat/modular-weapons`. Inspect the current checkout first, particularly uncommitted changes. Source and current playtest results take precedence over this document and historical tuning in the README.

See [Synergies](SYNERGIES.md) for gameplay interactions, [Rendering](RENDERING.md) for effects and shadows, and [Roadmap](ROADMAP.md) for outstanding work.

## Engine and boundaries

- Target: UZDoom 5.0.3 in the reviewed README. Desktop Linux and Android/Delta Touch are both relevant to development. Engine and renderer compatibility must be verified, particularly IQM features and custom shaders.
- The standalone monster ZSCRIPT starts at version 4.10. The weapon and combined translation units use 4.15.1 for the IQM weapon API. These are ZScript language versions, not UZDoom executable versions.
- Game behaviour, damage, movement and collision live in script actors and states. Rendering is implemented through resource definitions, attached model frames, effect actors and hardware shaders. A missing shader must not alter damage or AI.
- The player supplies their own Doom II IWAD. Preserve compatibility with ordinary maps and the ability to load monsters without TTA weapons.

## Repository layout

| Location | Responsibility |
| --- | --- |
| [src/ZSCRIPT](../src/ZSCRIPT), [src/DECORATE](../src/DECORATE) | Monster includes and remaining legacy actor definitions, including Swarmer replacement/gibs and Vault random spawners. |
| [src/actors/](../src/actors/) | Monster attacks, prediction, fragments, shadow simulation and test-lab actors. |
| [src/MAPINFO](../src/MAPINFO) | GameInfo event handlers and class/sound precaches; TESTMAP and editor-number declarations. |
| src/MODELDEF, GLDEFS, SNDINFO, TEXTURES | Model/frame, material, dynamic light, sound and texture bindings respectively. |
| src/models/, src/materials/, src/mats/, src/sprites/, src/graphics/, src/shaders/ | Game-ready meshes, material maps, sprites, shadow atlases and shader source. |
| [modules/weapons/](../modules/weapons/) | Bubbletron and Resonator source and assets; independent weapon entry points. |
| modules/weapons/shared/ | Shared pulse visuals and screen projection code, included in both weapons and full builds. |
| src/maps/, src/textures/VV*, src/music/D_VIOLET.mid | Vault map content; separated into the maps package during the build. |
| [tools/](../tools/) | Offline checks and asset/map generators. |
| [build.py](../build.py) | Package collection, definition merging, collision checks and archive creation. |
| dist/ | Generated archives. Do not edit them or use them as source. |

Keep editable Blender scenes and original export work outside game-ready directories. Preserve existing credits and ownership information in [CREDITS.md](../CREDITS.md).

## Packaging model

```text
src/ (monster actors, resources, Vault)
  ├─ monster selection ────────────────> TTA-Monsters.pk3
  └─ Vault selection ──────────────────> TTA-Maps.pk3

modules/weapons/
  shared + bubbletron + resonator ─────> TTA-Weapons.pk3

all selections + merged definitions ───> Tribute-to-Andras.pk3
```

| Target | Load contract |
| --- | --- |
| full | Load alone as the TTA package; includes weapons, monsters and the Vault. |
| monsters | Standalone creature replacement module; usable with vanilla or another compatible weapon set. |
| weapons | Standalone or alongside monsters. No dependency on monster effects. |
| maps | Load after monsters. Uses lab actors/spawners defined in the monster package. |

The builder uses a fixed definition-merge allowlist (DECORATE, GLDEFS, MODELDEF, TEXTURES), special handling of MAPINFO and ZSCRIPT, and rejects unintended and case-insensitive collisions. It splits the map declaration at TESTMAP, copies matching Vault assets to maps, merges the weapon event-handler list into full, and keeps only one version declaration in the combined ZSCRIPT. Non-merged assets belong to exactly the appropriate module and should be byte-identical in full. Account for the builder's actual input paths before adding a new actor, model or definition lump.

Do not load the full archive alongside its components. Remove old standalone weapon test archives and the old map replacement when testing the current modules.

## Actor map

| Gameplay name | Public actor / replacement | Main implementation |
| --- | --- | --- |
| Rioter | TAARioter / ZombieMan | [rioter.zs](../src/actors/rioter.zs) |
| Swarmer | TAASwarmer / DoomImp | [swarmer.zs](../src/actors/swarmer.zs) and src/DECORATE |
| Sorcerer | TAASorcerer / ShotgunGuy | [sorcerer.zs](../src/actors/sorcerer.zs) |
| Rammer | TAARammer / Demon | [rammer.zs](../src/actors/rammer.zs) |
| Prism (also called Shatterer in design discussions) | TAAPrism / HellKnight | [prism.zs](../src/actors/prism.zs) |
| Bubbletron | TTABubbletron / Pistol | [bubbletron.zs](../modules/weapons/bubbletron/actors/bubbletron.zs) |
| Resonator | TTAResonator / Chaingun | `modules/weapons/resonator/DECORATE` in this reviewed snapshot; local ZScript migration reported, inspect latest checkout. |

The TAA prefix identifies public classes. Existing helper names and asset folders retain historical names: Sinew = Swarmer, Cantor = Rioter, Vesper/VJ = Sorcerer. Prism's existing public actor is TAAPrism even when the design uses Shatterer. Preserve existing external identifiers unless a rename is intentional and includes all dependent references.

### Shared gameplay and event handlers

- [prediction.zs](../src/actors/prediction.zs): `TAA_AttackPrediction.Predict` estimates a constant-velocity intercept with initial speed, acceleration, cap, optional circular arc and launch delay. Returns an aim point and fractional flight time, or a negative time if no solution is found. Units are map units/tic, angles in degrees. Swarmer uses it directly. Rammer still has its own horizontal intercept calculation; any migration needs parity tests.
- `CantorVoice` in rioter.zs defines the active travelling pressure envelope. Its consumers implement the four current Rioter combinations. Keep wave geometry and cover tests consistent.
- `PrismFront` owns the target snapshot, voice list and per-player damage budget for one wave. Panes and shards reference that front rather than each searching all voices or separately granting a full damage budget.
- [fragments.zs](../src/actors/fragments.zs): `TAAFragment` manages shared gib motion, landing and fading. Swarmer keeps separate legacy gibs. Keep spawn/death actions, model mappings and precaches in sync.
- `CantorPressureFX` controls monster screen effects; `TAAShadowHandler` tracks light sources and attaches shadow actors. Both register in src/MAPINFO.
- `TTABubbletronStarter` replaces starting vanilla pistol inventory without granting extra ammunition or clearing an unrelated pending weapon. `TTAPulseLensFX` handles separate screen-lens passes for the two weapons. Both register in modules/weapons/MAPINFO.

### Weapon implementation

The Bubbletron is a ZScript IQM pistol replacement. The reviewed implementation uses one Clip round per press, NOAUTOFIRE, separate idle/select/deselect/fire/inspect/charge animation playback, and an explicit ammo-depletion action. The weapon's firing event occurs on tic 3; AltFire inspects and Reload plays the charge animation. Its starter handles the vanilla inventory edge case.

The reviewed Resonator is a sprite-based DECORATE replacement with Cell ammo (one for primary, five for charged secondary), pulse and burst projectile classes. A local ZScript port has been reported but was not in the pushed source reviewed here. Preserve replacement, pickup, slot, ammo, visual/timing and pulse-lens contracts while adapting implementation-specific checks.

For additions: put private weapon assets under that weapon's directory; truly shared effects go under shared/. Update the module ZSCRIPT includes and definition bindings together. Verify independent load and combined load before treating the work as complete.

## The Vault test environment

Violet Vault Resonance is `TESTMAP`, not a MAP01 replacement. It is generated by [tools/vault.py](../tools/vault.py). The map has a supply area, separate shadow laboratory, five isolated monster combat rooms, combined-attack arenas and two final mixed arenas (bright and dark). The shadow lab provides stationary pose-switchable examples and moving lamps; see Rendering for bay details.

The generator and the map audit are linked: changes to map geometry, labels and spawn placement require regenerating and rechecking the WAD. Preserve the deliberate coverage of doors, corners, ramps, ledges and solid 3D bridges.

## Build and verification workflow

From the repository root:

```sh
python3 build.py all
python3 tools/check.py
python3 tools/check_modules.py
git diff --check
```

For Android ZIPs:

```sh
python3 build.py all --zip
python3 tools/check_modules.py --zip
```

The normal builder uses Python 3.9+ standard library and stored assets. The offline checks examine archive contents/CRC, resource references, map audit, MD3 frames, material/atlas bindings, IQM skeletons, timing and prediction reference cases. They include some source-string assertions and do **not** execute or compile ZScript. If representation changes or a balance edit invalidates such a test, update what it verifies to match the intended contract; do not casually remove coverage.

For native desktop testing when the engine and IWAD are available:

```sh
uzdoom -iwad doom2.wad -file dist/Tribute-to-Andras.pk3 +gl_precache 1 +gl_lights 1 +map TESTMAP
```

Adjust the IWAD path to the local installation. On the existing Flatpak workflow, `fish tools/testmap.fish` rebuilds full and launches TESTMAP with Buddha mode. For module testing use the intended load combination and launch MAP01 for weapons/monsters without maps. Run a fresh game after weapon inventory changes. Capture logs, distinguish engine startup from actual gameplay, and report untested platforms.

Do not commit generated dist archives, local logs, settings, or proprietary IWADs. For specific behaviour and rendering checks consult the companion docs.
