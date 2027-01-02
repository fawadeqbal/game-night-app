"""The bow from nothing to full draw, and once the arrow has gone, as the
archer sees it with the sight's ring in the middle.

    python bow_frames.py <folder> <number> ...     0 to STEPS is the draw, 'gone' is after
"""

import json
import math
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy

import bow as B
import range as R

STEPS = 18
# What is in the picture: right, down and up of the ring, for a thing one away.
WIDE, DOWN, UP = .40, .68, .95
# Pixels for that one.
SHARP = float(os.environ.get('SHARP', 1600))


def shoot(folder, name, samples):
    gone = name == 'gone'
    q = 0 if gone else int(name) / STEPS
    draw = B.BRACE + (B.FULL - B.BRACE) * q
    B.scene(draw, not gone, not gone)
    R.sky(R.SKY)
    R.sun(R.SUNLIGHT)
    s = bpy.context.scene
    s.render.film_transparent = True
    s.view_settings.exposure = .5
    half = max(DOWN, UP)
    # It leans back a little while the string comes.
    eye = (B.EYE[0], B.EYE[1] - .05 * q, B.EYE[2])
    R.camera(eye, B.SIGHT, math.degrees(2 * math.atan(half)), round(2 * WIDE * SHARP), round(2 * half * SHARP))
    s.render.use_border = s.render.use_crop_to_border = True
    s.render.border_min_y, s.render.border_max_y = .5 - DOWN / half / 2, .5 + UP / half / 2
    s.render.border_min_x, s.render.border_max_x = 0, 1
    R.shoot(f'{folder}/bow_{name if gone else name.zfill(2)}.png', samples)


if __name__ == '__main__':
    for n in sys.argv[2:]:
        t = time.time()
        shoot(sys.argv[1], n, int(os.environ.get('SAMPLES', 64)))
        print(n, round(time.time() - t), 's', flush=True)
