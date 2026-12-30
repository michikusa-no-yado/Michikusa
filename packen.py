"""Baut aus dem Ordner Michikusa das Release-Paket: release/Michikusa-<Fassung>-forever.zip und release/release.json.
An release.json erkennt WowUp, dass das Paket fuer WoW Forever ist. Beide Dateien gehoeren in dasselbe Release. Aufruf: python packen.py"""
import json, re, zipfile
from pathlib import Path
H = Path(__file__).resolve().parent; toc = (H / 'Michikusa/Michikusa.toc').read_text(encoding='utf-8-sig')
def lies(k): return re.search(r'^## ' + k + r': *(.+?) *$', toc, re.M)[1]
fassung = lies('Version'); name = f'Michikusa-{fassung}-forever.zip'; Z = H / 'release'; Z.mkdir(exist_ok=True)
for p in Z.iterdir(): p.unlink()
with zipfile.ZipFile(Z / name, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as o:
    for p in sorted((H / 'Michikusa').rglob('*')):
        if p.is_file():
            i = zipfile.ZipInfo(p.relative_to(H).as_posix(), (2027, 1, 1, 12, 0, 0)); i.compress_type = zipfile.ZIP_DEFLATED; i.external_attr = 0o644 << 16; o.writestr(i, p.read_bytes())
meta = {'releases': [{'name': 'Michikusa', 'version': fassung, 'filename': name, 'nolib': False, 'metadata': [{'flavor': 'forever', 'interface': int(lies('Interface'))}]}]}
(Z / 'release.json').write_text(json.dumps(meta, indent=2) + '\n', encoding='utf-8', newline='\n')
print(name, round((Z / name).stat().st_size / 2 ** 20, 2), 'MiB')
