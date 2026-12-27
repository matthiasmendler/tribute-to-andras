# Monster synergies

A core design goal of TTA is that mixed encounters behave differently according to where attacks travel through one another. The Rioter creates a visible travelling pressure field; enemies can become more dangerous by crossing it. The player should be able to observe, anticipate and evade each ordinary attack and its empowered variant.

These interactions are implemented in source. Use the regression cases for manual playtesting. Values describe defaults, and the local scripts determine actual tuning. See [architecture](ARCHITECTURE.md) for paths and [roadmap](ROADMAP.md) for open verification.

## Interaction matrix

| Initiating attack | Other effect | Result | Source status |
| --- | --- | --- | --- |
| Rioter shout | Awake Skull | Every ten accumulated exposed tics give one 10% chance to become a Brooder if the new body fits. Overlapping voices count once per tic. | [Rioter](../src/actors/rioter.zs) and [Brooder](../src/actors/brooder.zs) |
| Swarmer travelling orb | Rioter pressure envelope | Accelerated growth, resonant state and exposure-based extra collapse damage; original arrival time stays fixed. | Implemented |
| Sorcerer sustained beam | Rioter pressure envelope | Green beam becomes turquoise past the first exposed crossing; moving four-arm rotating discharge. | Implemented |
| Prism expanding panes | Rioter pressure envelope | Intercepted panes split into amber homing shards targeting that wave's victim. | Implemented |
| Rammer run/dive | Rioter pressure envelope | Charged violet/black form, accelerated approach and suicide collapse at impact/arrival. | Implemented |
| Other pairs / chained synergies | Any non-Rioter attack contact | No specific direct transformation documented in the reviewed source. Ordinary damage and other simultaneous interactions may occur. | No direct combination identified |

The four implemented interactions are directional: the Rioter's wave empowers another monster's attack. The Rioter does not need to be that monster's target, and collision with a decorative ripple alone is not sufficient. Several attacks can be active simultaneously.

## Shared pressure geometry

Source: [rioter.zs](../src/actors/rioter.zs), `TAARioter`, `CantorVoice`.

- Rioter is a frail supporting creature with 25 HP in this snapshot. Ordinary retaliation is suppressed using NEVERTARGET and NOINFIGHTING; shout damage skips monsters. Stray damage can still kill it.
- `OpenVoice` locks an origin/orientation aimed at the target's centre. Emission lasts 104 tics, matching its cast and sound. `ReleaseVoice` can end emission sooner.
- With elapsed and releaseAt in tics, the active envelope starts at tail = max(0, (elapsed - releaseAt) × 20) and ends at lead = min(896, elapsed × 20). Its radius is `BowlRadius(axial)`, a piecewise flaring profile. Each consuming attack checks the axial span, radial extent and line of sight against geometry, with tolerances appropriate to the moving object's size.
- After release, the trailing edge travels onward, leaving existing pressure briefly active. Killing or interrupting the Rioter should stop new emission and let the existing wave finish.
- `Pressure` applies sampled damage every five tics and fractional carry per victim. The reviewed code accumulates 17% of its calculated pressure points into integer HP loss. Screen feedback preserves stronger distortion independently of this tuning. Do not infer damage from visual intensity or use old README multipliers.
- Orb excitation runs every tic. Other consumers consult the same live voice actors. The geometry excludes blocked cover; this is important for predictable interactions in corners and across doors.

## Swarmer + Rioter

Sources: [swarmer.zs](../src/actors/swarmer.zs) (`SinewVoidBall`, `SinewCollapse`, `SinewDamageConfig`), [prediction.zs](../src/actors/prediction.zs), rioter.zs (`ExciteSpheres`).

### Ordinary attack

The projectile calculates a timed intercept using target torso and velocity at launch. It tries a 60-degree circular arc, starting upright then alternating ±15-degree rotations up to horizontal, probing clearance along the sampled path. If curved shots are blocked it tries a straight shot. If the solver cannot intercept a fleeing target within 112 tics, it leads by an ordinary flight estimate and commits to a reachable, fixed point anyway; the target can escape that point.

Nominal flight acceleration is 16 to 28 units/tic, with a six-tic collapse/damage delay considered during prediction. The orb follows its programmed trajectory rather than homing. The intended victim can overlap it until the timed collapse. Other actors and geometry can intercept the orb, causing the normal impact path instead of the planned detonation.

### Empowered attack

- `CantorVoice.ExciteSpheres` tests active geometry and calls `orb.Excite()`. This marks contact, switches to the resonant sprite state and renews an eight-tic charge timer.
- Exposure increases at most once per tic, capped at 28. While charged, growth rate is multiplied by eight. The maximum growth increases with exposure (up to one extra growth unit); both size and direct-hit damage follow actual growth.
- Current code returns to the ordinary sprite state after the charge timer expires without renewed contact, but accumulated exposure and growth are retained. The planned arrival point and detonation time do not change.
- At timed arrival the collapse takes the stored exposure fraction. The current config is base collapse 24, radius 64 and extra collapse damage up to 32 at full exposure (up to 56 nominal explosion damage). Impact base is 4 plus a growth-based contribution of 16 per growth unit, before engine damage modifiers. These are config inputs, not guaranteed final damage to a player.
- Tune `CollapseBaseDamage` or `CollapseRadius` only when both the orb and empowered Rammer should change. For Rammer alone use `RamDamageMultiplier` or `RamRadiusMultiplier`. `RamVisualMultiplier` controls appearance.

Regression checks: stationary and strafing targets; target reversing after release; faster fleeing target; low ceiling, corner and blocked intercept; third-party actor collision; short and sustained wave exposure; two overlapping shouts; departure from wave; maximum exposure and fixed arrival time. Verify both gameplay damage and resonant colour/size. The longer-lived resonant visual discussed during design should be clarified against the current eight-tic timeout before modifying it.

