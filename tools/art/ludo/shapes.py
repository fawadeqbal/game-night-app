"""The shapes a Ludo board is built from."""

import math
from itertools import pairwise

import bmesh
import bpy

TAU = math.tau


def obj(name, bm, mat, loc=(0, 0, 0), bevel=0, seg=3, smooth=False, angle=35):
    me = bpy.data.meshes.new(name)
    bm.normal_update()
    bm.to_mesh(me)
    bm.free()
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    o.location = loc
    if mat:
        me.materials.append(mat)
    if smooth:
        for p in me.polygons:
            p.use_smooth = True
    if bevel:
        b = o.modifiers.new("b", "BEVEL")
        b.width = bevel
        b.segments = seg
        b.limit_method = "ANGLE"
        b.angle_limit = math.radians(angle)
        b.harden_normals = False
        for p in me.polygons:
            p.use_smooth = True
        w = o.modifiers.new("w", "WEIGHTED_NORMAL")
        w.keep_sharp = False
    return o


def prism(pts, z0, z1):
    bm = bmesh.new()
    a = [bm.verts.new((x, y, z0)) for x, y in pts]
    b = [bm.verts.new((x, y, z1)) for x, y in pts]
    n = len(pts)
    bm.faces.new(b)
    bm.faces.new(a[::-1])
    for i in range(n):
        bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def rrect(w, r, n=8, cx=0, cy=0):
    p = []
    for sx, sy, a in (
        (1, -1, -TAU / 4),
        (1, 1, 0),
        (-1, 1, TAU / 4),
        (-1, -1, TAU / 2),
    ):
        p += [
            (
                cx + sx * (w - r) + r * math.cos(a + i / n * TAU / 4),
                cy + sy * (w - r) + r * math.sin(a + i / n * TAU / 4),
            )
            for i in range(n + 1)
        ]
    return p


circ = lambda r, n=96, cx=0, cy=0: [
    (cx + r * math.cos(i * TAU / n), cy + r * math.sin(i * TAU / n)) for i in range(n)
]


def ringmesh(outer, inner, z0, z1):
    bm = bmesh.new()
    n = len(outer)
    v = [[bm.verts.new((*p, z)) for p in q] for q in (outer, inner) for z in (z0, z1)]
    for i in range(n):
        j = (i + 1) % n
        for a, b in ((0, 1), (1, 3), (3, 2), (2, 0)):
            bm.faces.new((v[a][i], v[a][j], v[b][j], v[b][i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def cut(o, bm, mat=None):
    c = obj("cut", bm, mat)
    c.hide_render = True
    c.hide_viewport = True
    m = o.modifiers.new("c", "BOOLEAN")
    m.object = c
    m.operation = "DIFFERENCE"
    m.solver = "EXACT"
    o.modifiers.move(len(o.modifiers) - 1, 0)


def lathe(prof, n=72):
    bm = bmesh.new()
    rows = [
        [
            bm.verts.new((r * math.cos(i * TAU / n), r * math.sin(i * TAU / n), z))
            for i in range(n)
        ]
        if r > 1e-5
        else [bm.verts.new((0, 0, z))]
        for r, z in prof
    ]
    for a, b in pairwise(rows):
        for i in range(n):
            j = (i + 1) % n
            f = [a[i % len(a)], a[j % len(a)], b[j % len(b)], b[i % len(b)]]
            u = []
            [u.append(q) for q in f if q not in u]
            bm.faces.new(u)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def bez(p0, *c, n=14):
    pts = []
    q = p0
    for a, b, d in c:
        for i in range(n):
            t = i / n
            u = 1 - t
            pts.append(
                tuple(
                    u**3 * q[k]
                    + 3 * u * u * t * a[k]
                    + 3 * u * t * t * b[k]
                    + t**3 * d[k]
                    for k in (0, 1)
                )
            )
        q = d
    return pts


def emblem(k, r):  # polygons, y up
    if k == 0:
        a = bez(
            (0, -1),
            ((0.95, -0.45), (0.8, 0.55), (0, 0.95)),
            ((-0.8, 0.55), (-0.95, -0.45), (0, -1)),
        )
        c, s = math.cos(0.6), math.sin(0.6)
        P = [[(x * c - y * s, x * s + y * c) for x, y in a]]
    elif k == 1:
        P = [circ(0.5, 40)]
        for i in range(8):
            c, s = math.cos(i * TAU / 8), math.sin(i * TAU / 8)
            P.append(
                [
                    (x * c - (y + 0.82) * s, x * s + (y + 0.82) * c)
                    for x, y in (
                        (-0.11, -0.17),
                        (0.11, -0.17),
                        (0.11, 0.17),
                        (-0.11, 0.17),
                    )
                ]
            )
    elif k == 2:
        P = [
            bez((0, -1.02), ((0.35, -0.45), (0.72, -0.1), (0.72, 0.32)))
            + [
                (
                    0.72 * math.cos(i * math.pi / 20),
                    0.32 + 0.72 * math.sin(i * math.pi / 20),
                )
                for i in range(20)
            ]
            + bez((-0.72, 0.32), ((-0.72, -0.1), (-0.35, -0.45), (0, -1.02)))
        ]
    else:
        P = [
            bez(
                (0, 0.9),
                ((-1.5, -0.1), (-0.85, -1.15), (0, -0.45)),
                ((0.85, -1.15), (1.5, -0.1), (0, 0.9)),
            )
        ]
    return [[(x * r, -y * r) for x, y in p] for p in P]


starp = lambda r: [
    (
        (r if i % 2 == 0 else r * 0.5) * math.sin(i * TAU / 10),
        (r if i % 2 == 0 else r * 0.5) * math.cos(i * TAU / 10),
    )
    for i in range(10)
]


def turn(pts, a):
    c, s = math.cos(a), math.sin(a)
    return [(x * c - y * s, x * s + y * c) for x, y in pts]


def inlay(pts, x, y, z, mat, h=0.012):
    return obj(
        "inlay",
        prism([(a, b) for a, b in pts], -0.02, h),
        mat,
        (x, y, z),
        bevel=0.006,
        seg=2,
    )
