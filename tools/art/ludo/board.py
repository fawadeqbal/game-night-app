"""The Ludo board and its pieces, as real things in Blender.

One unit is a square of the board. The middle is 0, 0 and y goes away from
whoever plays. LudoPlan in game_render has the same measures.
"""

import random

from materials import *
from shapes import *

COLOURS = ["#10924a", "#ffb000", "#1c6fe0", "#de2a3c"]
IVORY = "#fff9ec"

SQUARES = 7.5  # from the middle to the end of the squares
HALF = 8.15  # and to the end of the frame
TOP = 0.12  # how high the squares are, the yards and the frame
YARD_TOP = 0.18
FRAME_TOP = 0.36
TRAY = 0.09
HOLLOW = 1.02  # from the middle of a yard to its places

# The squares of one corner's quarter of the way round, on a grid of 15 by 15
# from the top left. LudoTrack in game_engines counts them the same.
QUARTER = [
    (6, 13),
    (6, 12),
    (6, 11),
    (6, 10),
    (6, 9),
    (5, 8),
    (4, 8),
    (3, 8),
    (2, 8),
    (1, 8),
    (0, 8),
    (0, 7),
    (0, 6),
]
YARDS = [(-4.5, -4.5), (-4.5, 4.5), (4.5, 4.5), (4.5, -4.5)]


def place(square, corner):
    """The middle of a square of the first corner, seen from [corner]."""
    for _ in range(corner):
        square = (14 - square[1], square[0])
    return square[0] - 7, 7 - square[1]


def pale(colour, over):
    """[colour] thinned out over the colour of the squares."""
    parts = [(int(colour[i : i + 2], 16), int(over[i : i + 2], 16)) for i in (1, 3, 5)]
    return "#" + "".join(f"{round(a * 0.42 + b * 0.58):02x}" for a, b in parts)


def looks(theme):
    """What the squares, the frame and the stars are made of, and the colour
    of the squares."""
    if theme == "onyx":
        slate = [("#6b6872", 0.9, 0.01), ("#8a6526", 0.6, 0.006)]
        black = [("#d79a36", 0.55, 0.012), ("#6b6872", 0.9, 0.012)]
        return (
            marble("slate", "#2a2731", "#3b3744", slate, scale=0.8),
            [marble("black", "#060608", "#1b1920", black, gold=True)] * 2,
            metal(),
            "#322e3a",
        )
    if theme == "mughal":
        veins = [("#b9b4aa", 0.7, 0.014), ("#d5caae", 1.2, 0.014)]
        return (
            marble("white", "#e9e4d9", "#fdfbf5", veins, scale=0.6),
            [gloss("shell", "#efe4cc", 0.18)] * 2,
            metal(),
            "#f6f1e6",
        )
    if theme == "truck":
        return (
            gloss("cream", "#fff0cb", 0.25, coat=0.5),
            [gloss("teal", "#0e8fa0", 0.16)] * 2,
            gloss("orange", "#e2741c", 0.2),
            "#fff0cb",
        )
    maple = ("#e6cfa6", "#f1dfbd", "#f9edd4")
    walnut = ("#3a1a0b", "#6b3717", "#945428")
    return (
        wood("maple", maple, 1.2, 0.4, 0.4, bump=0.04),
        [
            wood(f"walnut{a}", walnut, 0.8, 0.7, 0.34, along=a, bump=0.1)
            for a in "XY"
        ],
        gloss("ochre", "#b98a3c", 0.3),
        "#f1dfbd",
    )


def frame(theme, sides):
    a, b = HALF, SQUARES + 0.03
    side = [(-a, -a), (a, -a), (b, -b), (-b, -b)]
    for i in range(4):
        shape = prism(turn(side, i * TAU / 4), -0.4, FRAME_TOP)
        obj("frame", shape, sides[i % 2], bevel=0.1, seg=5)
    if theme != "classic":
        middle = (a + b) / 2
        outer, inner = rrect(middle + 0.045, 0.1), rrect(middle - 0.045, 0.1)
        shape = ringmesh(outer, inner, FRAME_TOP - 0.03, FRAME_TOP + 0.01)
        obj("line", shape, metal("line"))


