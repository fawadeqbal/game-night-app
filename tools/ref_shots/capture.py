"""Reference screenshots of the web app, for pixel-perfect Flutter work (plan task F0.3).

Drives the real web app (a ludo-game checkout) in Chrome against its in-browser mock
backend (tests/mock-supabase.js), so every state can be reached on purpose.

    python3 tools/ref_shots/capture.py --web ../ludo-game            # everything
    python3 tools/ref_shots/capture.py --web ../ludo-game --only home --variants base

Output: test/reference/<variant>/<area>/<state>.png and test/reference/INDEX.md.
"""
import argparse, asyncio, contextlib, datetime, functools, http.server, json, os, re, sys, threading, time
from dataclasses import dataclass

from playwright.async_api import async_playwright

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)


@dataclass(frozen=True)
class Variant:
    name: str
    width: int
    height: int
    mode: str   # light | dark
    board: str  # a board id from css/theme.css


VARIANTS = [
    Variant('base', 390, 844, 'light', 'classic'),      # iPhone 12-15
    Variant('dark', 390, 844, 'dark', 'classic'),
    Variant('small', 375, 667, 'light', 'classic'),     # iPhone SE
    Variant('large', 412, 915, 'light', 'classic'),     # common Android
    Variant('royal', 390, 844, 'light', 'royal'),       # gold rim, purple felt
    Variant('arcade', 390, 844, 'dark', 'arcade'),      # own accent colour and glow
]

SCENARIOS = []  # (area, fn)
STATES = {}     # 'area/state' -> description


def scenario(area):
    def wrap(fn):
        SCENARIOS.append((area, fn))
        return fn
    return wrap


CFG = "window.GAME_NIGHT_CONFIG={supabaseUrl:'https://example.supabase.co',supabaseKey:'test'};"