## Sorcerer + Rioter

Source: [sorcerer.zs](../src/actors/sorcerer.zs), `TAASorcerer`, `VJStormTrace`, `VJSurfaceWave`.

The Sorcerer locks its firing direction, emits a piercing green lance, clips its length against geometry and applies damage through a separate actor trace every three tics. The normal beam can produce short branches and surface discharges on nearby walls. Wall and branch effects have their own trace and damage rules.

`SplitDistance` finds the earliest visible contact between the actual beam segment and any active pressure envelope. From that point the lance and associated lights turn turquoise. `SpinLance` sends a discharge hub forward down the beam, emitting four rotating rays in the plane normal to the pitched shaft. Those rays trace actual collision geometry and have their own capped-per-window victim list. Animated ripple mesh surfaces are visual; the straight-ray traces determine damage.

If the intersection disappears, `EndSplit` clears the extra rays, hub, lights and hit list. `ClearLance` handles the overall cast end, interruption and death. The underlying beam continues to obey its geometry limit. Preserve hand-to-origin cover checks.

Regression checks: no wave, first of multiple crossings, near/far/partial crossings, wave behind a wall, angled beam, players at different heights, wall discharges, interrupt through pain/kill, and all lights/effect actors clearing after the attack. Test that the visual ripple never changes the damage trace.

## Prism (Shatterer) + Rioter

Source: [prism.zs](../src/actors/prism.zs), `TAAPrism`, `PrismFront`, `PrismPane`.

The caster winds up and releases three expanding waves with 48 panes each, separated by 22 tics. Each release computes one plane from the actual origin toward the target's collision-box centre, clamped to ±35 degrees of inclination; -6 degrees is the fallback without a valid target. The outer pane directions are projections of that common plane. All descendants share the front's target snapshot and damage accounting.

- Normal geometry contacts: a wall, ceiling or floor fractures a pane into five non-homing pieces. Wall pieces scatter into the room; floor pieces slide and can fall again from a ledge. Only the first three floor chips can do contact damage in their first 16 tics.
- Sonic contact: a pane samples its swept path against the front's current cached list of active `CantorVoice` actors. A successful unobstructed crossing produces seven amber sonic shards. These fan out first, then steer toward the target stored on the front. They are destroyed after contact or when blocked/exhausted by their own movement/lifetime rules.
- `PrismFront.Strike` limits the cumulative per-wave damage per player to 16 from intact panes or 32 including fragments. Shards do not get an independent full budget for every descendant. Damage checks include sight. Ordinary monster retaliation is suppressed as for the Rioter.
- `PrismFront.Tick` refreshes the voice list once per front per tic, not once per pane. Preserve this scaling property.

Regression checks: player above/below the caster and between floors; ≥35-degree cases; jump at range; all three releases and persistent target snapshot; floor, wall and ceiling impacts; ledges/bridges; Rioter in front of vs behind cover; mixed pane/shard hits in single-player and co-op; third-wave brief disappearance previously reported (reproduce before changing).

## Rammer + Rioter

Sources: [rammer.zs](../src/actors/rammer.zs), swarmer.zs (`SinewCollapse`, `SinewDamageConfig`).

The Rammer can start an attack when the target's base Z is within 32 units of its own. It lines up a horizontal intercept using target velocity and accelerates toward it, refreshing the aim every ten tics and adjusting its heading every five tics. If the angle to the aim exceeds the abort threshold at a steering update or the target rises more than 128 units above the Rammer, it decelerates along its current heading. Short movement substeps of up to four units limit tunnelling and test for pressure crossings. Ordinary contact spends one 50-damage horn hit. An airborne Rammer falls and gets back up after a hit or an abort.

- `InShout` samples the active unobstructed pressure envelope, including collision radius. `Ignite` permanently marks the current rush empowered and adds the `RammerField` visual anchor.
- Empowerment raises the running speed cap from 16 to 24 units/tic. Takeoff doubles the current speed and raises the cap to 32 or 48 units/tic respectively. The field attaches to the Rammer as a visual effect.
- `Impact` spawns a delayed `SinewCollapse` with `ramBlast = true` and kills the empowered Rammer. A collision, reaching the aim point, or landing during an active empowered charge can trigger it. An aborted charge clears the field on recovery.
- Shared config currently calculates the Rammer blast from base collapse damage × 1.50 and radius × 1.75 (36 nominal damage, 112 radius with the reviewed Swarmer values). It does not use orb exposure. Those multipliers mean a base collapse edit also changes Rammer balance; test both explicitly.

Regression checks: narrow opening, running vs airborne crossing, wall/actor obstruction, missing the player, falling off a bridge, impact once, kill before detonation, field/sound cleanup, and a wave that begins or ends during transit.

## Designing new interactions

Keep new combinations in the roadmap until a design is agreed. A proposal should identify the trigger geometry, which attack changes, duration and stacking rules, damage accounting, cover behaviour, visible tell, counterplay and cleanup. Avoid uncontrolled chain reactions or per-effect global searches. Verify damage and timing separately from effects, including combinations already implemented.

## Brooder and Skull regression cases

In Crossfire, keep the Brooder facing you through a cast. Check that the rear egg drops sideways and the front uses CantorVoice. Move above the hatchling on a bridge. Its charge should aim ahead in all three axes and hit once for 50 base damage. Try a wall behind the Brooder to check blocked laying. Compare equal hits from front and rear. In shadow bay 3, Use toggles the rear jaw pose.

Only a Rioter can trigger growth. A Brooder's own voice still carries the other CantorVoice interactions. Check that an intervening solid wall prevents growth and that a cramped Skull survives a failed expansion.
