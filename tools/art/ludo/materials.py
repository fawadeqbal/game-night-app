"""What the Ludo board and its pieces are made of."""

import os

import bpy
import numpy as np
from PIL import Image

TEX = os.path.join(os.path.dirname(os.path.abspath(__file__)), "build")


def lin(h, a=1):
    v = [int(h[i : i + 2], 16) / 255 for i in (1, 3, 5)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in v] + [
        a
    ]


# ---------- materials
class N:
    def __init__(s, name):
        s.m = bpy.data.materials.new(name)
        s.m.use_nodes = True
        s.t = s.m.node_tree
        s.b = next(n for n in s.t.nodes if n.type == "BSDF_PRINCIPLED")

    def n(s, kind, **kw):
        n = s.t.nodes.new("ShaderNode" + kind)
        for k, v in kw.items():
            if k.startswith("_"):
                setattr(n, k[1:], v)
            else:
                n.inputs[k.replace("__", " ")].default_value = v
        return n

    def l(s, a, b):
        s.t.links.new(a, b)

    def set(s, **kw):
        for k, v in kw.items():
            s.b.inputs[k.replace("__", " ")].default_value = v
        return s

    def ramp(s, fac, stops):
        r = s.n("ValToRGB")
        e = r.color_ramp.elements
        while len(e) < len(stops):
            e.new(0.5)
        for q, (p, c) in zip(e, stops):
            q.position = p
            q.color = c if not isinstance(c, str) else lin(c)
        s.l(fac, r.inputs[0])
        return r.outputs[0]

    def coord(s, scale, rnd=True, rotz=0, world=False):
        if world:
            src = s.n("NewGeometry").outputs["Position"]
        else:
            src = s.n("TexCoord").outputs["Object"]
        mp = s.n("Mapping")
        mp.inputs["Scale"].default_value = scale
        mp.inputs["Rotation"].default_value = (0, 0, rotz)
        s.l(src, mp.inputs["Vector"])
        if rnd:
            r = s.n("ObjectInfo").outputs["Random"]
            m = s.n("Math", _operation="MULTIPLY")
            m.inputs[1].default_value = 137
            s.l(r, m.inputs[0])
            c = s.n("CombineXYZ")
            [s.l(m.outputs[0], c.inputs[i]) for i in range(3)]
            s.l(c.outputs[0], mp.inputs["Location"])
        return mp.outputs[0]

    def bump(s, h, strength, dist=0.02):
        b = s.n("Bump", Strength=strength, Distance=dist)
        s.l(h, b.inputs["Height"])
        s.l(b.outputs[0], s.b.inputs["Normal"])

    def mix(s, f, a, b, mode="MIX"):
        m = s.n("MixRGB", _blend_type=mode)
        for i, q in enumerate((f, a, b)):
            if hasattr(q, "links"):
                s.l(q, m.inputs[i])
            else:
                m.inputs[i].default_value = lin(q) if isinstance(q, str) else q
        return m.outputs[0]


def wood(
    name, tones, grain=1.0, coat=0.5, rough=0.38, paint=None, along="X", bump=0.12
):
    m = N(name)
    k = 1.1 * grain
    sc = (k * 0.22, k * 2.6, k * 2.6) if along == "X" else (k * 2.6, k * 0.22, k * 2.6)
    v = m.coord(sc)
    big = m.n("TexNoise", Scale=1.0, Detail=6, Roughness=0.6, Distortion=1.1)
    m.l(v, big.inputs["Vector"])
    w = m.n(
        "TexWave",
        _bands_direction="Y" if along == "X" else "X",
        Scale=0.16,
        Distortion=9,
        Detail=4,
    )
    w.inputs["Detail Scale"].default_value = 0.7
    m.l(v, w.inputs["Vector"])
    f = m.mix(0.22, big.outputs[0], w.outputs[0])
    col = m.ramp(f, [(0.3, tones[0]), (0.5, tones[1]), (0.68, tones[2])])
    v2 = m.coord(tuple(c * 13 for c in sc))
    pore = m.n("TexNoise", Scale=1.6, Detail=3, Roughness=0.6)
    m.l(v2, pore.inputs["Vector"])
    pr = m.ramp(pore.outputs[0], [(0.36, (0.45, 0.4, 0.36, 1)), (0.52, (1, 1, 1, 1))])
    col = m.mix(0.55, col, pr, "MULTIPLY")
    if paint:  # stained and lacquered: the grain still shows
        g = m.ramp(f, [(0.3, (0.72, 0.72, 0.72, 1)), (0.68, (1.06, 1.06, 1.06, 1))])
        g = m.mix(0.3, g, pr, "MULTIPLY")
        col = m.mix(1, paint, g, "MULTIPLY")
    r = m.n("ObjectInfo").outputs["Random"]
    hv = m.n("HueSaturation")
    mr = m.n("MapRange")
    m.l(r, mr.inputs[0])
    mr.inputs[3].default_value = 0.86 if not paint else 0.95
    mr.inputs[4].default_value = 1.1 if not paint else 1.05
    m.l(mr.outputs[0], hv.inputs["Value"])
    m.l(col, hv.inputs["Color"])
    m.l(hv.outputs[0], m.b.inputs["Base Color"])
    m.bump(pore.outputs[0], bump, 0.012)
    return m.set(Roughness=rough, Coat__Weight=coat, Coat__Roughness=0.12).m


