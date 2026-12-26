# TTA development roadmap

Working backlog for development and playtesting. This is a suggested ordering based on the modular repository at commit `33ac9a3` and the owner's recent development reports. It does not impose a release deadline or authorize feature changes on its own. Update entries after verified implementation or playtesting; local code may be ahead of the reviewed GitHub branch.

## Current baseline

Present in the reviewed source:

- Five monster replacements, each with its own attack and gib behaviour.
- Four Rioter-driven attack combinations (see [Synergies](SYNERGIES.md)).
- Swarmer timed prediction with arc probing and fallback; Prism target-centred variable wave inclination.
- Shared five-monster GPU shadow path with quality options, laboratory poses, wall/step/ledge handling and fragment masks.
- Modular full, weapons, monsters and maps builds with Android ZIP output; Bubbletron and Resonator weapon content.
- Violet Vault Resonance: isolated rooms, shadow lab and combined encounters.
- Offline packaging, asset, timing, prediction and map validation.

These are source-present features. Their presence does not establish that the current checkout passes tests or that every interaction has been observed in-engine.

## Priority 1 — Modular weapons and reliable local verification

| Item | Status | Definition of done |
| --- | --- | --- |
| Resonator ZScript port | User reports local conversion and a brief UZDoom launch; pushed reviewed branch uses DECORATE. | Inspect latest source and preserved identifiers; update ZSCRIPT/MAPINFO/definition bindings and obsolete representation assertions as needed. Verify pickup, selection, primary/secondary ammo consumption, charge interruption, switching, projectile states and both lens passes in a fresh game. |
| Bubbletron manual balance change | User reported a local damage edit that triggered an exact-string assertion. | Reconcile the intended damage distribution with the current source, not a historically hardcoded expression. Check intended rounding/range and damage behaviour. Preserve no-autofire, one-round consumption and starting inventory. |
| Reliable engine smoke test | Offline checks exist; automated UZDoom run not established in the reviewed checkout. | Add or document a repeatable local invocation using the installed engine and user-supplied IWAD. Capture logs, exit status, script errors and positive evidence of map initialization. Engine compilation is a separate check from playability. |
| Module compatibility | Package and include checks exist. | Build all and validate PK3s and ZIPs. Start an actual engine with full, weapons only, monsters only, monsters+maps, and the intended separate module combination. Remove old test packages from load lists. Verify that unrelated weapon mods can pair with monsters. |

Do not undo local work just to match the reviewed branch. If a DECORATE-to-ZScript port has already landed, verify it and mark the item complete rather than repeating the conversion. Do not claim completion from a window flicker alone.

## Priority 2 — Gameplay regression checks

| Item | Status | Reproduction / acceptance |
| --- | --- | --- |
| Swarmer arc & prediction | Implemented; needs current build playtest across varied geometry. | Use stationary, strafing, reversing and faster-fleeing targets, low ceilings, corners, doorways and third-party interception. Fixed arrival; correct delay and hit behaviour. |
| Swarmer resonance and tuning | Implemented; active visual timeout/desired persistence needs confirmation. | Verify charge renewal, short/full exposures, maximum growth, actual collapse tier damage and unchanged flight time. Reconcile desired visual persistence with current eight-tic charge timer. Confirm intended current base damage/radius before updating the README. |
| Shared Rammer/Swarmer collapse config | Implemented; source and README values differ. | Check ordinary vs resonant orb and empowered Rammer damage/radius independently. Check charge stops correctly after collision or death; no blast if defender kills Rammer before trigger. Decide if shared base coupling remains intentional. |
| Prism plane and wave rendering | ±35° target-centred calculation implemented. Third-pulse brief disappearance reported previously; current reproduction unverified. | Test differing heights, slopes and bridges; verify all three releases in recorded runs. Isolate whether the blink concerns the core, panes or other effect before changing states. |
| Rioter pressure envelope | Implemented. | Check cover and trailing edge after interruption, direct pressure damage vs feedback, overlapping waves and absence of normal monster retaliation. |
| Sorcerer split | Implemented. | Verify first crossing, geometry-clipped rays and rotating arms, melee/interrupt transitions and cleanup, including more than one shout. |
| Mixed combinations / co-op | Implemented interactions, broader regression coverage pending. | Run five creatures together in the final Vault arenas. Verify damage budgets and deterministic actor behaviour under simultaneous attacks and multiple player pawns. |

