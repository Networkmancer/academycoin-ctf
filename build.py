"""Regenerate the readable download. Does not install or run the lab."""
import hashlib
from pathlib import Path

base = Path(__file__).resolve().parent
src, web = base/'src',base/'docs'
files = {n:(src/n).read_text(encoding='utf8') for n in ('game.py','desk.py','journal.py','index.html','readme.txt')}
for cmd in ('start','reboot','reset','uninstall'):
    files[cmd+'.sh'] = f'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B .infrastructure/desk.py {cmd} "$@"
'''
for path in sorted((src/'Hints').glob('Finding*/*.txt')):
    files[path.relative_to(src).as_posix()] = path.read_text(encoding='utf8')
if sum(name.startswith('Hints/') for name in files)!=12:
    raise ValueError('Expected three clues per finding')
for name in ('game.py','desk.py','journal.py'):
    files['.infrastructure/'+name] = files.pop(name)
files['.infrastructure/_NO_CLUES_HERE.txt'] = (
    "THERE ARE NO CLUES IN HERE.\n"
    "Seriously. This is the casino logic. Leave it as you found it.\n"
    "We didn't even teach you Python.\n\n"
    "Run cd .. to get back to the casino.\n"
)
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