class Session:
    """One browser context = one shared mock database. Each page is one player."""

    def __init__(self, browser, variant, web, out, base):
        self.browser, self.v, self.web, self.out, self.base = browser, variant, web, out, base
        self.mock = open(os.path.join(web, 'tests/mock-supabase.js')).read()
        self.errors = []
        self.area = ''

    async def __aenter__(self):
        v = self.v
        self.ctx = await self.browser.new_context(
            viewport={'width': v.width, 'height': v.height}, device_scale_factor=1,
            has_touch=True, is_mobile=True, locale='en-GB', timezone_id='Asia/Karachi',
            reduced_motion='no-preference', service_workers='block')
        # Same clock in every run, so dates and countdowns in the shots don't change between runs.
        await self.ctx.clock.install(time=datetime.datetime(2026, 12, 18, 20, 30, tzinfo=datetime.timezone(datetime.timedelta(hours=5))))
        await self.ctx.add_init_script(
            f"try{{if(!localStorage.getItem('gn_mode'))localStorage.setItem('gn_mode','{v.mode}');"
            f"if(!localStorage.getItem('gn_board'))localStorage.setItem('gn_board','{v.board}');"
            "localStorage.setItem('gn_sound','0');}catch(e){}")
        await self.ctx.route('**/*', self._route)
        return self

    async def __aexit__(self, *exc):
        await self.ctx.close()

    async def _route(self, r):
        u = r.request.url
        if 'supabase-js' in u or u.endswith('/supabase.js'):
            return await r.fulfill(body=self.mock, content_type='application/javascript')
        if u.endswith('/js/config.js'):
            return await r.fulfill(body=CFG, content_type='application/javascript')
        if u.startswith('http://localhost') or 'fonts.g' in u:
            return await r.continue_()
        return await r.abort()

    async def page(self, tag='p'):
        p = await self.ctx.new_page()
        p.on('pageerror', lambda e: self.errors.append(f'{tag}: {e}'))
        return p

    async def open(self, p, route=''):
        await p.goto(self.base + ('#/' + route if route else ''))
        await p.wait_for_timeout(900)

    async def player(self, name, email=None, *, coins=0, gems=0, xp=0, route='', extra=None):
        """A signed-up player on a new page, with a seeded wallet and the variant's board."""
        p = await self.page(name)
        await p.goto(self.base)
        await p.wait_for_selector('#af')
        await p.wait_for_timeout(900)  # the form is wired a moment after it is drawn
        await p.fill('#ae', email or f'{name.lower()}@example.com')
        for _ in range(3):
            await p.click('#ab')
            with contextlib.suppress(Exception):
                await p.wait_for_selector('#ac', timeout=4000)
                break
        await p.fill('#ac', '123456')
        await p.fill('#nmn', name)
        await p.click('#nmb')
        await p.wait_for_function("!!sessionStorage.getItem('mockuser')")
        await self.seed(p, coins=coins, gems=gems, xp=xp, extra=extra)
        await p.goto(self.base + ('#/' + route if route else ''))
        await p.reload()
        await p.wait_for_timeout(1200)
        return p

    async def seed(self, p, *, coins=0, gems=0, xp=0, extra=None):
        await p.evaluate("""([coins, gems, xp, board, extra]) => {
          const db = JSON.parse(localStorage.getItem('mockdb'));
          const me = JSON.parse(sessionStorage.getItem('mockuser'));
          db.prog = db.prog || {};
          const pr = db.prog[me.id] = db.prog[me.id] || {coins:0,gems:0,items:{},boost:0,lucky:[],owned:[],bonus_xp:0,streak:0,best:0,last:null,
            eq:{dice:'classic',theme:'classic',frame:'none',title:'none',sound:'classic'},ch:{}};
          pr.coins = coins; pr.gems = gems; pr.bonus_xp = xp;
          if (!pr.owned.includes('theme:' + board)) pr.owned.push('theme:' + board);
          pr.eq.theme = board;
          Object.assign(pr, extra || {});
          localStorage.setItem('mockdb', JSON.stringify(db));
        }""", [coins, gems, xp, self.v.board, extra])

    async def room(self, game, host, guests=(), *, name='Friday night', setup=None):
        """host creates a room for game; each guest (name) joins by the code. Returns (code, [guest pages])."""
        await host.goto(self.base + '#/new/' + game)
        await host.wait_for_selector('#nf')
        await host.fill('#rn', name)
        if setup:
            await setup(host)
        await host.click('#cb')
        await host.wait_for_selector('.codebig')
        code = (await host.inner_text('.codebig')).strip()
        pages = []
        for g in guests:
            q = await self.player(g)
            await q.goto(self.base + '#/join/' + code)
            await q.wait_for_selector('#jb')
            await q.click('#jb')
            await q.wait_for_selector('.codebig')
            pages.append(q)
        if guests:
            await host.wait_for_function(
                f"document.querySelectorAll('.plist li:not(.ghost)').length==={len(guests) + 1}", timeout=8000)
        return code, pages

    async def results(self, p, timeout=15000):
        """Wait for the results screen (Victory, Defeat or a draw)."""
        await p.wait_for_function(
            "/^(Victory!?|Defeat|Draw|It's a draw)/m.test(document.querySelector('#app')?.innerText || '')", timeout=timeout)
        await p.wait_for_timeout(2500)

    async def db(self, p, js):
        """Change the mock database directly: js gets (db, me)."""
        await p.evaluate(f"""() => {{ const db = JSON.parse(localStorage.getItem('mockdb'));
          const me = JSON.parse(sessionStorage.getItem('mockuser')); ({js})(db, me);
          localStorage.setItem('mockdb', JSON.stringify(db)); }}""")

    async def shot(self, p, state, desc, *, full=False, wait=500):
        key = f'{self.area}/{state}'
        STATES[key] = desc
        if wait:
            await p.wait_for_timeout(wait)
        path = os.path.join(self.out, self.v.name, self.area, state + '.png')
        os.makedirs(os.path.dirname(path), exist_ok=True)
        await p.bring_to_front()
        await p.screenshot(path=path, full_page=full, animations='allow', caret='hide')


def serve(web, port):
    h = functools.partial(http.server.SimpleHTTPRequestHandler, directory=web)
    h.log_message = lambda *a: None
    srv = http.server.ThreadingHTTPServer(('127.0.0.1', port), h)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv


async def run_one(browser, v, area, fn, a, sem, results, tries=2):
    """Run one scenario in one variant. A multi-player flow under load can miss a beat, so it gets one retry."""
    for attempt in range(tries):
        mine = []
        await _run_once(browser, v, area, fn, a, sem, mine)
        if mine[0][3] or attempt == tries - 1:
            results.extend(mine)
            return
        print('retry', v.name, area, fn.__name__, flush=True)


