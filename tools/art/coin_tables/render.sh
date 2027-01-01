#!/usr/bin/env bash
# Makes the pictures of the coin tables and the games' cards in
# packages/design_system/assets/tables.
#
#     tools/art/coin_tables/render.sh [name ...]
#
# Without names it makes them all. Needs Flutter, Playwright for Node, and
# `pip install bpy pillow`.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../../.." && pwd)"
python="${PYTHON:-python3}"
work="$(mktemp -d)"
snakes="$root/packages/game_render/test/table_art_test.dart"
trap 'rm -rf "$work" "$snakes"' EXIT

mkdir "$work/pages"
"$python" "$here/boards.py" "$work/pages"
node "$here/shoot.js" "$work/pages" 400 400 "$work/board_"
"$python" "$here/../sign_in/ludo_board.py" "$root/packages/design_system/assets/looks" "$work/board_ludo.png"
cp "$here/../sign_in/snakes_board.dart" "$snakes"
(cd "$root/packages/game_render" && SNAKES_PNG="$work/board_snakes.png" flutter test "$snakes")

names=("$@")
[ ${#names[@]} -gt 0 ] || names=(double_six snakes carrom kat ludo tic_tac_toe rung call_break bluff free cafe harbour lantern
  marble velvet skyline sapphire emerald golden diamond royal emperor)
for name in "${names[@]}"; do
  "$python" "$here/table.py" "$name" 40 760 "$work"
done
"$python" "$here/scenes.py" "$work"
node "$here/shoot.js" "$work" 346 410 "$work/card_"
"$python" - "$work" "$root/packages/design_system/assets/tables" "${names[@]}" <<'PY'
import pathlib
import sys

from PIL import Image

work, out = map(pathlib.Path, sys.argv[1:3])
out.mkdir(exist_ok=True)
for name in sys.argv[3:]:
    file = out / f"{name}.webp"
    with Image.open(work / f"card_{name}.png") as picture:
        picture.convert("RGB").resize((780, 924), Image.LANCZOS).save(file, quality=80, method=6)
    print(file.name, file.stat().st_size // 1024, "KB")
PY
