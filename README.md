# Tribute to Andras

An independent UZDoom project inspired by the creature ideas of Andras, a designer on Deluge. It includes game-ready monsters, weapons, PBR materials, sounds and a test map. Supply your own Doom II IWAD.

## Play

Build with Python 3.9+ using the standard library. Run from the repository root.

```sh
python3 build.py all
python3 tools/check.py
python3 tools/check_modules.py
```

For a manual game with the combined PK3, run

```sh
uzdoom -iwad doom2.wad -file dist/Tribute-to-Andras.pk3 +gl_precache 1 +gl_lights 1 +map MAP01
```

| Build target | File in dist/ | Load with |
| --- | --- | --- |
| `full` (default) | Tribute-to-Andras.pk3 | All content in one file. Load alone. |
| `weapons` | TTA-Weapons.pk3 | Standalone, or alongside TTA-Monsters |
| `monsters` | TTA-Monsters.pk3 | Standalone with vanilla weapons or another weapon mod |
| `maps` | TTA-Maps.pk3 | Load after TTA-Monsters. The Vault uses its spawners and lab actors. |

Use `python3 build.py weapons --zip` for Delta Touch, or `python3 build.py all --zip` for all four ZIPs. Select either the combined file or a selection of modules. Remove old Bubbletron and Resonator tests when using the new weapons. Avoid stacking multiple mods replacing the pistol or chaingun. For a monster-only upgrade, change the old full filename in your launcher to TTA-Monsters.

### Weapons

* **Bubbletron** replaces the starting pistol (slot 2). Each press spends one Clip round. The thumb presses the rear button on tic 3. Secondary fire inspects, Reload plays the charge animation. The tiny pulse retains a strong lens and rolls 12–48 damage before modifiers (mean 30).
* **Resonator** replaces the chaingun (slot 4). Primary fire uses one Cell per pulse. Secondary fire charges a burst for five Cells.
* Start a fresh game. Check the starting Clip count, hold primary to verify a single shot, then use `give TTAResonator` and `give cell` to test both attacks. Check both lenses against a patterned wall with hardware rendering enabled.

### Flight helmet

In the combined build or with all three modules loaded, walk forward in the first TESTMAP supply bay to collect the helmet. On other maps use `summon TTAFlightHelmet` for the pickup or `give TTAFlightHelmet` to equip it immediately. Regenerate its sprite with `python3 tools/flight_helmet.py` (Pillow).

Press **middle mouse** to mark the nearest visible hostile near the crosshair (3° tolerance). Aim at empty space and press again to clear. Death or losing sight breaks the lock. Configure **Tribute to Andras → Mark target** in Customize Controls. If Mouse3 has the stock zoom binding, the helmet uses it until you assign a mark key. Custom Mouse3 bindings are preserved.

Aim at the hollow circle. The helmet updates every tic using primary projectile speed for Bubbletron, Resonator, rocket launcher, plasma rifle and BFG. It assumes constant target velocity and immediate launch, so windup, autoaim and abrupt changes of direction can affect accuracy. Hitscan, melee and unrecognized weapons use the target center. If no intercept is possible within 105 tics, only the brackets remain.

### Module development

The existing `src/` directory remains directly playable as monsters plus the Vault. The builder splits map resources and map declarations from that tree. Monster-side lab classes remain there because the shadow handler references them. The weapons live in `modules/weapons/{bubbletron,resonator}`. Their shared directory owns the pulse sprites, lens shader, projection code and flight helmet. Each pass still has four lens slots. Change the shared source once, then rebuild both affected targets with `python3 build.py all`.

The combined build merges definition lumps, registers the event handlers once and uses ZScript 4.15.1 for IQM support. Keep the existing monster ZScript version for the separate monster package. The build rejects unexpected collisions. No separate core download is needed. Keep editable Blender files outside game directories. Run `python3 tools/check_modules.py --zip` after building all ZIPs. The offline checks do not compile ZScript.

Target engine is UZDoom 5.0.3 with hardware rendering. The combined PK3 includes Violet Vault Resonance as `TESTMAP`. New Game still starts on Doom II's MAP01. Enter `map TESTMAP` in the console to visit the test arena. Leave the old standalone Violet Vault WAD unloaded because it replaces MAP01.

For Fish and Flatpak, run `fish tools/testmap.fish` to rebuild and launch TESTMAP with Buddha mode. The Flatpak needs read access to the project directory.

### TESTMAP music

**Petal Storm at Terminal Velocity** runs for 10:31 before looping. The score uses all 16 General MIDI channels, including a dedicated drum kit. It plays only in Violet Vault Resonance. Try `changemus D_VIOLET` in the console to audition it elsewhere.

