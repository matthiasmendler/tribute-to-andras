# Linux Mint setup

## Existing checkout

Run commands from the repository root in Bash or fish. Check local changes before updating. For a first checkout with Git installed and GitHub access configured, use `git clone https://github.com/matthiasmendler/tribute-to-andras.git` and enter the cloned directory. A normal build needs Python 3.9+ and the checked-in assets.

```sh
git status --short --branch
python3 build.py all
python3 tools/check.py
python3 tools/check_modules.py
```

See [check coverage and ZIP builds](docs/ARCHITECTURE.md#build-and-verification-workflow). The offline workflow ends here. No IWAD or graphics session is needed.

## Maintainer playtests

Choose the scenario that exercises the change. Use your own Doom II IWAD and adjust the path as needed. For a native UZDoom install, start the Vault with the combined archive.

```sh
uzdoom -iwad doom2.wad -file dist/Tribute-to-Andras.pk3 +gl_precache 1 +gl_lights 1 +map TESTMAP
```

For Flatpak, [tools/testmap.fish](tools/testmap.fish) rebuilds full and launches TESTMAP with Buddha mode. Run `fish tools/testmap.fish` from a working desktop session with project and IWAD access. Account for Buddha mode when testing lethal damage.

| Change | Quick check | Expected result |
| --- | --- | --- |
| Starting inventory | Start a fresh MAP01 and hold primary fire. | Bubbletron fires once per press and spends one Clip round. |
| Resonator | Use `give TTAResonator` and `give cell`. Select slot 4 and compare both attacks against a patterned wall. | Primary spends one Cell, charged burst spends five. Both show lenses with supported effects enabled. |
| Helmet | Use `give TTAFlightHelmet` and mark a moving hostile with Mark target. Break sight. | Lead circle tracks a reachable intercept and lock clears behind cover. |
| Monster attack | Use `map TESTMAP`. Compare the isolated room with a Rioter crossing in a mixed encounter. | Only an exposed crossing empowers the attack. See [specific outcomes](docs/SYNERGIES.md#interaction-matrix). |
| Rendering | Compare the same camera and pose in the shadow lab. | Check the affected [rendering pass](docs/RENDERING.md) separately from gameplay. |

For package changes, use the [load combinations](README.md#play). Start MAP01 for weapons or monsters alone. TESTMAP requires full or monsters plus maps. Add weapons to the latter for the helmet. Remove older standalone tests before comparing results. Record the engine version, renderer, load order and shortest reproduction when reporting a failure.
