"""The Ludo board, a piece and a die, as real things in Blender.

One unit is a square of the board. The middle is 0, 0 and y goes away from
whoever plays.
"""

import math
import random

import bmesh
from materials import *
from mathutils import Vector
from shapes import *

COLOURS = {
    "classic": ["#0c8a47", "#ffb705", "#1168c4", "#cf1a30"],
    "onyx": ["#0b5a3a", "#b8780f", "#143f93", "#8e1226"],
    "mughal": ["#136b43", "#d08c14", "#1b3fa6", "#ae1a20"],
    "truck": ["#0c8f45", "#ffae00", "#0b5db8", "#dc1626"],
}

F = 0.95  # how wide the frame is
H = 7.5 + F  # from the middle to its edge
TOP = 0.16  # how high the squares, the yards and the frame are
YT = 0.24
FT = 0.52

# The squares of one corner's quarter of the way round, on a grid of 15 by 15
# from the top left. LudoTrack in game_engines counts them the same.
Q = [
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


def rot(p, k):
    """A square, [k] quarters further round."""
    for _ in range(k):
        p = (14 - p[1], p[0])
    return p


def sq(k, p):
    """The square of a piece of corner [k] on step [p]."""
    return (
        rot((7, 13 - (p - 51)), k)
        if p > 50
        else rot(Q[(k * 13 + p) % 13], (k * 13 + p) % 52 // 13)
    )


def W(c):
    """Where a square is."""
    return (c[0] - 7, 7 - c[1])


YARD = [(-4.5, -4.5), (-4.5, 4.5), (4.5, 4.5), (4.5, -4.5)]


def sock(k, i):
    """Where piece [i] of corner [k] waits in its yard."""
    return (
        YARD[k][0] + (1.02 if i % 2 else -1.02),
        YARD[k][1] + (-1.02 if i > 1 else 1.02),
    )


def board(theme):
    brass = metal()
    ivory = gloss("ivory", "#fbf0d8", 0.2)
    if theme == "classic":
        maple = wood("maple", ("#d2ae7c", "#ead0a2", "#f8e8c8"), 1.4, 0.35, 0.42)
        walnut = {
            a: wood(
                "walnut" + a,
                ("#2a1207", "#54290f", "#7d451f"),
                0.9,
                0.7,
                0.34,
                along=a,
                bump=0.2,
            )
            for a in "XY"
        }
        tilem = floor = maple
        base = wood("base", ("#2a1207", "#3d1d0c", "#54290f"))
        mark = brass
        colm = [
            wood(f"lac{k}", ("#888888",) * 3, 1.2, 1, 0.3, paint=c)
            for k, c in enumerate(COLOURS[theme])
        ]
        yardm = colm
    elif theme == "onyx":
        blk = marble(
            "blk",
            "#060608",
            "#1b1920",
            [("#d79a36", 0.55, 0.012), ("#6b6872", 0.9, 0.012)],
            gold=True,
            scale=0.8,
        )
        tilem = marble(
            "cham",
            "#cdb996",
            "#ecdfc6",
            [("#a87a2c", 0.8, 0.014), ("#8c7758", 1.3, 0.02)],
            scale=0.8,
        )
        floor = blk
        base = brass
        mark = brass
        colm = [
            marble(
                f"jewel{k}",
                c,
                c,
                [("#e0b050", 0.6, 0.008), ("#ffffff", 0.5, 0.004)],
                gold=True,
                scale=0.8,
            )
            for k, c in enumerate(COLOURS[theme])
        ]
        yardm = colm
    elif theme == "mughal":
        tilem = floor = marble(
            "mak",
            "#dcd7cc",
            "#fdfbf5",
            [("#9d988f", 0.7, 0.02), ("#c5b99c", 1.2, 0.02)],
            scale=0.6,
        )
        base = brass
        mark = brass
        colm = [gloss(f"enam{k}", c, 0.18) for k, c in enumerate(COLOURS[theme])]
        yardm = [
            image(f"y{k}", f"mughal_yard{k}", 5.88, YARD[k], 0.3, 1, True)
            for k in range(4)
        ]
    else:
        tilem = floor = gloss("cream", "#ffedbd", 0.25)
        base = gloss("pinkbase", "#a80f49", 0.3)
        mark = brass
        colm = [gloss(f"enam{k}", c, 0.18) for k, c in enumerate(COLOURS[theme])]
        yardm = [
            image(f"y{k}", f"truck_yard{k}", 5.88, YARD[k], 0.3, 1) for k in range(4)
        ]

    obj("base", prism(rrect(7.6, 0.1), -0.35, 0.02), base)
    if theme == "classic":  # four mitred boards
        a, b = H, 7.54
        for i in range(4):
            pts = turn([(-a, -a), (a, -a), (b, -b), (-b, -b)], i * TAU / 4)
            obj("frame", prism(pts, -0.45, FT), walnut["XY"[i % 2]], bevel=0.09, seg=5)
        obj(
            "line",
            ringmesh(
                rrect(7.54 + F * 0.5 + 0.03, 0.28),
                rrect(7.54 + F * 0.5 - 0.03, 0.22),
                FT - 0.03,
                FT + 0.008,
            ),
            brass,
        )
    else:
        obj(
            "frame",
            ringmesh(rrect(H, 0.5), rrect(7.54, 0.05), -0.45, FT),
            image(
                "fr", theme + "_frame", 2 * H, rough=0.28, coat=1, gold=theme != "truck"
            ),
            bevel=0.07,
            seg=5,
        )
        if theme != "truck":
            obj(
                "lip",
                ringmesh(rrect(7.6, 0.08), rrect(7.52, 0.05), 0, FT + 0.025),
                brass,
                bevel=0.02,
            )

    def tile(c, m):
        return obj(
            "tile",
            prism(rrect(0.473, 0.07, 5), 0, TOP),
            m,
            (*W(c), 0),
            bevel=0.028,
            seg=3,
        )

    random.seed(4)
    for k in range(4):
        for i, q in enumerate(Q):
            tile(rot(q, k), colm[k] if i == 0 else tilem)
        for p in range(51, 56):
            tile(sq(k, p), colm[k])
        x, y = W(rot(Q[8], k))
        inlay(starp(0.34), x, y, TOP, mark)
        x, y = W(rot(Q[0], k))
        inlay(starp(0.32), x, y, TOP, ivory)
        x, y = W(rot((7, 14), k))
        inlay(
            turn(
                [
                    (-0.07, -0.28),
                    (0.07, -0.28),
                    (0.07, 0.02),
                    (0.24, 0.02),
                    (0, 0.3),
                    (-0.24, 0.02),
                    (-0.07, 0.02),
                ],
                -k * TAU / 4,
            ),
            x,
            y,
            TOP,
            colm[k],
        )
        # yard: a thick slab with a round tray let into it
        X, Y = YARD[k]
        s = obj(
            "yard",
            prism(rrect(2.965, 0.22), 0, YT),
            yardm[k],
            (X, Y, 0),
            bevel=0.05,
            seg=4,
        )
        c = prism(circ(2.12, 128, X, Y), 0.06, 1)
        cut(s, c, None)
        s.modifiers["c"].object.location = (0, 0, 0)
        f = obj(
            "tray",
            prism(circ(2.118, 128), 0, 0.12),
            floor,
            (X, Y, 0),
            bevel=0.012,
            seg=2,
        )
        f.modifiers.clear()
        for i in range(4):
            a, b = sock(k, i)
            cut(f, prism(circ(0.5, 64, a, b), 0.07, 1))
        b = f.modifiers.new("b", "BEVEL")
        b.width = 0.02
        b.segments = 3
        b.limit_method = "ANGLE"
        b.angle_limit = 0.7
        for i in range(4):
            a, b = sock(k, i)
            obj("disc", prism(circ(0.495, 64), 0.0, 0.072), colm[k], (a, b, 0))
        if theme == "onyx":
            obj(
                "line",
                ringmesh(rrect(2.76, 0.14), rrect(2.7, 0.1), YT - 0.03, YT + 0.008),
                brass,
                (X, Y, 0),
            )
            for e in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                inlay(circ(0.24, 4), X + e[0] * 2.24, Y + e[1] * 2.24, YT, brass, 0.03)
        obj(
            "rim",
            ringmesh(circ(2.19, 128), circ(2.1, 128), YT - 0.03, YT + 0.03),
            brass,
            (X, Y, 0),
            bevel=0.018,
            seg=3,
        )
        for e in emblem(k, 0.4):
            inlay(e, X, Y, 0.12, colm[k], 0.02)
        # home
        t = turn(
            [(-0.02, -0.05), (-1.4, -1.43), (1.4, -1.43), (0.02, -0.05)], -k * TAU / 4
        )
        obj("home", prism(t, 0, TOP), colm[k], bevel=0.03)
    for a in (1, -1):
        obj(
            "div",
            prism(
                turn(
                    [(-2.02, -0.025), (2.02, -0.025), (2.02, 0.025), (-2.02, 0.025)],
                    a * TAU / 8,
                ),
                0,
                TOP + 0.012,
            ),
            brass,
        )
    obj(
        "hb",
        ringmesh(rrect(1.475, 0.05), rrect(1.425, 0.03), 0, TOP + 0.02),
        brass,
        bevel=0.01,
    )
    obj(
        "medal",
        lathe(
            [(0, 0.3), (0.46, 0.3), (0.5, 0.33), (0.56, 0.33), (0.6, 0.28), (0.62, 0)]
        ),
        brass,
        bevel=0.0,
        smooth=False,
    ).modifiers.new("b", "BEVEL").width = 0.015
    obj("mface", prism(circ(0.45), 0.2, 0.306), floor)
    inlay(
        [
            (-0.28, 0.12),
            (-0.13, 0),
            (0, 0.25),
            (0.13, 0),
            (0.28, 0.12),
            (0.21, -0.2),
            (-0.21, -0.2),
        ],
        0,
        0,
        0.306,
        brass,
        0.04,
    )


def arc(cz, r, a0, a1, n):
    return [
        (
            r * math.cos(a0 + (a1 - a0) * i / n),
            cz + r * math.sin(a0 + (a1 - a0) * i / n),
        )
        for i in range(n + 1)
    ]


PROF = (
    [
        (0, 0),
        (0.36, 0),
        (0.385, 0.02),
        (0.39, 0.06),
        (0.385, 0.1),
        (0.35, 0.135),
        (0.315, 0.15),
        (0.3, 0.175),
        (0.27, 0.24),
        (0.225, 0.34),
        (0.185, 0.46),
        (0.16, 0.58),
        (0.15, 0.66),
        (0.2, 0.69),
        (0.215, 0.71),
        (0.2, 0.735),
        (0.14, 0.755),
    ]
    + arc(0.96, 0.235, -1.0, math.pi / 2, 18)[1:-1]
    + [(0, 1.195)]
)


def pawn(mat, brass, x, y, z, s=1.0):
    o = obj("pawn", lathe(PROF), mat, (x, y, z), smooth=True)
    o.scale = (s,) * 3
    r = obj(
        "band",
        lathe(
            [(0.3, 0.158), (0.33, 0.158), (0.335, 0.168), (0.33, 0.178), (0.28, 0.178)]
        ),
        brass,
        (x, y, z),
        smooth=True,
    )
    r.scale = (s,) * 3
    return o, r


def die(theme):
    b = bmesh.new()
    bmesh.ops.create_cube(b, size=1)
    m = {
        "mughal": marble(
            "dmak",
            "#dcd7cc",
            "#fdfbf5",
            [("#9d988f", 0.7, 0.02), ("#c5b99c", 1.2, 0.02)],
            scale=0.6,
        )
        if theme == "mughal"
        else None,
        "onyx": marble(
            "dblk",
            "#060608",
            "#1b1920",
            [("#d79a36", 0.9, 0.012)],
            gold=True,
            scale=0.9,
        )
        if theme == "onyx"
        else None,
    }.get(theme) or gloss(
        "die", "#fff8e8" if theme == "classic" else "#ffbe1a", 0.12, 0.15
    )
    pm = {
        "classic": gloss("pip", "#150d0e", 0.2),
        "onyx": metal("pip"),
        "mughal": gloss("pip", "#1b3fa6", 0.2),
        "truck": gloss("pip", "#c4122a", 0.2),
    }[theme]
    o = obj("die", b, m, (0, 0, 0), bevel=0.13, seg=8)
    # which number is on top; the others follow a real die
    faces = {
        1: (0, 0, 1),
        6: (0, 0, -1),
        2: (0, -1, 0),
        5: (0, 1, 0),
        3: (1, 0, 0),
        4: (-1, 0, 0),
    }
    P = {
        1: [(0, 0)],
        2: [(-1, -1), (1, 1)],
        3: [(-1, -1), (0, 0), (1, 1)],
        4: [(-1, -1), (1, -1), (-1, 1), (1, 1)],
        5: [(-1, -1), (1, -1), (-1, 1), (1, 1), (0, 0)],
        6: [(-1, -1), (-1, 0), (-1, 1), (1, -1), (1, 0), (1, 1)],
    }
    cb = bmesh.new()
    cups = bmesh.new()
    for f, n in faces.items():
        n = Vector(n)
        u = n.orthogonal().normalized()
        w = n.cross(u)
        for a, b2 in P[f]:
            c = n * 0.56 + (u * a + w * b2) * 0.235
            for q, rr in ((cb, 0.115), (cups, 0.1135)):
                g = bmesh.ops.create_uvsphere(
                    q, u_segments=32, v_segments=16, radius=rr
                )
                [setattr(vv, "co", vv.co + c) for vv in g["verts"]]
                if q is cups:
                    vs = set(g["verts"])
                    es = {e for vv in vs for e in vv.link_edges}
                    fs = {ff for vv in vs for ff in vv.link_faces}
                    bmesh.ops.bisect_plane(
                        cups,
                        geom=list(vs | es | fs),
                        plane_co=n * 0.497,
                        plane_no=n,
                        clear_outer=True,
                    )
    cut(o, cb)
    o.modifiers.move(0, 1)  # after the rounding
    k = o.modifiers["c"].object
    k.parent = o
    k.location = (0, 0, 0)
    pobj = obj("pips", cups, pm, smooth=True)
    pobj.parent = o
    o.rotation_mode = "QUATERNION"
    return o
