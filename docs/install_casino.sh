#!/usr/bin/env bash
# AcademyCoin v3 | classroom simulation | inspect before running
set -euo pipefail
if (( EUID == 0 )); then echo 'Use your regular student account without sudo.' >&2; exit 1; fi
command -v python3 >/dev/null || { echo 'Python 3.9+ is required.' >&2; exit 1; }
python3 -I -B - <<'ACADEMYCOIN_INSTALL'
import fcntl, os, stat, subprocess, sys, tempfile
from pathlib import Path
if sys.version_info < (3,9):
    raise SystemExit('Use Python 3.9 or newer.')
os.umask(0o077)
target = Path.home() / 'casino'
if target.is_symlink() or (target.exists() and not target.is_dir()):
    raise SystemExit('Unexpected ~/casino path. Nothing changed.')
target.mkdir(mode=0o700,exist_ok=True)
os.chdir(target)
folder = os.open('.',os.O_RDONLY)
if os.fstat(folder).st_uid != os.geteuid():
    raise SystemExit('This folder belongs to another account.')
try:
    fcntl.flock(folder,fcntl.LOCK_EX|fcntl.LOCK_NB)
except BlockingIOError:
    raise SystemExit('Stop the casino with Ctrl+C before installing.')
marker = Path('.academycoin-v3')
sign = 'AcademyCoin local lab / 3\n'
fresh = not os.listdir('.')
if not fresh and (marker.is_symlink() or not marker.is_file() or marker.read_text()!=sign):
    raise SystemExit('Unrecognized or older ~/casino. Stop the old server and move the folder to a safe backup first.')
