"""The outdoor range: lawn, fence, bank, trees, hills and sky.

Everything is modelled here. Nothing is taken from elsewhere. Distances are
metres, the archer stands at 0, 0 and shoots along +y.
"""

import math
import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Quaternion, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import trees

SUN = (math.radians(33), math.radians(-128))  # height, and where from: 0 is +y, clockwise
SKY, SUNLIGHT = float(os.environ.get('SKY', .09)), float(os.environ.get('SUN', 5.5))
C = None


def start():
    global C
    bpy.ops.wm.read_factory_settings(use_empty=True)
    C = bpy.context.scene.collection
    s = bpy.context.scene
    s.render.engine = 'CYCLES'
    s.cycles.use_denoising = True
    s.cycles.max_bounces = 7
    s.cycles.transparent_max_bounces = 12
    s.cycles.sample_clamp_indirect = 6
    s.view_settings.view_transform = 'AgX'
    s.view_settings.look = 'AgX - Medium High Contrast'
    s.render.threads_mode = 'AUTO'
    return s


def mesh(name, verts, faces, mat=None, smooth=False, link=True, attrs=None):
    m = bpy.data.meshes.new(name)
    verts, faces = np.asarray(verts, np.float32), np.asarray(faces, np.int32)
    k = faces.shape[1]
    m.vertices.add(len(verts))
    m.vertices.foreach_set('co', verts.ravel())
    m.loops.add(faces.size)
    m.loops.foreach_set('vertex_index', faces.ravel())
    m.polygons.add(len(faces))
    m.polygons.foreach_set('loop_start', np.arange(0, faces.size, k))
    for key, value in (attrs or {}).items():
        m.attributes.new(key, 'FLOAT', 'POINT').data.foreach_set('value', np.asarray(value, np.float32))
    m.update(calc_edges=True)
    if smooth:
        m.polygons.foreach_set('use_smooth', np.ones(len(faces), bool))
    if mat:
        m.materials.append(mat)
    o = bpy.data.objects.new(name, m)
    if link:
        C.objects.link(o)
    return o


class Nodes:
    """A few words for shader nodes."""

    def __init__(self, name, tree=None):
        if tree is None:
            self.mat = bpy.data.materials.new(name)
            self.mat.use_nodes = True
            tree = self.mat.node_tree
        self.t = tree
        self.t.nodes.clear()

    def add(self, kind, **sets):
        n = self.t.nodes.new('ShaderNode' + kind)
        for k, v in sets.items():
            if k.startswith('_'):
                setattr(n, k[1:], v)
        for k, v in sets.items():
            if not k.startswith('_'):
                self.put(n, k.replace('__', ' '), v)
        return n

    def put(self, n, key, v):
        if key.startswith('i') and key[1:].isdigit():
            slot = n.inputs[int(key[1:])]
        else:
            slot = n.inputs[key]
        if isinstance(v, bpy.types.NodeSocket):
            self.t.links.new(v, slot)
        elif isinstance(v, bpy.types.Node):
            self.t.links.new(v.outputs[0], slot)
        else:
            slot.default_value = v

    def math(self, op, a, b=0.0, c=0.0, clamp=False):
        n = self.add('Math', _operation=op, _use_clamp=clamp, i0=a, i1=b)
        if op in ('MULTIPLY_ADD', 'SMOOTH_MIN', 'COMPARE'):
            self.put(n, 'i2', c)
        return n.outputs[0]

    def mix(self, f, a, b, how='MIX'):
        n = self.add('Mix', _data_type='RGBA', _blend_type=how)
        self.put(n, 'i0', f)
        self.put(n, 'i6', a)
        self.put(n, 'i7', b)
        return n.outputs[2]

    def smooth(self, x, lo, hi, out_lo=0.0, out_hi=1.0):
        n = self.add('MapRange', _interpolation_type='SMOOTHSTEP', i0=x, i1=lo, i2=hi, i3=out_lo, i4=out_hi)
        return n.outputs[0]

    def noise(self, at, scale, detail=3.0, rough=.55):
        return self.add('TexNoise', Vector=at, Scale=scale, Detail=detail, Roughness=rough).outputs[0]

    def out(self, shader, height=None):
        o = self.add('OutputMaterial', Surface=shader)
        return self.mat


