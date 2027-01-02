"""The pictures of the range that the app moves its camera through, each with
how far away everything in it is.

    python plates.py <folder> <name> ...     names as in PLATES
"""

import os
import struct
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy
import numpy as np
from mathutils import Vector

import range as R

EYE = 1.62
# name: (how far down the range, height of the view in degrees, width and height in pixels, samples)
PLATES = {'near': (0, 62, 1440, 1800, 72), 'far': (0, 20, 1200, 1500, 72)}
for _y in (7, 15, 24, 34, 44, 54, 64, 74, 84):
    PLATES[f'at{_y}'] = (_y, 62, 840, 1050, 56)
GRID = (32, 40)


def distances(fov, w, h):
    """One over the distance along the view, on a grid of corners."""
    s = bpy.context.scene
    deps = bpy.context.evaluated_depsgraph_get()
    at = s.camera.location.copy()
    t = np.tan(np.radians(fov / 2))
    cols, rows = GRID
    out = np.zeros((rows + 1, cols + 1))
    for j in range(rows + 1):
        for i in range(cols + 1):
            d = Vector(((2 * i / cols - 1) * t * w / h, 1, (1 - 2 * j / rows) * t))
            hit, p, *_ = s.ray_cast(deps, at, d.normalized())
            out[j, i] = 1 / max(.5, p.y - at.y) if hit else 0
    return out


if __name__ == '__main__':
    folder, names = sys.argv[1], sys.argv[2:]
    small = float(os.environ.get('SCALE', 1))
    R.build()
    bpy.context.scene.view_settings.exposure = .5
    for name in names:
        t = time.time()
        y, fov, w, h, n = PLATES[name]
        R.camera((0, y, EYE), (0, y + 10, EYE), fov, int(w * small), int(h * small))
        d = distances(fov, w, h)
        np.save(f'{folder}/{name}.npy', d)
        R.shoot(f'{folder}/{name}.png', int(n * small))
        print(name, round(time.time() - t), 's', flush=True)
