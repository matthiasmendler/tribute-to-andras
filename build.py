"""Build the combined mod or individual UZDoom packages with Python 3.9+."""
import argparse
from pathlib import Path
import zipfile

from tools.ripple import generate

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "src"
WEAPONS = ROOT / "modules/weapons"
OUTPUTS = {"full": "Tribute-to-Andras", "weapons": "TTA-Weapons",
           "monsters": "TTA-Monsters", "maps": "TTA-Maps"}
MERGE = {"DECORATE", "GLDEFS", "MODELDEF", "TEXTURES"}


def assets(folder):
    for path in sorted(folder.rglob("*")):
        rel = path.relative_to(folder)
        if (path.is_file() and not any(part.startswith(".") for part in rel.parts)
                and not path.name.endswith(("~", ".bak", ".swp"))):
            yield rel.as_posix(), path


def add(files, name, data):
    if name in files:
        if name not in MERGE:
            raise ValueError(f"Duplicate resource: {name}")
        data = read(files[name]).rstrip() + b"\n\n" + read(data)
    files[name] = data


def read(value):
    return value.read_bytes() if isinstance(value, Path) else value


def collect(target):
    files = {}
    if target in ("monsters", "maps", "full"):
        if target != "maps" and (SRC / "models/vesper/ripple.md3").read_bytes() != generate():
            raise ValueError("Run python3 tools/ripple.py")
        for name, path in assets(SRC):
            if name == "MAPINFO":
                # Keep the original src/ tree directly playable for map editing.
                game, marker, vault = path.read_bytes().partition(b'map TESTMAP "')
                if not marker:
                    raise ValueError("Missing TESTMAP definition")
                add(files, name, {"monsters": game, "maps": marker + vault,
                                  "full": path.read_bytes()}[target])
                continue
            vault_asset = name.startswith(("maps/", "textures/VV")) or name == "music/D_VIOLET.mid"
            if target == "full" or vault_asset == (target == "maps"):
                add(files, name, path)
    if target in ("weapons", "full"):
        for module in ("shared", "bubbletron", "resonator"):
            for name, path in assets(WEAPONS / module):
                add(files, name, path)
        for name in ("ZSCRIPT", "MAPINFO"):
            data = (WEAPONS / name).read_bytes()
            if name == "ZSCRIPT":
                # Both standalone packages may be loaded together. Give the
                # weapons-only copy a private name, sharing one solver in full.
                version, _, includes = data.partition(b"\n")
                if target == "weapons":
                    solver = (SRC / "actors/prediction.zs").read_bytes()
                    solver = solver.replace(b"TAA_AttackPrediction", b"TTASightPrediction")
                else:
                    solver = b"class TTASightPrediction : TAA_AttackPrediction {}"
                data = version + b"\n" + solver + b"\n" + includes
            if target == "full":
                base = files.pop(name)
                if name == "ZSCRIPT":
                    # Use the IQM weapon API version for the combined translation unit.
                    version, _, includes = data.partition(b"\n")
                    data = version + b"\n" + read(base).split(b"\n", 1)[1] + b"\n" + includes
                else:
                    handlers = data.split(b"AddEventHandlers = ", 1)[1].splitlines()[0]
                    key = b"AddEventHandlers = "
                    if base.count(key) != 1:
                        raise ValueError("Expected one monster handler list")
                    data = base.replace(key, key + handlers + b", ")
            add(files, name, data)
    if len({name.casefold() for name in files}) != len(files):
        raise ValueError("Case-insensitive resource collision")
    return files


def build(target, extension):
    files = collect(target)
    output = ROOT / "dist" / (OUTPUTS[target] + extension)
    output.parent.mkdir(exist_ok=True)
    tmp = output.with_suffix(".tmp")
    with zipfile.ZipFile(tmp, "w") as archive:
        for name, source in sorted(files.items()):
            info = zipfile.ZipInfo(name)
            info.external_attr = 0o100644 << 16
            archive.writestr(info, read(source), compress_type=0 if name.endswith(".png") else 8,
                             compresslevel=4)
    with zipfile.ZipFile(tmp) as archive:
        if archive.testzip() is not None:
            raise ValueError("Archive CRC failure")
    tmp.replace(output)
    print(output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", nargs="?", choices=[*OUTPUTS, "all"], default="full")
    parser.add_argument("--zip", action="store_true", help="Use .zip for Android")
    args = parser.parse_args()
    for target in OUTPUTS if args.target == "all" else [args.target]:
        build(target, ".zip" if args.zip else ".pk3")