def lin(hexa):
    v = [int(hexa[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple((c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4) for c in v) + (1,)


# ---------------------------------------------------------------- lawn

LINES = [0.9] + [d for d in (10, 20, 30, 40, 50, 60, 70, 80, 90)]


def lawn_color(n, tip):
    """The colour of the lawn at a place in the world: mowing stripes, worn
    and dry patches, and white lines of chalk."""
    where = n.add('NewGeometry').outputs['Position']
    xyz = n.add('SeparateXYZ', i0=where)
    x, y = xyz.outputs[0], xyz.outputs[1]
    flat = n.add('CombineXYZ', i0=x, i1=y, i2=0.0).outputs[0]
    wob = n.math('MULTIPLY', n.math('SUBTRACT', n.noise(flat, .5), .5), .5)
    stripe = n.math('SINE', n.math('MULTIPLY', n.math('ADD', x, wob), math.pi / 2.1))
    stripe = n.smooth(stripe, -.16, .16)
    green = n.mix(stripe, lin('#3f5f1c'), lin('#5d8029'))
    big = n.noise(flat, .16, 5, .6)
    dry = n.smooth(big, .5, .74)
    green = n.mix(n.math('MULTIPLY', dry, .55), green, lin('#8a8a3c'))
    fine = n.noise(flat, 2.6, 4, .65)
    green = n.mix(n.smooth(fine, .38, .72, 0, .42), green, lin('#2f4d17'))
    each = n.add('TexWhiteNoise', _noise_dimensions='3D', i0=n.add('VectorMath', _operation='SCALE', i0=where, Scale=40.0).outputs[0]) if False else None
    green = n.mix(tip, n.mix(.62, green, lin('#1c2c0c')), n.mix(.2, green, lin('#b4bf5c')))
    # Lines of chalk, thin in places.
    line = None
    for at in LINES:
        d = n.math('ABSOLUTE', n.math('SUBTRACT', y, float(at)))
        one = n.smooth(d, .02 + .01 * (at < 2), .045, 1, 0)
        line = one if line is None else n.math('MAXIMUM', line, one)
    within = n.math('LESS_THAN', n.math('ABSOLUTE', x), 7.0)
    patchy = n.smooth(n.noise(flat, 9.0, 3), .3, .5, .35, 1)
    line = n.math('MULTIPLY', n.math('MULTIPLY', line, within), patchy)
    return n.mix(line, green, (.78, .78, .74, 1))


def blade_material():
    n = Nodes('blade')
    tip = n.add('Attribute', _attribute_name='tip').outputs['Fac']
    color = lawn_color(n, tip)
    hue = n.add('Attribute', _attribute_name='hue').outputs['Fac']
    color = n.mix(n.smooth(hue, .82, 1, 0, .6), color, lin('#a89a55'))
    color = n.mix(n.smooth(hue, 0, .5, .25, 0), color, lin('#27400f'))
    front = n.add('BsdfPrincipled', Base__Color=color, Roughness=.48, Specular__IOR__Level=.35)
    through = n.add('BsdfTranslucent', Color=n.mix(.35, color, lin('#a6c832')))
    return n.out(n.add('MixShader', i0=.34, i1=front, i2=through))


def soil_material():
    n = Nodes('soil')
    color = lawn_color(n, .25)
    color = n.mix(.45, color, lin('#2a2413'))
    return n.out(n.add('BsdfPrincipled', Base__Color=color, Roughness=.95, Specular__IOR__Level=.1))


def patch(rng, blades, tall, size=1.0, wide=.0032):
    """One square of grass. It hangs over its edges a little, so that no seam shows."""
    x = rng.uniform(-size / 2, size / 2, (blades, 2))
    h = tall * rng.uniform(.45, 1.12, blades) * (.85 + .3 * np.sin(x[:, 0] * 9) * np.sin(x[:, 1] * 7))
    turn = rng.uniform(0, 2 * math.pi, blades)
    lean = rng.uniform(.1, .75, blades) * h
    fx, fy = np.cos(turn), np.sin(turn)
    sx, sy = -fy, fx
    w = wide * rng.uniform(.6, 1.3, blades)
    rows = []
    for t, ww in ((0, 1), (.45, .85), (.8, .5), (1, .06)):
        cx = x[:, 0] + fx * lean * t ** 1.8
        cy = x[:, 1] + fy * lean * t ** 1.8
        cz = h * (t - .18 * t * t * (lean / h))
        for sign in (-1, 1):
            rows.append(np.stack([cx + sx * w * ww * sign, cy + sy * w * ww * sign, cz], 1))
    v = np.stack(rows, 1).reshape(-1, 3)
    base = np.arange(blades)[:, None] * 8
    quads = np.concatenate([base + np.array([[a, a + 1, a + 3, a + 2]]) for a in (0, 2, 4)], 1).reshape(-1, 4)
    tip = np.tile(np.repeat([0, .45, .8, 1], 2), blades)
    hue = np.repeat(rng.uniform(0, 1, blades), 8)
    return v, quads, dict(tip=tip, hue=hue)


def lawn(rng, near=None, dense=8200):
    blade = blade_material()
    soil = soil_material()
    g = 120
    xs = np.linspace(-60, 60, g)
    ys = np.linspace(-12, 108, g)
    v = np.array([(x, y, ground(x, y) - .004) for y in ys for x in xs])
    f = [(j * g + i, j * g + i + 1, (j + 1) * g + i + 1, (j + 1) * g + i) for j in range(g - 1) for i in range(g - 1)]
    mesh('soil', v, f, soil, True)
    kinds = [patch(rng, dense, .042, wide=.0024) for _ in range(5)]
    made = [mesh(f'patch{i}', *k[:2], blade, False, False, k[2]) for i, k in enumerate(kinds)]
    rough = [patch(rng, 2600, .2, wide=.0032) for _ in range(4)]
    wild = [mesh(f'rough{i}', *k[:2], blade, False, False, k[2]) for i, k in enumerate(rough)]
    for yi in range(-3, 104):
        half = 12 if yi < 96 else 30
        for xi in range(-half - 18, half + 19):
            edge = abs(xi + .5) > 10.4 + .5 * math.sin(yi * 1.7) or yi > 96
            kind = wild if edge and rng.random() < .8 else made
            if abs(xi) > 24 and yi < 20:
                continue
            o = bpy.data.objects.new('g', kind[rng.integers(len(kind))].data)
            x, y = xi + .5, yi + .5
            o.location = (x, y, ground(x, y) - .002)
            o.rotation_mode = 'QUATERNION'
            up = Vector((ground(x - .2, y) - ground(x + .2, y), ground(x, y - .2) - ground(x, y + .2), .4)).normalized()
            o.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(up) @ Quaternion((0, 0, 1), rng.integers(4) * math.pi / 2 + rng.uniform(-.1, .1))
            # Larger on the bank, so that the squares still meet.
            s = rng.uniform(.98, 1.1) / up.z ** 1.6
            o.scale = (s, s, rng.uniform(.8, 1.15))
            C.objects.link(o)


def ground(x, y):
    """How high the ground is: nearly flat, and a bank behind the targets."""
    z = .03 * math.sin(x * .21 + .4) * math.sin(y * .13)
    side = max(0, abs(x) - 11.5)
    z += min(.5, side * .035)
    bank = max(0, min(1, (y - 97) / 6.5))
    return z + 3.1 * bank * bank * (3 - 2 * bank) * (1 + .1 * math.sin(x * .5))


# ---------------------------------------------------------------- wood

def timber_material(color='#8a7358', name='timber'):
    n = Nodes(name)
    at = n.add('TexCoord').outputs['Object']
    grain = n.add('Mapping', i0=at, Scale=(26, 26, 2.2)).outputs[0]
    lines = n.noise(grain, 1.6, 6, .7)
    blot = n.noise(at, 1.7, 3)
    c = n.mix(n.smooth(lines, .3, .7), lin(color), n.mix(.55, lin(color), lin('#3a2c1d')))
    c = n.mix(n.smooth(blot, .45, .75, 0, .5), c, lin('#6f7159'))
    b = n.add('Bump', Strength=.35, Distance=.004, Height=lines)
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.78, Normal=b))


def box(a, b, mat, bevel=.008, name='box'):
    a, b = Vector(a), Vector(b)
    h = (b - a) / 2
    v = [(x * h.x, y * h.y, z * h.z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
    f = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    o = mesh(name, v, f)
    o.location = (a + b) / 2
    if bevel:
        m = o.modifiers.new('b', 'BEVEL')
        m.width, m.segments = bevel, 2
    o.data.materials.append(mat)
    return o


def fence(rng, mat):
    for side in (-1, 1):
        x = side * 11.2
        for k in range(0, 41):
            y = -4 + k * 2.5
            z = ground(x, y)
            o = box((x - .055, y - .055, z - .1), (x + .055, y + .055, z + 1.05 + rng.uniform(-.02, .03)), mat, .012)
            o.rotation_euler = (rng.normal(0, .012), rng.normal(0, .012), rng.normal(0, .05))
            if k < 40:
                for h in (.45, .85):
                    z2 = ground(x, y + 2.5)
                    r = box((x - side * .07 - .018, y - .03, z + h - .05), (x - side * .07 + .018, y + 2.53, z + h + .05), mat, .006)
                    r.rotation_euler = (math.atan2(z2 - z, 2.5) + rng.normal(0, .006), 0, 0)


def boards(mat):
    """A small board with the distance beside every line."""
    white = Nodes('board')
    white = white.out(white.add('BsdfPrincipled', Base__Color=(.82, .82, .78, 1), Roughness=.55))
    dark = Nodes('digits')
    dark = dark.out(dark.add('BsdfPrincipled', Base__Color=(.02, .03, .05, 1), Roughness=.5))
    for d in range(10, 100, 10):
        for side in (-1, 1):
            x, z = side * 7.6, ground(side * 7.6, d)
            box((x - .02, d - .02, z - .1), (x + .02, d + .02, z + .62), mat, .004)
            box((x - .24, d - .04, z + .44), (x + .24, d - .02, z + .78), white, .006)
            t = bpy.data.curves.new('digits', 'FONT')
            t.body, t.size, t.align_x, t.align_y, t.extrude = str(d), .30, 'CENTER', 'CENTER', .002
            t.materials.append(dark)
            o = bpy.data.objects.new('digits', t)
            o.location = (x, d - .044, z + .61)
            o.rotation_euler = (math.pi / 2, 0, 0)
            C.objects.link(o)


# ---------------------------------------------------------------- trees

def leaf_material(a, b, name):
    n = Nodes(name)
    shade = n.add('Attribute', _attribute_name='shade').outputs['Fac']
    each = n.add('ObjectInfo').outputs['Random']
    c = n.mix(shade, lin(a), lin(b))
    c = n.mix(n.math('MULTIPLY', each, .4), c, lin('#7f8a35'))
    front = n.add('BsdfPrincipled', Base__Color=c, Roughness=.42, Specular__IOR__Level=.4)
    through = n.add('BsdfTranslucent', Color=n.mix(.4, c, lin('#a9c93a')))
    return n.out(n.add('MixShader', i0=.38, i1=front, i2=through))


def bark_material():
    n = Nodes('bark')
    at = n.add('TexCoord').outputs['Object']
    r = n.noise(n.add('Mapping', i0=at, Scale=(9, 9, 1.6)).outputs[0], 2.2, 7, .7)
    c = n.mix(n.smooth(r, .35, .65), lin('#2f261c'), lin('#75675a'))
    b = n.add('Bump', Strength=.8, Distance=.03, Height=r)
    return n.out(n.add('BsdfPrincipled', Base__Color=c, Roughness=.9, Normal=b))


def grove(rng):
    bark = bark_material()
    kinds = []
    for i, (h, bare, rad, lobes, a, b) in enumerate([
        (11, 2.1, 4.2, 11, '#35501c', '#5b7a2b'),
        (13, 2.8, 4.0, 10, '#2c4719', '#4f6e26'),
        (9, 1.5, 3.6, 10, '#47632a', '#7c9440'),
        (12, 1.6, 2.6, 9, '#30491f', '#56712e'),
        (5, .4, 2.6, 8, '#3b5622', '#6d8836'),
    ]):
        kept = os.path.join(tempfile.gettempdir(), f'archery_tree_{i}.npz')
        if not os.path.exists(kept):
            own = np.random.default_rng(100 + i)
            nodes, parent = trees.grow(own, h, bare, rad, lobes, points=3600 if h > 6 else 1700)
            r, kids = trees.thickness(nodes, parent)
            wv, wf = trees.wood(nodes, parent, r)
            lv, lf, shade = trees.leaves(own, nodes, r, kids, per=34, size=.115, spread=.5)
            np.savez(kept, wv=wv, wf=wf, lv=lv, lf=lf, shade=shade)
        k = np.load(kept)
        wv, wf, lv, lf, shade = (k[a] for a in ('wv', 'wf', 'lv', 'lf', 'shade'))
        print('tree', i, 'leaves', len(lf), flush=True)
        kinds.append((mesh(f'wood{i}', wv, wf, bark, True, False),
                      mesh(f'leaf{i}', lv, lf, leaf_material(a, b, f'leaf{i}'), False, False, dict(shade=shade))))

    def plant(kind, x, y, s, hazy=False):
        turn = rng.uniform(0, 2 * math.pi)
        for part in kinds[kind]:
            o = bpy.data.objects.new('t', part.data)
            o.location = (x, y, ground(x, y) - .05)
            o.rotation_euler = (0, 0, turn)
            o.scale = (s, s, s * rng.uniform(.95, 1.12))
            C.objects.link(o)

    # Both sides, open here and there.
    for side, rows in ((-1, ((16.5, 9), (23, 8), (31, 9))), (1, ((18, 10.5), (25, 9), (33, 9)))):
        for d, gap in rows:
            y = 14 + rng.uniform(0, 6)
            while y < 112:
                if rng.random() < .86:
                    k = int(rng.choice([0, 1, 2, 3, 4], p=[.3, .24, .2, .12, .14]))
                    plant(k, side * (d + rng.uniform(-1.6, 1.6)), y, rng.uniform(.82, 1.15))
                y += gap * rng.uniform(.6, 1.25)
    # Behind the bank.
    for row in range(3):
        x = -52
        while x < 52:
            k = int(rng.choice([0, 1, 2, 3], p=[.34, .32, .18, .16]))
            plant(k, x, 111 + row * 7 + rng.uniform(-1.5, 1.5), rng.uniform(.85, 1.25))
            x += rng.uniform(4.2, 7.5)
    for _ in range(46):
        x = rng.uniform(-45, 45)
        plant(4, x, 107 + rng.uniform(0, 4), rng.uniform(.5, .95))
    # Undergrowth further in, so that it is dark between the trunks.
    for row in range(3):
        x = -62
        while x < 62:
            plant(4, x, 126 + row * 5 + rng.uniform(-1, 1), rng.uniform(1.1, 1.5))
            x += rng.uniform(2, 3.1)


def hills(rng):
    n = Nodes('hill')
    at = n.add('TexCoord').outputs['Object']
    r = n.noise(at, .02, 8, .7)
    c = n.mix(n.smooth(r, .4, .6), lin('#3d5430'), lin('#6c7a45'))
    far = n.add('CameraData').outputs['View Distance']
    haze = n.smooth(far, 250, 2600, .25, .93)
    s = n.add('MixShader', i0=haze, i1=n.add('BsdfDiffuse', i0=c),
              i2=n.add('Emission', Color=(.42, .58, .80, 1), Strength=.62))
    mat = n.out(s)
    for dist, tall, seed in ((520, 42, 3), (950, 110, 8), (1700, 260, 5)):
        g = 220
        v, f = [], []
        for i in range(g):
            a = math.radians(-62 + 124 * i / (g - 1))
            h = 0
            for k in range(1, 9):
                h += math.sin(a * k * 3.1 * 1.37 + seed * k * 1.9) / k ** 1.15
            h = tall * (.55 + .28 * h)
            for z, dd in ((-20, 0), (h * .6, dist * .06), (h, dist * .1)):
                v.append((math.sin(a) * (dist + dd), math.cos(a) * (dist + dd), z))
        for i in range(g - 1):
            for k in range(2):
                f.append((i * 3 + k, i * 3 + 3 + k, i * 3 + 4 + k, i * 3 + 1 + k))
        mesh('hill', v, f, mat, True)


# ---------------------------------------------------------------- light

def sky(strength=1.0, picture=None):
    w = bpy.data.worlds.new('w')
    bpy.context.scene.world = w
    w.use_nodes = True
    n = Nodes('w', w.node_tree)
    t = n.add('TexSky')
    t.sky_type = 'MULTIPLE_SCATTERING' if 'MULTIPLE_SCATTERING' in t.bl_rna.properties['sky_type'].enum_items else 'NISHITA'
    t.sun_disc = False
    t.sun_elevation = SUN[0]
    t.sun_rotation = SUN[1]
    t.altitude = 200
    t.air_density = 1.0
    color = t.outputs[0]
    b = n.add('Background', Color=color, Strength=strength)
    if picture:
        d = n.add('SeparateXYZ', i0=n.add('TexCoord').outputs['Generated'])
        x, y, z = d.outputs
        deg = 180 / math.pi
        u = n.math('MULTIPLY_ADD', n.math('ARCTAN2', x, y), deg / 130, .5)
        v = n.math('MULTIPLY_ADD', n.math('ARCSINE', z), deg / 66, 4 / 66)
        im = n.add('TexImage', Vector=n.add('CombineXYZ', i0=u, i1=v).outputs[0], _extension='EXTEND')
        im.image = bpy.data.images.load(picture)
        seen = n.add('Background', Color=im.outputs[0], Strength=1.25)
        b = n.add('MixShader', i0=n.add('LightPath').outputs['Is Camera Ray'], i1=b, i2=seen)
    n.add('OutputWorld', Surface=b)
    return n, t, b


def sun(power):
    l = bpy.data.lights.new('sun', 'SUN')
    l.energy, l.angle, l.color = power, math.radians(.9), (1, .9, .76)
    o = bpy.data.objects.new('sun', l)
    h, a = SUN
    d = Vector((math.sin(a) * math.cos(h), math.cos(a) * math.cos(h), math.sin(h)))
    o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    C.objects.link(o)


def camera(at, look, fov, w, h):
    s = bpy.context.scene
    c = bpy.data.cameras.new('c')
    c.sensor_fit = 'VERTICAL'
    c.angle = math.radians(fov)
    c.clip_start, c.clip_end = .02, 6000
    o = bpy.data.objects.new('c', c)
    o.location = at
    o.rotation_euler = (Vector(look) - Vector(at)).to_track_quat('-Z', 'Y').to_euler()
    C.objects.link(o)
    s.camera = o
    s.render.resolution_x, s.render.resolution_y = w, h
    return o


def shoot(path, samples):
    s = bpy.context.scene
    s.cycles.samples = samples
    s.render.image_settings.file_format = 'PNG'
    s.render.filepath = path
    bpy.ops.render.render(write_still=True)


def build(seed=7):
    rng = np.random.default_rng(seed)
    start()
    lawn(rng)
    fence(rng, timber_material())
    boards(bpy.data.materials['timber'])
    grove(rng)
    hills(rng)
    sky(SKY, os.environ.get('CLOUDS'))
    sun(SUNLIGHT)


if __name__ == '__main__':
    import time
    t = time.time()
    build()
    print('built', time.time() - t, flush=True)
    camera((0, 0, 1.62), (0, 60, 1.3), 62, 480, 800)
    bpy.context.scene.view_settings.exposure = float(os.environ.get('EXPO', .5))
    shoot(sys.argv[1], int(sys.argv[2]))
    print('done', time.time() - t)
