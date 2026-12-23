"""The game's own Ludo board with a game going on, for the sign-in picture:
`python3 ludo_board.py packages/design_system/assets/looks out.png`."""

import sys
from pathlib import Path

from PIL import Image

# By the measures of LudoPlan: a picture of 17.5 squares with a frame of 16.3.
PICTURE, FRAME = 17.5, 16.3
GREEN, YELLOW, BLUE, RED = range(4)
YARDS = {GREEN: (-4.5, 4.5), YELLOW: (-4.5, -4.5), BLUE: (4.5, -4.5), RED: (4.5, 4.5)}
WAITING = {GREEN: (0, 1, 3), YELLOW: (1, 2, 3), BLUE: (0, 1, 3), RED: (0, 1)}
# From the middle of the board, right and down.
PLAYING = [(GREEN, -1, 3), (YELLOW, -3, -1), (BLUE, 1, -4), (RED, 3, 1), (RED, 4, 0)]

looks, out = Path(sys.argv[1]), sys.argv[2]
board = Image.open(looks / 'classic_ludo.webp').convert('RGBA')
pieces = Image.open(looks / 'ludo_pieces.webp').convert('RGBA')
shadow = Image.open(looks / 'ludo_shadow.webp').convert('RGBA')
square = board.width / PICTURE


def put(picture, x, y, size):
    side = round(size * square)
    at = (round(board.width / 2 + x * square - side / 2), round(board.width / 2 + y * square - side / 2))
    board.alpha_composite(picture.resize((side, side), Image.LANCZOS), at)


def piece(color, x, y, scale):
    cell = pieces.height
    put(shadow, x + 0.08, y + 0.12, 1.4 * scale)
    put(pieces.crop((color * cell, 0, (color + 1) * cell, cell)), x, y, 1.4 * scale)


for color, places in WAITING.items():
    x, y = YARDS[color]
    for at in places:
        piece(color, x + (1.02 if at % 2 else -1.02), y + (1.02 if at > 1 else -1.02), 1.25)
for color, x, y in PLAYING:
    piece(color, x, y, 1)

edge = (board.width - FRAME * square) / 2
board.crop((edge, edge, board.width - edge, board.width - edge)).save(out)
