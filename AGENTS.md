# Tribute to Andras · UZDoom

## Start small

- Run `git status --short --branch`. Check staged and unstaged diffs for affected paths. Preserve local tuning and unfinished work. Surface overlapping changes before overwriting them.
- Use the task table below. Read the matching definition, its callers and the relevant check. Expand only if a dependency crosses that boundary. A balance edit rarely needs a repository scan, generated assets or the entire docs folder.
- The request sets intent. The current checkout establishes behaviour. Treat old numbers, comments and [roadmap ideas](docs/ROADMAP.md) as context. Keep unrelated fixes, renames and refactors out of the patch. Use English for project text.
- **Leave gameplay, visual and performance testing to the maintainer.** Default to offline checks. Do not start UZDoom, run `tools/testmap.fish` or probe the desktop for routine changes.

## Where to start

Monster files below live in `src/actors/`. Weapon paths are relative to `modules/weapons/`. Search by symbol, including legacy names.

| Task | First stop | Also check |
| --- | --- | --- |
| Swarmer / Sinew | `swarmer.zs` → `SinewDamageConfig`, `SinewVoidBall` | `SinewCollapse` also powers Rammer blasts. Replacement and gibs in `src/DECORATE`. |
| Rammer | `rammer.zs` → `TAARammer`, `SteerRush`, `PrepareLeap`, `Impact` | Horn hit and empowered collapse are separate damage paths. |
| Rioter / Cantor | `rioter.zs` → `CantorVoice`, `Pressure`, `ExciteSpheres` | Geometry affects [four synergies](docs/SYNERGIES.md). |
| Sorcerer / Vesper | `sorcerer.zs` → `SustainLance`, `SplitDistance`, `SpinLance` | VJ helpers, trace damage, effect cleanup |
| Shatterer / Prism | `prism.zs` → `ReleaseGlass`, `PrismPane.Fracture` | `PrismFront.Strike` shares a per-player budget across descendants. |
| Prediction | `prediction.zs` → `TAA_AttackPrediction.Predict` | Swarmer, Rammer and [helmet packaging](docs/ARCHITECTURE.md#prediction-and-flight-helmet) |
| Weapon tuning | `bubbletron/actors/bubbletron.zs` or `resonator/actors/resonator.zs` | Projectile defaults, ammo, firing state, RNG and `shared/actors/pulse_lens.zs` |
| Mark target / HUD | `shared/actors/helmet.zs`, `shared/KEYCONF` | `PrimarySpeed`, event registration, custom bindings |
| Shadows, lenses, models | [Rendering](docs/RENDERING.md) | Find the generator before editing generated files. |
| Packages, new actors, Vault | [Architecture](docs/ARCHITECTURE.md), `build.py` | ZSCRIPT includes, MAPINFO handlers, definition lumps and case collisions |

## Keep these contracts

- Edit sources, never `dist/`. Regenerate only affected outputs and review binary diffs. Keep local settings, logs and IWADs out of commits. Preserve public TAA/TTA names and script versions unless the task requires migration.
- Keep monsters and weapons independently loadable. Maps require monsters. Keep TESTMAP separate from MAP01. Never stack full with its components.
- For ports preserve replacements, slots, pickups, ammo, timing in tics, damage distribution, RNG streams, sounds and visuals. Check inherited defaults, switching and interruptions. Remove obsolete registrations.
- Trace ordinary and empowered paths. Keep damage independent of rendering. Reuse shared helpers and avoid new per-tic global scans per shard, projectile or shadow. Check cleanup on interruption, death and target loss.

## Verify from the repository root

**Docs only** — verify changed links, commands and claims against source. Run `git diff --check` and check staged edits with `git diff --cached --check`. Skip building.

**Code, assets or packaging** — run once in order, stopping on failure. Rebuild after source changes so checks see fresh archives.

```sh
python3 build.py all
python3 tools/check.py
python3 tools/check_modules.py
git diff --check
```

For requested Android ZIPs also run `python3 build.py all --zip` then `python3 tools/check_modules.py --zip`. See [check coverage](docs/ARCHITECTURE.md#build-and-verification-workflow) before diagnosing a failure. Preserve coverage. Never revert intended tuning to satisfy an obsolete literal assertion.

**Engine exception** — only on explicit request, use an already working setup for one bounded startup check. Stop at the first environment failure. Leave installation, IWAD discovery, SDL, tmux, display and audio troubleshooting for a separate request. Report script errors separately from environment failures. A window opening proves neither map startup nor correct gameplay.

**Handoff** — summarize the change and checks actually run. Flag failures and unverified behaviour. When useful, give the maintainer one short scenario with the command, action and expected result. Update affected docs when a contract changes.
