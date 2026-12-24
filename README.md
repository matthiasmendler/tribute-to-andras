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
- The Swarmer locks onto the target’s velocity at release. The orb accelerates from 16 to 28 units per tic and starts imploding six tics before the predicted torso intercept. The intended victim can overlap the orb. Other actors intercept it for regular impact damage instead of the blast. Change direction after release to dodge.
- The 60° circular arc starts upright. The Swarmer samples clearance against geometry in alternating 15° tilts out to either side, then tries a straight intercept. If no intercept exists within 112 tics, the Swarmer projects the target forward by the flight time to its current position plus six tics and throws to that fixed point anyway. Moving doors, narrow edges and later growth can still intercept the orb.
- A Rioter shout keeps the resonant effect and gives 8× growth for eight tics from last contact. Maximum power still takes 28 tics of exposure. The blast peaks at 64–96 with a 340-unit radius. Charging never changes the arrival time.
- The Sorcerer's green beam changes at the first exposed wave crossing. Its turquoise section and rotating arms use a 16-frame travelling ripple. The effect bends the visible surface only. Damage traces stay straight.

- Prism inherits the Hell Knight’s 64-unit height, 24-unit radius and 500 HP. During the one-second windup, a luminous core shines through smoked glass. The four strongest visible cores can bloom in the scene shader even with global bloom off. Each core pulses for each of three waves spaced 22 ticks (0.63 seconds) apart. Each wave has 48 panes tilted down 6° toward the locked target, moving 10% slower than before. Jump at medium range, around 400–500 units away on level ground. Up close, the plates pass too high to jump over. An intact pane hitting a wall, ceiling or floor scatters five non-homing fragments. Wall impacts fan back into the room and ceiling impacts spray downward. Fragments slide and fade on landing, falling again if they cross a ledge. Only the three ruby chips from a floor strike can deal contact damage, for the first 16 ticks.
- Inside the Rioter’s active shout, each intercepted pane bursts into seven spinning amber shards. They fan out and steer toward the target Prism had at that wave’s release. They stop on player contact or a wall. Floor chips never home. An intact wave deals up to 16 damage per player, rising to a shared cap of 32 with fragments. Only players take wave damage. Prism uses the Rioter’s anti-infighting flags.
- To try it in `TESTMAP`, face into an open room, enter `summon TAAPrism` and back away. Try again with a Rioter off to one side so its shout crosses the rings.

## Extreme deaths

All five monsters have separate gib deaths. Rioter, Rammer and Prism use overkill thresholds of 25, 65 and 100 HP respectively. Each scatters five model-specific pieces. The Rammer’s charged detonation still uses its own implosion. The Sorcerer’s head and the new fragments tumble until they reach the floor, bounce once when there is headroom, settle and fade. The Swarmer keeps its existing gibs.

## Animated floor shadows

All five monsters and 27 large fragments use a translucent flat sprite. The mask combines a soft silhouette projected slightly behind the body with darker contact around low geometry. It follows the current MD3 pose and facing, including death and recovery. The airborne part of the Rammer dive drops the tight contact layer.

These shadows use a fixed projection relative to the body. They do not track lamps or project onto walls. Height fades the mask, and floor probes tilt it on ramps or shrink it near steps. A single flat sprite can still overhang narrow ledges. To check in TESTMAP, watch a Rammer dive across a lit floor, then look at monsters above and below a bridge.

The PNG atlases and frame definitions are checked in. After changing MD3 geometry or MODELDEF poses, run `python3 tools/shadows.py` with NumPy and SciPy installed, then build normally. The regular build and checks need neither package.

## Editing

`src/` is the PK3 root. Edit each monster under `src/actors/`. The Swarmer also uses `src/DECORATE` for its replacement and gibs. `MODELDEF`, `GLDEFS`, `MAPINFO` and `SNDINFO` connect the resources. Internal helper names and asset paths retain Sinew, Cantor and Vesper for continuity. Public actor names use a TAA prefix to reduce mod conflicts.

Edit `tools/ripple.py` and run `python3 tools/ripple.py` to regenerate the ripple mesh. Commit that mesh along with the generator. The remaining MD3s are exported game assets. Original FBX/Blender scenes and the previous conversion workspace are outside this source package.

See [Linux Mint setup](SETUP.md) and [credits](CREDITS.md). No redistribution licence is assumed.
