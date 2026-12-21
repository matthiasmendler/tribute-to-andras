"""Build the mod from game-ready assets with Python 3."""
import zipfile
from pathlib import Path
from tools.ripple import generate

root=Path(__file__).resolve().parent
src=root/'src'
output=root/'dist/Tribute-to-Andras.pk3'
output.parent.mkdir(exist_ok=True)
tmp=output.with_suffix('.tmp')
assert (src/'models/vesper/ripple.md3').read_bytes()==generate(), 'Run python3 tools/ripple.py'
with zipfile.ZipFile(tmp,'w') as archive:
    for asset in sorted(src.rglob('*')):
        if asset.is_file() and not asset.name.startswith('.') and not asset.name.endswith(('~','.bak','.swp')):
            info=zipfile.ZipInfo(asset.relative_to(src).as_posix())
            info.external_attr=0o100644<<16
            archive.writestr(info,asset.read_bytes(),compress_type=0 if asset.suffix=='.png' else 8,compresslevel=4)
with zipfile.ZipFile(tmp) as archive:
    if archive.testzip() is not None: raise ValueError('Archive CRC failure')
tmp.replace(output)
print(output)