Use [SYNERGIES.md](SYNERGIES.md) for the detailed test cases. Changes to beam, cone, projectile or collision rules should be checked against their base attack and every existing consumer of the same mechanic.

## Priority 3 — Rendering and performance

| Item | Status | Next verification |
| --- | --- | --- |
| Dynamic shadows on all species | Shared path present; mobile improvement previously reported. | Keep current default Dynamic. Compare Off, Blob, Dynamic and Full in the lab and final arenas. Record frame times and pose transitions at the same camera. |
| First-use hitches | Gib precaching improvement reported; occasional door-related hitch reported. Current exact cause unverified. | Compare first vs repeated door opens with shadows/effects on and off, same map and settings. Compare first vs repeated gibs and model pose switches. Check actual logs/measurements before attributing the hitch to a specific asset or renderer subsystem. |
| Android shader support | Some Delta Touch configurations reportedly lack pressure/lens effects or fall back from Vulkan to GLES. | Record engine version/backend and settings on the actual device. Test pressure distortion, orb/weapon lenses, Prism bloom, PBR and shadow custom materials separately. Keep gameplay operational with effects unavailable. |
| Wall, step, ledge and slope projection | Supported approximate implementation, with known single-receiver limits. | Reproduce visible issues in the Walls/Ramps bay; determine frequency and severity. Improve receiver logic only with measured performance and quality benefits. |
| Attack-effect cost in large fights | Existing caps/caches; further changes depend on profiling. | Examine per-tic thinker searches, line traces, effect lifetimes, transient lights, particles and worst-case Full shadow workload. Prefer measured reductions that preserve gameplay timing and visual clarity. |

The original per-species shadow modes are superseded by `taa_shadows`. See [RENDERING.md](RENDERING.md) for the shared algorithm and generated-asset workflow.

## Priority 4 — Extend the weapon set and architecture

Proposed future work, to be scoped by the owner after the present weapons are validated:

- Continue exploring decoupled IQM weapon animation and reusable firing/effect helpers (Bubbletron is the current starting point). Consider reuse in Deluge only after the TTA contracts are stable.
- Consolidate repeated weapon screen-projection logic without losing independent per-weapon lens budgets or existing visual character.
- Consider a common active-wave intersection helper if duplication begins to cause discrepancies. Preserve the current differences between swept projectile, line/beam, pane and charging-body tests; measure before adding centralized caching.
- Evaluate using the shared attack-prediction helper for Rammer if that improves maintainability. Keep its actual two-dimensional intercept, fixed destination and movement behaviour equivalent unless explicitly rebalanced.
- Design additional monster interactions only when there is a readable tell, clear counterplay, controlled damage/stacking and a practical performance budget. Unspecified combinations are not implicitly scheduled.
- Add targeted offline or runtime regression scenarios around numerical and state-transition behaviour where current source-string assertions are brittle. Avoid pretending offline checks can establish native engine behaviour.

## Documentation maintenance

Read the implementation before changing documented status. Keep `README.md` accurate for users, `AGENTS.md` concise for Codex, and the companion documents focused on implementation details, tests and rationale. Update only the affected sections when a change lands.

For each completed item, record the commit/branch, tests that actually ran, hardware/engine when relevant and any unverified edge cases. Keep reports and hypotheses distinct, and remove obsolete backlog items rather than perpetuating them. Balance figures should come from the current constants/scripts; historical README values must not silently become requirements.
