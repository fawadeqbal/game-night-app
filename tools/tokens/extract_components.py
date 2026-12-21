"""Screenshots web components (with the real css/theme.css and css/app.css
and the bundled fonts) as reference images for the Flutter widgets.

    python3 tools/tokens/extract_components.py ../ludo-game

Each sample is a 340x150 box (or its own size) on a 390 px wide page filled with the board's felt colour, with the
component at the top inside 20 px of padding. Writes
packages/design_system/test/fixtures/components/<sample>__<board>_<mode>.png
"""
import base64
import json
import os
import pathlib
import sys

from playwright.sync_api import sync_playwright

from web import web_css

CHROME = os.environ.get('CHROME', '/usr/bin/google-chrome')
ROOT = pathlib.Path(__file__).resolve().parents[2]
FONTS = ROOT / 'packages/design_system/fonts'
W, H = 340, 150
# The page is as wide as the base reference phone, so the web's narrow-phone
# media rules don't kick in.
VIEWPORT = 390

# Boards and modes every sample is taken on: the default, a dark board with
# its own accent, and a light one in dark mode.
SETS = [('classic', 'light'), ('arcade', 'dark'), ('ocean', 'dark')]
# The whole game page is taken on every board, light and dark.
COLORS = ROOT / 'packages/design_system/test/fixtures/web_colors.json'
EVERY_SET = [tuple(k.split('/')) for k in json.loads(COLORS.read_text())['colors']]
EVERY_BOARD = {'game'}

# The web's coin with a star for its mark, which looked like a cross.
COIN = '<svg class="coin" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="#ffc94d" stroke="#b8862a" stroke-width="2"/><circle cx="12" cy="12" r="6.2" fill="none" stroke="#e0a92c" stroke-width="1.6"/><path d="M12 7.4l1.35 2.74 3.03.44-2.19 2.13.52 3.01L12 14.3l-2.71 1.42.52-3.01-2.19-2.13 3.03-.44z" fill="#8a5a12"/></svg>'
GEM = '<svg class="gem" viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3h10l4 6-9 12L3 9z" fill="#6fe3ff" stroke="#155f7d" stroke-width="1.7" stroke-linejoin="round"/><path d="M3 9h18M9 3l3 6 3-6M12 9v12" stroke="#155f7d" stroke-width="1.1" fill="none" opacity=".75"/><path d="M8 5l-2 3" stroke="#fff" stroke-width="1.4" stroke-linecap="round" opacity=".8"/></svg>'

# The toast as the web shows it, held in place.
TOAST = '<div class="toast t-{k} on" style="position:static;transform:none;transition:none"><span class="ti">{i}</span><span class="tt">{t}</span></div>'
# A plain icon for tiles: a rounded square in the icon colour.
SQUARE = '<svg viewBox="0 0 24 24"><rect x="4" y="4" width="16" height="16" rx="3" fill="currentColor"/></svg>'

PIPS = {1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8], 6: [0, 2, 3, 5, 6, 8]}


def die(x, y, cls=''):
    """A 92 px die on its own stage (so the perspective is centred on it),
    turned rotateX(x) rotateY(y)."""
    faces = ''.join(
        f'<div class="face f{f}">' + ''.join('<b></b>' if k in PIPS[f] else '<span></span>' for k in range(9)) + '</div>'
        for f in range(1, 7))
    return (f'<div class="stage" style="display:block;margin:0;min-height:0;width:92px;height:92px">'
            f'<div class="dwrap {cls}" style="--s:92px"><div class="cube" style="transform:rotateX({x}deg) rotateY({y}deg)">{faces}</div></div></div>')


def seat(cls, p, color, name, line, extra=''):
    return (f'<div class="sp {cls}" style="--p:{p}"><div class="ring"><span class="av" style="background:{color}">{name[0]}</span>{extra}</div>'
            f'<b>{name}</b><span>{line}</span></div>')


def frame(inner):
    """Inside the game frame (`.gs.gf`), without its full-screen grid."""
    return f'<div class="gs gf" style="height:auto;display:block;padding:0;overflow:visible">{inner}</div>'


SEAT_ME = seat('on me', 40, '#2ec4b6', 'You', '12 pts')
SEAT_DONE = seat('done', 100, '#ff8fa3', 'Sara', '9 pts', '<i class="ck">✓</i>')
SEAT_3 = seat('', 25, '#8ecae6', 'Omar', '3 left')
SQ22 = SQUARE.replace('<svg', '<svg width="22" height="22"')
DICE = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linejoin="round" aria-hidden="true"><rect x="3.5" y="3.5" width="17" height="17" rx="4.5"/><circle cx="8.5" cy="8.5" r="1.4" fill="currentColor"/><circle cx="15.5" cy="15.5" r="1.4" fill="currentColor"/><circle cx="12" cy="12" r="1.4" fill="currentColor"/></svg>'