async def _run_once(browser, v, area, fn, a, sem, results):
    async with sem:
        t = time.time()
        async with Session(browser, v, a.web, a.out, a.base) as s:
            s.area = area
            try:
                await fn(s)
                ok, msg = True, ''
            except Exception as e:  # keep going: one broken state must not stop the rest
                for k, pg in enumerate(s.ctx.pages):
                    with contextlib.suppress(Exception):
                        await pg.screenshot(path=f'/tmp/fail-{v.name}-{area}-{fn.__name__}-{k}.png')
                import traceback
                ok, msg = False, f'{type(e).__name__}: {str(e).splitlines()[0][:160]} @ ' + ' < '.join(f'{fr.name}:{fr.lineno}' for fr in traceback.extract_tb(e.__traceback__) if 'ref_shots' in fr.filename)
            results.append((v.name, area, fn.__name__, ok, msg, s.errors[:3], round(time.time() - t)))
            print(('ok  ' if ok else 'FAIL'), v.name, area, fn.__name__, f'{round(time.time()-t)}s', msg, flush=True)


def write_index(out, web_commit=''):
    old = {}
    os.makedirs(out, exist_ok=True)
    ip = os.path.join(out, 'index.json')
    if os.path.exists(ip):
        old = json.load(open(ip))
    old.update(STATES)
    json.dump(dict(sorted(old.items())), open(ip, 'w'), indent=1)
    variants = [v.name for v in VARIANTS]
    lines = ['# Web app reference screenshots', '',
             'Captured from the web app with `tools/ref_shots/capture.py` (plan task F0.3). '
             f'Web app commit: `{web_commit}` (fawadeqbal/ludo-game). '
             'Each state is shot in every variant:', '',
             '| Variant | Size | Mode | Board |', '|---|---|---|---|']
    lines += [f'| {v.name} | {v.width}×{v.height} | {v.mode} | {v.board} |' for v in VARIANTS]
    lines += ['', 'A Flutter screen is done when its golden matches the `base` shot (and the others) within 1%.', '']
    area = None
    for key, desc in sorted(old.items()):
        a, st = key.split('/', 1)
        if a != area:
            area = a
            lines += ['', f'## {a}', '', '| State | What it shows | Shots |', '|---|---|---|']
        have = [v for v in variants if os.path.exists(os.path.join(out, v, a, st + '.png'))]
        links = ' · '.join(f'[{v}]({v}/{a}/{st}.png)' for v in have)
        lines.append(f'| `{st}` | {desc} | {links} |')
    open(os.path.join(out, 'INDEX.md'), 'w').write('\n'.join(lines) + '\n')


async def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--web', required=True, help='path to a ludo-game checkout')
    ap.add_argument('--out', default=os.path.join(HERE, '../../test/reference'))
    ap.add_argument('--only', default='', help='regex on area/scenario')
    ap.add_argument('--variants', default='', help='comma list, default all')
    ap.add_argument('-j', type=int, default=4, help='parallel browser contexts')
    ap.add_argument('--port', type=int, default=8790)
    ap.add_argument('--chrome', default=os.environ.get('CHROME', '/usr/bin/google-chrome'))
    a = ap.parse_args()
    a.web, a.out = os.path.abspath(a.web), os.path.abspath(a.out)
    a.base = f'http://localhost:{a.port}/index.html'
    sys.modules.setdefault('capture', sys.modules[__name__])  # scenarios import this module by name
    import scenarios  # noqa: F401  (registers every @scenario)
    serve(a.web, a.port)
    vs = [v for v in VARIANTS if not a.variants or v.name in a.variants.split(',')]
    todo = [(area, fn) for area, fn in SCENARIOS if re.search(a.only, f'{area}/{fn.__name__}')]
    results = []
    async with async_playwright() as pw:
        browser = await pw.chromium.launch(executable_path=a.chrome, args=['--no-sandbox', '--font-render-hinting=none'])
        sem = asyncio.Semaphore(a.j)
        await asyncio.gather(*(run_one(browser, v, area, fn, a, sem, results) for v in vs for area, fn in todo))
        await browser.close()
    import subprocess
    commit = subprocess.run(['git', '-C', a.web, 'rev-parse', '--short', 'HEAD'], capture_output=True, text=True).stdout.strip()
    write_index(a.out, commit)
    bad = [r for r in results if not r[3]]
    print(f'\n{len(results) - len(bad)} of {len(results)} scenario runs passed, {len(STATES)} states.')
    for r in bad:
        print('FAIL', *r[:3], r[4])
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    asyncio.run(main())
