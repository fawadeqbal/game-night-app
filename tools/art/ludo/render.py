"""Renders the pictures of the Ludo board into packages/design_system/assets/looks.

    node tools/art/ludo/textures.js
    python tools/art/ludo/render.py <what> [<look>]

<what> is board, pieces, shadow or die, and <look> classic, onyx, mughal or
truck. Needs `pip install bpy pillow`.

They are pictures because wood, stone and brass in a soft light are far more
than a phone can work out while a piece moves. The board is empty: the app puts
the pieces, their shadows and the die on it.
"""

import math
import os
import sys

import bpy
from mathutils import Quaternion, Vector
from PIL import Image

bpy.ops.wm.read_factory_settings(use_empty=True)
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from board import COLOURS, TAU, board, die, pawn
from materials import gloss, metal
from shapes import obj, prism, rrect

OUT = os.path.join(HERE, "../../../packages/design_system/assets/looks")
SCENE = bpy.context.scene

# The camera looks down at this angle, with parallel lines. LudoPlan in
# game_render counts on it.
TILT = math.radians(30)

# What a picture shows, in squares: how wide, how high, and how far up its
# middle is.
BOARD = (18, 17, -0.3)
PIECE = (1.2, 1.5, 0.3)
SHADOW = (2.4, 1.6, -0.3)
DIE = (1.75, 1.75, 0)

BIG = 1.18
"""How big a piece is next to a square."""

TUMBLES = 12


def area(loc, size, energy, colour, at=(0, 0, 0)):
    light = bpy.data.lights.new("light", "AREA")
    light.energy, light.size, light.color = energy, size, colour
    o = bpy.data.objects.new("light", light)
    SCENE.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()


def room():
    """The light a board lies in: a warm lamp on the left, the sky behind."""
    area((-13, 9, 17), 5, 5200, (1, 0.9, 0.76))
    area((14, -6, 15), 12, 900, (0.8, 0.88, 1))


def look(shows, dots):
    """The camera on [shows], with [dots] pixels to a square."""
    wide, high, up = shows
    cam = bpy.data.objects.new("camera", bpy.data.cameras.new("camera"))
    SCENE.collection.objects.link(cam)
    SCENE.camera = cam
    way = Vector((0, -math.sin(TILT), math.cos(TILT)))
    cam.location = Vector((0, math.cos(TILT), math.sin(TILT))) * up + way * 50
    cam.rotation_euler = (TILT, 0, 0)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(wide, high)
    render = SCENE.render
    render.resolution_x = round(wide * dots)
    render.resolution_y = round(high * dots)


def shoot(samples):
    path = os.path.join(HERE, "build", f"shot{os.getpid()}.png")
    SCENE.cycles.samples = samples
    SCENE.render.filepath = path
    bpy.ops.render.render(write_still=True)
    with Image.open(path) as shot:
        picture = shot.convert("RGBA")
    os.remove(path)
    return picture


def catcher(z):
    """Shows nothing but the shadows on it."""
    o = obj("table", prism(rrect(60, 1), z - 0.1, z), gloss("table", "#6b1626"))
    o.is_shadow_catcher = True


def row(pictures):
    wide, high = pictures[0].size
    sheet = Image.new("RGBA", (wide * len(pictures), high))
    for at, picture in enumerate(pictures):
        sheet.paste(picture, (at * wide, 0))
    return sheet


def save(picture, name, quality=84):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, f"{name}.webp")
    picture.save(path, quality=quality, alpha_quality=90, method=6)
    print(name, picture.size, os.path.getsize(path) // 1024, "KB")


def shoot_board(theme):
    room()
    board(theme)
    catcher(-0.45)
    look(BOARD, 66)
    save(shoot(220), f"{theme}_ludo")


def shoot_pieces(theme):
    room()
    look(PIECE, 110)
    brass = metal()
    shots = []
    for corner, colour in enumerate(COLOURS[theme]):
        body = gloss(f"piece{corner}", colour, 0.1, 0.12)
        parts = pawn(body, brass, 0, 0, 0, BIG)
        shots.append(shoot(200))
        for part in parts:
            part.hide_render = True
    save(row(shots), f"{theme}_ludo_pieces", 90)


def faded(shadow, floor=14, edge=0.3):
    """[shadow] with nothing left at its sides, where the picture ends."""

    def share(at, size):
        t = min(1, min(at + 0.5, size - at - 0.5) / (size * edge))
        return t * t * (3 - 2 * t)

    wide, high = shadow.size
    result = Image.new("L", shadow.size)
    for y in range(high):
        for x in range(wide):
            dark = max(0, shadow.getpixel((x, y)) - floor) * 255 / (255 - floor)
            result.putpixel((x, y), round(dark * share(x, wide) * share(y, high)))
    return result


def shoot_shadow():
    room()
    look(SHADOW, 60)
    for part in pawn(gloss("piece", "#808080"), metal(), 0, 0, 0, BIG):
        part.visible_camera = False
    catcher(0)
    shot = shoot(200)
    black = Image.new("RGBA", shot.size, (0, 0, 0, 0))
    black.putalpha(faded(shot.getchannel("A")))
    save(black, "classic_ludo_shadow", 60)


def shoot_die(theme):
    """The six numbers at rest, then the die as it turns through the air."""
    area((-3, 3, 3.5), 1.6, 260, (1, 0.93, 0.84))
    area((4, -2, 2.5), 3, 50, (0.85, 0.9, 1))
    look(DIE, 120)
    o = die(theme)
    half = math.pi
    tops = {
        1: Quaternion(),
        6: Quaternion((1, 0, 0), half),
        2: Quaternion((1, 0, 0), -half / 2),
        5: Quaternion((1, 0, 0), half / 2),
        3: Quaternion((0, 1, 0), -half / 2),
        4: Quaternion((0, 1, 0), half / 2),
    }
    lies = Quaternion((0, 0, 1), 0.3)
    shots = []
    for value in range(1, 7):
        o.rotation_quaternion = lies @ tops[value]
        shots.append(shoot(120))
    axis = Vector((1, 0.45, 0.35)).normalized()
    for at in range(TUMBLES):
        o.rotation_quaternion = Quaternion(axis, at * TAU / TUMBLES) @ lies
        shots.append(shoot(48))
    save(row(shots), f"{theme}_ludo_die", 86)


def main():
    what, theme = sys.argv[1], (sys.argv[2:] or [None])[0]
    world = bpy.data.worlds.new("world")
    SCENE.world = world
    world.use_nodes = True
    sky = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    sky.inputs[0].default_value = (1, 0.93, 0.86, 1)
    sky.inputs[1].default_value = 0.32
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
    shots = {"board": shoot_board, "pieces": shoot_pieces, "die": shoot_die}
    shoot_shadow() if what == "shadow" else shots[what](theme)


main()
