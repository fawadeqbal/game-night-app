"""Screenshots the web app's felt (the table background) for each board in
light and dark mode, at 1x, as reference images for the Flutter Felt widget.

    python3 tools/tokens/extract_felts.py ../ludo-game

Writes packages/design_system/test/fixtures/felt/<board>_<mode>.png.
"""
import os
import pathlib
import sys

from playwright.sync_api import sync_playwright

from web import web_css

CHROME = os.environ.get('CHROME', '/usr/bin/google-chrome')
BOARDS = ['classic', 'emerald', 'ocean', 'midnight', 'royal', 'wood', 'sunset',
          'sakura', 'desert', 'arctic', 'galaxy', 'arcade']
W, H = 180, 240


def main(web_root: str) -> None:
    root = pathlib.Path(web_root)
    css = web_css(root, 'theme.css')
    # Only the felt rules: the default table background and the two special boards.
    app = (root / 'css' / 'app.css').read_text().splitlines()
    special = [l for l in app if l.startswith(('html[data-board=galaxy] body', 'html[data-board=arcade] .table'))]
    style = css + '\n'.join(special) + f"""
      html,body{{margin:0;background:none}}
      .felt{{width:{W}px;height:{H}px;background:radial-gradient(ellipse 70% 60% at 50% 45%,var(--felt2),var(--felt) 80%)}}
      html[data-board=arcade] .felt{{box-shadow:none}}"""
    out = pathlib.Path(__file__).resolve().parents[2] / 'packages/design_system/test/fixtures/felt'
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=CHROME, args=['--no-sandbox'])
        page = browser.new_page(viewport={'width': W, 'height': H}, device_scale_factor=1)
        page.set_content(f'<!doctype html><html><head><style>{style}</style></head><body><div class="felt"></div></body></html>')
        for mode in ['light', 'dark']:
            for b in BOARDS:
                page.evaluate('([b, m]) => { const h = document.documentElement; h.dataset.board = b; h.dataset.mode = m; }', [b, mode])
                page.locator('.felt').screenshot(path=str(out / f'{b}_{mode}.png'))
        browser.close()
    print(f'{len(BOARDS) * 2} felts → {out}')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else '../ludo-game')
