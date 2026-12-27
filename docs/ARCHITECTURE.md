# TTA architecture

Use this guide to trace a change through source and packaging. Check local diffs before relying on documented defaults. See [AGENTS.md](../AGENTS.md) for the verification policy.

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
| [modules/weapons/](../modules/weapons/) | Weapon entry points, Bubbletron, Resonator and flight helmet. |
| modules/weapons/shared/ | Pulse sprites, lens shader, projection, helmet logic and key bindings. |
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
| Resonator | TTAResonator / Chaingun | [resonator.zs](../modules/weapons/resonator/actors/resonator.zs) |
| Flight helmet | TTAFlightHelmet / inventory | [helmet.zs](../modules/weapons/shared/actors/helmet.zs) |

Monster classes use TAA and weapon-side classes use TTA. Existing helper names and asset folders retain historical names: Sinew = Swarmer, Cantor = Rioter, Vesper/VJ = Sorcerer. Prism's existing public actor is TAAPrism even when the design uses Shatterer. Preserve existing external identifiers unless a rename is intentional and includes all dependent references.

### Shared gameplay and event handlers

- [prediction.zs](../src/actors/prediction.zs): `TAA_AttackPrediction.Predict` estimates a constant-velocity intercept with initial speed, acceleration, cap, optional circular arc and launch delay. Returns an aim point and fractional flight time, or a negative time if no solution is found. Units are map units/tic, angles in degrees. Swarmer uses it for curved shots and Rammer uses it for horizontal charge updates.
- `CantorVoice` in rioter.zs defines the active travelling pressure envelope. Its consumers implement the four current Rioter combinations. Keep wave geometry and cover tests consistent.
- `PrismFront` owns the target snapshot, voice list and per-player damage budget for one wave. Panes and shards reference that front rather than each searching all voices or separately granting a full damage budget.
- [fragments.zs](../src/actors/fragments.zs): `TAAFragment` manages shared gib motion, landing and fading. Swarmer keeps separate legacy gibs. Keep spawn/death actions, model mappings and precaches in sync.
- `CantorPressureFX` controls monster screen effects; `TAAShadowHandler` tracks light sources and attaches shadow actors. Both register in src/MAPINFO.
- `TTABubbletronStarter` replaces the starting pistol without granting extra ammunition or clearing an unrelated pending weapon. `TTAPulseLensFX` handles separate screen-lens passes. Both register alongside `TTAHelmetHUD` in [weapon MAPINFO](../modules/weapons/MAPINFO).

### Weapon implementation

The Bubbletron is a ZScript IQM pistol replacement. The reviewed implementation uses one Clip round per press, NOAUTOFIRE, separate idle/select/deselect/fire/inspect/charge animation playback, and an explicit ammo-depletion action. The weapon's firing event occurs on tic 3; AltFire inspects and Reload plays the charge animation. Its starter handles the vanilla inventory edge case.

Resonator uses ZScript with sprite states. `Fire` launches `TTAResonatorPulse` for one Cell. `AltFire` waits 12 tics and fires `TTAResonatorBurst` for five Cells. The burst inherits from the pulse and overrides size, speed, damage and states. Check inherited behaviour before changing the base projectile.

For Bubbletron damage, inspect `TTABubbletronPulse.DamageFunction`. The two named RNG streams control the base roll and rounding. Preserve their order and distribution unless explicitly changing them. Check minimum, maximum and expected damage independently of package validation.

### Prediction and flight helmet

Edit [prediction.zs](../src/actors/prediction.zs) once. The three callers use different assumptions.

| Caller | Behaviour to preserve |
| --- | --- |
| `SinewVoidBall.PlanShot` | Predict at release with arc travel and collapse delay. A dodge after release can work. |
| `TAARammer.UpdateRushAim` | Refresh the horizontal intercept during the rush and recheck reach at takeoff. |
| `TTAFlightHelmet.DoEffect` | Recompute lead each tic using `PrimarySpeed`. Unknown weapons use target centre. Unreachable intercepts leave brackets only. |

`collect()` in `build.py` inserts a private copy named `TTASightPrediction` into weapons-only ZSCRIPT. Full includes the original solver and derives `TTASightPrediction` from it. Keep the solver self-contained so weapons can load without monster classes. Check both outputs after changing the helper or its name.

The mark command lives in [KEYCONF](../modules/weapons/shared/KEYCONF). Trace input and network events through `TTAHelmetHUD` before editing the overlay. Preserve custom Mouse3 bindings. The handler spawns the pickup on a fresh Vault load, keeping the WAD independent of weapons. If the supply bay moves, check `WorldLoaded` as well as the map generator.

Put private assets under the weapon directory and shared effects under `shared/`. For a new weapon directory, extend the collection list in `build.py`, the [weapon includes](../modules/weapons/ZSCRIPT), relevant definition lumps and module tests. Review `PrimarySpeed` for projectile weapons.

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

### What a passing check establishes

| Tool | Inputs and coverage |
| --- | --- |
| [build.py](../build.py) | Python 3.9+. Reads the working tree including local edits. No target builds full only. `all` refreshes all four archives and checks CRCs. |
| [check.py](../tools/check.py) | Always opens `dist/Tribute-to-Andras.pk3`, even after a ZIP build. Checks generated Vault data, resources, shadows, actor patterns and Python reference calculations for prediction and blast tiers. |
| [check_modules.py](../tools/check_modules.py) | Needs four archives of the same format. Checks inventories, shared resources, weapon source parity, registrations, prediction injection and IQM skeletons. |

None compiles ZScript. A ZIP-only rebuild can leave the PK3 check reading yesterday's code.

If an assertion fails, inspect the failing line and local diff first. Compare the packed entry with its source. For example, `unzip -p dist/TTA-Weapons.pk3 actors/bubbletron.zs | diff -u modules/weapons/bubbletron/actors/bubbletron.zs -` should print nothing. Merged lumps such as ZSCRIPT intentionally differ. If an assertion encodes old tuning, protect the intended property instead. The Bubbletron check verifies source parity and the presence of a damage function. It cannot establish the roll distribution.

See [SETUP.md](../SETUP.md) for maintainer playtests.