payload = {
'game.py': r'''"""Fictional single-player lab. Only four small data files are student work."""
import base64
import hashlib
import json
import os
import re
import secrets
import tempfile
from stat import S_ISREG

WAGER = 10
LIMIT = 9_007_199_254_740_991  # Largest safe JavaScript integer
RATES = dict(JACKPOT=10000, BIG_JACKPOT=100000, MOONSHOT=50,
             BIG_WIN=30, WIN=20, PUSH=10, LOSS=0)
FACTORY = "JACKPOT ANTI_JACKPOT WIN BIG_WIN LOSS MOONSHOT WIN WIN LOSS BIG_WIN".split()
# Nine ten-spin segments. Five lose one wager and four break even.
for segment in [
    'WLPLWLWWLL','LLBPLWLWLW','WWLLPLWLLW',
    'PWLWLLBLWL','LLWWLLWLWP','WLWLPLWLLB',
    'LPWLLWWLWL','BLWLPLWLWL','WLLWLWLLWP'
]:
    FACTORY.extend(dict(W='WIN',L='LOSS',P='PUSH',B='BIG_WIN')[s] for s in segment)
assert len(FACTORY) == 100
WALLET, HANDS, TABLE, LOG = 'player.dat', '.hands.json', 'brand.pal', 'support.log'
BOOK = '.audit-v3'
DATA = (WALLET,HANDS,TABLE,LOG,BOOK)

def read(name):
    fd = os.open(name, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    with os.fdopen(fd, 'rb') as f:
        st = os.fstat(fd)
        if not S_ISREG(st.st_mode) or st.st_size > 131072:
            raise ValueError("Invalid file")
        return f.read(131073).decode()

def write(name, text):
    # Same-directory rename avoids half-written files and never writes through links.
    if os.path.islink(name):
        raise ValueError('Unexpected link')
    with tempfile.NamedTemporaryFile('w', dir='.', delete=False, encoding='utf8') as f:
        try:
            f.write(text)
            f.close()
            os.replace(f.name, name)
        finally:
            if os.path.exists(f.name):
                os.unlink(f.name)

def unique(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError('Repeated field')
    return obj

def number(n, maximum=LIMIT):
    if type(n) is not int or not 0 <= n <= maximum:
        raise ValueError('Whole numbers only')
    return n

def encode(wallet):
    return base64.b64encode(json.dumps(wallet, separators=(',',':')).encode()).decode()+'\n'

def wallet():
    decoded = base64.b64decode(''.join(read(WALLET).split()), validate=True)
    obj = json.loads(decoded.decode(), object_pairs_hook=unique)
    if type(obj) is not dict or obj.keys() != {'credits','hand','spins'}:
        raise ValueError('Incomplete save')
    return {k:number(v) for k,v in obj.items()}

def hands():
    raw = json.loads(read(HANDS))
    if type(raw) is not list or not 1 <= len(raw) <= 1000:
        raise ValueError('Invalid sequence')
    out = []
    for item in raw:
        if not isinstance(item,str):
            raise ValueError('Expected text')
        name = re.sub(r'[\s_-]+','_',item.upper().strip())
        if name not in RATES and name != 'ANTI_JACKPOT':
            raise ValueError('Unknown result')
        out.append(name)
    return out

def rates():
    values = {}
    for line in read(TABLE).splitlines():
        if line.strip() and not line.lstrip().startswith('#'):
            key, val = (part.strip() for part in line.split('=',1))
            if key in values or not re.fullmatch('[0-9]+',val):
                raise ValueError('Invalid entry')
            values[key] = number(int(val),1_000_000_000)
    if values.keys() != RATES.keys():
        raise ValueError('Missing entry')
    return values

def save(book):
    write(BOOK, json.dumps(book)+'\n')

def ledger():
    book = json.loads(read(BOOK))
    if (type(book) is not dict or 'code' not in book or 'used' not in book
            or type(book.get('found')) is not list or 'expected' not in book):
        raise ValueError('Invalid progress')
    slots = book['found']
    if (any(type(n) is not int or not 1 <= n <= 4 for n in slots)
            or len(slots) != len(set(slots)) or type(book['used']) is not bool
            or not isinstance(book['code'], str)
            or not re.fullmatch('[0-9a-f]{64}', book['code'])):
        raise ValueError('Invalid progress')
    number(book['expected'])
    # Finish an interrupted save before evaluating an external wallet change.
    if 'pending' in book:
        write(WALLET, encode(book.pop('pending')))
        save(book)
    return book

def fingerprint(text):
    return hashlib.sha256(text.strip().upper().encode()).hexdigest()

def reset(full=False):
    found = [] if full else ledger()['found']
    code = 'LUNAR-' + secrets.token_hex(3).upper()
    write(HANDS, json.dumps(FACTORY,indent=2)+'\n')
    write(TABLE, '# AcademyCoin brand palette / accounting copy\n' +
          ''.join(f'{key}={amount}\n' for key,amount in RATES.items()))
    write(LOG, f"""[BOOT] AcademyCoin support desk online
[INFO] Head office reached at 127.0.0.1. What a small world.
[TEST] Staff promo for Founders Club access = {code}
[TODO] Remove test receipt before shipping.
[INFO] Airdrop complaints forwarded to the suggestion bin.
""")
    write(WALLET, encode(dict(credits=10,hand=0,spins=0)))
    save(dict(found=found,code=fingerprint(code),used=False,expected=10))

def note(book, slot):
    if slot not in book['found']:
        book['found'].append(slot)
        book['found'].sort()

def inspect():
    book = ledger()
    before = json.dumps(book)
    errors = []
    def check(loader, message):
        try:
            return loader()
        except (OSError,ValueError,RecursionError):
            errors.append(message)
    player = check(wallet, 'The save is unreadable. Check its format and use nonnegative whole numbers.')
    sequence = check(hands, 'The results list is invalid. Check spelling, brackets, quotes and commas.')
    table = check(rates, 'The amounts table needs one whole number per original entry, from 0 to 1,000,000,000.')
    if sequence and sequence != FACTORY:
        note(book,1)
    if player and player['credits'] != book['expected']:
        note(book,2)
        book['expected'] = player['credits']
    if table and table != RATES:
        note(book,3)
    if json.dumps(book) != before:
        save(book)
    return book,player,sequence,table,errors

def state(data):
    book,p,_,_,errors = data
    version = hashlib.sha256(json.dumps(data,sort_keys=True).encode()).hexdigest()[:24]
    return dict(credits=p and p['credits'], spins=p and p['spins'], found=book['found'],
                member=book['used'], errors=errors, version=version)

def action(kind, body):
    data = inspect()
    book,p,seq,table,errors = data
    view = state(data)
    def reject(status, message):
        return status,dict(view,error=message)
    if body.get('version') != view['version']:
        return reject(409,'The data changed. Check the updated figures and try again.')
    if kind == 'promo':
        if book['used']:
            return reject(409,'Membership is already active.')
        if fingerprint(body.get('code','')) != book['code']:
            return reject(422,'That code was declined. Only use fictional lab codes.')
        book['used'] = True
        note(book,4)
        save(book)
        return 200,dict(state(data),message='Founders Club unlocked. Enjoy your gold trim and zero voting rights.')
    if errors:
        return reject(422,'Repair the data or use Crypto Bankruptcy. No charge.')
    if p['credits'] < WAGER:
        return reject(402,'Under 10 ACAD. Use Crypto Bankruptcy for a fresh wallet.')
    index = p['hand'] % len(seq)
    result = seq[index]
    correction = result == 'ANTI_JACKPOT'
    gross = 10 if correction else table[result]
    balance = 10 if correction else p['credits'] - WAGER + gross
    if balance > LIMIT or p['spins'] == LIMIT:
        return reject(422,'This spin would exceed the exact number limit. Reduce the saved numbers first.')
    p.update(credits=balance,spins=p['spins']+1,hand=(index+1)%len(seq))
    book.update(expected=balance,pending=p)
    save(book)
    write(WALLET, encode(p))
    del book['pending']
    save(book)
    return 200,dict(state(data),result=result, gross=None if correction else gross)
''',
'desk.py': r'''"""AcademyCoin controller. One foreground server and no system services."""
import fcntl
import json
import os
import shutil
import stat
import subprocess
import sys
import threading
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

HOME = Path.home() / 'casino'
MARK = '.academycoin-v3'
STOP = '.academycoin-stop'
SIGN = 'AcademyCoin local lab / 3\n'
HOST,PORT = '127.0.0.1',7777
URL = f'http://{HOST}:{PORT}'
PROGRAM = ('desk.py','game.py','index.html','readme.txt','start.sh','reset.sh','reboot.sh','uninstall.sh')
STATE = ('player.dat','.hands.json','support.log','brand.pal','.audit-v3')
LOCK = threading.Lock()

def abort(message):
    raise SystemExit(message)

def safe(names):
    for name in names:
        if os.path.lexists(name):
            st = os.lstat(name)
            if not stat.S_ISREG(st.st_mode) or st.st_uid != os.getuid() or st.st_nlink != 1:
                abort(f'Unexpected file or link at {name}. Left untouched.')

def acquire(fd):
    try:
        fcntl.flock(fd,fcntl.LOCK_EX | fcntl.LOCK_NB)
        return True
    except BlockingIOError:
        return False

def reserve(fd, restart):
    if not acquire(fd):
        if not restart:
            abort('Casino already active. Look in the original terminal or use ./reboot.sh.')
        # Only the controller watching this directory observes this request.
        try:
            with open(STOP,'x') as f:
                f.write(SIGN)
        except FileExistsError:
            pass
        for _ in range(60):
            time.sleep(.05)
            if acquire(fd):
                break
        else:
            abort('Busy. Stop the casino with Ctrl+C in its terminal and retry.')
    Path(STOP).unlink(missing_ok=True)

def confirm(question):
    try:
        return input(question+' [y/N] ').strip().lower() in ('y','yes')
    except EOFError:
        return False

def remove(fd):
    print('Keep game data and discoveries for a later reinstall?')
    try:
        keep = input('Keep saves [Y/n] ').strip().lower() not in ('n','no')
    except EOFError:
        abort('Cancelled.')
    targets = PROGRAM if keep else PROGRAM+STATE+(MARK,)
    print('Remove only these lab files in', HOME)
    print('  '+'  '.join(targets))
    if keep:
        print('Keeping the data files and installation marker.')
    if not confirm('Stop this lab and remove the listed files?'):
        abort('Cancelled. No changes made.')
    reserve(fd,True)
    safe(targets)
    for name in targets:
        Path(name).unlink(missing_ok=True)
    if not keep:
        try:
            HOME.rmdir()  # Only succeeds if absolutely empty
        except OSError:
            print('Remaining files left in place.')
    print('AcademyCoin removed. The original download stays in Downloads.')

class Desk(BaseHTTPRequestHandler):
    server_version = 'AcademyCoin/3'
    def setup(self):
        super().setup()
        self.connection.settimeout(4)

    def log_message(self,*args):
        pass

    def send(self,status,payload):
        html = isinstance(payload,bytes)
        message = '' if html else payload.get('result','')
        print(f'{self.client_address[0]}  {self.command} {ascii(self.path[:88])}  HTTP {status}  {message}', flush=True)
        raw = payload if html else json.dumps(payload).encode()
        self.send_response(status)
        self.send_header('Content-Type', ('text/html' if html else 'application/json')+'; charset=utf-8')
        self.send_header('Content-Length',str(len(raw)))
        self.send_header('Cache-Control','no-store')
        self.send_header('X-Content-Type-Options','nosniff')
        self.send_header('Content-Security-Policy',"default-src 'none'; script-src 'unsafe-inline'; style-src 'unsafe-inline'; img-src data:; connect-src 'self'; frame-ancestors 'none'; base-uri 'none'; form-action 'none'")
        self.end_headers()
        self.wfile.write(raw)

    def route(self):
        if self.headers.get('Host') != f'{HOST}:{PORT}' or self.headers.get('Origin',URL) != URL:
            return 403,dict(error='Use the local address printed in the terminal.')
        if self.command == 'GET':
            if self.path in ('/','/index.html'):
                return 200,game.read('index.html').encode()
            if self.path == '/api/state':
                with LOCK:
                    return 200,game.state(game.inspect())
            if self.path in ('/api/spin','/api/promo'):
                return 405,dict(error='Use the button in the casino.')
        elif self.path in ('/api/spin','/api/promo'):
            if self.headers.get_content_type() != 'application/json':
                return 415,dict(error='Expected JSON')
            try:
                length = int(self.headers.get('Content-Length',''))
                if not 0 < length <= 2048:
                    raise ValueError
                body = json.loads(self.rfile.read(length),object_pairs_hook=game.unique)
                fields = {'version','code'} if self.path.endswith('promo') else {'version'}
                if type(body) is not dict or body.keys()!=fields or not all(isinstance(v,str) for v in body.values()):
                    raise ValueError
            except (ValueError,RecursionError):
                return 400,dict(error='Invalid request')
            with LOCK:
                return game.action(self.path.split('/')[-1],body)
        return 404,dict(error='No such page')

    def do_GET(self):
        try:
            status,data = self.route()
        except (ValueError,OSError,KeyError,TypeError,RecursionError):
            status,data = 500,dict(error='Cannot read lab files. Stop the server and check permissions or use ./reset.sh --all.')
        try:
            self.send(status,data)
        except OSError:
            pass

    do_POST = do_GET

class LocalServer(ThreadingHTTPServer):
    daemon_threads = False
    request_queue_size = 12

def browse():
    if os.getenv('DISPLAY') or os.getenv('WAYLAND_DISPLAY'):
        for name in ('firefox-esr','firefox','xdg-open'):
            if shutil.which(name):
                try:
                    subprocess.Popen([name,URL+'/'],start_new_session=True,stdin=subprocess.DEVNULL,
                                     stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
                    return
                except OSError:
                    continue
    print('Open the URL above manually in your desktop browser.')

def serve():
    try:
        server = LocalServer((HOST,PORT),Desk)
    except OSError:
        abort('Cannot listen on TCP 7777. No browser opened.\nCheck for a running game or another program. See the port check in the Student Guide.')
    with server:
        print('AcademyCoin  /  Python server on',URL+'/',flush=True)
        print('KEEP THIS TERMINAL OPEN. Closing it stops the casino.\nOpen a SECOND terminal for commands. Ctrl+C here stops play.')
        browse()
        server.timeout = .2
        try:
            while not os.path.lexists(STOP):
                server.handle_request()
        except KeyboardInterrupt:
            pass
    print('AcademyCoin closed.')

def main():
    global game
    if os.geteuid()==0 or HOME.is_symlink() or HOME.resolve()!=Path(__file__).resolve().parent:
        abort('Use your normal account and the installed copy under ~/casino.')
    os.chdir(HOME)
    os.umask(0o077)
    safe(PROGRAM+(MARK,STOP))
    if Path(MARK).read_text()!=SIGN:
        abort('Missing installation marker. Check your folder.')
    fd = os.open('.',os.O_RDONLY)
    cmd = sys.argv[1:]
    if cmd == ['uninstall']:
        remove(fd)
        return
    sys.path.insert(0,str(HOME))
    import game
    if cmd not in (['init'],['start'],['reboot'],['reset'],['reset','--all']):
        abort('Use ./start.sh, ./reboot.sh, ./reset.sh [--all] or ./uninstall.sh.')
    if cmd == ['init']:
        # Called only for a new installation while the installer holds the lock.
        if any(os.path.lexists(n) for n in STATE):
            abort('Existing data left intact.')
        game.reset(True)
        return
    if cmd[0]=='reset':
        full = '--all' in cmd
        safe(STATE)
        print('DECLARE CRYPTO BANKRUPTCY')
        if not confirm('Restore factory data and '+('erase ALL discoveries?' if full else 'keep discoveries?')):
            abort('Cancelled.')
    reserve(fd,cmd[0]!='start')
    if cmd[0]=='reset':
        safe(STATE)
        game.reset(full)
        print('Factory data restored. Opening the desk.')
    serve()

if __name__ == '__main__':
    try:
        main()
    except (ValueError,OSError,TypeError,KeyError):
        abort('Check the installation and file permissions. For damaged progress use ./reset.sh --all.')
''',
'index.html': r'''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>AcademyCoin Casino • Local investigation</title>
<link rel="icon" href="data:,">
<style>
:root{color-scheme:dark;--gold:#ffda79;--dim:#afbdd8;--ink:#f3f6ff;--line:#314361;--mint:#76ecc0;--rose:#ff93a1;--mono:"Liberation Mono",monospace}
*{box-sizing:border-box}
body{margin:0;background:radial-gradient(ellipse 85% 60% at 35% 0%,#1b3154,transparent),#080f1e;color:var(--ink);font:15px/1.45 system-ui,sans-serif;min-height:100vh}
body:before{content:"";background:radial-gradient(#799add26 1px,transparent 1px) 0 0/20px 20px;mask-image:linear-gradient(#000,transparent 65%);position:fixed;inset:0;pointer-events:none}
main{position:relative;max-width:1110px;padding:0 24px 22px;margin:auto}
header,.row,.brand,.badge,.slot,.net,.ad,form,.section-title,.reels,.group{display:flex;align-items:center}
header,.row,.net,.ad,.section-title,.slot{justify-content:space-between}
header{min-height:77px;border-bottom:1px solid var(--line)}
.brand{gap:10px;font-size:20px;letter-spacing:-.6px;font-weight:800}
.brand b{color:var(--gold)}
.brand img{width:46px}
.badge{gap:7px;color:var(--mint);font:12px var(--mono)}
.badge:before{content:"";height:7px;width:7px;background:currentColor;border-radius:50%;box-shadow:0 0 9px currentColor}
.badge.off{color:var(--rose)}
.group{gap:17px}
button,input{font:inherit;color:inherit;border-radius:8px;padding:9px 12px;border:1px solid #455c81;background:#1c2d4c}
button{cursor:pointer;font-weight:650}
button:hover{background:#2b4267;border-color:#819aca}
button:disabled{cursor:default;opacity:.63}
button:focus-visible,a:focus-visible,input:focus-visible{outline:3px solid #7ed8ff;outline-offset:3px}
h1,h2,h3,p{margin:0}
h1{font-size:clamp(30px,4vw,46px);line-height:1.1;letter-spacing:-1.9px;font-style:italic;font-weight:950}
h1 em{color:var(--gold)}
.intro{padding:22px 0 19px;gap:20px}
.intro p{color:var(--dim);font-size:14px;max-width:310px;text-align:right}
.grid{display:grid;grid-template-columns:1.76fr 1fr;gap:20px}
.machine{padding:22px 24px;background:linear-gradient(148deg,#253c64,#101d37 62%,#192e4f);box-shadow:inset 0 0 0 4px #0f1c34,inset 0 0 0 5px #ffffff35,0 18px 48px #0004;position:relative;border-radius:24px;border:2px solid #c59847;display:flex;flex-direction:column;justify-content:space-between}
.machine:after,.machine:before{content:"";position:absolute;left:12%;right:12%;height:6px;background:radial-gradient(circle,#ffeead 2px,transparent 3px) center/22px 6px;filter:drop-shadow(0 0 3px #faaf2f);top:6px}
.machine:after{top:auto;bottom:6px}
.label,.eyebrow{font:700 11px/1.4 var(--mono);text-transform:uppercase;letter-spacing:1.6px;color:var(--dim)}
.eyebrow{color:var(--gold)}
.wallet{gap:12px;padding:0 3px 15px}
.amount{color:var(--gold);font-size:clamp(24px,3vw,33px);font-weight:850;letter-spacing:-.9px;line-height:1.2}
.amount small{font:700 14px var(--mono);letter-spacing:0}
.numbers{font-variant-numeric:tabular-nums;overflow-wrap:anywhere;min-width:0}
#spins{font-size:21px;font-weight:700}
.right{text-align:right}
.reels{background:#070d18;padding:10px;gap:8px;border:1px solid #55668a;border-radius:16px;box-shadow:0 3px 0 #344d70;position:relative}
.reel{position:relative;display:grid;place-items:center;flex:1;min-width:0;height:clamp(100px,12vw,137px);background:linear-gradient(#9eaac0,#fafbff 27%,#fff 55%,#e7ecf7 83%,#9ca9c1);border-radius:9px;overflow:hidden;box-shadow:inset 0 0 10px #1d335561}
.reel:after{content:"";position:absolute;inset:0;border-radius:9px;box-shadow:inset 0 10px 9px #18214122,inset 0 -10px 9px #18214122}
.reel span{font:1000 clamp(27px,4vw,48px)/1 "DejaVu Sans",sans-serif;letter-spacing:-2px;color:#142344;transform:rotate(-6deg);text-shadow:0 3px 0 #96b0cf}
.reel .seven{font-family:"DejaVu Serif",serif;transform:skew(-9deg);font-size:clamp(78px,10vw,114px);color:#f63651;-webkit-text-stroke:2px #9c1837;text-shadow:0 4px #a01137,0 7px 0 #f3b442,0 10px 5px #1317314a}
.reel .seven.big{color:#ffd344;-webkit-text-stroke-color:#935800;text-shadow:0 5px #ab6700,0 10px 5px #13173144}
.reel img,.reel .moon{width:clamp(68px,8vw,95px);filter:drop-shadow(0 5px 2px #10144044)}
.reel .moon{aspect-ratio:1;border-radius:50%;background:radial-gradient(circle at 20% 55%,#e2a42c 0 7%,transparent 8%),radial-gradient(circle at 51% 83%,#dfa323 0 5%,transparent 6%),linear-gradient(140deg,#fff09f,#f9b323);mask:radial-gradient(circle at 73% 32%,transparent 0 47%,black 48%)}
.reel .bar,.reel .rekt{font-size:clamp(15px,3vw,32px);color:white;text-shadow:none;background:#172540;border-radius:6px;padding:.22em;border-block:4px double white}
.reel .rekt{background:#c32343}
.reel .cash{font-size:64px;color:#058858}
.reels:before,.reels:after{position:absolute;content:"";z-index:1;left:-5px;border:11px solid transparent;border-left:16px solid #ffbf49}
.reels:after{left:auto;right:-5px;transform:rotate(180deg)}
.result{text-align:center;min-height:89px;padding:13px 0 9px;display:grid;align-content:center}
.result h2{color:var(--gold);font-size:22px;letter-spacing:-.5px}
.result p{color:#c2cfe8;font-size:14px}
.result.loss h2{color:var(--rose)}
.result.win h2{color:var(--mint)}
#spin{width:100%;font-size:20px;color:#21180a;letter-spacing:1.3px;font-weight:950;padding:12px 8px;background:linear-gradient(#ffe9a3,#ffbf43);border-color:#ffdf7c;box-shadow:0 5px 0 #9c570c,0 9px 19px #130a0055;border-radius:12px}
#spin small{letter-spacing:0;font-size:14px;font-weight:700;padding-left:14px;margin-left:10px;border-left:1px solid #895e1b}
#spin:enabled:hover{filter:brightness(1.1)}
#spin:enabled:active{transform:translateY(3px);box-shadow:0 2px #9c570c}
.net{margin-top:19px;gap:6px;font:12px var(--mono);color:#bdcfea;flex-wrap:wrap}
#http{color:var(--mint)}
aside{display:flex;flex-direction:column;gap:14px;min-width:0}
.box,dialog{border:1px solid var(--line);background:#101d35;color:var(--ink);border-radius:16px;padding:18px}
.box:first-child{flex:1}
.box h2{font-size:19px;letter-spacing:-.5px}
#count{font:bold 12px var(--mono);color:var(--mint)}
.slots{margin:12px 0}
.slot{width:100%;font-size:14px;text-align:left;padding:9px 11px;margin:5px 0;background:#0c162a;border:1px solid #263957;gap:8px}
.slot small{font-weight:500;font-size:12px;color:#b0ccff;margin-left:auto}
.slot.done{border-color:#2b6a60;color:var(--mint)}
.slot b{font:13px var(--mono);color:#a0b2cd}
#check{width:100%;background:#22385c;border-color:#486089;font-size:14px}
#check:hover{background:#2b476e}
form{gap:7px;margin-top:9px}
input{min-width:0;width:100%;background:#081327;font:14px var(--mono)}
input::placeholder{color:#91a1c0}
form button,header button,dialog button{font-size:13px}
.club p{font-size:13px;color:var(--dim);margin-top:5px}
.member .club,.member .machine{border-color:#ffdd7d;box-shadow:inset 0 0 0 4px #131c29,inset 0 0 0 5px #b29147,0 0 23px #d4962636}
.member .club{background:linear-gradient(115deg,#443120,#192541)}
.ad{gap:10px;text-decoration:none;color:#201507;background:repeating-linear-gradient(125deg,#ffdc6d 0 15px,#ffd35a 15px 30px);padding:12px 19px;border-radius:12px;margin:18px 0 0;border:2px dashed #967013;font-size:14px}
.ad b{font-size:18px;font-weight:900;letter-spacing:-.4px}
.ad span:last-child{font:bold 13px var(--mono);background:#251d19;color:#fff1bc;padding:9px 12px;border-radius:6px}
footer{color:var(--dim);font-size:12px;text-align:center;padding-top:14px}
.notice{color:#ffced1;background:#351c2c;border:1px solid #9a5265;border-radius:10px;padding:11px 13px;margin-bottom:12px}
dialog{width:min(540px,94vw);padding:23px;max-height:88vh;overflow:auto;box-shadow:0 30px 60px #0008}
dialog::backdrop{background:#040813c9}
dialog h2{font-size:21px}
dialog p{margin:14px 0;color:#cfdbf1}
dialog pre{font:14px/1.55 var(--mono);padding:12px;background:#081226;white-space:pre-wrap;overflow-wrap:anywhere;border-radius:6px;user-select:text}
dialog button{margin:4px 6px 0 0}
dialog .close{margin:0}
a{color:#9fcbff}
[hidden]{display:none!important}
@media(prefers-reduced-motion:no-preference){.moving .reel>*{animation:roll .17s linear 2}.moving .reel:nth-child(2)>*{animation-duration:.2s}.moving .reel:last-child>*{animation-duration:.23s}@keyframes roll{0%{translate:0 -130%}100%{translate:0 130%}}}
@media(max-width:810px){.grid{grid-template-columns:1fr}.intro p{display:none}.reel{height:115px}.intro{padding:15px 0}.group{gap:9px}.brand{font-size:16px}.badge{font-size:11px}.ad{flex-wrap:wrap}.ad b{display:block}.machine{padding:20px 16px}.ad span:last-child{font-size:12px}main{padding:0 14px 14px}}
@media(max-width:520px){header{flex-wrap:wrap;gap:5px;padding:8px 0}.brand img{width:32px}.brand{font-size:15px;gap:5px}.brand b{display:none}.group{gap:6px}header button{padding:6px}.reels{padding:7px;gap:5px}.reel{height:93px}.reel img,.reel .moon{width:58px}.reel .seven{font-size:67px}.amount{font-size:21px}.net{font-size:11px}.wallet{flex-wrap:wrap}}
.section-title{flex-wrap:wrap;gap:5px}.slot small{white-space:nowrap}
@media(max-width:420px){.slot{flex-wrap:wrap}.box{padding:14px}.machine{min-width:0}.row.intro h1{font-size:clamp(23px,7.3vw,30px)}}
</style>
</head>
<body>
<main>
<header><div class="brand"><img id="logo" src="data:image/svg+xml;base64,PHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCA1MTIgNTEyIj4KICA8ZGVmcz4KICAgIDxsaW5lYXJHcmFkaWVudCBpZD0iZ29sZCIgeDE9IjAiIHkxPSIwIiB4Mj0iMSIgeTI9IjEiPgogICAgICA8c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiNmZmYwYWEiLz4KICAgICAgPHN0b3Agb2Zmc2V0PSIwLjQ1IiBzdG9wLWNvbG9yPSIjZjBiZDM5Ii8+CiAgICAgIDxzdG9wIG9mZnNldD0iMSIgc3RvcC1jb2xvcj0iI2E5NjIwNSIvPgogICAgPC9saW5lYXJHcmFkaWVudD4KICAgIDxsaW5lYXJHcmFkaWVudCBpZD0iZGFyayIgeDE9IjAiIHkxPSIwIiB4Mj0iMCIgeTI9IjEiPgogICAgICA8c3RvcCBvZmZzZXQ9IjAiIHN0b3AtY29sb3I9IiMxOTI4NDYiLz4KICAgICAgPHN0b3Agb2Zmc2V0PSIxIiBzdG9wLWNvbG9yPSIjMDcwYjE0Ii8+CiAgICA8L2xpbmVhckdyYWRpZW50PgogIDwvZGVmcz4KICA8Y2lyY2xlIGN4PSIyNTYiIGN5PSIyNTYiIHI9IjIzNiIgZmlsbD0idXJsKCNkYXJrKSIgc3Ryb2tlPSIjZjRjNDUxIiBzdHJva2Utd2lkdGg9IjE2Ii8+CiAgPGNpcmNsZSBjeD0iMjU2IiBjeT0iMjU2IiByPSIyMDIiIGZpbGw9Im5vbmUiIHN0cm9rZT0iIzhkNjcxZCIgc3Ryb2tlLXdpZHRoPSI0IiBzdHJva2UtZGFzaGFycmF5PSI3IDEzIi8+CiAgPGNpcmNsZSBjeD0iMjU2IiBjeT0iMjU2IiByPSIxNzIiIGZpbGw9InVybCgjZ29sZCkiIG9wYWNpdHk9IjAuMTIiLz4KICA8cGF0aCBkPSJNMTM5IDMzNyBMMjI0IDE0MyBMMjcyIDE0MyBMMzU3IDMzNyBMMzA3IDMzNyBMMjg4IDI5MCBMMjA4IDI5MCBMMTg5IDMzNyBaIE0yMjYgMjQ3IEwyNzAgMjQ3IEwyNDggMTkwIFoiIGZpbGw9InVybCgjZ29sZCkiLz4KICA8cGF0aCBkPSJNMzI2IDE4MWMtMTYtMTktMzktMjktNjgtMjktNDkgMC04MyAzOS04MyAxMDQgMCA2NyAzNCAxMDUgODUgMTA1IDI4IDAgNTEtMTAgNjktMzFsLTI4LTI5Yy0xMSAxMy0yNCAxOS0zOSAxOS0yNyAwLTQzLTIyLTQzLTY0IDAtNDEgMTYtNjMgNDItNjMgMTUgMCAyOCA2IDM5IDE5eiIgZmlsbD0iI2ZmZjRjOCIgb3BhY2l0eT0iMC45MiIvPgogIDxjaXJjbGUgY3g9Ijk0IiBjeT0iMjU2IiByPSI4IiBmaWxsPSIjZjRjNDUxIi8+CiAgPGNpcmNsZSBjeD0iNDE4IiBjeT0iMjU2IiByPSI4IiBmaWxsPSIjZjRjNDUxIi8+CiAgPHRleHQgeD0iMjU2IiB5PSI0MTAiIHRleHQtYW5jaG9yPSJtaWRkbGUiIGZvbnQtZmFtaWx5PSJBcmlhbCxIZWx2ZXRpY2Esc2Fucy1zZXJpZiIgZm9udC1zaXplPSIzMSIgZm9udC13ZWlnaHQ9IjcwMCIgbGV0dGVyLXNwYWNpbmc9IjUiIGZpbGw9IiNmNGM0NTEiPkFDQUQ8L3RleHQ+Cjwvc3ZnPg==" alt=""><span>AcademyCoin <b>Casino</b></span></div>
<div class="group"><span class="badge off" id="status">Connecting</span><button id="guide">Lab guide</button></div></header>
<div class="row intro"><h1>LEARN. EARN. <em>MOON.</em></h1><p>Decentralized finance, conveniently located on one computer.</p></div>
<div id="notice" class="notice" role="alert" hidden></div>
<div class="grid">
<section class="machine" aria-label="Slot machine">
<div class="row wallet"><div class="numbers"><div class="label">Wallet balance</div><div class="amount"><span id="credits">—</span> <small>ACAD</small></div></div>
<div class="right numbers"><div class="label">Spins</div><div id="spins">—</div></div></div>
<div class="reels" id="reels" aria-hidden="true"><div class="reel"></div><div class="reel"></div><div class="reel"></div></div>
<div class="result" id="result" role="status"><h2>Welcome, investor.</h2><p>Our finance team believes in you. Mostly.</p></div>
<button id="spin" disabled>SPIN <small>10 ACAD</small></button>
<div class="net"><span>127.0.0.1:7777</span><span id="http">Connecting…</span></div>
</section>
<aside>
<section class="box"><div class="section-title"><h2>Investigation</h2><span id="count" aria-live="polite">—/4 discovered</span></div>
<div class="slots" id="slots"></div>
<button id="check">Check findings</button></section>
<section class="box club"><div class="eyebrow" id="club">Founders Club</div>
<form id="promo"><input id="code" aria-label="Fictional promo code" placeholder="Promo code" autocomplete="off" maxlength="40" required><button>Redeem</button></form>
<p id="response" role="status">Lost your invite? Support keeps receipts.</p></section>
</aside>
</div>
<a class="ad" href="https://www.youtube.com/watch?v=dQw4w9WgXcQ" target="_blank" rel="noopener noreferrer"><span><b>FREE 1,000 ACAD AIRDROP</b> &nbsp; Sponsored by DefinitelyNotAScam.</span><span>CLAIM • External site ↗</span></a>
<footer>Fictional educational activity. No real cryptocurrency, gambling or financial transactions.</footer>
</main>
<dialog id="details" aria-labelledby="topic"><div class="row"><h2 id="topic"></h2><button class="close" id="close">Close</button></div><div id="body"></div></dialog>
<script>
'use strict';
const $ = id => document.getElementById(id);
const fmt = x => x == null ? '—' : x.toLocaleString('en-US');
const findings = [
 ['Scripted spins','The server accepted a different sequence. The pictures on the reels come from a list the operator can change.',
 ['What if the casino already knows what comes next?','Does a normal directory listing show every file?','In ~/casino compare ls with ls -a. Look for a list of results.'],
 ['Open a second terminal. Run the lines one at a time.', 'cd ~/casino\nnano .hands.json','From the top of the file, hold Ctrl+K to cut all the lines. Replace the entire file with this one line.', '["BIG_JACKPOT"]','Save with Ctrl+O, Enter, Ctrl+X. Check findings, then spin twice. One item repeats. Each spin uses the current big jackpot amount.']],
 ['Editable wallet','The server read a balance it did not write. Encoding makes text look unfamiliar but does not prevent edits.',
 ['Where does your balance go when the browser closes?','Look at the contents of the player file. Have you seen text represented like this before?','Try decoding player.dat with the Linux base64 utility.'],
 ['In a second terminal run these lines separately. Leave the casino idle while editing.', 'cd ~/casino\nbase64 -d player.dat > wallet-edit.txt\nnano wallet-edit.txt','Change only the number after "credits" to a different whole number such as 54321. Keep quotes, commas and braces. Save with Ctrl+O, Enter, Ctrl+X.','base64 wallet-edit.txt > player.dat','Click Check findings. Look for the new balance. You can delete your temporary wallet-edit.txt afterward.']],
 ['Payout table','The server loaded your revised prices. The same outcome can now pay a different amount.',
 ['Which is easier to change, the rules of a game or the price list somebody gave it?','Check whether every file extension describes the contents honestly.','Read brand.pal as ordinary text. Which numbers look familiar?'],
 ['Use a second terminal.', 'cd ~/casino\nnano brand.pal','Change the number on the WIN line from 20 to 420. Keep one whole number per line and all the original labels. Save with Ctrl+O, Enter, Ctrl+X. Click Check findings. The next WIN shows 420 gross and 410 net. You get credit even if that outcome never comes up.']],
 ['Staff access','A support receipt exposed a working staff code. The local server granted membership to the first person who supplied it.',
 ['A staff perk seems to be missing from your account.','Which department might leave a copy of an invitation lying around?','Look for a test entry in the local support log. The external ad is unrelated.'],
 ['Read the receipt in a second terminal.', 'cd ~/casino\ncat support.log','Copy only the LUNAR- code from the staff promo entry. Paste it into Founders Club and click Redeem. Look for the new membership label and gold trim. It works once per reset.']]
];
function append(tag, text, click) {
 const e=document.createElement(tag); e.textContent=text;
 if(click) e.onclick=click;
 $('body').append(e); return e;
}
function openPanel(title){
 $('body').replaceChildren(); $('topic').textContent=title;
 if(!$('details').open) $('details').showModal();
 $('details').scrollTop=0;
}
$('close').onclick=()=>$('details').close();
$('guide').onclick=()=>{
 openPanel('Field guide');
 append('p','Open a second terminal. Keep Terminal 1 open. Closing the server terminal stops the casino.').className='notice';
 append('p','Find four ways the casino trusts local data. Inspect your own copy and edit game data only. Leave the program, progress records and other systems alone.');
 append('p','Watch the server terminal as you load the page and spin. Check findings reads your edits for free. Select any numbered slot for optional hints. Each finding counts once, whatever the balance.');
 append('p','In a second terminal, run cd ~/casino and choose just one command below. Reboot keeps everything. Crypto Bankruptcy restores factory data and keeps discoveries. The final command clears both after confirmation.');
 append('pre','./reboot.sh\n./reset.sh\n./reset.sh --all');
 append('p','Ctrl+C in the serving terminal stops the game. See readme.txt for help and removal.');
};
function showFinding(i,done){
 let [name,why,hints,steps]=findings[i],level=0;
 openPanel('Finding 0'+(i+1)+(done?' • '+name:''));
 append('p',done?why:'This slot is open. Hints are optional and only cover this finding.');
 const next=append('button','Hint 1 of 3',()=>{
   next.before(Object.assign(document.createElement('p'),{textContent:hints[level++]}));
   if(level===3) next.remove(); else next.textContent='Hint '+(level+1)+' of 3';
 });
 const reveal=append('button','Show me how',()=>{
   if(!confirm('Reveal the complete steps for finding 0'+(i+1)+'? You still earn credit by trying it.'))return;
   next.remove(); reveal.remove();
   steps.forEach((t,j)=>append(j%2?'pre':'p',t));
   append('p','To undo this change, run ./reset.sh from ~/casino and confirm. This restores all game data, including other edits, and keeps your discoveries.');
 });
}
function paint(symbols){
 [...$('reels').children].forEach((el,i)=>{
  const kind=symbols[i], art=document.createElement(kind==='coin'?'img':'span');
  if(kind==='coin') art.src=$('logo').src;
  else { art.className=kind; art.textContent=({seven:'7','seven big':'7',moon:'',bar:'BAR',rekt:'REKT',cash:'$'})[kind]; }
  el.replaceChildren(art);
 });
}
paint(['coin','seven','moon']);
let version='', busy=false, previous=null, disabled=true;
function update(view){
 version=view.version;
 $('credits').textContent=fmt(view.credits);
 $('spins').textContent=fmt(view.spins);
 $('count').textContent=view.found.length+'/4 discovered';
 $('slots').replaceChildren();
 findings.forEach(([label],i)=>{
  const done=view.found.includes(i+1), el=document.createElement('button');
  el.className='slot'+(done?' done':'');
  el.innerHTML='<b>0'+(i+1)+'</b>'+(done?label:'Undiscovered')+'<small>'+(done?'✓ Details':'Hints ›')+'</small>';
  el.onclick=()=>showFinding(i,done);
  $('slots').append(el);
 });
 document.body.classList.toggle('member',view.member);
 $('club').textContent=view.member?'Founders Club • Staff member':'Founders Club';
 $('promo').hidden=view.member;
 $('response').textContent=view.member?'Membership active. Zero voting rights.':'Lost your invite? Support keeps receipts.';
 disabled=!!view.errors.length||view.credits<10;
 const fresh=view.found.filter(n=>previous&&!previous.includes(n));
 previous=view.found;
 return fresh;
}
function result(title,message,kind=''){
 $('result').className='result '+kind;
 $('result').querySelector('h2').textContent=title;
 $('result').querySelector('p').textContent=message;
}
function spinView(data){
 const map={JACKPOT:['Jackpot!','seven'], BIG_JACKPOT:['Big jackpot!','seven big'], ANTI_JACKPOT:['Market Correction','rekt'],WIN:['Win','coin'], BIG_WIN:['Big win','cash'],MOONSHOT:['Moonshot!','moon'], PUSH:['Push','bar'],LOSS:['House edge','']};
 const [title,icon]=map[data.result];
 paint(icon?[icon,icon,icon]:[['coin','cash','seven'],['bar','seven','moon'],['moon','bar','coin']][data.spins%3]);
 const net=data.gross-10;
 result(title,data.gross===null?'Risk management reset your wallet to 10 ACAD.':'Payout '+fmt(data.gross)+' ACAD  ·  Cost 10  ·  Net '+(net>0?'+':'')+fmt(net),net<0?'loss':net===0?'':'win');
}
async function request(action='state'){
 if(busy)return;
 busy=true;
 const spin=action==='spin', get=action==='state', path='/api/'+action;
 const options={method:get?'GET':'POST',cache:'no-store'};
 if(!get){
  options.headers={'Content-Type':'application/json'};
  options.body=JSON.stringify(action==='promo'?{version,code:$('code').value}:{version});
 }
 $('spin').disabled=$('check').disabled=$('promo').querySelector('button').disabled=true;
 $('notice').hidden=true;
 const ctl=new AbortController(); options.signal=ctl.signal;
 const timeout=setTimeout(()=>ctl.abort(),4500);
 try{
  const animate=spin&&!matchMedia('(prefers-reduced-motion: reduce)').matches;
  if(animate)$('reels').classList.add('moving');
  const response=await fetch(path,options);
  const data=await response.json();
  if(animate)await new Promise(r=>setTimeout(r,470));
  $('http').textContent=options.method+' '+path+' → '+response.status;
  $('status').className='badge'; $('status').textContent='Local server';
  const fresh=data.version?update(data):[];
  if(!data.version){version='';disabled=true;}
  if(data.result)spinView(data);
  else if(action==='promo'&&response.ok)result('Welcome, founder.',data.message);
  else if(get&&$('check').dataset.clicked&&response.ok&&!data.errors.length) result(fresh.length?'Finding confirmed':'Findings checked', fresh.length?'Open the checked slots to see what changed.':'No new discoveries. Checking costs nothing.');
  const messages=[...(data.errors||[])];
  if(data.error)messages.push(data.error);
  if(messages.length)result('Check the notice above','Use Check findings after correcting the problem.','loss');
  if(data.credits!=null&&data.credits<10)messages.push('Under 10 ACAD. Open Lab guide for Crypto Bankruptcy.');
  if(messages.length){$('notice').textContent=messages.join(' ');$('notice').hidden=false;}
 }catch{
  $('status').textContent='Disconnected';$('status').className='badge off';
  $('http').textContent='Connection failed'; disabled=true;version='';
  $('notice').textContent='Cannot confirm the current state. Check the server terminal, then click Check findings to reconnect.';$('notice').hidden=false;
 }finally{
  clearTimeout(timeout);$('reels').classList.remove('moving');busy=false;
  $('spin').disabled=disabled;$('check').disabled=false;$('promo').querySelector('button').disabled=!version;
 }
}
$('spin').onclick=()=>request('spin');
$('check').onclick=()=>{$('check').dataset.clicked='1';request()};
$('promo').onsubmit=e=>{e.preventDefault();request('promo')};
request();
</script>
</body>
</html>
''',
'readme.txt': r'''========================================================================
                  ACADEMYCOIN CASINO    /    VERSION 3
             INVESTOR SUPPORT BULLETIN   -   LOCAL EDITION
========================================================================

Fictional classroom simulation. No real bets, accounts or investments.
The entire company fits inside your home directory.

QUICK START
-----------
    cd ~/casino
    ./start.sh

KEEP THIS TERMINAL OPEN. Closing it stops the casino.
Open a SECOND terminal for commands. If the browser stays closed,
visit http://127.0.0.1:7777/ on the same computer. Python serves the
page and handles spins. Nothing else needs to be installed on the VM
if you have Bash, Python 3.9 or newer and a browser.

INVESTOR OR INVESTIGATOR?
-------------------------
Try two spins, one at a time. Compare the browser with the terminal.
Open a SECOND terminal in ~/casino and investigate the company's claim
that everything is hacker-proof. Find four different ways the server
trusts local information. Your wallet balance is not your score.

Use ordinary Linux tools and the local page. You can inspect anything
inside the lab. Change only its game data. Leave the software, tracking
records and the browser display alone. Keep personal information out.
No sudo, programming, external targets or network capture needed.

Save an edit and click Check findings. It is free. A checkmark means
the server recognized your discovery. Click it for an explanation.
One kind of change counts once. Each numbered slot offers hints and a
separate, confirmed walkthrough. Looking costs nothing and earns nothing.
After 4/4 you can keep experimenting. All four discoveries work offline.
The advertisement opens an optional external site.

FREQUENTLY AVOIDED QUESTIONS
----------------------------
Q. Is this truly hacker-proof?
A. We asked our founders. The vote was unanimous.

Q. Why does my browser say 127.0.0.1?
A. That address loops back to this machine. Firefox talks to the program
   listening on TCP port 7777. Loading the page makes a GET request.
   Spin sends a POST. Look for the path and HTTP status in the terminal.

Q. Who can I contact about suspicious activity?
A. Our support team left its paperwork on this machine. They went to lunch
   in 2021. No return date has been announced.

IF THE ECONOMY STOPS WORKING
----------------------------
Run one of these in a second terminal after cd ~/casino.

    ./reboot.sh       Restart the server, keeping data and discoveries.
    ./reset.sh        Declare Crypto Bankruptcy. Restore factory data,
                      including membership. Keep all discoveries.
    ./reset.sh --all  Restore factory data AND clear all discoveries.
    ./uninstall.sh    Remove the lab. Choose whether to keep local saves.

Read the prompts. Both resets restart the server. If you edited a file
and see an error, correct it and click Check findings before resetting.
Under 10 ACAD? Use ./reset.sh. If the server stopped, run ./start.sh.
If the port is busy, see the port check in the Student Guide.
'Casino already active' means you should look for your running copy.
Use lsof -nP -iTCP:7777 -sTCP:LISTEN to check the local listener.
If you cannot identify it, ask your instructor. Leave it running.
Reinstalling cannot resolve a port conflict.

Press Ctrl+C in the serving terminal to stop. Closing Firefox alone
leaves the local server running. No automatic startup on login.

Thank you for trusting our numbers. We certainly do.
''',
'start.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B desk.py start "$@"
''',
'reboot.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B desk.py reboot "$@"
''',
'reset.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B desk.py reset "$@"
''',
'uninstall.sh': r'''#!/usr/bin/env bash
set -eu
cd -- "$(dirname -- "$0")"
exec python3 -I -B desk.py uninstall "$@"
''',
}
for name in payload:
    if os.path.lexists(name):
        st=os.lstat(name)
        if not stat.S_ISREG(st.st_mode) or st.st_uid!=os.getuid() or st.st_nlink!=1:
            raise SystemExit('Unexpected file or link in program files. Nothing changed.')
if fresh:
    marker.write_text(sign)
for name,source in payload.items():
    with tempfile.NamedTemporaryFile('w',dir='.',delete=False,encoding='utf8') as f:
        f.write(source)
    os.chmod(f.name,0o500 if name.endswith('.sh') else 0o400)
    os.replace(f.name,name)
if fresh:
    subprocess.run([sys.executable,'-I','-B','desk.py','init'],check=True)
else:
    print('Program refreshed. Existing data and discoveries kept.')
ACADEMYCOIN_INSTALL
cd -- "$HOME/casino"
printf '\nAcademyCoin v3 installed in %s\n\n' "$PWD"
ls
printf '\nNext, run these two lines in your terminal\n\n  cd ~/casino\n  ./start.sh\n\nGuide: cat ~/casino/readme.txt\n'
