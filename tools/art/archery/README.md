# The pictures of the archery range

Everything here is modelled and lit by these scripts and rendered with Cycles, through Blender's own Python package (`pip install bpy==5.3.1 scipy pillow`). Nothing is a photo and nothing is downloaded, except for the hands: they are cut out of the base body of [MakeHuman](https://github.com/makehumancommunity/makehuman), whose assets are CC0. The digits on the distance boards are in the font that comes with Blender.

| Script | What it makes |
| --- | --- |
| `clouds.py` | The sky: clouds lit by the same sun |
| `plates.py` | The range from the line and from places down it, each with how far away everything in it is |
| `bow_frames.py` | The bow and the archer's arms, from nothing to full draw |
| `target.py` | The target on its stand, with the small face (`RADIUS=.30`) or the large one (`RADIUS=.61`) |
| `pack.py` | Everything above as the small files in `packages/game_render/assets/archery` |

`range.py`, `trees.py`, `bow.py` and `arm.py` hold the models. In the order they go:

```
python clouds.py sky.exr 96 4096
CLOUDS=sky.exr python plates.py out far near at7 at15 at24 at34 at44 at54 at64 at74 at84
MAKEHUMAN=…/makehuman/makehuman/data python bow_frames.py out $(seq 0 18) gone
RADIUS=.30 python target.py out/target_small.png 96 1700
RADIUS=.61 python target.py out/target_large.png 96 1300
python pack.py out ../../../packages/game_render/assets/archery
```

It all takes about an hour on four cores. The arrows, the flag and every shadow that moves are drawn by the app itself (`packages/game_render/lib/src/archery`).

The sounds of the string and of the arrow are made by `tools/sounds/make_sounds.py`, like all the others.
