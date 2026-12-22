# Tribute to Andras

An independent UZDoom monster mod inspired by the creature ideas of Andras, a designer on Deluge. This is a separate tribute project. It includes game-ready models, animations, PBR materials, sounds and scripts. No base game or official Deluge release is included.

## Play

Build with Python 3.9+ using only the standard library. Run from this directory.

```sh
python3 build.py
python3 tools/check.py
uzdoom -iwad doom2.wad -file dist/Tribute-to-Andras.pk3 +gl_precache 1 +gl_lights 1 +map MAP01
```

Target engine is UZDoom 5.0.3 with hardware rendering. Use your own Doom II IWAD. Load this package alone in place of previous monster packs. Start a fresh map because actor names and saved state changed. The PK3 includes Violet Vault Resonance as `TESTMAP`. New Game still starts on Doom II's MAP01. Enter `map TESTMAP` in the console to visit the test arena. Leave the old standalone Violet Vault WAD unloaded because it replaces MAP01.

For Fish and Flatpak, run `fish tools/testmap.fish` to rebuild and launch TESTMAP with Buddha mode. The Flatpak needs read access to the project directory.

### TESTMAP music

**Petal Storm at Terminal Velocity** runs for 10:31 before looping. The score uses all 16 General MIDI channels, including a dedicated drum kit. It plays only in Violet Vault Resonance. Try `changemus D_VIOLET` in the console to audition it elsewhere.

