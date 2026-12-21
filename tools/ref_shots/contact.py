"""Contact sheet of shots, for a quick look: contact.py OUT.png a.png b.png ..."""
import sys
from PIL import Image, ImageDraw
out, files = sys.argv[1], sys.argv[2:]
ims = [Image.open(f).convert('RGB') for f in files]
w = max(i.width for i in ims); h = max(i.height for i in ims); cols = min(4, len(ims)); rows = -(-len(ims) // cols)
c = Image.new('RGB', (cols * w, rows * (h + 18)), 'white'); d = ImageDraw.Draw(c)
for k, (i, f) in enumerate(zip(ims, files)):
    x, y = (k % cols) * w, (k // cols) * (h + 18); c.paste(i, (x, y + 18)); d.text((x + 4, y + 3), f.split('/')[-1], fill='black')
s = min(1.0, 1400 / c.width); c.resize((int(c.width * s), int(c.height * s))).save(out)
