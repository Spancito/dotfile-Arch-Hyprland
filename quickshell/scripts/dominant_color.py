import colorsys
import sys
from PIL import Image

if len(sys.argv) < 2:
    sys.exit(1)

img = Image.open(sys.argv[1]).convert("RGB").resize((64, 64))
buckets = {}

for r, g, b in img.getdata():
    h, s, v = colorsys.rgb_to_hsv(r / 255.0, g / 255.0, b / 255.0)
    if v < 0.15 or v > 0.96 or s < 0.20:
        continue
    hb = int(h * 36) % 36
    sb = int(s * 5)
    vb = int(v * 5)
    key = (hb, sb, vb)
    if key not in buckets:
        buckets[key] = [0.0, 0, 0, 0, 0]
    buckets[key][0] += (s ** 1.5)
    buckets[key][1] += r
    buckets[key][2] += g
    buckets[key][3] += b
    buckets[key][4] += 1

if not buckets:
    sys.exit(2)

best = max(buckets.values(), key=lambda x: x[0])
cnt = best[4]
ar = int(best[1] / cnt)
ag = int(best[2] / cnt)
ab = int(best[3] / cnt)
print("#{:02x}{:02x}{:02x}".format(ar, ag, ab))
