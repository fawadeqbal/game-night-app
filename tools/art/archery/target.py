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
    n = R.Nodes('straw')
    at = n.add('TexCoord').outputs['Object']
    lay = n.noise(n.add('Mapping', i0=at, Scale=(5, 30, 75)).outputs[0], 3.0, 6, .7)
    c = n.mix(n.smooth(lay, .3, .7), R.lin('#7d6238'), R.lin('#d3b57a'))
    c = n.mix(n.smooth(n.noise(at, 5, 4), .5, .8, 0, .5), c, R.lin('#6c5a3a'))
    b = n.add('Bump', Strength=.9, Distance=.01, Height=lay)
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.9, Normal=b))


def build(rng):
    R.start()
    wood = R.timber_material('#9a7b50', 'stand')
    half, mid = .665, MIDDLE
    root = bpy.data.objects.new('root', None)
    R.C.objects.link(root)
    parts = [R.box((-half, 0, mid - half), (half, .20, mid + half), straw(), .02, 'boss')]
    # The face, held by four pins.
    g = 60
    edge = RADIUS + .025
    q = np.linspace(-edge, edge, g)
    v = [(a, -.004 - .006 * (max(abs(a), abs(b)) / edge) ** 6 * rng.uniform(.3, 1), b) for b in q for a in q]
    f = [(j * g + i, j * g + i + 1, (j + 1) * g + i + 1, (j + 1) * g + i) for j in range(g - 1) for i in range(g - 1)]
    paper = R.mesh('face', v, f, face(), True)
    paper.location = (0, 0, mid)
    parts.append(paper)
    pin = edge - .035 if edge > .5 else edge - .018
    for a in (-pin, pin):
        for b in (-pin, pin):
            parts.append(B.tube([(a, -.014, mid + b), (a, -.008, mid + b)], .011, B.paint('pin', '#202226', .4), 'pin', 20))
    # Small holes of earlier arrows.
    hole = B.paint('hole', '#1a140c', 1)
    for _ in range(34):
        r, t = min(.66, abs(rng.normal(0, .26))) * RADIUS, rng.uniform(0, 2 * math.pi)
        x, z = r * math.cos(t), mid + r * math.sin(t)
        parts.append(B.tube([(x, -.0062, z), (x, -.0052, z)], .0032, hole, 'hole', 10))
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
