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