def board(theme):
    tile, sides, star, ground = looks(theme)
    ivory = gloss("ivory", IVORY, 0.3, coat=0.4)
    paints = [gloss(f"paint{k}", c, 0.22, coat=0.6) for k, c in enumerate(COLOURS)]
    dark = gloss("dark", "#21140b", 0.5, coat=0)
    obj("base", prism(rrect(7.6, 0.1), -0.3, 0.02), dark)
    frame(theme, sides)

    def square(at, material):
        shape = prism(rrect(0.475, 0.07, 5), 0, TOP)
        obj("square", shape, material, (*at, 0), bevel=0.025)

    random.seed(4)
    for k, paint in enumerate(paints):
        for i, at in enumerate(QUARTER):
            square(place(at, k), paint if i == 0 else tile)
        for row in range(9, 14):
            square(place((7, row), k), paint)
        inlay(starp(0.33), *place(QUARTER[8], k), TOP, star, 0.006)
        inlay(starp(0.32), *place(QUARTER[0], k), TOP, ivory, 0.006)
        arrow = [
            (-0.08, -0.28),
            (0.08, -0.28),
            (0.08, 0),
            (0.25, 0),
            (0, 0.3),
            (-0.25, 0),
            (-0.08, 0),
        ]
        arrow = turn(arrow, -k * TAU / 4)
        inlay(arrow, *place((7, 14), k), TOP, paint, 0.006)
        yard(k, paint, tile, gloss(f"pale{k}", pale(COLOURS[k], ground), 0.3))
        home = [(0, -0.04), (-1.42, -1.46), (1.42, -1.46)]
        obj("home", prism(turn(home, -k * TAU / 4), 0, TOP), paint, bevel=0.03)
    obj("middle", prism(circ(0.5), 0, 0.17), tile, bevel=0.03)
    inlay(starp(0.34), 0, 0, 0.17, star, 0.006)


def yard(k, paint, tile, place_paint):
    """A thick painted frame round a tray with four places."""
    x, y = YARDS[k]
    outer, inner = rrect(2.965, 0.2, 12), rrect(2.07, 0.55, 12)
    shape = ringmesh(outer, inner, 0, YARD_TOP)
    obj("yard", shape, paint, (x, y, 0), bevel=0.045, seg=4)
    obj("tray", prism(rrect(2.2, 0.55, 12), 0, TRAY), tile, (x, y, 0))
    for dx in (-HOLLOW, HOLLOW):
        for dy in (-HOLLOW, HOLLOW):
            at = (x + dx, y + dy, TRAY)
            obj("place", prism(circ(0.64), -0.02, 0.004), place_paint, at)
            ring = ringmesh(circ(0.68), circ(0.62), -0.02, 0.014)
            obj("ring", ring, paint, at, bevel=0.008)
    for shape in emblem(k, 0.33):
        inlay(shape, x, y, TRAY, paint, 0.008)


def piece(k):
    """A turned counter with an ivory ring and the sign of its corner."""
    body = gloss(f"piece{k}", COLOURS[k], 0.08)
    ivory = gloss(f"ivory{k}", IVORY, 0.25)
    side = [
        (0, 0),
        (0.4, 0),
        (0.435, 0.03),
        (0.45, 0.1),
        (0.44, 0.18),
        (0.41, 0.235),
        (0.375, 0.255),
        (0.35, 0.24),
        (0.29, 0.24),
        (0.27, 0.262),
        (0.2, 0.275),
        (0, 0.28),
    ]
    ring = [(0.29, 0.2), (0.352, 0.2), (0.352, 0.252), (0.29, 0.252), (0.29, 0.2)]
    return [
        obj("piece", lathe(side), body, smooth=True),
        obj("ring", lathe(ring), ivory),
        *(inlay(shape, 0, 0, 0.275, ivory, 0.012) for shape in emblem(k, 0.2)),
    ]
