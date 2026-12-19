"""Optional instructor regression check. Use a normal account and free TCP 7777."""
import base64, concurrent.futures, itertools, json, os, re, signal, socket
import subprocess, sys, tempfile, time, urllib.request, urllib.error
from pathlib import Path

installer=Path(sys.argv[1]).resolve()
url='http://127.0.0.1:7777'
client=urllib.request.build_opener(urllib.request.ProxyHandler({}))
def call(path='/api/state', body=None, status=200):
    r=urllib.request.Request(url+path, data=json.dumps(body).encode() if body is not None else None,
                             headers={'Content-Type':'application/json'})
    try:
        res=client.open(r, timeout=2)
    except urllib.error.HTTPError as ex:
        res=ex
    with res:
        assert res.code==status,(res.code,status,path,res.read())
        return json.load(res)

def spin(v,status=200):
    return call('/api/spin',dict(version=v['version']),status)

def edit_wallet(n):
    obj=json.loads(base64.b64decode(w.read_bytes()))
    obj['credits']=n
    w.write_bytes(base64.encodebytes(json.dumps(obj,indent=4).encode()))

def run(args,answer='',success=True):
    r=subprocess.run(args,env=env,input=answer,text=True,capture_output=True,timeout=6)
    assert (r.returncode==0)==success,r
    return r.stdout

def launch(command='start',full=False):
    args=[str(root/(command+'.sh'))]+(['--all'] if full else [])
    p=subprocess.Popen(args,env=env,stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    children.append(p)
    if command=='reset':
        p.stdin.write('yes\n')
        p.stdin.flush()
    for line in p.stdout:
        if 'Python server on' in line: return p
    raise RuntimeError('Could not launch '+command)

def stop(p):
    p.send_signal(signal.SIGINT)
    assert p.wait(timeout=5)==0

def check():
    global root,w,env
    env={**os.environ,'HOME':os.getcwd(),'DISPLAY':'','WAYLAND_DISPLAY':''}
    root=Path.cwd()/'casino'
    root.mkdir()
    sentinel=root/'notes.txt'
    sentinel.write_text('keep')
    install=['bash',str(installer),'--install-only']
    run(install,success=False)
    assert sentinel.read_text()=='keep'
    sentinel.unlink()
    x=run(install)
    assert '.hands.json' not in x
    sentinel.write_text('keep')
    for script in root.glob('*.sh'): run(['bash','-n',str(script)])
    w=root/'player.dat'
    h=root/'.hands.json'
    t=root/'brand.pal'
    reset=str(root/'reset.sh')
    remove=str(root/'uninstall.sh')
    with socket.socket() as s:
        s.setsockopt(socket.SOL_SOCKET,socket.SO_REUSEADDR,1)
        s.bind(('127.0.0.1',7777))
        s.listen()
        run([str(root/'start.sh')],success=False)
    p=launch()
    run([str(root/'start.sh')],success=False)
    run(install,success=False)
    assert b'AcademyCoin' in client.open(url).read()
    v=call()
    for i in range(1,103):
        v=spin(v)
        assert v['spins']==i and not v['found']
        assert v['credits']=={1:10000,2:10,10:100,100:50,101:10040,102:10}.get(i,v['credits'])
    print('Factory cycle and clean 0/4 OK')
    call('/api/spin',{},400)
    call('/missing',status=404)
    before=h.read_text()
    h.write_text('["NO_SUCH_PRIZE"]')
    assert spin(call(),422)['spins']==102
    h.write_text(json.dumps(json.loads(before)))
    assert not call()['found']
    h.write_text('["jackpot"]')
    v=spin(call())
    assert v['credits']==10000 and v['found']==[1]
    assert spin(v)['credits']==19990
    p2=launch('reset')
    p.wait(timeout=4)
    assert call()['found']==[1]
    h.write_text('[" Big-Jackpot "]')
    v=spin(call())
    assert v['credits']==100000 and spin(v)['credits']==199990
    p=launch('reboot')
    p2.wait(timeout=4)
    assert call()['credits']==199990
    stop(p)
    edit_wallet(54321)
    run(install)
    p=launch()
    assert call()['found']==[1,2] and call()['credits']==54321
    good=w.read_bytes()
    for raw in (b'!bad',base64.b64encode(b'{"credits":Infinity,"hand":0,"spins":0}')):
        w.write_bytes(raw)
        assert spin(call(),422)['errors'] and w.read_bytes()==raw
    w.write_bytes(good)
    for n in (-1,2**53,1.5):
        edit_wallet(n)
        assert call()['errors']
    edit_wallet(0)
    assert spin(call(),402)['credits']==0
    p2=launch('reset',True)
    p.wait(timeout=4)
    v=call()
    assert not v['found']
    def race(_):
        try:
            return spin(v)['credits']
        except AssertionError as e:
            assert e.args[0][0]==409
            return 409
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        assert sorted(pool.map(race,[0,1]))==[409,10000]
    assert call()['spins']==1
    stop(p2)
    print('Data validation, repeats, concurrent clicks, lifecycle OK')
    # Run every order through the installed game's normal state functions.
    os.chdir(root)
    sys.path.insert(0,str(root/'.infrastructure'))
    sys.dont_write_bytecode=True
    import game
    for order in itertools.permutations(range(1,5)):
        game.reset(True)
        view=lambda: game.state(game.inspect())
        for _ in range(2): game.action('spin',{'version':view()['version']})
        done=[]
        for n in order:
            if n==1: h.write_text('["BIG_JACKPOT"]')
            if n==2: edit_wallet(54321)
            if n==3: t.write_text(t.read_text().replace('\nWIN=20','\nWIN=420'))
            if n==4:
                code=re.search('LUNAR-[A-F0-9]+',Path('support.log').read_text())[0]
                claim=lambda: game.action('promo',dict(version=view()['version'],code=code))[0]
                assert claim()==200 and claim()==409
            done.append(n)
            assert view()['found']==sorted(done)
            assert game.action('spin',{'version':view()['version']})[1]['found']==sorted(done)
    game.reset(True)
    t.write_text(t.read_text().replace('\nWIN=20','\nWIN=420'))
    for _ in range(3): _,v=game.action('spin',dict(version=view()['version']))
    assert (v['credits'],v['gross'],v['found'])==(420,420,[3])
    record=Path(game.BOOK)
    original=record.read_bytes()
    for slots in ([1,1,1,1],[0],[5],[True],['1']):
        record.write_text(json.dumps(dict(json.loads(original),found=slots)))
        try:
            game.inspect()
        except ValueError:
            pass
        else:
            raise AssertionError('Invalid tracker accepted')
    record.write_bytes(original)
    print('24 orders and no unearned checkmarks OK')
    os.chdir(root.parent)
    p=launch()
    run([remove],'y\ny\n')
    p.wait(timeout=4)
    assert w.exists() and not (root/'.infrastructure').exists()
    run(install)
    old=h.read_text()
    h.unlink()
    h.symlink_to(sentinel)
    run([remove],'n\ny\n',False)
    assert sentinel.read_text()=='keep'
    h.unlink()
    h.write_text(old)
    run([remove],'n\ny\n')
    assert list(root.iterdir())==[sentinel]
    print('Removal, reinstall, links and unrelated files OK')

children=[]
old=Path.cwd()
with tempfile.TemporaryDirectory(prefix='academy test ') as d:
    try:
        os.chdir(d)
        check()
    finally:
        for child in children:
            if child.poll() is None:
                child.terminate()
                child.wait(timeout=5)
        os.chdir(old)