def table(cls='', extra='', lock=''):
    """A table slide (`.tsl`) with a plain 90 px block for its art. The deck
    sets the scale and opacity from js, so they are off here."""
    return (f'<button type="button" class="tsl {cls}" style="--t1:#56a57c;--t2:#1f5239;width:260px;transform:none;opacity:1">'
            '<span class="tshd"><span class="tsnm"><b>Garden table</b><small>A calm start</small></span></span>'
            f'<span class="tstb"><span style="display:block;height:90px;background:#3c7a5a"></span>{lock}</span>'
            f'<span class="tsnums"><span><small>Entry</small><b>{COIN}100</b></span><i></i><span><small>Prize</small><b>{COIN}200</b></span></span>'
            f'<span class="tsst"><span class="tsneed">12 playing</span></span>{extra}</button>')


LOCK = '<span class="tslock"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="10.5" width="14" height="10" rx="2.2"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/></svg></span>'
CROWN = '<svg class="crown" viewBox="0 0 84 60" aria-hidden="true"><path d="M8 50 4 14l20 16L42 4l18 26 20-16-4 36z" fill="#ffc94d" stroke="#b8862a" stroke-width="3" stroke-linejoin="round"/><rect x="8" y="48" width="68" height="9" rx="3" fill="#e0a92c"/><circle cx="42" cy="34" r="6" fill="#c42a40"/><circle cx="22" cy="40" r="4" fill="#2ec4b6"/><circle cx="62" cy="40" r="4" fill="#2ec4b6"/></svg>'


def stand(place, label, name, color, score, me='', unit='points'):
    return (f'<div class="pd pd{place} {me}">{CROWN if place == 1 else ""}<span class="av" style="background:{color}">{name[0]}</span>'
            f'<b>{name}</b><span class="v">{score}</span><span class="l">{unit}</span><div class="blk">{label}</div></div>')


FAWAD = ('Fawad', '#2ec4b6')
SARA = ('Sara', '#ff8fa3')
OMAR = ('Omar', '#8ecae6')


def hero(tone, head, sub, stands, n, tag, rest='', chips=''):
    return (f'<section class="schero rsh sc-{tone}"><div class="shtop"><span class="shart">{SQUARE}</span><span class="shnm"><b>Double Six</b><span>Friday night</span></span>{tag}</div>'
            f'<h2 class="shres">{head}</h2><p class="rssub">{sub}</p><div class="podium3 scpod n{n}">{stands}</div>{rest}{chips}</section>')


TAG = f'<span class="rsmode m-friends">{SQUARE}<b>Friends</b></span>'
TAG_GOLD = f'<span class="rsmode m-ranked">{SQUARE}<b>Ranked</b><i>Season 3</i></span>'
SCREST = '<ol class="screst"><li class="me"><span class="rk">4</span><span class="av" style="background:#b9e769">Z</span><b>Zain</b><span class="v">21</span></li></ol>'
FACTS = f'<div class="shchips"><span>{SQUARE}12 min</span><span>{SQUARE}Rules</span></div>'


def row(cls, rk, name, color, tag, note, score):
    return (f'<li class="{cls}"><span class="rk">{rk}</span><span class="av" style="background:{color}">{name[0]}</span>'
            f'<span class="n"><b>{name}{tag}</b><small>{note}</small></span><span class="t">{score}</span></li>')

# A tall phone page, for the frame's default row sizes.
TALL = 780

