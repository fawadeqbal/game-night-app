"""Measures sample text in Chrome with the bundled fonts, so the Flutter
type styles can be checked to lay out at the same width and height.

    python3 tools/tokens/extract_type.py

Writes packages/design_system/test/fixtures/web_type.json.
"""
import base64
import json
import os
import pathlib

from playwright.sync_api import sync_playwright

CHROME = os.environ.get('CHROME', '/usr/bin/google-chrome')
ROOT = pathlib.Path(__file__).resolve().parents[2]
FONTS = ROOT / 'packages/design_system/fonts'

# (name, family, weight, size px, letter-spacing em, text)
SAMPLES = [
    ('brand', 'LilitaOne', 400, 30, .01, 'Game Night'),
    ('button', 'LilitaOne', 400, 20, .02, 'Quick match'),
    ('h2', 'LilitaOne', 400, 22, .01, 'Double six'),
    ('number', 'LilitaOne', 400, 42, .01, '1,250'),
    ('body', 'Nunito', 500, 16, 0, 'Roll the dice and race your friends home.'),
    ('label', 'Nunito', 700, 13, 0, 'Invite friends'),
    ('small', 'Nunito', 800, 12, 0, 'Level 12 · 340 XP'),
    ('caption', 'Nunito', 900, 11, 0, 'WAITING FOR SARA'),
]


def face(family, weight, path):
    data = base64.b64encode(path.read_bytes()).decode()
    return f"@font-face{{font-family:{family};font-weight:{weight};src:url(data:font/ttf;base64,{data})}}"


def main():
    css = face('LilitaOne', 400, FONTS / 'LilitaOne-Regular.ttf')
    css += ''.join(face('Nunito', w, FONTS / f'Nunito-{w}.ttf') for w in (500, 700, 800, 900))
    spans = ''.join(
        f'<span id="{n}" style="font-family:{f};font-weight:{w};font-size:{s}px;letter-spacing:{ls}em;'
        f'line-height:{1.05 if f == "LilitaOne" else 1.5};white-space:pre;display:inline-block">{t}</span><br>'
        for n, f, w, s, ls, t in SAMPLES)
    with sync_playwright() as p:
        browser = p.chromium.launch(executable_path=CHROME, args=['--no-sandbox'])
        page = browser.new_page()
        page.set_content(f'<!doctype html><style>{css}body{{margin:0}}</style>{spans}')
        page.evaluate('document.fonts.ready')
        out = {}
        for n, f, w, s, ls, t in SAMPLES:
            box = page.evaluate(f'(() => {{ const r = document.getElementById("{n}").getBoundingClientRect(); return [r.width, r.height]; }})()')
            out[n] = {'family': f, 'weight': w, 'size': s, 'letterSpacing': ls, 'text': t, 'width': box[0], 'height': box[1]}
        browser.close()
    path = ROOT / 'packages/design_system/test/fixtures/web_type.json'
    path.write_text(json.dumps(out, indent=1, ensure_ascii=False) + '\n')
    print(json.dumps(out, indent=1, ensure_ascii=False))


if __name__ == '__main__':
    main()
