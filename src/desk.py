# Casino staff only. No clues here. Leave the Python alone.
"""AcademyCoin controller. One foreground server and no system services."""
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
MARK = '.academycoin-v4'
STOP = '.academycoin-stop'
SIGN = 'AcademyCoin local lab / 4\n'
HOST,PORT = '127.0.0.1',7777
URL = f'http://{HOST}:{PORT}'
HINTS = tuple(f'Hints/Finding{n:02}/{name}.txt' for n in range(1,5)
              for name in ('01-SubtleHint','02-DirectHint','03-FinalHint'))
PROGRAM = HINTS + ('.infrastructure/journal.py','.infrastructure/desk.py','.infrastructure/game.py','.infrastructure/_NO_CLUES_HERE.txt','index.html','readme.txt','start.sh','reset.sh','reboot.sh','uninstall.sh')
STATE = ('player.dat','.hands.json','support.log','brand.pal','.audit-v4','beta.test')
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
    targets = PROGRAM+STATE+(MARK,)
    print('Remove only these lab files in', HOME)
    for item in targets:
        if os.path.lexists(item):
            print('  '+item)
    if not confirm('Stop this lab and remove the listed files?'):
        abort('Cancelled. No changes made.')
    reserve(fd,True)
    check_dirs()
    safe(targets)
    for name in targets:
        Path(name).unlink(missing_ok=True)
    for folder in ['.infrastructure',*(f'Hints/Finding{n:02}' for n in range(1,5)), 'Hints']:
        try:
            Path(folder).rmdir()
        except FileNotFoundError:
            pass
        except OSError:
            print('Remaining files left in', folder)
    try:
        HOME.rmdir()
    except OSError:
        print('Extra files left in place.')
    print('AcademyCoin removed. The original download stays in Downloads.')

class Desk(BaseHTTPRequestHandler):
    server_version = 'AcademyCoin/4'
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
        if message:
            journal.record('INFO','game','Spin recorded')
        if not html and payload.get('errors'):
            journal.record('WARN','config','Invalid game data. Review file format.')
        if status >= 400:
            journal.record('ERROR' if status >= 500 else 'WARN','http',f'Request failed, status={status}')
        # Keep the record to a single line and omit query strings and request bodies.
        route = self.path.split('?',1)[0]
        if route not in ('/', '/index.html', '/api/state', '/api/spin', '/favicon.ico'):
            route = '/other'
        protocol = 'HTTP/1.1' if self.request_version == 'HTTP/1.1' else 'HTTP/1.0'
        journal.record('ACCESS', self.client_address[0],
                       f'"{self.command} {route} {protocol}" {status} {len(raw)}')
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
            if self.path == '/api/spin':
                return 405,dict(error='Use the button in the casino.')
        elif self.path == '/api/spin':
            if self.headers.get_content_type() != 'application/json':
                return 415,dict(error='Expected JSON')
            try:
                length = int(self.headers.get('Content-Length',''))
                if not 0 < length <= 2048:
                    raise ValueError
                body = json.loads(self.rfile.read(length),object_pairs_hook=game.unique)
                fields = {'version'}
                if type(body) is not dict or body.keys()!=fields or not all(isinstance(v,str) for v in body.values()):
                    raise ValueError
            except (ValueError,RecursionError):
                return 400,dict(error='Invalid request')
            with LOCK:
                return game.spin(body)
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
    game.prepare_log()
    journal.record('INFO','system','Starting AcademyCoin build=4.0 profile=local')
    journal.record('INFO','network',f'Binding listener to {HOST}:{PORT}')
    try:
        server = LocalServer((HOST,PORT),Desk)
    except OSError:
        journal.record('ERROR','network','Cannot open TCP port 7777')
        abort('Cannot listen on TCP 7777. No browser opened.\nCheck for an existing casino or another program using this port.')
    with server:
        journal.record('INFO','network','TCP listener established')
        journal.record('INFO','system','Application startup completed')
        print('AcademyCoin  /  Python server on',URL+'/',flush=True)
        print('KEEP THIS TERMINAL OPEN. Closing it stops the casino.\nOpen a SECOND terminal for commands. Ctrl+C here stops play.')
        browse()
        server.timeout = .2
        try:
            while not os.path.lexists(STOP):
                server.handle_request()
        except KeyboardInterrupt:
            pass
    journal.record('INFO','network','TCP listener closed')
    journal.record('INFO','system','Shutdown complete')
    print('AcademyCoin closed.')

def check_dirs():
    for name in ('.infrastructure','Hints',*(f'Hints/Finding{i:02}' for i in range(1,5))):
        if os.path.lexists(name):
            info = os.lstat(name)
            if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid():
                abort('Unexpected folder or link at '+name+'. Left untouched.')

def main():
    global game, journal
    if os.geteuid()==0 or HOME.is_symlink() or (HOME.resolve()/'.infrastructure')!=Path(__file__).resolve().parent:
        abort('Use your normal account and the installed copy under ~/casino.')
    os.chdir(HOME)
    os.umask(0o077)
    check_dirs()
    safe(PROGRAM+(MARK,STOP,'support.log'))
    if Path(MARK).read_text()!=SIGN:
        abort('Missing installation marker. Check your folder.')
    fd = os.open('.',os.O_RDONLY)
    cmd = sys.argv[1:]
    if cmd == ['uninstall']:
        remove(fd)
        return
    sys.path.insert(0,str(HOME/'.infrastructure'))
    import game, journal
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
        print('This replaces game edits.')
        if game.beta_active():
            print('This also removes beta.test.')
        if not confirm('Restore factory data and '+('erase ALL discoveries?' if full else 'keep discoveries?')):
            abort('Cancelled.')
    reserve(fd,cmd[0]!='start')
    if cmd[0]=='reset':
        safe(STATE)
        game.reset(full)
        journal.record('INFO','system','Full reset completed' if full else 'Game data restored')
        print('Factory data restored. Opening the desk.')
    if cmd[0]=='reboot':
        game.prepare_log()
        journal.record('INFO','system','Restart requested')
    serve()

if __name__ == '__main__':
    try:
        main()
    except (ValueError,OSError,TypeError,KeyError):
        abort('Check the installation and file permissions. For damaged progress use ./reset.sh --all.')
