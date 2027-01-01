"""Draws the plain Carrom, Kat and Tic tac toe boards that lie on the tables of `games.py`,
as pages for `shoot.js`: python tools/art/coin_tables/boards.py <folder>"""

import pathlib
import sys

INK = "#3a1c0a"
GRAIN = (
    '<filter id="g" x="0" y="0" width="1" height="1"><feTurbulence '
    'type="fractalNoise" baseFrequency=".006 .11" numOctaves="4" seed="3"/>'
    '<feColorMatrix values="0 0 0 0 .35 0 0 0 0 .18 0 0 0 0 .05 .9 0 0 0 -.28"/>'
    "</filter>"
)


def page(body, fill, edge):
    return (
        '<body style="margin:0"><svg xmlns="http://www.w3.org/2000/svg" '
        f'width="400" height="400" viewBox="0 0 400 400"><defs>{GRAIN}</defs>'
        f'<rect width="400" height="400" fill="{edge}"/>'
        f'<rect x="22" y="22" width="356" height="356" rx="4" fill="{fill}"/>'
        f'<rect width="400" height="400" filter="url(#g)" opacity=".55"/>{body}</svg>'
    )


def carrom():
    s = ""
    for x in (42, 358):
        for y in (42, 358):
            s += f'<circle cx="{x}" cy="{y}" r="19" fill="#120804" stroke="#c98f3a" stroke-width="2.5"/>'
    for turn in range(4):
        s += (
            f'<g transform="rotate({turn * 90} 200 200)" stroke="{INK}" fill="none">'
            '<path d="M100 322H300" stroke-width="3.5"/><path d="M100 340H300" stroke-width="2"/>'
            '<circle cx="100" cy="331" r="9" fill="#c81e24" stroke-width="2"/>'
            '<circle cx="300" cy="331" r="9" fill="#c81e24" stroke-width="2"/>'
            '<path d="M72 72L132 132M132 118A14 14 0 1 1 118 132" stroke-width="2"/></g>'
        )
    s += f'<circle cx="200" cy="200" r="58" fill="none" stroke="{INK}" stroke-width="3"/>'
    s += '<circle cx="200" cy="200" r="52" fill="none" stroke="#c81e24" stroke-width="2"/>'
    return page(s, "#f0cf95", "#6e3214")


def kat():
    # The board is 4.06 wide in `games.py`, and its pieces are at these.
    a, b, c = (200 * v / 2.03 for v in (1.6, 1.02, 0.45))
    s = "".join(f'<rect x="{200 - r}" y="{200 - r}" width="{2 * r}" height="{2 * r}"/>' for r in (a, b, c))
    s += f'<path d="M200 {200 - a}V{200 - c}M200 {200 + c}V{200 + a}M{200 - a} 200H{200 - c}M{200 + c} 200H{200 + a}"/>'
    body = f'<g fill="none" stroke="{INK}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round">{s}</g>'
    return page(body, "#d9a766", "#8a5a2b")


def tic_tac_toe():
    # A slate, with the lines in chalk. Its marks lie at the middles of the cells.
    chalk = (
        '<defs><filter id="c" x="-.1" y="-.1" width="1.2" height="1.2"><feTurbulence type="fractalNoise" '
        'baseFrequency=".5" numOctaves="2" seed="5" result="n"/><feDisplacementMap in="SourceGraphic" '
        'in2="n" scale="3.5"/></filter></defs>'
    )
    lines = '<path d="M146 48V352M254 50V351M49 146H352M48 254H351"/>'
    return page(
        f'{chalk}<rect x="22" y="22" width="356" height="356" rx="4" fill="#2b3a38"/>'
        '<path d="M60 330Q150 250 340 300M70 90Q200 60 330 120" stroke="#fff" stroke-width="46" opacity=".035" '
        'fill="none" stroke-linecap="round"/>'
        f'<g fill="none" stroke="#f3eedf" stroke-width="8" stroke-linecap="round" filter="url(#c)">{lines}</g>',
        "#2b3a38",
        "#8e5326",
    )


out = pathlib.Path(sys.argv[1])
(out / "carrom.html").write_text(carrom())
(out / "kat.html").write_text(kat())
(out / "tic_tac_toe.html").write_text(tic_tac_toe())