def metal(name="brass", c="#d9a441", rough=0.24):
    m = N(name)
    v = m.coord((1, 1, 1))
    n = m.n("TexNoise", Scale=9, Detail=4)
    m.l(v, n.inputs["Vector"])
    m.l(
        m.ramp(
            n.outputs[0],
            [(0.3, (rough - 0.06,) * 3 + (1,)), (0.7, (rough + 0.12,) * 3 + (1,))],
        ),
        m.b.inputs["Roughness"],
    )
    return m.set(Base__Color=lin(c), Metallic=1).m


def gloss(name, c, rough=0.16, sss=0.0, coat=1):
    m = N(name)
    m.set(
        Base__Color=lin(c),
        Roughness=rough + 0.12,
        Coat__Weight=coat,
        Coat__Roughness=0.05,
    )
    if sss:
        m.set(
            Subsurface__Weight=sss,
            Subsurface__Radius=(0.12, 0.06, 0.04),
            Subsurface__Scale=0.4,
        )
    return m.m


def glow(name, c, k):
    m = N(name)
    return m.set(Base__Color=lin(c), Emission__Color=lin(c), Emission__Strength=k).m


def marble(name, a, b, vein, veins2=None, gold=False, scale=1.0, rnd=True, tint=None):
    m = N(name)
    v = m.coord((scale,) * 3, rnd)
    cl = m.n("TexNoise", Scale=0.7, Detail=7, Roughness=0.6, Distortion=0.8)
    m.l(v, cl.inputs["Vector"])
    col = m.ramp(cl.outputs[0], [(0.3, a), (0.7, b)])
    metal_f = None
    for i, (c, sc, w) in enumerate(vein):
        n = m.n("TexNoise", Scale=sc, Detail=4, Roughness=0.5, Distortion=1.1)
        mp = m.n("Mapping")
        mp.inputs["Location"].default_value = (i * 9 + 3, i * 5, 2)
        m.l(v, mp.inputs[0])
        m.l(mp.outputs[0], n.inputs["Vector"])
        d = m.n("Math", _operation="SUBTRACT")
        d.inputs[1].default_value = 0.5
        m.l(n.outputs[0], d.inputs[0])
        ab = m.n("Math", _operation="ABSOLUTE")
        m.l(d.outputs[0], ab.inputs[0])
        line = m.ramp(ab.outputs[0], [(0, (1, 1, 1, 1)), (w, (0, 0, 0, 1))])
        k = m.n("TexNoise", Scale=sc * 0.8, Detail=1)
        m.l(mp.outputs[0], k.inputs["Vector"])
        line = m.mix(
            1,
            line,
            m.ramp(k.outputs[0], [(0.42, (0.05, 0.05, 0.05, 1)), (0.62, (1, 1, 1, 1))]),
            "MULTIPLY",
        )
        col = m.mix(line, col, c)
        if gold and i == 0:
            metal_f = line
    if metal_f:
        m.l(metal_f, m.b.inputs["Metallic"])
    m.l(col, m.b.inputs["Base Color"])
    return m.set(
        Roughness=0.22, Coat__Weight=0.6, Coat__Roughness=0.05, Subsurface__Weight=0
    ).m


def gold_in(file):
    """Where a picture is painted gold it shines like metal: white in here."""
    path = f"{TEX}/{file}_gold.png"
    with Image.open(f"{TEX}/{file}.png") as picture:
        r, g, b = (np.asarray(c, int) for c in picture.convert("RGB").split())
    is_gold = (r > 150) & (r - b > 70) & (g - b > 30) & (abs(r - g - 52) < 38)
    Image.fromarray((is_gold * 255).astype("uint8")).save(path)
    return path


def image(name, file, size, center=(0, 0), rough=0.3, coat=0.8, gold=False):
    # a flat picture laid over [size] units round [center], from above
    m = N(name)
    v = m.coord((1 / size, 1 / size, 1), rnd=False, world=True)
    mp = m.n("Mapping")
    mp.inputs["Location"].default_value = (
        0.5 - center[0] / size,
        0.5 - center[1] / size,
        0,
    )
    m.l(v, mp.inputs[0])
    t = m.n("TexImage", _extension="EXTEND", _interpolation="Cubic")
    t.image = bpy.data.images.load(f"{TEX}/{file}.png")
    m.l(mp.outputs[0], t.inputs[0])
    m.l(t.outputs[0], m.b.inputs["Base Color"])
    if gold:
        g = m.n("TexImage", _extension="EXTEND")
        g.image = bpy.data.images.load(gold_in(file))
        g.image.colorspace_settings.name = "Non-Color"
        m.l(mp.outputs[0], g.inputs[0])
        m.l(g.outputs[0], m.b.inputs["Metallic"])
    return m.set(Roughness=rough, Coat__Weight=coat, Coat__Roughness=0.08).m
