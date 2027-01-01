"""What lies on the round table of each game, for `table.py`."""

import math
import os

import bpy
from materials import N, gloss, wood
from mathutils import Vector
from shapes import obj, prism, rrect

NAMES = ("double_six", "snakes", "carrom", "kat", "ludo", "tic_tac_toe", "rung", "call_break", "bluff")
CREAM, BLACK, RED = "#f8ecd2", "#26201f", "#c42a2a"
PIPS = {
    1: [(0, 0)],
    2: [(-1, -1), (1, 1)],
    3: [(-1, -1), (0, 0), (1, 1)],
    4: [(-1, -1), (1, 1), (-1, 1), (1, -1)],
    5: [(-1, -1), (1, 1), (-1, 1), (1, -1), (0, 0)],
    6: [(-1, -1), (-1, 0), (-1, 1), (1, -1), (1, 0), (1, 1)],
}


def _corners(r, k=8):
    """Round corners of a sheet of 2 by 2, as how far out they are and on which side."""
    for sx, sy, a in ((1, -1, -math.pi / 2), (1, 1, 0), (-1, 1, math.pi / 2), (-1, -1, math.pi)):
        for i in range(k + 1):
            t = a + i / k * math.pi / 2
            yield 1 - r + r * abs(math.cos(t)), 1 - r + r * abs(math.sin(t)), sx, sy


