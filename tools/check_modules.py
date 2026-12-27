"""Check actual build outputs, including dependencies between the packages."""
from pathlib import Path
import re
import struct
import zipfile
import sys

dist = Path(__file__).resolve().parents[1] / "dist"
suffix = ".zip" if "--zip" in sys.argv else ".pk3"


def inventory(name):
    with zipfile.ZipFile(dist / (name + suffix)) as archive:
        files = {f.filename: (f.CRC, f.file_size) for f in archive.infolist()}
        assert len({k.casefold() for k in files}) == len(archive.infolist())
        assert archive.testzip() is None
        return files


def check_weapons(name):
    with zipfile.ZipFile(dist / (name + suffix)) as z:
        def read(path):
            return z.read(path).decode()

        main = read("ZSCRIPT")
        assert main.startswith('version "4.15.1"') and main.count('version "') == 1
        for path in re.findall(r'#include "([^"]+)"', main):
            assert path in z.namelist(), path
        assert main.count('#include "actors/helmet.zs"') == 1
        assert read("MAPINFO").count('"TTAHelmetHUD"') == 1
        assert "defaultbind mouse3 tta_mark" in read("KEYCONF")
        assert z.read("sprites/TFHLA0.png")
        if name == "TTA-Weapons":
            prediction = (dist.parent / "src/actors/prediction.zs").read_text()
            assert prediction.replace("TAA_AttackPrediction", "TTASightPrediction") in main
            assert "TAA_AttackPrediction" not in main
        else:
            assert main.count('#include "actors/prediction.zs"') == 1
            assert "class TTASightPrediction : TAA_AttackPrediction" in main
        pistol = read("actors/bubbletron.zs")
        assert "replaces Pistol" in pistol and "+WEAPON.NOAUTOFIRE" in pistol
        assert pistol == (dist.parent / "modules/weapons/bubbletron/actors/bubbletron.zs").read_text()
        assert "DamageFunction" in pistol
        assert main.count('#include "actors/resonator.zs"') == 1
        resonator = read("actors/resonator.zs")
        assert resonator == (dist.parent / "modules/weapons/resonator/actors/resonator.zs").read_text()
        assert "class TTAResonator : Weapon replaces Chaingun" in resonator
        assert "TTAResonatorBurst : TTAResonatorPulse" in resonator
        for handler in ("TTABubbletronStarter", "TTAPulseLensFX"):
            assert read("MAPINFO").count('"'+handler+'"') == 1
        assert read("GLDEFS").count('"shaders/tta_pulse.fp"') == 2
        for path in ("shaders/tta_pulse.fp", "sprites/RZB1A0.png", "sprites/RZB1B0.png", "sprites/RZB1C0.png"):
            assert z.read(path)
        skeletons = []
        for model in ("bubbletron", "burst"):
            data = z.read("models/bubbletron/" + model + ".iqm")
            assert data[:16] == b"INTERQUAKEMODEL\0"
            header = struct.unpack_from("<27I", data, 16)
            assert header[:2] == (2, len(data))
            def string(offset):
                return data[header[4]+offset:].split(b"\0", 1)[0].decode()
            joints = []
            for i in range(header[13]):
                joint = struct.unpack_from("<Ii10f", data, header[14]+48*i)
                joints.append((string(joint[0]), joint[1:]))
            skeletons.append(joints)
            for i in range(header[5]):
                texture = string(struct.unpack_from("<I", data, header[6]+24*i+4)[0])
                assert "models/bubbletron/" + texture in z.namelist()
        assert skeletons[0] == skeletons[1]
        assert {"hand.thumb.3", "gun.muzzleflash", "bubbletron.thumb_button"} <= {j[0] for j in joints}


full = inventory("Tribute-to-Andras")
monsters = inventory("TTA-Monsters")
weapons = inventory("TTA-Weapons")
maps = inventory("TTA-Maps")
assert full.keys() == monsters.keys() | weapons.keys() | maps.keys()
assert "actors/swarmer.zs" in monsters and "actors/bubbletron.zs" in weapons
assert monsters.keys() & maps.keys() == {"MAPINFO"}
assert "maps/TESTMAP.wad" in maps and "music/D_VIOLET.mid" in maps
assert not any(k.startswith("actors/") for k in maps)
merged = {"MAPINFO", "ZSCRIPT", "MODELDEF", "GLDEFS", "TEXTURES"}
assert monsters.keys() & weapons.keys() == merged
for package in (monsters, weapons, maps):
    for path in package.keys() - merged:
        assert full[path] == package[path], path
check_weapons("TTA-Weapons")
check_weapons("Tribute-to-Andras")
print("Module inventories, shared effects, weapon definitions and IQM skeletons passed")