For the intended brass, piano and stereo guitar sound, try FluidSynth with [GeneralUser GS by S. Christian Collins](https://www.schristiancollins.com/generaluser.php). Extract the SF2 into UZDoom's `soundfonts` directory, restart the game, select FluidSynth as the MIDI device and choose the bank in its settings. This optional setting affects other MIDI music too. The PK3 includes the MIDI and works with the stock bank.

Edit `tools/violet.py` and run `python3 tools/violet.py` to regenerate `src/music/D_VIOLET.mid` before rebuilding. Normal builds already include the finished score.

| Creature | Replaces | Console command | Role |
|---|---|---|---|
| Brooder | Pain Elemental | `summon TAABrooder` | Armored front shouts while the rear lays a skull |
| Skull | Lost Soul | `summon TAASkull` | Predictive three-dimensional ram with original sprites |
| Rioter | Zombieman | `summon TAARioter` | Amber pressure waves amplify nearby allied attacks |
| Swarmer | Imp | `summon TAASwarmer` | Predictive violet orb with gravitational lensing |
| Sorcerer | Shotgunner | `summon TAASorcerer` | Piercing lightning beam with wall discharges |
| Rammer | Pinky (Demon) | `summon TAARammer` | Predictive horn charge and antimatter detonation |
| Prism | Hell Knight | `summon TAAPrism` | Three rings of accelerating glass plates |

## Violet Vault Resonance

**Shadow lab** — Turn around at the player start and follow the short passage behind the supply bay to the central shadow hub. All six test bays have labeled entrances directly off this room; Rammer and Prism face one another across the hub. The short turns between bays preserve separate test lighting. Approach a frozen figure and press Use to alternate between idle and a held attack. These displays have no AI, damage, kill credit or weapon effects.

| Bay | Figures | Light motion |
| --- | --- | --- |
| 1 | Swarmer | Warm orbit every 10 seconds |
| 2 | Rioter and Sorcerer | Cool sweep every 5 seconds |
| 3 | All six modeled monsters | Opposing blue and orange lights with varying height |
| 4 | Rammer only | Single warm lamp, circling wide/low to close/high every 10 seconds |
| 5 | Prism only | Same lamp cycle and room dimensions as Rammer |
| 6 | Walls / Ramps | Prism by a wall, Rammer in a corner, low block, two ramps with rotating lights |

To investigate a hitch, start a fresh TESTMAP, watch one full orbit, then switch the same pose several times. Compare the first switch to repeats. The Rammer and Prism change MD3 files between poses. The other four use different frames within a single file. Restart the game before comparing against a cold run through the combat rooms.

Use the numbered shutters to advance. The first supply bay has weapons on both sides. Take the stairs along either wall to reach the bridges, or stay in the charge lanes underneath. Crossing the fifth row of each room releases two Rioters behind you.

Gates 06–10 each add a Brooder and a Skull. The 164 monster slots include 23 fixed Rammers, 68 fixed Rioters and five Prisms. Two Prisms guard the shrine, one overlooks Stampede and one appears in each final arena. The 22 random flanking slots can add Rammers and Rioters. They never add Prisms.

| Gate | Fight | Landmark |
| --- | --- | --- |
| 01 | Rioter | Ribbed stone vault with amber side galleries |
| 02 | Swarmer | Twin channels under a staggered catwalk |
| 03 | Sorcerer | Server aisles beneath a luminous ceiling slot |
| 04 | Rammer | Open brick yard with a narrow bridge |
| 05 | Prism | Marble shrine with reflecting pools and a raised crossing |
| 06 | Crossfire | Stacked cargo and an overlooking platform |
| 07 | Stampede | Lava channels flanking a long charge lane |
| 08 | Feedback | Stepped hall with a ring walkway |
| 09 | Fusion | Bright reactor arena with a square elevated circuit |
| 10 | Blackout | Unlit crypt with a central spine and crossing galleries |

The liquid channels are shallow and safe to cross. Both final arenas contain all seven monsters. The switches at the far end of Blackout exit to MAP01.

Run `python3 tools/vault.py` after layout edits, then `python3 tools/check_vault.py` to check the generated map without building the PK3. The audit checks closed sector outlines, both faces of each shutter, spawn clearance and walkable paths with the gates open. Rebuild the PK3 before testing in-game.

## Design notes

- Brooder has 400 HP. Its forward hemisphere halves directional damage, rounding up. The rear takes full damage. It glides toward a 384-unit standoff, turns at most 1.5 degrees per tic and slides sideways. Below 128 units of floor clearance it climbs toward 192, reserving four units above its head when possible. It starts winding up within five degrees of its target. Position and facing lock for the 12-tic windup and 104-tic shout. Breaking sight or moving more than ten degrees off axis before release cancels the cast. Flank during the shout to hit the exposed rear. The egg drifts sideways and down for 14 tics before waking. An obstructed rear path cancels laying. Laying pauses at 21 Skulls globally.
- Rebuild the Brooder with `python3 tools/brooder.py original.glb` using the original Sogni export, NumPy and Pillow. The IQM has root, front, front_jaw, rear and rear_jaw joints. Frame indices 0–2 are idle, shout and lay. The jaw weights are an initial geometric approximation.

- The armored Rammer has 300 HP and keeps the Pinky’s collision size. The 24,000-triangle mesh has 2K color and normal maps and 1K roughness and ambient occlusion maps. Its standard walk uses Drunk Walk. Its idle, claw, pain and death poses come from the Swarmer.
- The Rammer starts attacks when the target's base Z is within 32 units of its own. After a 17-tick windup it accelerates toward a predicted horizontal intercept. It updates that point every 10 ticks and turns up to 12° toward it every 5 ticks. It brakes if the point lies more than 90° from its heading at a steering update or the target rises more than 128 units above it. If it runs off a ledge, it keeps its running animation, horizontal speed and heading while falling. On landing it checks the target again and resumes the run if possible. At takeoff it re-aims and doubles its horizontal speed. It keeps running if it cannot reach the target within six ticks. The Rammer launches horn-first, deals 50 damage once on contact and holds the dive until it lands. A missed dive can carry it off a bridge. Standing Up plays on landing, followed by one second of rest.
- Crossing an active Rioter shout during the run or dive turns it into a black silhouette inside the Swarmer’s violet field. Its top speed rises from 16 to 24 units per tick. Contact or arrival during an active charge triggers a suicide blast. The blast uses the [shared collapse settings](docs/SYNERGIES.md#rammer--rioter) with separate Rammer damage and radius multipliers. Killing it before impact prevents detonation.

- The Rioter has 25 HP. Its shout emits for 104 ticks (2.97 seconds). Direct damage is halved from the prior version, with the original pressure distortion and synergy strength. Its scream skips monsters, and NEVERTARGET and NOINFIGHTING suppress ordinary monster retaliation in both directions. It can still take stray hits. Map scripts that force targets can bypass normal AI.
- The Swarmer locks onto the target’s velocity at release. The orb accelerates from 16 to 28 units per tic and starts imploding six tics before the predicted torso intercept. The intended victim can overlap the orb. Other actors intercept it for regular impact damage instead of the blast. Change direction after release to dodge.
- The 60° circular arc starts upright. The Swarmer samples clearance against geometry in alternating 15° tilts out to either side, then tries a straight intercept. If no intercept exists within 112 tics, the Swarmer projects the target forward by the flight time to its current position plus six tics and throws to that fixed point anyway. Moving doors, narrow edges and later growth can still intercept the orb.
- A Rioter shout keeps the resonant effect and gives 8× growth for eight tics from last contact. Maximum power still takes 28 tics of exposure. Exposure increases [collapse damage](docs/SYNERGIES.md#empowered-attack) while radius stays constant. Charging never changes the arrival time.
- The Sorcerer's green beam changes at the first exposed wave crossing. Its turquoise section and rotating arms use a 16-frame travelling ripple. The effect bends the visible surface only. Damage traces stay straight.

- Prism inherits the Hell Knight’s 64-unit height, 24-unit radius and 500 HP. During the one-second windup, a luminous core shines through smoked glass. The four strongest visible cores can bloom in the scene shader even with global bloom off. Each core pulses for each of three waves spaced 22 ticks (0.63 seconds) apart. Each wave has 48 panes in a plane aimed at the target’s centre at release, limited to ±35° with a −6° fallback, moving 10% slower than before. Jump at medium range, around 400–500 units away on level ground. Up close, the plates pass too high to jump over. An intact pane hitting a wall, ceiling or floor scatters five non-homing fragments. Wall impacts fan back into the room and ceiling impacts spray downward. Fragments slide and fade on landing, falling again if they cross a ledge. Only the three ruby chips from a floor strike can deal contact damage, for the first 16 ticks.
- Inside the Rioter’s active shout, each intercepted pane bursts into seven spinning amber shards. They fan out and steer toward the target Prism had at that wave’s release. They stop on player contact or a wall. Floor chips never home. An intact wave deals up to 16 damage per player, rising to a shared cap of 32 with fragments. Only players take wave damage. Prism uses the Rioter’s anti-infighting flags.
- To try it in `TESTMAP`, face into an open room, enter `summon TAAPrism` and back away. Try again with a Rioter off to one side so its shout crosses the rings.

## Extreme deaths

The five MD3 monsters have separate gib deaths. Rioter, Rammer and Prism use overkill thresholds of 25, 65 and 100 HP respectively. Each scatters five model-specific pieces. The Rammer’s charged detonation still uses its own implosion. The Sorcerer’s head and the new fragments tumble until they reach the floor, bounce once when there is headroom, settle and fade. The Swarmer keeps its existing gibs.

## Monster shadows

Open **Options → Tribute to Andras → Shadows**. The setting is saved and changes live. In co-op it is shared because the shadow helpers are simulated actors. The old per-monster experiment settings have been retired.

| Shadows | Console | Behaviour |
|---|---|---|
| Off | `taa_shadows 0` | Hide all mod shadows, including fragments. |
| Blob | `taa_shadows 1` | A simple oval under each nearby monster, independent of lighting. No fragment shadows. |
| Dynamic (default) | `taa_shadows 2` | Detailed GPU projection nearby, then a soft blob, then a fade to zero. |
| Full (unlimited distance) | `taa_shadows 3` | Keep detailed projection active for every monster, regardless of player distance. Large fragments retain their single masks at all distances. |

Dynamic uses the nearest player in 3D. Detailed shadows blend to blobs from 512 to 640 map units. Large fragment shadows fade out in that interval. Both Blob and Dynamic fade the oval out from 1152 to 1408 units. Full can be expensive in populated maps, including rooms behind closed doors. Dynamic and Full need a hardware renderer with custom material shaders enabled.

The Brooder uses a single projected overhead silhouette with the shared slope, distance and blob controls. The five MD3 monsters use the same four-sample GPU shader, pose crossfades, airborne offset, slope alignment and wall projection previously tested as Rammer and Prism mode 4. Each pose has an overhead mask plus sixteen directions at five light elevations. The dominant visible light is sampled every three tics. The masks approximate the silhouette, so slow light movement can still reveal blending between poses or directions.

### Walls / Ramps

Enter `map TESTMAP`, turn around and follow the passage to the shadow hub. Use the mixed bay to compare all six modeled monsters or enter **WALLS / RAMPS**. Press Use on a figure to change pose. The south wall has a Prism and a corner Rammer. The north side has a Prism on a 1:8 ramp and a Rammer on a 1:4 ramp. Look down at the 24-unit block to see the shadow cross the front and top.

On flat floors and solid 3D bridges, detailed shadows stop at the nearest detected drop. The controller caches the nearby boundary and recomputes its distance as the caster moves. The shader antialiases the cut over at most one screen pixel. The encoded edge distance and angle are approximate. This does not project the missing part onto the floor below. Only one edge is clipped at a time, wall and step projections take precedence, and blob shadows retain their simple oval.

The shader handles one wall or flat raised step at a time. Corners can switch faces, and narrow steps may show spill at the edges. Successive steps, drop-offs, portals and transitions between slope planes can clip the shadow.

### Rebuilding shadow assets

Normal builds use the stored pages. With NumPy, SciPy and Pillow installed, use `python3 tools/rammer_shadows.py --monster sorcerer` to rebake one monster, or omit `--monster sorcerer` for all five. Use `--bindings-only` to regenerate the shader bindings without rasterizing. Run `python3 tools/shadows.py` for the fragment masks and oval.

## Editing

See the [task index](AGENTS.md#where-to-start), [architecture](docs/ARCHITECTURE.md) and [local setup](SETUP.md).

`src/` contains monsters and the Vault. Edit each monster under `src/actors/`. The Swarmer also uses `src/DECORATE` for its replacement and gibs. `MODELDEF`, `GLDEFS`, `MAPINFO` and `SNDINFO` connect the resources. Internal helper names and asset paths retain Sinew, Cantor and Vesper for continuity. Monster names use TAA and weapon-side classes use TTA to reduce mod conflicts.

Edit `tools/ripple.py` and run `python3 tools/ripple.py` to regenerate the ripple mesh. Commit that mesh along with the generator. The remaining MD3s are exported game assets. Original FBX/Blender scenes and the previous conversion workspace are outside this source package.

See [Linux Mint setup](SETUP.md) and [credits](CREDITS.md). No redistribution licence is assumed.
