"""Draws the app's icons and start screens, and the small icon of its notifications,
from the web app's logo, `img/brand/icon.svg`.

    python3 tools/app_icons/app_icons.py <ludo-game>

Needs Python with Playwright and Pillow, and Chrome (CHROME=/path/to/chrome).
"""
import io
import json
import os
import re
import sys
from pathlib import Path

from PIL import Image
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[2] / 'apps/game'
RES = ROOT / 'android/app/src/main/res'
ASSETS = ROOT / 'ios/Runner/Assets.xcassets'
DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
SIDE = 512  # Of the logo.


def layers(web):
    """The logo as it is, with square corners, and its mark alone."""
    icon = (web / 'img/brand/icon.svg').read_text()
    square = icon.replace(f' rx="{corner(icon)}"', '')
    mark = re.sub(r'<rect width="512" height="512"[^>]*/>', '', icon)
    return icon, square, mark


def corner(icon):
    return re.search(r'<rect width="512" height="512" rx="([\d.]+)"', icon)[1]


def single_colour(mark):
    """For Android's themed icons, which only look at what is see-through: the pips become holes in the die."""
    pips = ''.join(re.findall(r'<circle[^>]*fill="#(?:2a1418|c8283d)"/>', mark))
    holes = re.sub(r'fill="#\w+"', 'fill="#000"', pips)
    die = re.search(r'<rect [^>]*fill="#fffaf0"/>', mark)[0]
    turned = re.search(r'<g transform="([^"]+)">', mark)[1]
    solid = mark.replace(pips, '').replace(die, die.replace('/>', ' mask="url(#pips)"/>'))
    solid = re.sub(r'<ellipse[^>]*/>', '', solid)
    solid = re.sub(r'<rect [^>]*fill="#e9d8c0"/>', '', solid)
    # The moon stays clear of the die, or the two are one blot.
    box = re.sub(r'fill="#\w+"', 'fill="#000" stroke="#000" stroke-width="28"', die)
    masks = (
        f'<mask id="pips" maskUnits="userSpaceOnUse" x="0" y="0" width="512" height="512">'
        f'<rect width="512" height="512" fill="#fff"/>{holes}</mask>'
        f'<mask id="clear" maskUnits="userSpaceOnUse" x="0" y="0" width="512" height="512">'
        f'<rect width="512" height="512" fill="#fff"/><g transform="{turned}">{box}</g></mask>'
    )
    moon = re.search(r'<circle[^>]*mask="url\(#\w+\)"/>', solid)[0]
    solid = solid.replace(moon, f'<g mask="url(#clear)">{moon}</g>')
    solid = re.sub(r'(<path[^>]*fill=|<rect x[^>]*fill=|<circle[^>]*fill=)"#(?:ffd35c|fffaf0)"', r'\1"#fff"', solid)
    return solid.replace('<mask', masks + '<mask', 1)


def small(themed):
    """For the top of the phone, 24 wide: only the die and the moon, right up to the edges."""
    return re.sub(r'viewBox="[^"]+"', 'viewBox="84 58 382 382"', re.sub(r'<path[^>]*/>', '', themed))


def main():
    web = Path(sys.argv[1])
    icon, square, mark = layers(web)
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(executable_path=os.environ.get('CHROME'), args=['--no-sandbox'])
        page = browser.new_page()

        def draw(svg, size, to, inner=1.0, opaque=False):
            """[svg] in the middle of a picture [size] wide, [inner] of it."""
            page.set_viewport_size({'width': size, 'height': size})
            side = size * inner
            page.set_content(
                f'<style>*{{margin:0}}svg{{position:absolute;left:{(size - side) / 2}px;top:{(size - side) / 2}px;'
                f'width:{side}px;height:{side}px}}</style>{svg}')
            picture = Image.open(io.BytesIO(page.screenshot(omit_background=True)))
            to.parent.mkdir(parents=True, exist_ok=True)
            (picture.convert('RGB') if opaque else picture).save(to)

        themed = single_colour(mark)
        for name, scale in DENSITIES.items():
            draw(icon, round(48 * scale), RES / f'mipmap-{name}/ic_launcher.png')
            # An adaptive icon is 108 wide, of which 72 are seen.
            for part, svg in {'foreground': mark, 'monochrome': themed}.items():
                draw(svg, round(108 * scale), RES / f'mipmap-{name}/ic_launcher_{part}.png', inner=72 / 108)
            draw(mark, round(192 * scale), RES / f'drawable-{name}/launch_mark.png')
            draw(small(themed), round(24 * scale), RES / f'drawable-{name}/ic_notification.png')
        draw(small(themed), 96, ROOT / 'web/icons/badge-96.png')

        folder = ASSETS / 'AppIcon.appiconset'
        for image in json.loads((folder / 'Contents.json').read_text())['images']:
            points, scale = float(image['size'].split('x')[0]), int(image['scale'][0])
            # The App Store takes none with see-through parts.
            draw(square, round(points * scale), folder / image['filename'], opaque=True)
        for scale in (1, 2, 3):
            suffix = '' if scale == 1 else f'@{scale}x'
            draw(mark, 192 * scale, ASSETS / f'LaunchImage.imageset/LaunchImage{suffix}.png')
        browser.close()


if __name__ == '__main__':
    main()