# A sample is its HTML, or (HTML, width, height[, page height]) when it
# needs a bigger box than 340x150 or a page taller than the box.
SAMPLES = {
    'state_error': (f'<div class="card" style="width:300px"><div class="state st-error"><span style="width:34px;height:34px;line-height:1">{SQUARE}</span><p>Could not load your friends.</p><button class="btn">Try again</button></div></div>', 340, 240),
    'btn': '<button class="btn">Play now</button>',
    'btn_gold': '<button class="btn gold">Collect</button>',
    'btn_soft': '<button class="btn soft">Maybe later</button>',
    'btn_sec': '<button class="sec">Cancel</button>',
    'btn_danger': '<button class="btn danger">Leave game</button>',
    'btn_disabled': '<button class="btn" disabled>Play now</button>',
    'mbtn_play': '<button class="mbtn play"><span><b>Play</b></span></button>',
    'mbtn_quick': '<button class="mbtn quick"><span><b>Quick</b></span></button>',
    'mbtn_ranked': '<button class="mbtn ranked"><span><b>Ranked</b></span></button>',
    'mbtn_cpu': '<button class="mbtn cpu"><span><b>vs CPU</b></span></button>',
    'mbtn_join': '<button class="mbtn join"><span><b>Join</b><small>Enter a code</small></span></button>',
    'mbtn_off': '<button class="mbtn off"><span><b>Rooms</b></span></button>',
    'coins': f'<span class="coins">{COIN}<b>12,345</b></span>',
    'coins_big': f'<span class="coins">{COIN}<b>12.3K</b></span>',
    'gems': f'<span class="coins gems">{GEM}<b>48</b></span>',
    'coins_light': f'<div class="coinsl"><span class="coins">{COIN}<b>1,250</b></span></div>',
    'gems_light': f'<div class="coinsl"><span class="coins gems">{GEM}<b>48</b></span></div>',
    'xp': '<span class="xp"><i style="width:60%"></i></span>',
    'avatar': '<div class="av" style="background:#2ec4b6;margin:5px">F</div>',
    'avatar_ring': '<div class="av" style="background:#ff8fa3;margin:5px;width:56px;height:56px;font-size:28px;box-shadow:0 0 0 5px var(--gold)">S</div>',
    'card': '<div class="card">Come back tomorrow for more coins.</div>',
    'sheet': ('<div class="sheetm"><button class="x" type="button">×</button><h2>Settings</h2><div>Sound and music are on.</div></div>', 340, 220),
    'toast_ok': (TOAST.format(k='ok', i='✓', t='Link copied'), 340, 100),
    'toast_err': (TOAST.format(k='err', i='!', t="You're offline"), 340, 100),
    'toast_info': (TOAST.format(k='info', i='i', t='New season starts'), 340, 100),
    'die_1': (die(0, 0), 340, 160),
    'die_6': (die(0, 180, 'six'), 340, 160),
    'die_turned': (die(-22, 30), 340, 160),
    'die_corner': (die(-35, 45), 340, 160),
    'strip_duel': (frame(f'<div class="strip" style="margin:0">{SEAT_ME}{SEAT_DONE}</div>'), 340, 120, TALL),
    'strip_three': (frame(f'<div class="strip" style="margin:0">{SEAT_ME}{SEAT_DONE}{SEAT_3}</div>'), 340, 120, TALL),
    'gbar': (frame(f'<div class="gbar"><button class="gb">{SQ22}</button><div class="gt"><b>Double Six</b><span>Table 4 · 100 coins</span></div><button class="gb">{SQ22}</button></div>'), 340, 120, TALL),
    'shell': (frame('<div class="darea" style="padding:0"><div class="felt" style="flex:none;height:120px"></div></div>'), 340, 200, TALL),
    'shell_myturn': (frame('<div class="darea" style="padding:0"><div class="felt myturn" style="flex:none;height:120px"></div></div>'), 340, 200, TALL),
    'roll': (frame(f'<div class="dctl" style="place-items:start"><div class="rring"><button class="rollb" type="button">{DICE}<span>Roll</span></button></div></div>'), 340, 130, TALL),
    'roll_off': (frame(f'<div class="dctl" style="place-items:start"><div class="rring"><button class="rollb" type="button" disabled>{DICE}<span>Roll</span></button></div></div>'), 340, 130, TALL),
    'table': (table(), 340, 300, TALL),
    'table_on': (table('on', '<span class="tspop">Popular</span>'), 340, 300, TALL),
    'table_grand': (table('ttx'), 340, 300, TALL),
    'table_locked': (table('tlk', lock=LOCK), 340, 300, TALL),
    'hero_win': (hero('win', 'Victory!', 'Top score of 48.', stand(2, '2nd', *SARA, 36) + stand(1, '1st', *FAWAD, 48, 'me') + stand(3, '3rd', *OMAR, 30), 3, TAG_GOLD, SCREST, FACTS), 340, 580, TALL),
    'hero_lose': (hero('lose', 'Defeat', 'Top score of 48.', stand(2, '2nd', *FAWAD, 36, 'me') + stand(1, '1st', *SARA, 48), 2, TAG), 340, 480, TALL),
    'hero_tie': (hero('tie', 'Draw!', 'Same score.', stand(1, '1st', *FAWAD, 36, 'me') + stand(1, '1st', *SARA, 36), 2, TAG), 340, 480, TALL),
    'rewards': (f'<section class="card rwd"><h3>Rewards</h3><div class="rwt"><span class="rw c">{COIN}<b>+200</b><small>coins</small></span><span class="rw g">{GEM}<b>+5</b><small>gems</small></span>'
                f'<span class="rw rp">{SQUARE}<b>+12</b><small>ranked · 240 total</small></span><span class="rw lv"><b>Lv 7</b><i class="xpb" style="--f:20%;--w:60%"><i></i></i><small>60% to Lv 8</small></span></div>'
                '<ul class="rwl"><li>Challenge done</li></ul></section>', 340, 340, TALL),
    'level_up': ('<section class="card rwd"><h3>Rewards</h3><div class="rwt"><span class="rw lv up"><b>Lv 8</b><i class="xpb" style="--f:0%;--w:30%"><i></i></i><small>Level up!</small></span><span class="rw rp down"><b>-8</b><small>ranked</small></span></div></section>', 340, 200, TALL),
    'result_rows': ('<section class="card rsst"><h3>How everyone played</h3><ol>' + row('w me', 1, *FAWAD, ' <i>you</i>', '12 rolls · 1 cancelled', 48) + row('', 2, *SARA, '', '11 rolls · 3 cancelled', 36) + '</ol></section>', 340, 260, TALL),
    'tiles': f'<div class="tiles" style="margin:0"><a>{SQUARE}<span>Shop</span></a><a>{SQUARE}<span>Friends</span></a><a>{SQUARE}<span>Clubs</span></a></div>',
}

