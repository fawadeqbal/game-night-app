"""Packs the finished pictures for the app.

    python pack.py <folder with the pictures> <packages/game_render/assets/archery>
"""

import json
import pathlib
import sys

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, str(pathlib.Path(__file__).parent))
from bow_frames import UP, WIDE
from plates import PLATES

src, out = map(pathlib.Path, sys.argv[1:3])
out.mkdir(parents=True, exist_ok=True)
info = {}


def calm(d):
    """Without the ragged edges of leaves: what stands over the lawn gets the
    middle of what is round it."""
    rows, cols = d.shape
    e = d.copy()
    top = rows // 2
    for j in range(top):
        for i in range(cols):
            e[j, i] = np.median(d[max(0, j - 1):j + 2, max(0, i - 1):i + 2])
    return e


def finer(d, rows=60):
    """One over the distance is straight along every flat thing, so places in
    between are plain averages."""
    at = np.linspace(0, d.shape[0] - 1, rows + 1)
    lo = np.minimum(at.astype(int), d.shape[0] - 2)
    f = (at - lo)[:, None]
    return d[lo] * (1 - f) + d[lo + 1] * f


# A sunny day is a little lighter than the pictures come out.
LIGHT = [round(255 * (i / 255) ** .9) for i in range(256)] * 3


def grown(im):
    """The grass round the feet of a stand thins out to its sides and its foot,
    and the feet end in it."""
    a = np.asarray(im).astype(float)
    h, w = a.shape[:2]
    high, low, wide = 2.19, -.06, 1.8
    y, x = np.mgrid[0:h, 0:w]
    z = high - (y + .5) / h * (high - low)
    x = ((x + .5) / w - .5) * wide
    off = np.minimum(abs(x - .6), abs(x + .6))
    side = 1 - np.clip((off - .045) / .13, 0, 1) ** 1.4
    foot = np.clip((z + .025) / .035, 0, 1)
    f = np.where(z < .12, np.where(off < .045, foot, side * foot), 1)
    a[..., 3] *= f
    return Image.fromarray(a.round().astype('uint8'), 'RGBA')


plates = []
depths = []
for name, (along, fov, w, h, _) in PLATES.items():
    if not (src / f'{name}.png').exists():
        print('missing', name)
        continue
    im = Image.open(src / f'{name}.png').convert('RGB').point(LIGHT)
    quality = 74
    if fov < 30:
        # Out of focus behind the target, as through a real eye.
        im = im.filter(ImageFilter.GaussianBlur(im.height / 620))
    elif name != 'near':
        quality = 62
    im.save(out / f'{name}.webp', quality=quality, method=6)
    if fov >= 30:
        # The same out of focus, for when the target fills the screen.
        small = im.resize((round(320 * im.width / im.height), 320), Image.LANCZOS)
        small.filter(ImageFilter.GaussianBlur(3.2)).save(out / f'{name}_soft.webp', quality=70, method=6)
    d = finer(calm(np.load(src / f'{name}.npy')))
    depths.append(np.round(np.sqrt(np.clip(d, 0, 2) / 2) * 65535).astype('<u2'))
    plates.append(dict(name=name, along=along, view=fov))
(out / 'nearness.bin').write_bytes(np.stack(depths).tobytes())
def box_of(a):
    ys, xs = np.nonzero(a)
    return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1


def halves(a):
    """The limb over the hands is narrow, and the arms are wide. In two pieces
    they take less than half of the memory."""
    def size(box):
        return (box[2] - box[0]) * (box[3] - box[1])

    def cut(at):
        low = box_of(a[at - 1:])
        return box_of(a[:at + 1]), (low[0], low[1] + at - 1, low[2], low[3] + at - 1)

    first, last = box_of(a)[1::2]
    return min((cut(at) for at in range(first + 60, last - 60, 20)), key=lambda two: sum(map(size, two)))


bows = []
for f in sorted(src.glob('bow_*.png')):
    im = Image.open(f)
    # While the string moves nobody sees how sharp it is.
    if f.stem not in ('bow_00', 'bow_18', 'bow_gone'):
        im = im.resize((848, round(848 * im.height / im.width)), Image.LANCZOS)
    # Only where something is, with its place round the ring of the sight for a
    # thing one away.
    one = im.width / (2 * WIDE)
    parts = []
    for k, (left, top, right, bottom) in enumerate(halves(np.asarray(im.getchannel('A')) > 6)):
        name = f'{f.stem}_{"ab"[k]}'
        im.crop((left, top, right, bottom)).save(out / f'{name}.webp', quality=80, alpha_quality=88, method=6)
        parts.append(dict(name=name, at=[round(float(v), 5) for v in (
            left / one - WIDE, top / one - UP, right / one - WIDE, bottom / one - UP)]))
    bows.append(parts)
for f in sorted(src.glob('target_*.png')):
    # The straw has so much in it that less will do.
    grown(Image.open(f)).save(out / f'{f.stem}.webp', quality=62, alpha_quality=88, method=6)
(out / 'archery.json').write_text(json.dumps(dict(plates=plates, bow=bows), separators=(',', ':')) + '\n')
total = 0
for f in sorted(out.iterdir()):
    total += f.stat().st_size
    print(f'{f.name:22}{f.stat().st_size // 1024:6} KB')
print('all', total // 1024, 'KB')
