"""Reads every semantic colour token out of the web app's css/theme.css, as
Chrome draws it, for each of the 12 boards in light and dark mode.

The Flutter design system is tested against this file, so the OKLab maths
must land on the same 8-bit sRGB values the browser paints.

    python3 tools/tokens/extract_colors.py ../ludo-game

Writes packages/design_system/test/fixtures/web_colors.json.
"""
import json
import os
import pathlib
import sys

from playwright.sync_api import sync_playwright

CHROME = os.environ.get('CHROME', '/usr/bin/google-chrome')
BOARDS = ['classic', 'emerald', 'ocean', 'midnight', 'royal', 'wood', 'sunset',
          'sakura', 'desert', 'arctic', 'galaxy', 'arcade']
TOKENS = ['felt', 'felt2', 'rim', 'tint', 'card', 'soft', 'line', 'ink', 'muted',
          'shade', 'trophy', 'trophy-hi', 'accent', 'accent-ink', 'accent-text',
          'accent-soft', 'gold', 'gold-ink', 'gold-edge', 'bad', 'on-felt', 'die', 'pip',
          'sk0', 'sk1', 'sk2', 'sk3', 'sk4']

JS = """([boards, tokens]) => {
  const c = document.createElement('canvas'); c.width = c.height = 1;
  const g = c.getContext('2d', {willReadFrequently: true});
  const out = {};
  for (const mode of ['light', 'dark']) {
    document.documentElement.dataset.mode = mode;
    for (const b of boards) {
      const host = document.createElement('div'); host.dataset.board = b;
      document.body.append(host);
      const row = {};
      for (const t of tokens) {
        const el = document.createElement('i');
        el.style.color = `var(--${t})`; host.append(el);
        g.clearRect(0, 0, 1, 1);
        g.fillStyle = getComputedStyle(el).color; g.fillRect(0, 0, 1, 1);
        const [r, gg, bl, a] = g.getImageData(0, 0, 1, 1).data;
        row[t] = '#' + [a, r, gg, bl].map(v => v.toString(16).padStart(2, '0')).join('');
      }
      out[`${b}/${mode}`] = row; host.remove();
    }
  }
  return out;
}"""


def main(web_root: str) -> None:
    css = (pathlib.Path(web_root) / 'css' / 'theme.css').read_text()
    html = f'<!doctype html><html><head><style>{css}</style></head><body></body></html>'
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=CHROME, args=['--no-sandbox'])
        page = browser.new_page()
        page.set_content(html)
        data = page.evaluate(JS, [BOARDS, TOKENS])
        version = browser.version
        browser.close()
    out = pathlib.Path(__file__).resolve().parents[2] / 'packages/design_system/test/fixtures/web_colors.json'
    out.write_text(json.dumps({'chromium': version, 'colors': data}, indent=1) + '\n')
    print(f'{len(data)} board/mode pairs × {len(TOKENS)} tokens → {out}')


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else '../ludo-game')
