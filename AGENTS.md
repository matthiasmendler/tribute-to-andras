# Tribute to Andras

TTA is a modular UZDoom mod. Keep desktop Linux and Delta Touch on Android in mind. Read the relevant README section and inspect the current checkout before relying on older setup notes.

## Before editing

- Check `git status --short --branch` and inspect staged and unstaged changes in files you will touch. Preserve local experiments, especially balance tweaks and in-progress conversions.
- Trace the affected actor through its includes, registrations, resources and build rules. Search by class name as well as display name. Older names include Sinew (Swarmer), Cantor (Rioter), Vesper (Sorcerer) and Prism (Shatterer).
- Keep changes focused. Flag conflicts with existing edits before overwriting them. Leave unrelated refactors and balance changes for separate tasks.

## Source and packaging

- Inspect `build.py` for the current layout. On the modular branch, `src/` contains monsters and the Vault. Look under `modules/` for the weapon sources. Running `src/` alone misses the packaged weapons.
- Edit source files, never the archives in `dist/`. For generated resources, find the generator in `tools/`, change it and regenerate only affected outputs. Review binary changes. Keep local IWADs, logs and engine configs out of Git.
- Keep weapons and monsters independently loadable. Maps may depend on monsters. Check merged ZSCRIPT includes, MAPINFO handlers and resource names for duplicate definitions and case collisions. Preserve the declared script version unless a change is required and explained.
- Use the combined archive by itself or the intended modules together. Remove old standalone weapon tests from the test load order.

## Gameplay and performance

- For DECORATE to ZScript ports, preserve class names, replacements, slots, pickups, ammo use, timing in tics, damage distribution, RNG streams, sounds and visuals unless the task changes them. Remove obsolete registrations. Verify inherited defaults and state transitions, especially interrupted attacks and weapon switching.
- Reuse existing prediction, damage and effect helpers where applicable. When changing a monster, trace interactions with Rioter waves and check both ordinary and empowered attacks. Keep cosmetic effects separate from gameplay outcomes.
- Avoid repeated global actor scans per projectile, shard or shadow per tic. Prefer shared results where safe. Check that temporary actors and lights expire on interruption, death and target loss. For rendering changes, identify what needs testing on mobile hardware.

## Verification

For code or asset changes on a checkout with the modular builder, run from the repository root in order:

```sh
python3 build.py all
python3 tools/check.py
python3 tools/check_modules.py
git diff --check
```

On older checkouts without module support, use `python3 build.py` and `python3 tools/check.py`. For Android packages use `python3 build.py all --zip` when supported. For documentation-only edits, check the diff and verify referenced paths and commands.

- Investigate failures against the local diff. If a check hardcodes an obsolete implementation, replace it with a check for the intended behavior or packaging invariant. Explain what it protects. Never restore stale tuning or drop coverage just to pass.
- When UZDoom and an IWAD are available, use the local launcher or installed engine with the freshly built archive. Capture output and exit status. Check the log for script errors, missing resources and evidence that the requested map started. A window briefly appearing proves only that the engine launched.
- Test affected standalone modules and the combined build separately. For weapons, start a fresh game and check pickup, switching, firing and insufficient ammo. For the Resonator, use `give TTAResonator` and `give cell`, try both attacks, interrupt a charge and inspect both lenses against a patterned wall. For monsters, use the Vault to isolate the changed attack before testing combinations.
- Report what changed, which checks ran, failures and any remaining manual playtest steps. Distinguish archive validation, engine startup and observed gameplay. State when the engine, IWAD or Android device was unavailable.

## Project reference docs

For tasks involving a specific subsystem, read the relevant document first. These describe the reviewed modular source and must be checked against the current checkout.

- [Architecture](docs/ARCHITECTURE.md) — source paths, public classes, module contracts and verification commands.
- [Synergies](docs/SYNERGIES.md) — existing monster combinations, geometry, damage budgets and counterplay.
- [Rendering](docs/RENDERING.md) — shared shadow system, shaders, asset generation and renderer tests.
- [Roadmap](docs/ROADMAP.md) — implemented features, reported issues and suggested priorities; do not treat proposed work as implemented or as an instruction to start unrelated tasks.


## Testing Responsibilities and Resource Efficiency

The project maintainer is responsible for in-engine gameplay
testing, visual verification and performance evaluation.

Agents should:
- Run existing automated tests and static validation.
- Verify ZScript syntax and cross-module dependencies.
- Validate PK3 structure and build integrity.
- Perform a quick engine compilation check if an already
  functional UZDoom environment is available.

Agents should not:
- Install or configure UZDoom without explicit permission.
- Troubleshoot graphics, display or audio environments.
- Perform repeated engine launches to verify speculative fixes.
- Attempt extended interactive gameplay testing.

If an engine check fails for environmental reasons, stop
after the first attempt and report the limitation.

Do not confuse an unavailable test environment with a
defect in the project's code.

When manual testing is required, provide the maintainer
with a concise test checklist, expected behaviour and
relevant console commands.
