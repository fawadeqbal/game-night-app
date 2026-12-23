"""Renders the pictures of the Ludo board into packages/design_system/assets/looks.

    python tools/art/ludo/render.py board <look>
    python tools/art/ludo/render.py pieces

<look> is classic, onyx, mughal or truck. Needs `pip install bpy pillow`.

Everything is seen from straight above, so the board is flat and easy to read,
but it is wood, stone and paint in a soft light. The board is empty: the app
puts the pieces and their shadows on it.
"""

import os
import sys
import tempfile

import bpy
import numpy as np
from mathutils import Vector
from PIL import Image

bpy.ops.wm.read_factory_settings(use_empty=True)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from board import HALF, board, piece
from materials import gloss
from shapes import obj, prism, rrect

OUT = os.path.join(HERE, "../../../packages/design_system/assets/looks")
SCENE = bpy.context.scene

# How wide a picture is, in squares.
BOARD = 17.5
PIECE = 1.4


def area(loc, size, energy, colour):
    light = bpy.data.lights.new("light", "AREA")
    light.energy, light.size, light.color = energy, size, colour
    o = bpy.data.objects.new("light", light)
    SCENE.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = (-Vector(loc)).to_track_quat("-Z", "Y").to_euler()


def look(width, dots):
    """The camera above [width] squares, with [dots] pixels to each."""
    cam = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    SCENE.collection.objects.link(cam)
    SCENE.camera = cam
    cam.location = (0, 0, 50)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = width
    SCENE.render.resolution_x = SCENE.render.resolution_y = round(width * dots)


def shoot(samples):
    with tempfile.TemporaryDirectory() as folder:
        path = os.path.join(folder, "shot.png")
        SCENE.cycles.samples = samples
        SCENE.render.filepath = path
        bpy.ops.render.render(write_still=True)
        with Image.open(path) as shot:
            return shot.convert("RGBA")


def catcher(z):
    """Shows nothing but the shadows on it."""
    o = obj("table", prism(rrect(60, 1), z - 0.1, z), gloss("table", "#6b1626"))
    o.is_shadow_catcher = True


def save(picture, name, quality=86):
    path = os.path.join(OUT, f"{name}.webp")
    picture.save(path, quality=quality, alpha_quality=90, method=6)
    print(name, picture.size, os.path.getsize(path) // 1024, "KB")


def fade(picture, rim):
    """Lets the shadow end softly: its picture is [rim] dots wider than the
    board on every side."""
    alpha = np.asarray(picture.getchannel("A"), float)
    at = np.arange(alpha.shape[0])
    share = np.clip((np.minimum(at, at[::-1]) + 0.5) / rim, 0, 1)
    share = share * share * (3 - 2 * share)
    alpha = alpha * np.minimum.outer(share, share)
    picture.putalpha(Image.fromarray(alpha.round().astype("uint8")))
    return picture


def shoot_board(theme):
    board(theme)
    catcher(-0.4)
    look(BOARD, 68)
    save(fade(shoot(160), (BOARD / 2 - HALF) * 68), f"{theme}_ludo")


def shoot_pieces():
    look(PIECE, 110)
    shots = []
    for corner in range(4):
        parts = piece(corner)
        shots.append(shoot(200))
        for part in parts:
            part.hide_render = True
    size = shots[0].width
    row = Image.new("RGBA", (size * 4, size))
    for at, shot in enumerate(shots):
        row.paste(shot, (at * size, 0))
    save(row, "ludo_pieces", 92)
    for part in piece(0):
        part.visible_camera = False
    catcher(0)
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    dark = shoot(200).getchannel("A")
    # Nothing is left at the sides, where the picture ends.
    shadow.putalpha(dark.point(lambda a: max(0, a - 12) * 255 // 243))
    save(shadow, "ludo_shadow", 60)


def main():
    world = bpy.data.worlds.new("world")
    SCENE.world = world
    world.use_nodes = True
    sky = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    sky.inputs[0].default_value = (1, 0.97, 0.93, 1)
    sky.inputs[1].default_value = 0.45
    area((-12, 13, 16), 5, 4600, (1, 0.95, 0.88))
    area((13, -9, 18), 14, 1400, (0.88, 0.93, 1))
    render = SCENE.render
    render.engine = "CYCLES"
    cycles = SCENE.cycles
    cycles.use_denoising = True
    cycles.denoiser = "OPENIMAGEDENOISE"
    cycles.use_adaptive_sampling = True
    cycles.adaptive_threshold = 0.02
    cycles.max_bounces = 6
    render.film_transparent = True
    render.image_settings.file_format = "PNG"
    render.image_settings.color_mode = "RGBA"
    SCENE.view_settings.view_transform = "Khronos PBR Neutral"
    if sys.argv[1] == "pieces":
        shoot_pieces()
    else:
        shoot_board(sys.argv[2])


main()
