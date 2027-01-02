"""The recurve bow, the arrow and the archer's arms, seen from the archer.

The arrow lies along +y through 0, 0, 0, where it crosses the riser. x is
right, z is up, all in metres.
"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import numpy as np
from mathutils import Vector

import arm
import range as R

BRACE, FULL = .215, .70
POCKET = (.02, .315)  # y and z where a limb leaves the riser
LIMB = .50


# ---------------------------------------------------------------- shapes

def loft(rings, mat, name, closed=True, smooth=True):
    """Skin over rings of points, each the same number of points."""
    rings = [np.asarray(r, float) for r in rings]
    k = len(rings[0])
    v = np.concatenate(rings)
    f = []
    for i in range(len(rings) - 1):
        for j in range(k):
            n = (j + 1) % k
            f.append((i * k + j, i * k + n, (i + 1) * k + n, (i + 1) * k + j))
    o = R.mesh(name, v, f, mat, smooth)
    if closed:
        for r in (rings[0], rings[-1]):
            c = r.mean(0)
            vv = np.concatenate([r, [c]])
            ff = [(j, (j + 1) % k, k, k) for j in range(k)]
            tri = np.array([(a, b, c_) for a, b, c_, _ in ff])
            R.mesh(name + 'cap', vv, tri, mat, smooth)
    return o


def squircle(w, h, power=4.5, count=28):
    t = np.arange(count) / count * 2 * math.pi
    c, s = np.cos(t), np.sin(t)
    return np.stack([np.sign(c) * np.abs(c) ** (2 / power) * w / 2, np.sign(s) * np.abs(s) ** (2 / power) * h / 2], 1)


def tube(points, radius, mat, name='tube', sides=12):
    p = np.asarray(points, float)
    d = np.gradient(p, axis=0)
    d /= np.linalg.norm(d, axis=1, keepdims=True)
    side = np.cross(d, np.where(np.abs(d[:, :1]) > .9, [[0, 0, 1.]], [[1., 0, 0]]))
    side /= np.linalg.norm(side, axis=1, keepdims=True)
    up = np.cross(d, side)
    r = np.broadcast_to(radius, len(p))
    t = np.arange(sides) / sides * 2 * math.pi
    return loft([p[i] + r[i] * (np.outer(np.cos(t), side[i]) + np.outer(np.sin(t), up[i])) for i in range(len(p))], mat, name)


def ease(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- materials

def paint(name, color, rough=.35, metal=0.0, coat=0.0, bump=None, spec=.5):
    n = R.Nodes(name)
    sets = dict(Base__Color=R.lin(color) if isinstance(color, str) else color, Roughness=rough, Metallic=metal, Coat__Weight=coat, Coat__Roughness=.06, Specular__IOR__Level=spec)
    if bump:
        scale, much = bump
        at = n.add('TexCoord').outputs['Object']
        sets['Normal'] = n.add('Bump', Strength=much, Distance=.0006, Height=n.noise(at, scale, 4))
    return n.out(n.add('BsdfPrincipled', **sets))


def carbon():
    n = R.Nodes('carbon')
    at = n.add('TexCoord').outputs['Object']
    w1 = n.add('TexWave', Vector=at, Scale=90.0, _bands_direction='DIAGONAL').outputs[1]
    c = n.mix(n.smooth(w1, .35, .65), R.lin('#0b0c0e'), R.lin('#1d2024'))
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.3, Coat__Weight=1.0, Coat__Roughness=.05))


def skin():
    n = R.Nodes('skin')
    at = n.add('TexCoord').outputs['Object']
    blot = n.noise(at, 38, 4, .6)
    fine = n.noise(at, 420, 3, .7)
    c = n.mix(n.smooth(blot, .35, .7), R.lin('#a9714f'), R.lin('#935c40'))
    cells = n.add('TexVoronoi', Vector=at, Scale=900.0).outputs[0]
    h = n.math('ADD', n.math('MULTIPLY', fine, .5), n.math('MULTIPLY', cells, .5))
    b = n.add('Bump', Strength=.22, Distance=.0006, Height=h)
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.46, Subsurface__Weight=.22, Subsurface__Radius=(1, .35, .18), Subsurface__Scale=.006, Specular__IOR__Level=.42, Normal=b))


def cloth(name, color):
    n = R.Nodes(name)
    at = n.add('TexCoord').outputs['Object']
    a = n.add('TexWave', Vector=at, Scale=900.0, _bands_direction='Z').outputs[1]
    b = n.add('TexWave', Vector=at, Scale=900.0, _bands_direction='X').outputs[1]
    bump = n.add('Bump', Strength=.12, Distance=.0003, Height=n.math('MULTIPLY', a, b))
    c = n.mix(n.noise(at, 30, 3), R.lin(color), n.mix(.5, R.lin(color), (0, 0, 0, 1)))
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.82, Sheen__Weight=.35, Sheen__Roughness=.4, Specular__IOR__Level=.25, Normal=bump))


# ---------------------------------------------------------------- bow

def limb_curve(k, count=60):
    """Points (y, z) up a limb that bends by `k`, and its angles."""
    s = np.linspace(0, LIMB, count)
    u = s / LIMB
    angle = math.radians(13) + k * (u - .18 * u * u) - math.radians(66) * ease(u, .60, 1.0) * (1 - .25 * k)
    ds = s[1]
    y = POCKET[0] - np.concatenate([[0], np.cumsum(np.sin((angle[1:] + angle[:-1]) / 2) * ds)])
    z = POCKET[1] + np.concatenate([[0], np.cumsum(np.cos((angle[1:] + angle[:-1]) / 2) * ds)])
    return y, z, angle


STRING = None


def bend_for(draw):
    """How far the limbs bend, so that the string keeps its length."""
    global STRING
    if STRING is None:
        lo, hi = 0, 1.2
        for _ in range(50):
            k = (lo + hi) / 2
            y, z, _a = limb_curve(k)
            lo, hi = (k, hi) if y[-1] > -BRACE + .012 else (lo, k)
        y, z, _a = limb_curve(k)
        STRING = math.hypot(y[-1] + BRACE, z[-1])
    lo, hi = 0, 2.0
    for _ in range(50):
        k = (lo + hi) / 2
        y, z, _a = limb_curve(k)
        need = math.hypot(y[-1] + draw, z[-1])
        lo, hi = (k, hi) if need > STRING else (lo, k)
    return k


def riser(red, black, grip):
    z = np.linspace(-.335, .335, 150)
    window = ease(z, -.018, .012) * (1 - ease(z, .165, .215))
    low = ease(-z, .10, .30)
    top = ease(z, .20, .32)
    grasp = ease(-z, .012, .035) * (1 - ease(-z, .118, .145))
    xc = .0185 * window
    wx = .030 - .009 * window + .012 * np.maximum(low, top) - .001 * grasp
    wy = .046 - .010 * window + .004 * np.maximum(low, top) - .008 * grasp
    yc = .012 + .016 * window + .012 * np.abs(z / .335) ** 2 - .004 * grasp + .006 * np.sin(z * 24) * (1 - grasp) * .6
    rings = []
    for i in range(len(z)):
        s = squircle(wx[i], wy[i], 5)
        rings.append(np.stack([s[:, 0] + xc[i], s[:, 1] + yc[i], np.full(len(s), z[i])], 1))
    body = loft(rings, red, 'riser')
    # Holes milled through from the side, as on a real one.
    cuts = [(.245, .030, .016), (.205, .022, .013), (-.175, .026, .015), (-.218, .030, .016), (-.262, .026, .015)]
    for zz, tall, wide in cuts:
        c = R.box((-.06, -wide / 2, -tall / 2), (.08, wide / 2, tall / 2), red, .005, 'cut')
        c.location = (0, float(np.interp(zz, z, yc)), zz)
        c.rotation_euler = (.25 if zz > 0 else -.25, 0, 0)
        c.hide_render = True
        m = body.modifiers.new('c', 'BOOLEAN')
        m.object, m.operation, m.solver = c, 'DIFFERENCE', 'EXACT'
    b = body.modifiers.new('b', 'BEVEL')
    b.width, b.segments, b.limit_method, b.angle_limit = .0012, 2, 'ANGLE', math.radians(50)
    # The grip: a fuller shape round the handle.
    zg = np.linspace(-.128, -.030, 40)
    rings = []
    for q in zg:
        u = (q + .128) / .098
        fat = math.sin(math.pi * min(1, u * .96 + .02)) ** .35
        s = squircle((.027 + .007 * (1 - u)) * fat + .004, (.050 + .012 * (1 - u) - .006 * u) * fat + .003, 2.6)
        rings.append(np.stack([s[:, 0] * (1 + .12 * np.clip(-s[:, 1] / .03, 0, 1)), s[:, 1] + .004 - .004 * (1 - u), np.full(len(s), q)], 1))
    loft(rings, grip, 'grip')
    # Pockets and limb bolts.
    for side in (-1, 1):
        R.box((-.0225, -.012, side * .322 - .022), (.0225, .046, side * .322 + .022), black, .004, 'pocket')
        bolt = tube([(0, -.018, side * .318), (0, -.008, side * .318)], .0085, R.bpy.data.materials['steel'], 'bolt', 20)


def limbs(k, white, black, red):
    y, z, a = limb_curve(k)
    u = np.linspace(0, 1, len(y))
    wide = .043 - .025 * u ** 1.35
    wide = np.where(u > .93, wide * (1 - .35 * ease(u, .93, 1)), wide)
    thick = .0068 - .0034 * u
    for side in (-1, 1):
        for part in ('back', 'belly', 'line'):
            rings = []
            for i in range(len(y)):
                n = np.array([0, math.cos(a[i]), math.sin(a[i])])  # away from the archer
                mid = np.array([0, y[i], z[i]])
                off, t, w = {'back': (.25, .5, 1), 'belly': (-.25, .5, .985), 'line': (-.52, .03, .16)}[part]
                s = squircle(wide[i] * w, thick[i] * t, 7, 20)
                p = mid + n * thick[i] * off + np.outer(s[:, 0], [1, 0, 0]) + np.outer(s[:, 1], n)
                p[:, 2] *= side
                rings.append(p)
            if part == 'line':
                rings = rings[8:44]
            loft(rings, {'back': black, 'belly': white, 'line': red}[part], 'limb')
    return y[-3], z[-3]


def string(draw, tip, mat, serving):
    y, z = tip
    nock = np.array([0, -draw, 0])
    for side in (-1, 1):
        a = np.array([0, y - .002, side * z])
        t = np.linspace(0, 1, 30)[:, None]
        tube(a + (nock - a) * t, .00125, mat, 'string', 8)
        b = nock + (a - nock) / np.linalg.norm(a - nock) * .09
        tube(nock + (b - nock) * t, .0017, serving, 'serving', 8)


def arrow(at, mats, length=.735):
    """`at` is where the string holds it, along +y."""
    shaft, vane, cock, nock, steel = mats
    x, y, z = at
    tube([(x, y + .012 + q * (length - .05), z) for q in np.linspace(0, 1, 6)], .0031, shaft, 'shaft', 20)
    tip = np.linspace(0, 1, 12)
    tube([(x, y + length - .04 + q * .04, z) for q in tip], .0032 * np.sqrt(np.clip(1 - tip ** 3, .002, 1)), steel, 'point', 20)
    tube([(x, y - .002 + q * .018, z) for q in np.linspace(0, 1, 5)], [.0026, .0032, .0033, .0033, .0031], nock, 'nock', 16)
    for i in range(3):
        a = math.radians(90 + 120 * i)  # one vane square to the string
        a += math.radians(90)
        out = np.array([math.cos(a), 0, math.sin(a)])
        side = np.array([-math.sin(a), 0, math.cos(a)])
        prof = [(0, 0), (.004, .0095), (.012, .0108), (.030, .0072), (.046, 0)]
        t = np.linspace(0, 1, 16)
        ys = t * .046
        hs = np.interp(ys, [p[0] for p in prof], [p[1] for p in prof])
        rings = []
        for yy, h in zip(ys, hs):
            c = np.array([x, y + .030 + yy, z]) + side * .0006 * math.sin(yy * 60)
            q = [c + out * .0028 + side * .00035, c + out * (.0029 + h) + side * .0002, c + out * (.0029 + h) - side * .0002, c + out * .0028 - side * .00035]
            rings.append(q)
        loft(rings, cock if i == 0 else vane, 'vane', smooth=False)


SIGHT = (.0, .235, .150)


def sight(black, steel, red):
    x, y, z = SIGHT
    R.box((.031, .020, .055), (.043, .060, .085), black, .003, 'mount')
    R.box((.0345, .040, .066), (.0415, y + .012, .074), black, .0015, 'bar')
    R.box((.0335, y - .003, .030), (.0425, y + .009, .215), black, .0015, 'rail')
    R.box((.0305, y - .007, z - .011), (.0455, y + .013, z + .011), red, .002, 'slide')
    tube([(.046, y + .003, z), (.060, y + .003, z)], .006, steel, 'knob', 20)
    tube([(.020, y, z), (.031, y, z)], .0022, steel, 'pin', 12)
    t = np.linspace(0, 2 * math.pi, 65)
    ring = np.stack([x + .0195 * np.cos(t), np.full(65, y), z + .0195 * np.sin(t)], 1)
    d = []
    for i in range(65):
        out = np.array([math.cos(t[i]), 0, math.sin(t[i])])
        s = squircle(.0032, .014, 4, 16)
        d.append(ring[i] + np.outer(s[:, 0], out) + np.outer(s[:, 1], [0, 1, 0]))
    loft(d, black, 'ring', closed=False)


def stabilizer(black, steel, red):
    a = np.array([0, .035, -.150])
    d = np.array([0, 1, -.035])
    tube([a, a + d * .02], .011, steel, 'bush', 24)
    tube([a + d * q for q in np.linspace(.02, .62, 20)], .0075, black, 'rod', 24)
    for q, w, r, m in ((.62, .018, .0125, steel), (.640, .018, .0135, black), (.660, .014, .0125, steel)):
        tube([a + d * q, a + d * (q + w)], r, m, 'weight', 32)
    for side in (-1, 1):
        b = np.array([0, -.004, -.150])
        e = np.array([side * .55, -.72, -.16])
        e = e / np.linalg.norm(e)


# ---------------------------------------------------------------- arms

def dress(v, f, reach, mats, cuff, seed):
    """Skin, and a sleeve from the cuff up, with folds."""
    skin_mat, sleeve, band = mats
    hand = f[(reach[f] < cuff + .05).any(1)]
    o = R.mesh('hand', v, hand, skin_mat, True)
    m = o.modifiers.new('s', 'SUBSURF')
    m.levels = m.render_levels = 2
    part = f[(reach[f] > cuff - .004).any(1)]
    used = np.unique(part)
    back = np.zeros(len(v), int)
    back[used] = np.arange(len(used))
    vv, ff = v[used], back[part]
    nrm = np.zeros_like(vv)
    a, b, c = vv[ff[:, 0]], vv[ff[:, 1]], vv[ff[:, 2]]
    n = np.cross(b - a, c - a)
    for i in range(4):
        np.add.at(nrm, ff[:, i], n)
    nrm /= np.linalg.norm(nrm, axis=1, keepdims=True) + 1e-12
    r = reach[used]
    puff = .004 + .005 * ease(r, cuff + .02, cuff + .10) + .006 * ease(r, cuff + .2, cuff + .35)
    vv = vv + nrm * puff[:, None]
    o = R.mesh('sleeve', vv, ff, sleeve, True)
    o.data.materials.append(band)
    mid = reach[used][ff].mean(1)
    o.data.polygons.foreach_set('material_index', (mid < cuff + .018).astype(np.int32))
    m = o.modifiers.new('s', 'SUBSURF')
    m.levels = m.render_levels = 3
    for size, much in ((.05, .009), (.02, .004)):
        t = bpy.data.textures.new('folds', 'CLOUDS')
        t.noise_scale, t.noise_depth = size, 2
        d = o.modifiers.new('d', 'DISPLACE')
        d.texture, d.strength, d.mid_level, d.texture_coords = t, much, .5, 'OBJECT'
        e = bpy.data.objects.new('e', None)
        e.scale = (1.0, 1.9, 1.0)
        e.location = (seed, 0, 0)
        R.C.objects.link(e)
        d.texture_coords_object = e
    s = o.modifiers.new('t', 'SOLIDIFY')
    s.thickness = .0016
    return o


BODY = None


def arms(draw, mats, right=True):
    global BODY
    BODY = BODY or arm.Body()
    v, f, reach, H = BODY.arm(
        'L', wrist=(-.020, -.096, -.094), along=(-.30, 1, .22), palm_up=(.62, -.05, .78),
        forearm=(.10, 1, .10), upper=(.03, 1, .04),
        curl=((38, 62, 30), (46, 66, 34), (52, 66, 36), (56, 62, 34)),
        thumb=((((0, 1, 0), 34), ((1, 0, 0), 12)), (((0, 1, 0), 22), ((1, 0, 0), 10)), (((0, 1, 0), 14),)), spread=2)
    dress(v, f, reach, mats, .035, 1.3)
    if right:
        v, f, reach, H = BODY.arm(
            'R', wrist=(.030, -draw - .118, -.012), along=(-.10, 1, .02), palm_up=(.04, 0, 1),
            forearm=(-.22, 1, -.06), upper=(-.55, .55, .25),
            curl=((28, 92, 48), (30, 90, 46), (32, 88, 46), (48, 86, 46)),
            thumb=((((1, 0, 0), -104), ((0, 1, 0), 18)), (((1, 0, 0), -16), ((0, 1, 0), 12)), (((1, 0, 0), -12), ((0, 1, 0), 10))), spread=1)
        dress(v, f, reach, mats, .030, 7.7)


def scene(draw, has_arrow=True, right=True):
    R.start()
    red = paint('red', '#b3121c', .26, 1.0, .5)
    black = paint('black', '#121316', .42, .3, .3, (500, .2))
    steel = paint('steel', '#b9bcc2', .25, 1.0)
    white = paint('white', '#e9eaec', .22, 0, 1.0)
    grip = paint('gripmat', '#1a1a1c', .7, 0, 0, (900, .7))
    red2 = paint('redline', '#c3131f', .25, 0, 1.0)
    dark = carbon()
    riser(red, black, grip)
    tip = limbs(bend_for(draw), white, dark, red2)
    string(draw, tip, paint('cord', '#d8d3c6', .7), paint('serving', '#16181c', .6))
    sight(black, steel, red)
    stabilizer(dark, steel, red)
    if has_arrow:
        arrow((0, -draw, 0), (dark, paint('vane', '#ffd21c', .45, 0, .2), paint('cock', '#f4f4f0', .45, 0, .2), paint('nock', '#46ff3a', .35), steel))
    arms(draw, (skin(), cloth('sleeve', '#141b2c'), cloth('band', '#c8ccd4')), right)


EYE = (-.012, -.93, .185)


if __name__ == '__main__':
    out, samples, draw = sys.argv[1], int(sys.argv[2]), float(sys.argv[3])
    scene(draw, '-noarrow' not in sys.argv, '-noright' not in sys.argv)
    R.sky(R.SKY)
    R.sun(R.SUNLIGHT)
    s = bpy.context.scene
    s.render.film_transparent = True
    s.view_settings.exposure = .5
    eye = eval(os.environ.get('EYE', str(EYE)))
    look = eval(os.environ.get('LOOK', str((0, .235, .150 - .0))))
    R.camera(eye, look, float(os.environ.get('FOV', 56)), 450, 975)
    R.shoot(out, samples)
