"""The target on its stand, seen straight from the front.

Written with everything round it clear, 1.8 m wide and 2.25 m high from the
ground up. The middle of the face is 1.30 m up.
"""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import numpy as np

import bow as B
import range as R

WIDE, LOW, HIGH, MIDDLE, RADIUS = 1.8, -.06, 2.19, 1.30, float(os.environ.get('RADIUS', .61))


def face():
    n = R.Nodes('face')
    at = n.add('TexCoord').outputs['Object']
    xyz = n.add('SeparateXYZ', i0=at)
    x, z = xyz.outputs[0], xyz.outputs[2]
    d = n.math('SQRT', n.math('ADD', n.math('MULTIPLY', x, x), n.math('MULTIPLY', z, z)))
    ring = n.math('DIVIDE', d, RADIUS / 10)
    colors = ['#f7c600', '#f7c600', '#d01020', '#d01020', '#1583cf', '#1583cf', '#17181a', '#17181a', '#f2f1ec', '#f2f1ec']
    c = R.lin('#efeee8')
    for i in range(9, -1, -1):
        c = n.mix(n.math('LESS_THAN', ring, i + 1.0), c, R.lin(colors[i]))
    # Thin lines between the rings, white on black.
    for i in range(1, 11):
        on = n.math('LESS_THAN', n.math('ABSOLUTE', n.math('SUBTRACT', ring, float(i))), .022)
        c = n.mix(on, c, R.lin('#e8e8e4' if i in (7,) else '#1a1a1a'))
    on = n.math('LESS_THAN', n.math('ABSOLUTE', n.math('SUBTRACT', ring, .5)), .018)
    c = n.mix(on, c, R.lin('#1a1a1a'))
    cross = n.math('MAXIMUM', n.math('MULTIPLY', n.math('LESS_THAN', n.math('ABSOLUTE', x), .0011), n.math('LESS_THAN', n.math('ABSOLUTE', z), .006)),
                   n.math('MULTIPLY', n.math('LESS_THAN', n.math('ABSOLUTE', z), .0011), n.math('LESS_THAN', n.math('ABSOLUTE', x), .006)))
    c = n.mix(cross, c, R.lin('#1a1a1a'))
    # Paper that has been outside: faint stains and fibres.
    c = n.mix(n.smooth(n.noise(at, 3.4, 5, .6), .5, .78, 0, .22), c, R.lin('#a8997a'))
    c = n.mix(n.smooth(n.noise(at, 60, 4, .7), .4, .8, 0, .10), c, R.lin('#6c6350'))
    wave = n.add('TexNoise', Vector=at, Scale=4.5, Detail=3.0).outputs[0]
    fold = n.add('TexNoise', Vector=at, Scale=16.0, Detail=5.0).outputs[0]
    b = n.add('Bump', Strength=.55, Distance=.012, Height=n.math('ADD', wave, n.math('MULTIPLY', fold, .25)))
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.62, Specular__IOR__Level=.3, Normal=b))


def straw():
    """Dry stalks, each with a colour of its own (`tone`, 0 to 1)."""
    n = R.Nodes('straw')
    at = n.add('TexCoord').outputs['Object']
    tone = n.add('Attribute')
    tone.attribute_name = 'tone'
    tone = tone.outputs['Fac']
    c = n.mix(n.smooth(tone, 0, .55), R.lin('#6f5127'), R.lin('#b89350'))
    c = n.mix(n.smooth(tone, .55, 1), c, R.lin('#ead49a'))
    # Along the stalk it is streaked, and the weather has been at the lot.
    fine = n.noise(n.add('Mapping', i0=at, Scale=(9, 200, 420)).outputs[0], 2.0, 4, .7)
    c = n.mix(n.smooth(fine, .35, .75, 0, .35), c, R.lin('#5d4522'))
    c = n.mix(n.smooth(n.noise(at, 2.6, 5, .6), .52, .8, 0, .45), c, R.lin('#6b5f48'))
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.55, Specular__IOR__Level=.35))


def stalks(rng, half, mid):
    """The front of the boss: stalks pressed into bands, one on the other."""
    bands = 30
    tall = 2 * half / bands
    v, f, tones = [], [], []
    for band in range(bands):
        low = mid - half + band * tall
        shade = rng.uniform(-.12, .12)
        for _ in range(520):
            long = rng.uniform(.10, .46)
            x0 = rng.uniform(-half - .01, half - long + .01)
            # The ends at the sides are cut, so many lie there.
            side = rng.uniform()
            if side < .14:
                x0 = -half + rng.uniform(-.008, .006)
            elif side < .28:
                x0 = half - long + rng.uniform(-.006, .008)
            # Round like a rope: what is in its middle stands out the most.
            t = rng.uniform(-1, 1)
            z0 = low + tall * (.5 + .47 * t)
            deep = -.013 * math.sqrt(1 - t * t) + rng.uniform(0, .005)
            r = rng.uniform(.0009, .0021)
            lean, bow = rng.normal(0, .010), rng.normal(0, .0030)
            tone = min(1, max(0, rng.normal(.52, .24) + shade))
            at = len(v)
            cuts = 5
            for k in range(cuts + 1):
                u = k / cuts
                x = x0 + long * u
                z = z0 + lean * (u - .5) * long * 6 + bow * math.sin(u * math.pi)
                y = deep - .0016 * math.sin(u * math.pi) + .002 * (u < .01 or u > .99)
                for a in range(5):
                    w = a * 2 * math.pi / 5
                    v.append((min(half + .012, max(-half - .012, x)), y + r * math.cos(w), z + r * math.sin(w)))
                    tones.append(tone)
            for k in range(cuts):
                for a in range(5):
                    p, q = at + k * 5 + a, at + k * 5 + (a + 1) % 5
                    f.append((p, q, q + 5, p + 5))
    m = R.mesh('stalks', v, f, straw(), True)
    m.data.attributes.new('tone', 'FLOAT', 'POINT').data.foreach_set('value', tones)
    return m


