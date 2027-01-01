"""Draws the plain Carrom, Kat and Tic tac toe boards and the cards that lie on the tables of
`games.py`, as pages for `shoot.js`: python tools/art/coin_tables/boards.py <folder>"""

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


# As in `packages/design_system/lib/src/game/card_paint.dart`.
SIGNS = {
    "S": (
        "M12 2C13.5 6 22 10 22 15C22 18 19.8 19.6 17.5 19.6C15.6 19.6 14 18.6 13.2 17.2C13.3 19.4 14 21 15.6 22.4H8.4"
        "C10 21 10.7 19.4 10.8 17.2C10 18.6 8.4 19.6 6.5 19.6C4.2 19.6 2 18 2 15C2 10 10.5 6 12 2Z"
    ),
    "H": (
        "M12 21.4C5 15.8 2 12.2 2 8.2C2 5.2 4.3 3 7 3C9.2 3 11 4.2 12 6.2C13 4.2 14.8 3 17 3C19.7 3 22 5.2 22 8.2"
        "C22 12.2 19 15.8 12 21.4Z"
    ),
    "C": (
        "M12 2.2A4.7 4.7 0 0 1 15.9 9.6A4.7 4.7 0 1 1 13.2 16.6C13.4 19 14.1 21 15.6 22.4H8.4C9.9 21 10.6 19 10.8 16.6"
        "A4.7 4.7 0 1 1 8.1 9.6A4.7 4.7 0 0 1 12 2.2Z"
    ),
    "D": "M12 1.8C14 5.6 17 9.2 20.2 12C17 14.8 14 18.4 12 22.2C10 18.4 7 14.8 3.8 12C7 9.2 10 5.6 12 1.8Z",
}
CARDS = ("AS", "TS", "7S", "AH", "TH", "7H", "9D", "4C", "back")
FONT = pathlib.Path(__file__).resolve().parents[3] / "packages/design_system/fonts/LilitaOne-Regular.ttf"


def card(code):
    """A card of 60 by 84, over the whole page. `games.py` lays it out again."""
    if code == "back":
        star = "M-4.4 -4.4H4.4V4.4H-4.4ZM0 -6.1L6.1 0L0 6.1L-6.1 0Z"
        stars = "".join(
            f'<path transform="translate({0.5 + x * 11.8} {0.7 + y * 11.8})" d="{star}"/>'
            for x in range(6)
            for y in range(8)
        )
        body = (
            '<rect width="60" height="84" fill="#fdf4df"/><rect x="3.4" y="3.4" width="53.2" height="77.2" rx="3.6" '
            'fill="#14566b"/><clipPath id="in"><rect x="6" y="6" width="48" height="72" rx="1"/></clipPath>'
            f'<g fill="none" stroke="#e9c272" stroke-width=".9"><g clip-path="url(#in)">{stars}</g>'
            '<rect x="6" y="6" width="48" height="72" rx="1"/></g>'
        )
    else:
        sign = SIGNS[code[1]]
        colour = "#d0262f" if code[1] in "HD" else "#1f2430"
        rank = {"T": "10"}.get(code[0], code[0])

        def at(x, y, size):
            k = size / 24
            return f'<path transform="translate({x - size / 2} {y - size / 2}) scale({k})" d="{sign}"/>'

        body = (
            f'<rect width="60" height="84" fill="#fffdf6"/><g fill="{colour}">{at(13.5, 38, 16)}'
            f"{at(35, 51, 38) if rank == 'A' else at(40, 61, 28)}"
            f'<text x="13.5" y="24" text-anchor="middle" font-family="card" font-size="{23 if rank == "10" else 26}">'
            f"{rank}</text></g>"
        )
    return (
        f"<style>@font-face{{font-family:card;src:url('{FONT.as_uri()}')}}body{{margin:0}}</style>"
        f'<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 60 84" '
        f'preserveAspectRatio="none">{body}</svg>'
    )


out = pathlib.Path(sys.argv[1])
(out / "carrom.html").write_text(carrom())
(out / "kat.html").write_text(kat())
(out / "tic_tac_toe.html").write_text(tic_tac_toe())
for code in CARDS:
    (out / f"card_{code}.html").write_text(card(code))
