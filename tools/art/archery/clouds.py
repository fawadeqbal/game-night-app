"""The sky over the range: real scattering air with heaps of cloud, once for
all pictures, as seen from the ground. Saved with its full range of light."""

import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import range as R

WIDE, LOW, HIGH = 130, -4, 62  # degrees


def build():
    s = R.start()
    n = R.Nodes('cloud')
    at = n.add('NewGeometry').outputs['Position']
    xyz = n.add('SeparateXYZ', i0=at)
    z = xyz.outputs[2]
    warp = n.add('TexNoise', Vector=at, Scale=.0016, Detail=2.0)
    moved = n.add('VectorMath', _operation='MULTIPLY_ADD', i0=warp.outputs[1], i1=(200, 200, 90), i2=at).outputs[0]
    heap = n.noise(n.add('Mapping', i0=moved, Location=(float(os.environ.get('CX', 400)), float(os.environ.get('CY', 900)), 0), Scale=(1, 1, 1.25)).outputs[0], float(os.environ.get('SC', .0021)), 10, .6)
    base = n.smooth(z, 900, 960)
    top = n.smooth(z, 980, 1500, 0, .34)
    d = n.math('SUBTRACT', heap, n.math('ADD', float(os.environ.get('CUT', .55)), top))
    d = n.math('MULTIPLY', n.math('MULTIPLY', d, 14.0, clamp=True), base)
    v = n.add('VolumePrincipled', Color=(1, 1, 1, 1), Density=n.math('MULTIPLY', d, .016), Anisotropy=.35)
    n.add('OutputMaterial', Volume=v)
    o = R.box((-7000, 300, 890), (7000, 9000, 1900), n.mat, 0)
    w, t, b = R.sky(R.SKY)
    R.sun(R.SUNLIGHT * 1.15)
    c = bpy.data.cameras.new('c')
    c.type = 'PANO'
    c.panorama_type = 'EQUIRECTANGULAR'
    c.longitude_min, c.longitude_max = math.radians(-WIDE / 2), math.radians(WIDE / 2)
    c.latitude_min, c.latitude_max = math.radians(LOW), math.radians(HIGH)
    c.clip_end = 20000
    o = bpy.data.objects.new('c', c)
    o.location = (0, 0, 1.6)
    o.rotation_euler = (math.pi / 2, 0, 0)
    R.C.objects.link(o)
    s.camera = o
    s.cycles.volume_bounces = 14
    s.cycles.max_bounces = 16
    return s


if __name__ == '__main__':
    out, samples, wide = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    s = build()
    s.render.resolution_x, s.render.resolution_y = wide, int(wide * (HIGH - LOW) / WIDE)
    s.cycles.samples = samples
    s.render.image_settings.file_format = 'OPEN_EXR'
    s.render.filepath = out
    s.view_settings.exposure = float(os.environ.get('EXPO', .5))
    bpy.ops.render.render(write_still=True)
    s.render.image_settings.file_format = 'PNG'
    bpy.data.images['Render Result'].save_render(out.replace('.exr', '.png'))
