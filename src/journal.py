"""Plain text support journal. All times use UTC."""
from datetime import datetime, timezone, timedelta
import os
import stat
import sys
import threading

FILE = 'support.log'
_MUTEX = threading.Lock()
_warned = False


def line(when, level, component, detail):
    return f'{when:%Y-%m-%dT%H:%M:%SZ} {level:<6} {component:<9} {detail}\n'


def history():
    """Replay ten QA sessions with consistent dates, ports and request sizes."""
    today = datetime.now(timezone.utc).replace(hour=8, minute=0, second=0, microsecond=0)
    notes = {
        0: [('INFO','storage','Restored local test fixture, schema=4')],
        1: [('INFO','build','Original educational content sourced from networkmancer.com'),
            ('WARN','build','Attribution retained against marketing department recommendations')],
        2: [('INFO','marketing','Motto approved: Our solution is simple. Never cheat an investor out of an answer. Read the fine print below.')],
        3: [('INFO','features','[Beta Version Deactivated] beta.test not found in the casino directory')],
        4: [('WARN','renderer','Missing preferred typeface, using system fallback')],
        5: [('INFO','features','[Beta Version Active] Internal statistics panel enabled'),
            ('INFO','developer','Remember to delete beta.test before production launch.')],
        6: [('INFO','features','[Beta Version Active] Verified statistics after restart')],
        7: [('INFO','release','Removed test flag. Public interface selected.')],
        8: [('INFO','release','Packaged web assets and checked relative download paths')],
        9: [('INFO','release','Distribution build approved for local installation')],
    }
    for session in range(10):
        when = today - timedelta(days=110-4*session) + timedelta(minutes=(session*53)%347)
        def emit(level, component, detail, elapsed=1):
            nonlocal when
            when += timedelta(seconds=elapsed)
            return line(when, level, component, detail)
        yield emit('INFO','system',f'Starting AcademyCoin build=4.0-rc{1+session//3} profile=qa')
        yield emit('INFO','config','Configuration loaded from working directory')
        yield emit('INFO','storage','Local storage initialized')
        for row in notes[session]:
            yield emit(*row)
        yield emit('INFO','network','Binding listener to 127.0.0.1:7777')
        if session == 4:
            yield emit('ERROR','network','TCP 7777 already in use')
            yield emit('INFO','system','QA restart requested',63)
        yield emit('INFO','network','TCP listener established')
        yield emit('INFO','system','Application startup completed')
        size=49280+session*387
        for visit in range(3):
            yield emit('ACCESS','127.0.0.1',f'"GET / HTTP/1.1" 200 {size}', 5+visit)
            yield emit('ACCESS','127.0.0.1','"GET /api/state HTTP/1.1" 200 129',0)
            if visit==0 and session in (0,1,3):
                yield emit('ACCESS','127.0.0.1','"GET /favicon.ico HTTP/1.1" 404 25',0)
            for turn in range(3+(session+visit)%3):
                wait=3+(turn*7+session*5+visit)%16
                yield emit('INFO','game','Spin recorded',wait)
                yield emit('ACCESS','127.0.0.1',f'"POST /api/spin HTTP/1.1" 200 {159+(session*3+turn)%11}',0)
                if turn%2==0:
                    yield emit('ACCESS','127.0.0.1','"GET /api/state HTTP/1.1" 200 131',3)
            yield emit('INFO','storage','Local save verified',2)
        yield emit('INFO','network','TCP listener closed',13)
        yield emit('INFO','system','Shutdown complete',0)


def record(level, component, detail):
    global _warned
    with _MUTEX:
        try:
            # Open the named file each time so an editor can replace it.
            fd = os.open(FILE, os.O_WRONLY | os.O_APPEND | os.O_NOFOLLOW | os.O_NONBLOCK)
            try:
                info = os.fstat(fd)
                if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1 or info.st_uid != os.getuid():
                    raise ValueError('Unexpected log')
                os.write(fd, line(datetime.now(timezone.utc), level, component, detail).encode())
            finally:
                os.close(fd)
        except (OSError, ValueError):
            if not _warned:
                print('Cannot append support.log. Check the lab folder and file permissions.', file=sys.stderr)
                _warned = True