def build(rng):
    R.start()
    wood = R.timber_material('#9a7b50', 'stand')
    half, mid = .665, MIDDLE
    root = bpy.data.objects.new('root', None)
    R.C.objects.link(root)
    parts = [R.box((-half + .004, 0, mid - half + .004), (half - .004, .20, mid + half - .004), B.paint('dark', '#2c2010', 1), .02, 'boss'),
             stalks(rng, half, mid)]
    # Cords hold the bands together.
    cord = B.paint('cord', '#8d7a55', .9)
    for x in (-.52, -.27, .27, .52):
        parts.append(B.tube([(x + .0015 * math.sin(k * 2.1), -.0165 - .002 * math.sin(k * math.pi), mid - half + k * 2 * half / 60) for k in range(61)], .0026, cord, 'cord', 8))
    # The face, held by four pins.
    g = 60
    edge = RADIUS + .025
    q = np.linspace(-edge, edge, g)
    v = [(a, -.019 - .006 * (max(abs(a), abs(b)) / edge) ** 6 * rng.uniform(.3, 1), b) for b in q for a in q]
    f = [(j * g + i, j * g + i + 1, (j + 1) * g + i + 1, (j + 1) * g + i) for j in range(g - 1) for i in range(g - 1)]
    paper = R.mesh('face', v, f, face(), True)
    paper.location = (0, 0, mid)
    parts.append(paper)
    pin = edge - .035 if edge > .5 else edge - .018
    for a in (-pin, pin):
        for b in (-pin, pin):
            parts.append(B.tube([(a, -.029, mid + b), (a, -.021, mid + b)], .011, B.paint('pin', '#202226', .4), 'pin', 20))
    # Small holes of earlier arrows.
    hole = B.paint('hole', '#1a140c', 1)
    for _ in range(34):
        r, t = min(.66, abs(rng.normal(0, .26))) * RADIUS, rng.uniform(0, 2 * math.pi)
        x, z = r * math.cos(t), mid + r * math.sin(t)
        parts.append(B.tube([(x, -.0212, z), (x, -.0202, z)], .0032, hole, 'hole', 10))
    for x in (-.60, .60):
        parts.append(R.box((x - .035, .20, -.1), (x + .035, .27, mid + half + .05), wood, .006))
        parts.append(R.box((x - .035, -.02, .1), (x + .035, .20, .1), wood, 0))
    parts.append(R.box((-.74, -.03, mid - half - .085), (.74, .20, mid - half - .004), wood, .008))
    parts.append(R.box((-.70, .20, .32), (.70, .245, .41), wood, .006))
    for x in (-.60, .60):
        parts.append(R.box((x - .038, -.028, -.1), (x + .038, .03, mid - half - .08), wood, .007))
    parts.append(B.tube([(0, .1, mid + half - .05), (0, .1, HIGH)], .005, B.paint('pole', '#d9dbdd', .35), 'pole', 12))
    for p in list(R.C.objects):
        if p is not root:
            p.parent = root
    root.rotation_euler = (math.radians(-5), 0, 0)
    root.location = (0, -.06, 0)


def floor(rng):
    """Grass round the feet, so that the stand grows out of the lawn."""
    blade = R.blade_material()
    for _ in range(9):
        v, f, a = R.patch(rng, 420, .075, .3, .0026)
        m = R.mesh('tuft', v, f, blade, False, False, a)
        for x in (-.6, .6):
            o = bpy.data.objects.new('t', m.data)
            o.location = (x + rng.uniform(-.13, .13), rng.uniform(-.1, .12), -.03)
            o.rotation_euler = (0, 0, rng.uniform(0, 6))
            s = rng.uniform(.5, 1)
            o.scale = (s, s, s * rng.uniform(.8, 1.2))
            R.C.objects.link(o)


if __name__ == '__main__':
    out, samples, wide = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    rng = np.random.default_rng(5)
    build(rng)
    floor(rng)
    R.sky(R.SKY)
    R.sun(R.SUNLIGHT)
    s = bpy.context.scene
    s.render.film_transparent = True
    # The plain view keeps the gold golden. It is darker by as much as the
    # other one is.
    s.view_settings.view_transform = 'Khronos PBR Neutral'
    s.view_settings.look = 'None'
    s.view_settings.exposure = float(os.environ.get('EXPO', -.25))
    c = R.camera((0, -12, (LOW + HIGH) / 2), (0, 0, (LOW + HIGH) / 2), 20, wide, round(wide * (HIGH - LOW) / WIDE))
    c.data.type = 'ORTHO'
    c.data.ortho_scale = HIGH - LOW
    R.shoot(out, samples)