BLOCK = 'background:rgba(0,0,0,.2)'
# Whole pages, 390x780 with the web's own page background: the empty page,
# and the game frame with plain blocks for the chips row and room strip.
PAGES = {
    'page': '',
    'game': f'''<div class="gs gf">
      <div class="gbar"><button class="gb">{SQ22}</button><div class="gt"><b>Double Six</b><span>Table 4 · 100 coins</span></div><button class="gb">{SQ22}</button></div>
      <div class="gchips"><div style="flex:1;height:100%;{BLOCK}"></div></div>
      <div class="strip">{SEAT_ME}{SEAT_DONE}</div>
      <div class="rstrip" style="display:block;border:0;border-radius:0;box-shadow:none;{BLOCK}"></div>
      <div class="darea"><div class="felt myturn"></div></div>
      <div class="hud"><div class="hl"></div><div class="hc"><div class="dctl"><div class="rring"><button class="rollb" type="button">{DICE}<span>Roll</span></button></div></div></div><div class="hr"><button class="gb">{SQUARE}</button></div></div>
    </div>''',
}


def face(family, weight, file):
    data = base64.b64encode((FONTS / file).read_bytes()).decode()
    return f"@font-face{{font-family:'{family}';font-weight:{weight};src:url(data:font/ttf;base64,{data})}}"


def main(web_root, only=None):
    root = pathlib.Path(web_root)
    css = face('Lilita One', 400, 'LilitaOne-Regular.ttf')
    css += ''.join(face('Nunito', w, f'Nunito-{w}.ttf') for w in (500, 700, 800, 900))
    css += web_css(root, 'theme.css', 'app.css', 'frame.css', 'economy.css')
    css += ".ref{box-sizing:border-box;padding:20px;background:var(--felt);overflow:hidden}"
    css += 'body{margin:0}body:not(.page){background:none!important}*,*::before,*::after{animation:none!important;transition:none!important}'
    out = ROOT / 'packages/design_system/test/fixtures/components'
    out.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=CHROME, args=['--no-sandbox', '--font-render-hinting=none'])
        page = browser.new_page(viewport={'width': VIEWPORT, 'height': H}, device_scale_factor=1)
        def each_set(name, shoot):
            page.evaluate('document.fonts.ready')
            for board, mode in EVERY_SET if name in EVERY_BOARD else SETS:
                page.evaluate('([b, m]) => { const h = document.documentElement; h.dataset.board = b; h.dataset.mode = m; }', [board, mode])
                shoot(str(out / f'{name}__{board}_{mode}.png'))

        page.set_viewport_size({'width': VIEWPORT, 'height': TALL})
        for name, html in PAGES.items():
            if only and name not in only:
                continue
            page.set_content(f'<!doctype html><html><head><style>{css}</style></head><body class="page">{html}</body></html>')
            each_set(name, lambda path: page.screenshot(path=path))
        for name, sample in SAMPLES.items():
            if only and name not in only:
                continue
            html, w, h, *vh = sample if isinstance(sample, tuple) else (sample, W, H)
            # The page is as tall as the box unless the sample says, so
            # vh-based limits match the Flutter test's view.
            page.set_viewport_size({'width': VIEWPORT, 'height': vh[0] if vh else h})
            page.set_content(f'<!doctype html><html><head><style>{css}</style></head><body><div class="ref" style="width:{w}px;height:{h}px">{html}</div></body></html>')
            each_set(name, lambda path: page.locator('.ref').screenshot(path=path))
        browser.close()
    print(f'{len(SAMPLES) + len(PAGES)} samples x {len(SETS)} → {out}')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else '../ludo-game', sys.argv[2:] or None)
