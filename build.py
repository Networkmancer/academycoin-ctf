"""Regenerate the readable download. Does not install or run the lab."""
import hashlib
from pathlib import Path

base = Path(__file__).resolve().parent
src, web = base/'src',base/'docs'
files = {n:(src/n).read_text(encoding='utf8') for n in ('game.py','desk.py','index.html','readme.txt')}
for cmd in ('start','reboot','reset','uninstall'):
    files[cmd+'.sh'] = f'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B desk.py {cmd} "$@"
'''
pieces = []
for name, data in files.items():
    if "'''" in data or '\nACADEMYCOIN_INSTALL\n' in data or not data.endswith('\n'):
        raise ValueError('Check installer delimiter or final newline in '+name)
    pieces.append(f"{name!r}: r'''{data}''',")
source = (src/'installer.in').read_text(encoding='utf8').replace('# GENERATED FILES','\n'.join(pieces))
file = web/'install_casino.sh'
file.write_bytes(source.encode())
digest = hashlib.sha256(file.read_bytes()).hexdigest()
(web/'install_casino.sh.sha256').write_bytes(f'{digest}  {file.name}\n'.encode())
print(digest, file.name)
