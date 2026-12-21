"""Screenshots web components (with the real css/theme.css and css/app.css
and the bundled fonts) as reference images for the Flutter widgets.

    python3 tools/tokens/extract_components.py ../ludo-game

Each sample is a 340x150 box on a 390 px wide page filled with the board's felt colour, with the
component at the top inside 20 px of padding. Writes
packages/design_system/test/fixtures/components/<sample>__<board>_<mode>.png
"""
import base64
import os
import pathlib
import sys

from playwright.sync_api import sync_playwright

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

COIN = '<svg class="coin" viewBox="0 0 24 24" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="#ffc94d" stroke="#b8862a" stroke-width="2"/><circle cx="12" cy="12" r="6.2" fill="none" stroke="#e0a92c" stroke-width="1.6"/><path d="M12 8.2v7.6M9.8 10.2h4.4" stroke="#8a5a12" stroke-width="1.8" stroke-linecap="round"/></svg>'
GEM = '<svg class="gem" viewBox="0 0 24 24" aria-hidden="true"><path d="M7 3h10l4 6-9 12L3 9z" fill="#6fe3ff" stroke="#155f7d" stroke-width="1.7" stroke-linejoin="round"/><path d="M3 9h18M9 3l3 6 3-6M12 9v12" stroke="#155f7d" stroke-width="1.1" fill="none" opacity=".75"/><path d="M8 5l-2 3" stroke="#fff" stroke-width="1.4" stroke-linecap="round" opacity=".8"/></svg>'

SAMPLES = {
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
}


def face(family, weight, file):
    data = base64.b64encode((FONTS / file).read_bytes()).decode()
    return f"@font-face{{font-family:'{family}';font-weight:{weight};src:url(data:font/ttf;base64,{data})}}"


def main(web_root, only=None):
    root = pathlib.Path(web_root)
    css = face('Lilita One', 400, 'LilitaOne-Regular.ttf')
    css += ''.join(face('Nunito', w, f'Nunito-{w}.ttf') for w in (500, 700, 800, 900))
    css += (root / 'css/theme.css').read_text() + (root / 'css/app.css').read_text()
    css += f".ref{{box-sizing:border-box;width:{W}px;height:{H}px;padding:20px;background:var(--felt);overflow:hidden}}"
    css += 'body{margin:0;background:none!important}*{animation:none!important;transition:none!important}'
    out = ROOT / 'packages/design_system/test/fixtures/components'
    out.mkdir(parents=True, exist_ok=True)
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=CHROME, args=['--no-sandbox', '--font-render-hinting=none'])
        page = browser.new_page(viewport={'width': VIEWPORT, 'height': H}, device_scale_factor=1)
        for name, html in SAMPLES.items():
            if only and name not in only:
                continue
            page.set_content(f'<!doctype html><html><head><style>{css}</style></head><body><div class="ref">{html}</div></body></html>')
            page.evaluate('document.fonts.ready')
            for board, mode in SETS:
                page.evaluate('([b, m]) => { const h = document.documentElement; h.dataset.board = b; h.dataset.mode = m; }', [board, mode])
                page.locator('.ref').screenshot(path=str(out / f'{name}__{board}_{mode}.png'))
        browser.close()
    print(f'{len(SAMPLES)} samples x {len(SETS)} → {out}')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else '../ludo-game', sys.argv[2:] or None)
