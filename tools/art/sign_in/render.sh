#!/usr/bin/env bash
# Draws the boards of the sign-in page into packages/design_system/assets/sign_in.
#
#   bash tools/art/sign_in/render.sh
#
# Needs Flutter, Python with Pillow, and Node with Playwright.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../../.." && pwd)
looks=$root/packages/design_system/assets/looks
work=$(mktemp -d)
test_file=$root/packages/game_render/test/sign_in_art_test.dart
trap 'rm -rf "$work" "$test_file"' EXIT

cp "$here/snakes_board.dart" "$test_file"
(cd "$root/packages/game_render" && SNAKES_PNG=$work/snakes.png flutter test "$test_file")
python3 "$here/ludo_board.py" "$looks" "$work/ludo.png"
python3 -c "from PIL import Image; import sys
Image.open(sys.argv[1]).save(sys.argv[2])" "$looks/mughal_carrom.webp" "$work/carrom.png"
node "$here/boards.js" "$work"
python3 -c "from PIL import Image; import sys
Image.open(sys.argv[1]).save(sys.argv[2], quality=86, method=6)" \
  "$work/boards.png" "$root/packages/design_system/assets/sign_in/boards.webp"
