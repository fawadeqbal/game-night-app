"""Plays Double six in the real web app, for the test of a game between both apps.

    python3 web_player.py --web <ludo-game> --supabase-js <supabase.js> join <code>
    python3 web_player.py --web <ludo-game> --supabase-js <supabase.js> host
    python3 web_player.py --web <ludo-game> --supabase-js <supabase.js> quick

API_URL and ANON_KEY say where the backend is, and SESSION is the player's signed-in session. It prints one JSON
object a line: {"code": ...} once a room is open, {"result": ...} at the end, or {"error": ...}.
CHROME picks the browser, and SHOTS is a folder for a picture of each step.
"""
import argparse
import functools
import http.server
import json
import os
import re
import threading
import time
import traceback
from urllib.parse import urlparse

from playwright.sync_api import TimeoutError as PageTimeout
from playwright.sync_api import sync_playwright

RESULT = """() => ({
  headline: document.querySelector('.shres').textContent.trim(),
  scores: Object.fromEntries([...document.querySelectorAll('.scpod .pd')].map(p =>
    [p.querySelector(':scope > b').textContent.trim(), +p.querySelector('.v').textContent])),
})"""


def say(**what):
    print(json.dumps(what), flush=True)


def serve(folder):
    class Quiet(http.server.SimpleHTTPRequestHandler):
        def log_message(self, *args):
            pass

    server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), functools.partial(Quiet, directory=folder))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    return f'http://127.0.0.1:{server.server_port}'


def open_app(browser, a):
    api, session = os.environ['API_URL'], os.environ['SESSION']
    context = browser.new_context(viewport={'width': 390, 'height': 844}, service_workers='block')
    # Fonts and other files from the internet: a slow one would hold the page back.
    here = {'127.0.0.1', 'localhost', urlparse(api).hostname}
    context.route(lambda url: urlparse(url).hostname not in here, lambda r: r.abort())
    config = json.dumps({'supabaseUrl': api, 'supabaseKey': os.environ['ANON_KEY']})
    script = 'application/javascript'
    context.route('**/js/config.js', lambda r: r.fulfill(body=f'window.GAME_NIGHT_CONFIG={config}', content_type=script))
    context.route('**/dist/umd/supabase.js', lambda r: r.fulfill(path=a.supabase_js, content_type=script))
    key = f"sb-{urlparse(api).hostname.split('.')[0]}-auth-token"
    context.add_init_script(f'localStorage.setItem({json.dumps(key)}, {json.dumps(session)})')
    return context.new_page()


def host(page):
    page.goto(f'{page.site}/index.html#/new/double_six')
    page.click('#rcz')
    page.click('#rsx [data-res="1"]')
    page.click('#rsv')
    page.click('#cb')
    say(code=re.sub(r'\W', '', page.inner_text('.codebig')))
    page.click('#st:has-text("2 players")', timeout=60_000)


def join(page, code):
    page.goto(f'{page.site}/index.html#/join/{code}')
    page.click('#jb')
    for _ in range(3):
        try:
            return page.wait_for_selector('.codebig', timeout=6_000)
        except PageTimeout:
            # The page was drawn again under the tap, so tap again, as anyone would.
            if page.is_visible('#jb'):
                page.click('#jb')
    page.wait_for_selector('.codebig')


def quick(page):
    # The table it picks depends on the player's coins, so those come first. Without them it would wait at the free one.
    page.goto(f'{page.site}/index.html')
    page.wait_for_selector('#wal:not([hidden])')
    page.evaluate("location.hash = '#/quick/double_six'")
    page.click('#qgo:not([disabled]):has-text("Play")')


def play(page):
    """Rolls whenever it can, until there is a result."""
    ends = time.time() + 120
    while time.time() < ends:
        if page.query_selector('.shres'):
            page.wait_for_timeout(500)
            return page.evaluate(RESULT)
        roll = page.query_selector('#roll:not([disabled])')
        if roll:
            try:
                roll.click(timeout=1000)
            except Exception:  # The turn or the board changed under it.
                pass
        page.wait_for_timeout(300)
    raise TimeoutError('The game never ended.')


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--web', required=True)
    p.add_argument('--supabase-js', required=True)
    p.add_argument('what', choices=['join', 'host', 'quick'])
    p.add_argument('code', nargs='?')
    a = p.parse_args()
    shots = os.environ.get('SHOTS')
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(executable_path=os.environ.get('CHROME'), args=['--no-sandbox'])
        page = open_app(browser, a)
        page.set_default_timeout(20_000)
        page.site = serve(a.web)
        errors = []
        page.on('pageerror', lambda e: errors.append(str(e)))
        name = 'web-' + a.what
        try:
            {'host': host, 'quick': quick, 'join': lambda p: join(p, a.code)}[a.what](page)
            end = {'result': play(page)}
            name += '-result'
        except Exception:
            name += '-stuck'
            end = {'error': traceback.format_exc(limit=3), 'page': page.inner_text('body')[:600], 'errors': errors}
        if shots:
            page.screenshot(path=f'{shots}/{name}.png')
        say(**end)
        browser.close()


if __name__ == '__main__':
    main()