def lay(name, folder, mesh, lathe, put):
    """Puts the game [name] on the table. Its board is a picture in [folder]."""

    def board(side):
        walnut = wood("slab", ("#3a1c0c", "#5e3016", "#80471f"), coat=0.8, rough=0.3)
        obj("slab", prism(rrect(side / 2, 0.12), 0, 0.32), walnut, (0, 0, 0.02), 0.06)
        m = N("board")
        m.set(Roughness=0.6)
        picture = m.n("TexImage")
        picture.image = bpy.data.images.load(os.path.join(folder, f"board_{name}.png"))
        m.l(picture.outputs[0], m.b.inputs["Base Color"])
        h = side / 2 - 0.03
        me = mesh("board", [(-h, -h, 0), (h, -h, 0), (h, h, 0), (-h, h, 0)], [(0, 1, 2, 3)], m.m, False)
        uv = me.uv_layers.new()
        for i, c in enumerate(((0, 0), (1, 0), (1, 1), (0, 1))):
            uv.data[i].uv = c
        put(me, (0, 0, 0.345))

    def die(x, y, side, colour, pip, turn):
        h, k, q = side / 2, 0.105 * side, math.pi / 2
        root = bpy.data.objects.new("die", None)
        bpy.context.scene.collection.objects.link(root)
        root.location, root.rotation_euler = (x, y, 0.02 + h), (0, 0, turn)
        square = [(-h, -h), (h, -h), (h, h), (-h, h)]
        obj("body", prism(square, -h, h), gloss("die", colour, 0.1), bevel=side * 0.17, seg=8).parent = root
        profile = [(0.001, 0.012 * side), (k * 0.7, 0.011 * side), (k, 0.004 * side), (k, -0.01 * side)]
        dot = lathe("pip", profile, gloss("pip", pip, 0.2), 24)
        faces = ((6, (0, 0, 0)), (2, (q, 0, 0)), (4, (q, 0, q)), (5, (q, 0, 2 * q)), (3, (q, 0, 3 * q)))
        for number, turned in faces:
            for u, v in PIPS[number]:
                o = put(dot, (0, 0, 0), turned)
                at = Vector((u * 0.27 * side, v * 0.27 * side, h))
                at.rotate(o.rotation_euler)
                o.location, o.parent = at, root

    def disc(x, y, r, colour, h=0.12, ring=None):
        z = 0.35
        p = [(0.001, h), (r * 0.55, h), (r * 0.6, h * 0.86), (r * 0.68, h * 0.86), (r * 0.73, h)]
        p += [(r * 0.9, h), (r * 0.98, h * 0.85), (r, h * 0.6), (r, 0)]
        put(lathe("disc", p, gloss("disc", colour, 0.12), 64), (x, y, z))
        if ring:
            p = [(r * 0.73, h + 0.002), (r * 0.8, h + 0.008), (r * 0.87, h + 0.002)]
            put(lathe("ring", p, gloss("ring", ring, 0.12), 64), (x, y, z))

    def pawn(x, y, colour):
        p = [(0.3, 0), (0.3, 0.06), (0.26, 0.12), (0.17, 0.2), (0.11, 0.36), (0.1, 0.48)]
        p += [(0.17, 0.52), (0.17, 0.55), (0.1, 0.58)]
        turns = [-1.0 + i * (math.pi / 2 + 1) / 12 for i in range(13)]
        p += [(max(0.001, 0.175 * math.cos(t)), 0.73 + 0.175 * math.sin(t)) for t in turns]
        put(lathe("pawn", p, gloss("pawn", colour, 0.1), 48), (x, y, 0.34), (0, 0, 0), 1.15)

    def ring(x, y, r, thick, colour):
        """An O that lies on the board."""
        k = 24
        p = [(r + thick * math.cos(t), thick * math.sin(t)) for t in [2 * math.pi * i / k for i in range(k + 1)]]
        put(lathe("o", p, gloss("o", colour, 0.14), 72), (x, y, 0.35 + thick))

    def cross(x, y, r, thick, colour):
        """An X that lies on the board."""
        k = 12
        cap = [math.pi / 2 * i / k for i in range(k + 1)]
        p = [(max(0.001, thick * math.sin(t)), -r - thick * math.cos(t)) for t in cap]
        p += [(thick * math.cos(t), r + thick * math.sin(t)) for t in cap[:-1]] + [(0.001, r + thick)]
        bar = lathe("x", p, gloss("x", colour, 0.14), 40)
        for turn in (1, -1):
            put(bar, (x, y, 0.35 + thick), (math.pi / 2, 0, turn * math.pi / 4))

    faces = {}

    def card(code, x, y, turn, z=0.02, side=1.3):
        """A card that lies on the felt, `side` wide and `turn` degrees round."""
        h, w, r = side * 0.7, side / 2, side * 0.1
        if code not in faces:
            m = N("card")
            m.set(Roughness=0.35, Coat__Weight=0.25)
            picture = m.n("TexImage")
            picture.image = bpy.data.images.load(os.path.join(folder, f"board_card_{code}.png"))
            m.l(picture.outputs[0], m.b.inputs["Base Color"])
            edge = [(sx * (abs(px) - 1 + w), sy * (abs(py) - 1 + h)) for px, py, sx, sy in _corners(r)]
            me = mesh("card", [(u, v, 0) for u, v in edge], [tuple(range(len(edge)))], m.m, False)
            uv = me.uv_layers.new()
            for i, (u, v) in enumerate(edge):
                uv.data[i].uv = (u / (2 * w) + 0.5, v / (2 * h) + 0.5)
            faces[code] = (me, edge)
        me, edge = faces[code]
        a = math.radians(turn)
        obj("sheet", prism(edge, 0, 0.03), gloss("paper", "#f4ecd8", 0.4), (x, y, z)).rotation_euler = (0, 0, a)
        put(me, (x, y, z + 0.033), (0, 0, a))

    def heap(x, y, turn, count, side=1.3):
        for i in range(count):
            card("back", x + 0.02 * (i % 3), y + 0.015 * (i % 2), turn + (i * 37 % 7 - 3) * 1.2, 0.02 + i * 0.04, side)

    if name == "rung":
        # A trick: hearts were led, and the seven of spades takes it.
        for i, (code, x, y, turn) in enumerate(
            (("TH", 0.05, -1.12, 4), ("AH", 1.05, 0.02, 80), ("7H", -0.02, 0.95, -5), ("7S", -1.02, -0.05, 12))
        ):
            card(code, x, y, turn, 0.02 + i * 0.04)
        heap(-1.62, 1.18, 24, 8, 0.85)
        heap(1.66, 1.14, -30, 5, 0.85)
        return
    if name == "call_break":
        for i, code in enumerate(("9D", "TH", "4C", "7S", "TS", "AS")):
            a = math.radians(38 - i * 15.5)
            card(code, -1.75 * math.sin(a) - 0.05, -1.5 + 1.85 * math.cos(a), math.degrees(a), 0.02 + i * 0.04, 1.42)
        heap(-1.55, -1.1, 12, 6, 0.95)
        heap(1.6, -1.05, -16, 4, 0.95)
        return
    if name == "bluff":
        for i, (x, y, turn) in enumerate(
            ((-0.7, 0.5, 25), (0.5, 0.75, -40), (0.9, -0.15, 70), (-0.9, -0.35, -15), (0.1, 0.1, 8), (-0.35, 0.95, 100))
        ):
            card("back", x, y, turn, 0.02 + i * 0.04)
        card("7H", -0.5, -0.75, 14, 0.27)
        card("4C", 0.55, -0.85, -12, 0.31)
        return
    if name == "double_six":
        die(-0.98, 0.12, 1.55, "#fff8ea", "#1D1416", 0.28)
        die(1.02, -0.28, 1.55, "#ffb81c", "#2A1418", -0.36)
        return
    board(4.12)
    if name == "ludo":
        die(1.98, -1.8, 0.62, "#fff8ea", "#c81e24", 0.5)
    elif name == "snakes":
        pawn(-1.15, -1.45, "#d8262c")
        pawn(1.12, -0.62, "#1f62e0")
        die(1.98, -1.8, 0.62, "#fff8ea", "#1D1416", 0.5)
    elif name == "carrom":
        disc(0, 0, 0.165, "#d3202a")
        for i in range(6):
            a = math.pi / 3 * i + 0.3
            disc(0.345 * math.cos(a), 0.345 * math.sin(a), 0.165, (CREAM, BLACK)[i % 2])
        for x, y, c in ((-1, 0.75, CREAM), (0.85, 0.95, BLACK), (1.2, -0.35, CREAM), (-0.95, -0.6, BLACK)):
            disc(x, y, 0.165, c)
        disc(0.32, -1.32, 0.23, "#eaf3f8", 0.13, "#2EC4B6")
    elif name == "kat":
        # Where the lines of its board meet, see `boards.py`.
        o, m, i = 1.6, 1.02, 0.45
        for x, y in ((-o, o), (0, o), (m, m), (-m, 0), (-i, -i), (o, -o), (0, -m)):
            disc(x, y, 0.24, CREAM, 0.15)
        for x, y in ((o, o), (-m, m), (i, 0), (0, -i), (-o, -o), (m, -m), (o, 0)):
            disc(x, y, 0.24, RED, 0.15)
    elif name == "tic_tac_toe":
        # Its cells are 1.11 apart, see `boards.py`. X has just won from corner to corner.
        for x, y in ((-1, 1), (0, 0), (1, -1), (-1, -1)):
            cross(x * 1.11, y * 1.11, 0.36, 0.115, "#ff6f47")
        for x, y in ((1, 1), (0, 1), (-1, 0)):
            ring(x * 1.11, y * 1.11, 0.36, 0.105, "#3db4ee")
