"""Optional maintainer QA. Requires an existing Playwright Python + Firefox setup.
Run from the repo root with TCP 7777 free. Uses a temporary HOME and saves real
browser screenshots to a new output directory only after all checks succeed.
"""
import argparse
import base64
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import re
import signal
import subprocess
import tempfile
import threading

ROOT = Path(__file__).resolve().parents[1]
WEB = ROOT / 'docs'
LOCAL = 'http://127.0.0.1:7777/'
SIZES = [(1280, 900), (1024, 700), (820, 800), (390, 844), (320, 700)]


def layout(page):
    for width, height in SIZES:
        page.set_viewport_size(dict(width=width, height=height))
        assert page.evaluate('document.documentElement.scrollWidth <= innerWidth'), (page.url, width)
        assert page.evaluate("""Array.from(document.querySelectorAll('button, a, input, pre'))
            .filter(x => x.getClientRects().length)
            .every(x => x.getBoundingClientRect().right <= innerWidth + 1 &&
                        x.getBoundingClientRect().left >= -1)"""), (page.url, width)
    page.set_viewport_size(dict(width=1280, height=900))


def run(page, expect, home, portal):
    page.goto(portal)
    layout(page)
    downloads = home / 'Downloads'
    downloads.mkdir()
    for name in ('install_casino.sh', 'AcademyCoin-Student-Guide.pdf'):
        with page.expect_download() as event:
            page.locator(f'a[href="./{name}"][download]').click()
        download = event.value
        assert download.suggested_filename == name
        download.save_as(downloads / name)
        assert (downloads / name).read_bytes() == (WEB / name).read_bytes()
    env = dict(os.environ, HOME=str(home), DISPLAY='', WAYLAND_DISPLAY='')
    subprocess.run(['bash', 'install_casino.sh'], cwd=downloads, env=env, check=True)
    lab = home / 'casino'
    server = subprocess.Popen(['./start.sh'], cwd=lab, env=env, stdout=subprocess.PIPE, text=True)
    try:
        assert 'Python server on' in server.stdout.readline()
        page.goto(LOCAL)
        def label(selector, value):
            expect(page.locator(selector)).to_have_text(value)
        def check(total):
            page.locator('#check').click()
            label('#count', f'{total}/4 discovered')
        def capture():
            page.mouse.move(1, 1)
            return page.screenshot(full_page=True, type='png')
        label('#credits', '10')
        label('#spins', '0')
        label('#count', '0/4 discovered')
        layout(page)
        shots = {'01-welcome.png': capture()}
        for title, amount in [('Jackpot!', '10,000'), ('Market Correction', '10')]:
            page.locator('#spin').click()
            label('#result h2', title)
            label('#credits', amount)
        label('#spins', '2')
        shots['02-opening.png'] = capture()
        page.emulate_media(reduced_motion='reduce')
        page.locator('.slot').first.press('Enter')
        for i in range(1, 4):
            page.get_by_role('button', name=f'Hint {i} of 3').click()
        page.once('dialog', lambda dialog: dialog.dismiss())
        page.get_by_role('button', name='Show me how').click()
        expect(page.locator('dialog pre')).to_have_count(0)
        page.once('dialog', lambda dialog: dialog.accept())
        page.get_by_role('button', name='Show me how').click()
        expect(page.locator('dialog pre').first).to_be_visible()
        page.keyboard.press('Escape')
        label('#count', '0/4 discovered')
        table = lab / 'brand.pal'
        table.write_text(table.read_text().replace('\nWIN=20', '\nWIN=420'))
        check(1)
        page.locator('#spin').click()
        label('#credits', '420')
        shots['03-discovery.png'] = capture()
        (lab / '.hands.json').write_text('["BIG_JACKPOT"]\n')
        check(2)
        wallet = lab / 'player.dat'
        data = json.loads(base64.b64decode(wallet.read_bytes()))
        data['credits'] = 54321
        wallet.write_bytes(base64.b64encode(json.dumps(data).encode()))
        check(3)
        label('#credits', '54,321')
        code = re.search(r'LUNAR-[A-F0-9]+', (lab / 'support.log').read_text())[0]
        page.locator('#code').fill(code)
        page.get_by_role('button', name='Redeem').click()
        label('#count', '4/4 discovered')
        expect(page.locator('#promo')).to_be_hidden()
        shots['04-complete.png'] = capture()
        layout(page)
        page.reload()
        label('#count', '4/4 discovered')
        return shots
    finally:
        if server.poll() is None:
            server.send_signal(signal.SIGINT)
        try:
            server.wait(timeout=8)
        except subprocess.TimeoutExpired:
            server.terminate()
            server.wait()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('output', type=Path, help='New directory for PNG files')
    opts = parser.parse_args()
    if opts.output.exists():
        parser.error('Choose a new output directory.')
    from playwright.sync_api import sync_playwright, expect
    errors = []
    with tempfile.TemporaryDirectory() as folder, sync_playwright() as engine:
        home = Path(folder)
        public = home / 'public'
        public.mkdir()
        (public / 'academycoin-ctf').symlink_to(WEB, target_is_directory=True)
        handler = partial(SimpleHTTPRequestHandler, directory=str(public))
        with ThreadingHTTPServer(('127.0.0.1', 0), handler) as site:
            threading.Thread(target=site.serve_forever, daemon=True).start()
            browser = engine.firefox.launch()
            try:
                page = browser.new_page()
                page.on('pageerror', lambda e: errors.append(str(e)))
                page.on('console', lambda m: errors.append(m.text) if m.type == 'error' else None)
                shots = run(page, expect, home, f'http://127.0.0.1:{site.server_port}/academycoin-ctf/')
                assert not errors, errors
            finally:
                browser.close()
                site.shutdown()
    opts.output.mkdir(parents=True)
    for name, data in shots.items():
        (opts.output / name).write_bytes(data)
    print('Passed. Review the four captures in', opts.output)


if __name__ == '__main__':
    main()
