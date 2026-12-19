# Casino staff only. No clues here. Leave the Python alone.
"""Fictional single-player lab. Only four small data files are student work."""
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
