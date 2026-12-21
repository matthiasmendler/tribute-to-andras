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

| Creature | Replaces | Console command | Role |
|---|---|---|---|
| Rioter | Zombieman | `summon TAARioter` | Amber pressure waves amplify nearby allied attacks |
| Swarmer | Imp | `summon TAASwarmer` | Predictive violet orb with gravitational lensing |
| Sorcerer | Shotgunner | `summon TAASorcerer` | Piercing lightning beam with wall discharges |
| Rammer | Pinky (Demon) | `summon TAARammer` | Predictive horn charge and antimatter detonation |
| Prism | Hell Knight | `summon TAAPrism` | Three rings of accelerating glass plates |

## Violet Vault Resonance

Use the numbered shutters to advance. The first supply bay has weapons on both sides. Take the stairs along either wall to reach the bridges, or stay in the charge lanes underneath. Crossing the fifth row of each room releases two Rioters behind you.

- **01–05** introduce Rioter, Swarmer, Sorcerer, Rammer and Prism in order. Rioters support each encounter.
- **06–08** are Crossfire, Stampede and Feedback. The main threats are fixed and the flanking monsters reroll on a fresh map start.
- **09–10** are Fusion and Blackout. Both pit all five monsters against you on two linked bridges and the floor below. Blackout has no room lights. Follow the exit switch at the far end to MAP01.

Run `python3 tools/vault.py` after editing the layout to regenerate the UDMF map and shutter textures. Rebuild the PK3 before testing.

## Design notes

- The armored Rammer keeps the Pinky’s 150 HP and collision size. The bulky mesh has 24,000 triangles, a 2K hide and normal map, and 1K roughness and ambient occlusion maps. The standard and antimatter charges share the same horn and armor geometry. Its idle, walk, left-handed claw, pain and death poses come from the Swarmer, retargeted onto the horned mesh. The sprint uses the supplied Run animation with root travel removed and the horn rigidly attached to the skull.
- After a 17-tick windup the Rammer locks onto an intercept based on current target velocity. Sidestep after launch to dodge. A direct hit deals 50 damage. On a miss it brakes over another 256 units or stops at an obstacle. After a normal charge it lifts its horn for 10 ticks and rests for 35 more ticks (one second) before chasing or attacking again.
- Crossing an active Rioter shout during the run turns it into a black silhouette inside the Swarmer’s violet field. It keeps its original destination and accelerates from 16 to 24 units per tick. Contact or arrival triggers a suicide blast instead of the usual hit. After six ticks of implosion the blast deals up to 128 damage with a 680-unit radius, twice the ordinary Swarmer blast. Killing it before impact prevents detonation.

- The Rioter has 25 HP. Its shout emits for 104 ticks (2.97 seconds). Direct damage is halved from the prior version, with the original pressure distortion and synergy strength. Its scream skips monsters, and NEVERTARGET and NOINFIGHTING suppress ordinary monster retaliation in both directions. It can still take stray hits. Map scripts that force targets can bypass normal AI.
- The Swarmer samples position and velocity at launch. A two-stage curve passes 10 units above the original head position, then targets a point 48 horizontal units beyond the predicted position as seen from the hand, 5 units above predicted head height. The timer includes a six-tic implosion in its prediction. The orb accelerates and does not home. Abrupt changes in movement, gravity, doors or a low ceiling can spoil the shot. Direct collisions retain the old impact behaviour.
- The uncharged blast peaks at 64, the fully charged blast at 96, with unchanged 340-unit falloff. Direct-hit damage is unchanged. The Rioter increases growth and the maximum size but cannot advance the scheduled detonation.
- The Sorcerer's green beam changes at the first exposed wave crossing. Its turquoise section and rotating arms use a 16-frame travelling ripple. The effect bends the visible surface only. Damage traces stay straight.

- Prism inherits the Hell Knight’s 64-unit height, 24-unit radius and 500 HP. During the one-second windup, a luminous core shines through smoked glass. The four strongest visible cores can bloom in the scene shader even with global bloom off. Each core pulses for each of three waves spaced 22 ticks (0.63 seconds) apart. Each wave has 48 panes tilted down 6° toward the locked target, moving 10% slower than before. Jump at medium range, around 400–500 units away on level ground. Up close, the plates pass too high to jump over. An intact pane hitting a wall, ceiling or floor scatters five non-homing fragments. Wall impacts fan back into the room and ceiling impacts spray downward. Fragments slide and fade on landing, falling again if they cross a ledge. Only the three ruby chips from a floor strike can deal contact damage, for the first 16 ticks.
- Inside the Rioter’s active shout, each intercepted pane bursts into seven spinning amber shards. They fan out and steer toward the target Prism had at that wave’s release. They stop on player contact or a wall. Floor chips never home. An intact wave deals up to 16 damage per player, rising to a shared cap of 32 with fragments. Only players take wave damage. Prism uses the Rioter’s anti-infighting flags.
- To try it in `TESTMAP`, face into an open room, enter `summon TAAPrism` and back away. Try again with a Rioter off to one side so its shout crosses the rings.

## Extreme deaths

All five monsters have separate gib deaths. Rioter, Rammer and Prism use overkill thresholds of 25, 65 and 100 HP respectively. Each scatters five model-specific pieces. The Rammer’s charged detonation still uses its own implosion. The Sorcerer’s head and the new fragments tumble until they reach the floor, bounce once when there is headroom, settle and fade. The Swarmer keeps its existing gibs.

## Editing

`src/` is the PK3 root. Edit each monster under `src/actors/`. The Swarmer also uses `src/DECORATE` for its replacement and gibs. `MODELDEF`, `GLDEFS`, `MAPINFO` and `SNDINFO` connect the resources. Internal helper names and asset paths retain Sinew, Cantor and Vesper for continuity. Public actor names use a TAA prefix to reduce mod conflicts.

Edit `tools/ripple.py` and run `python3 tools/ripple.py` to regenerate the ripple mesh. Commit that mesh along with the generator. The remaining MD3s are exported game assets. Original FBX/Blender scenes and the previous conversion workspace are outside this source package.

See [Linux Mint setup](SETUP.md) and [credits](CREDITS.md). No redistribution licence is assumed.