For the intended brass, piano and stereo guitar sound, try FluidSynth with [GeneralUser GS by S. Christian Collins](https://www.schristiancollins.com/generaluser.php). Extract the SF2 into UZDoom's `soundfonts` directory, restart the game, select FluidSynth as the MIDI device and choose the bank in its settings. This optional setting affects other MIDI music too. The PK3 includes the MIDI and works with the stock bank.

Edit `tools/violet.py` and run `python3 tools/violet.py` to regenerate `src/music/D_VIOLET.mid` before rebuilding. Normal builds already include the finished score.

| Creature | Replaces | Console command | Role |
|---|---|---|---|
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
| 3 | All five | Opposing blue and orange lights with varying height |
| 4 | Rammer only | Single warm lamp, circling wide/low to close/high every 10 seconds |
| 5 | Prism only | Same lamp cycle and room dimensions as Rammer |
| 6 | Walls / Ramps | Prism by a wall, Rammer in a corner, low block, two ramps with rotating lights |

To investigate a hitch, start a fresh TESTMAP, watch one full orbit, then switch the same pose several times. Compare the first switch to repeats. The Rammer and Prism change MD3 files between poses. The other three use different frames within a single file. Restart the game before comparing against a cold run through the combat rooms.

Use the numbered shutters to advance. The first supply bay has weapons on both sides. Take the stairs along either wall to reach the bridges, or stay in the charge lanes underneath. Crossing the fifth row of each room releases two Rioters behind you.

The 154 monster slots include 23 fixed Rammers, 68 fixed Rioters and five Prisms. Two Prisms guard the shrine, one overlooks Stampede and one appears in each final arena. The 22 random flanking slots can add Rammers and Rioters. They never add Prisms.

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

The liquid channels are shallow and safe to cross. Both final arenas contain all five monsters. The switches at the far end of Blackout exit to MAP01.

Run `python3 tools/vault.py` after layout edits, then `python3 tools/check_vault.py` to check the generated map without building the PK3. The audit checks closed sector outlines, both faces of each shutter, spawn clearance and walkable paths with the gates open. Rebuild the PK3 before testing in-game.

## Design notes

- The armored Rammer has 300 HP and keeps the Pinky’s collision size. The 24,000-triangle mesh has 2K color and normal maps and 1K roughness and ambient occlusion maps. Its standard walk uses Drunk Walk. Its idle, claw, pain and death poses come from the Swarmer.
- After a 17-tick windup the Rammer sprints toward a predicted intercept. Run To Dive takes over near the target. The Rammer launches horn-first, deals 50 damage once on contact and holds the dive until it lands. A missed dive can carry it off a bridge. Forward travel is capped at 256 units past the aim point. Standing Up plays on landing, followed by one second of rest. Sidestep after launch to dodge.
- Crossing an active Rioter shout during the run or dive turns it into a black silhouette inside the Swarmer’s violet field. It keeps its original destination and accelerates from 16 to 24 units per tick. Contact or arrival triggers a suicide blast instead of the usual hit. After six ticks of implosion the blast deals up to 128 damage with a 680-unit radius, twice the ordinary Swarmer blast. Killing it before impact prevents detonation.

- The Rioter has 25 HP. Its shout emits for 104 ticks (2.97 seconds). Direct damage is halved from the prior version, with the original pressure distortion and synergy strength. Its scream skips monsters, and NEVERTARGET and NOINFIGHTING suppress ordinary monster retaliation in both directions. It can still take stray hits. Map scripts that force targets can bypass normal AI.
- The Swarmer samples position and velocity at launch. A two-stage curve passes 10 units above the original head position, then targets a point 48 horizontal units beyond the predicted position as seen from the hand, 5 units above predicted head height. The timer includes a six-tic implosion in its prediction. The orb accelerates and does not home. Abrupt changes in movement, gravity, doors or a low ceiling can spoil the shot. Direct collisions retain the old impact behaviour.
- The uncharged blast peaks at 64, the fully charged blast at 96, with unchanged 340-unit falloff. Direct-hit damage is unchanged. The Rioter increases growth and the maximum size but cannot advance the scheduled detonation.
- The Sorcerer's green beam changes at the first exposed wave crossing. Its turquoise section and rotating arms use a 16-frame travelling ripple. The effect bends the visible surface only. Damage traces stay straight.

- Prism inherits the Hell Knight’s 64-unit height, 24-unit radius and 500 HP. During the one-second windup, a luminous core shines through smoked glass. The four strongest visible cores can bloom in the scene shader even with global bloom off. Each core pulses for each of three waves spaced 22 ticks (0.63 seconds) apart. Each wave has 48 panes tilted down 6° toward the locked target, moving 10% slower than before. Jump at medium range, around 400–500 units away on level ground. Up close, the plates pass too high to jump over. An intact pane hitting a wall, ceiling or floor scatters five non-homing fragments. Wall impacts fan back into the room and ceiling impacts spray downward. Fragments slide and fade on landing, falling again if they cross a ledge. Only the three ruby chips from a floor strike can deal contact damage, for the first 16 ticks.
- Inside the Rioter’s active shout, each intercepted pane bursts into seven spinning amber shards. They fan out and steer toward the target Prism had at that wave’s release. They stop on player contact or a wall. Floor chips never home. An intact wave deals up to 16 damage per player, rising to a shared cap of 32 with fragments. Only players take wave damage. Prism uses the Rioter’s anti-infighting flags.
- To try it in `TESTMAP`, face into an open room, enter `summon TAAPrism` and back away. Try again with a Rioter off to one side so its shout crosses the rings.

## Extreme deaths

All five monsters have separate gib deaths. Rioter, Rammer and Prism use overkill thresholds of 25, 65 and 100 HP respectively. Each scatters five model-specific pieces. The Rammer’s charged detonation still uses its own implosion. The Sorcerer’s head and the new fragments tumble until they reach the floor, bounce once when there is headroom, settle and fade. The Swarmer keeps its existing gibs.

## Dynamic floor shadows (test branch)

The original close-range method uses three height bands baked from the animated MD3. The lower band anchors the feet. The middle and upper bands slide away from nearby lights, up to 32 units for the upper band on a unit-scale model. The airborne part of the Rammer dive drops the tight contact layer. The 27 large fragments retain their single shadow.

Shadow distance follows the nearest player pawn in 3D, shared in co-op. Thresholds in `TAAGroundShade` are in map units.

| Range | Shadow | Lighting checks |
| --- | --- | --- |
| 0–512 | Rammer/Prism directional atlas (selected by mode), other monsters three animated layers | Up to two visibility traces every 3 tics |
| 512–640 | Blend to a soft oval | Same as close range |
| 640–1152 | Static oval centered under the body | None |
| 1152–1408 | Centered oval fades out | None |
| 1408+ | Hidden | Distance check every 4 tics only |

Large fragments fade out between 512 and 640. The helper actors use a 64-unit buffer around the blend to avoid repeated respawns. In the third lab bay, back away diagonally from the Rammer to see the blend. The long arena sightlines are better for checking the far fade. The baked masks have increased density with less change at already-dark foot contacts.

Lighting checks are staggered across monsters. Point lamps use their map arguments. Selected attack effects, including Swarmer spheres, Sorcerer beam lights, Rioter flares and Prism pulses, use approximate light ranges. This works independently of renderer light settings. With no source the layers settle directly underneath. Opposing lamps can cancel out in the original layered method. These sprites do not project onto walls, and may overhang ledges or show gaps between bands.

For a comparison, start a fresh TESTMAP on each branch. Watch a monster moving past a fixed lamp, then let a Swarmer fire across its path. Check a Rammer diving under a bridge and a Prism collapsing. Compare frame times in the mixed arenas. Avoid reusing saves between branches.

### Walls / Ramps

Start a fresh TESTMAP and enter **WALLS / RAMPS** from the south end of the shadow hub. Set `taa_prism_shadow 4` and `taa_rammer_shadow 4` independently. Switch either to 3 to compare from the same spot. Press Use on a figure to change pose.

The south wall has a Prism and a corner Rammer. Watch the floor seam from an angle as the lamps move. The north side has a Prism on a 1:8 ramp and a Rammer on a 1:4 ramp. Both slopes lead to level landings. At the 24-unit block, look down from the side as the light moves behind the Prism. The shadow should climb the front and continue onto the top when the projected silhouette reaches that high.

Mode 4 traces along the cast at close range. It clips the floor mask and reprojects it onto one nearby solid, one-sided wall using up to two reusable wall sprites for pose blending. On a nearby flat step (8–32 units at normal scale), the front projection stops at the lip and a second pair of reusable sprites projects onto the raised floor. Its offset depends on the rise and light direction. All three surfaces share the same atlas. Packing the wall angle and distance into the sprite color reduces directional and elevation precision while a wall is active. The normal mode 3 path remains in use away from a wall and on continuous slopes. The existing distance fades still apply.

This first pass can switch faces at corners. It does not split a shadow across two walls, across a ramp seam, down a ledge or across successive steps. The raised surface is approximated as a plane beyond the front edge, so narrow blocks may show spill at the sides or back. The finite wall endpoints, jumping past the wall plane and very shallow light angles can cause clipping or a brief pop. Moving geometry and portals are outside the test scope.

### Rammer directional shadow experiment

The default close-range Rammer/LabRammer shadow uses at most two reusable floor sprites, with masks projected from the actual animated MD3 triangles. All 108 distinct poses have 81 masks: directly overhead, plus sixteen directions (22.5-degree steps) at each of five ray slopes. The charged rush/dive aliases share the same textures. The same staggered dominant-lamp visibility sampler feeds both sprites; the second sprite has no independent lighting or LOD logic.

The continuous cast vector selects the two strongest of four neighboring angle/elevation samples and normalizes their weights. The two sprites track those weights during steady motion. When a different mask or pose is needed, the less visible slot fades to zero before it is reused; a full pose handoff takes two tics (up to three including slot retirement). In a fast animation the committed handoff finishes, then catches up to the latest pose rather than repeatedly restarting. Alpha compensation reduces darkening/brightening pulses where masks overlap. A bounded airborne offset still follows the diving Rammer. With no lamp it uses the overhead mask.

To A/B test in the **fourth shadow-lab bay**, use the same frozen Rammer, viewing position and full 10-second lamp cycle. Press Use to hold the windup pose, then enter one of the console commands (changes live):

```
taa_rammer_shadow 0
taa_rammer_shadow 1
taa_rammer_shadow 2
taa_rammer_shadow 3
taa_rammer_shadow 4
```

- **0:** original three displaced animated bands.
- **1:** denser directional atlas with two-sprite interpolation (default).
- **2:** same denser atlas, nearest mask only, to distinguish the benefit of interpolation from the benefit of more samples.
- **3:** experimental GPU four-mask interpolation (OpenGL/Vulkan hardware renderer with custom material shaders enabled). The frozen pose normally uses one visible sprite; the second is only visible during animation crossfades.
- **4:** GPU blend with experimental single-wall projection. See Walls / Ramps above.

Mode 3 uses a fullbright translucent stencil carrier for each pose page. The shader receives the independent light direction and slope encoded as 8-bit values and samples all four adjacent masks at their original world scales, with explicit bilinear texture filtering and mild contrast recovery. It continuously blends angle and elevation without choosing and discarding the two weaker neighbors. The shader uses the same staggered lamp sampler, the same airborne placement, and the same LODs as before. In UZDoom 5.0.3 the carrier also enables native interpolated alpha and angles: each 2-tic pose handoff is drawn smoothly between simulation tics. The previous slot remains valid through its final zero-opacity tic. Future light-direction targets still update at 35 Hz (not at display refresh), so this is not fully sub-tic light motion. GZDoom 4.14 lacks interpolated alpha, but it can run the four-mask shader with tic-based pose fades.

The 8,748 64-pixel masks have been repacked into twelve 1728×1728 PNG pages (about 5 MB compressed). All original sprite bindings and GPU material layers reference the same pages, and the mask pixels are identical to the previous atlas. Decoded RGBA mask data is about 137 MiB; separately cached composite sprite textures and GPU page textures can still increase working memory. The Rammer atlas class remains in the map precache list so `gl_precache 1` may front-load the masks. Compare cold launches with the same precache settings as well as warmed frame times: mode 3 has fewer visible draws in a held pose but up to sixteen texel fetches per shaded pixel, and may be more GPU-intensive up close. Mode 1 deliberately stays the default until testing on actual UZDoom hardware confirms the look and performance. With shaders unsupported or disabled, choose mode 1 instead. These floor sprites still cannot wrap onto walls or clip correctly across ledges. Other creatures and medium/far LODs are unchanged except for the independent Prism experiment described below.

### Prism directional shadow comparison

The Prism (including the frozen LabPrism) now uses the same four-sample GPU material, with the same sixteen azimuths, five ray slopes, overhead mask, density correction and pose crossfade as the Rammer. Its 75 unique MD3 poses cover idle, walking, punch, casting (including the separate locked charge pose) and death. Each has 81 projected masks, for 6,075 masks in nine packed pages (about 3.3 MB compressed). The original three-band shadow and both sprite-atlas comparison modes use those same pixels. The two monsters have independent mode settings; the Prism uses mode 3 by default, while the Rammer default stays 1.

The **fifth shadow-lab bay**, opposite the isolated Rammer across the hub, holds a single Prism with exactly the same ten-second moving lamp cycle and room dimensions as bay four. Press Use to change between idle and held casting. Switch live:

```
taa_prism_shadow 0  // original three-band approximation
taa_prism_shadow 1  // two strongest directional masks
taa_prism_shadow 2  // nearest mask only
taa_prism_shadow 3  // full four-mask shader (default)
taa_prism_shadow 4  // GPU + single wall
```

This isolates silhouette interpolation from animation timing. The shader blends alpha masks rather than reconstructing continuous geometry: articulated limbs may still appear to morph or ghost between samples. A higher angular sampling rate or a geometry-aware morph would be a separate experiment. The additional atlas contains about 95 MiB of decoded tile data before page padding, sprite caching and mipmaps. Both atlas classes are in the precache list; with `gl_precache 1`, first-launch loading and VRAM use can increase. Other LOD thresholds are unchanged.

The PNG atlases, material definitions and frame bindings are checked in. After changing MD3 geometry or MODELDEF poses, run `python3 tools/shadows.py` and the relevant directional baker with NumPy, SciPy and Pillow installed:

```
python3 tools/rammer_shadows.py           # Rammer
python3 tools/rammer_shadows.py --prism   # Prism
```

`--bindings-only` regenerates definitions from the current MODELDEF and already-baked pose pages (only when the pose ordering and geometry are unchanged). The regular build and checks need none of these packages.

## Editing

`src/` is the PK3 root. Edit each monster under `src/actors/`. The Swarmer also uses `src/DECORATE` for its replacement and gibs. `MODELDEF`, `GLDEFS`, `MAPINFO` and `SNDINFO` connect the resources. Internal helper names and asset paths retain Sinew, Cantor and Vesper for continuity. Public actor names use a TAA prefix to reduce mod conflicts.

Edit `tools/ripple.py` and run `python3 tools/ripple.py` to regenerate the ripple mesh. Commit that mesh along with the generator. The remaining MD3s are exported game assets. Original FBX/Blender scenes and the previous conversion workspace are outside this source package.

See [Linux Mint setup](SETUP.md) and [credits](CREDITS.md). No redistribution licence is assumed.
