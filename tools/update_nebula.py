import math, os, random

random.seed(777)
# Wielooktawowy szum fraktalny (fBm) 256x256 z naturalnymi pasmami pylu kosmicznego
grid = [[[random.random() for _ in range(32)] for _ in range(32)] for _ in range(4)]

def vnoise(x, y, oct_idx, freq):
    g = grid[oct_idx]
    fx = (x * freq / 256.0) % freq
    fy = (y * freq / 256.0) % freq
    x0, y0 = int(fx) % freq, int(fy) % freq
    x1, y1 = (x0 + 1) % freq, (y0 + 1) % freq
    tx, ty = fx - int(fx), fy - int(fy)
    tx = tx * tx * (3.0 - 2.0 * tx)
    ty = ty * ty * (3.0 - 2.0 * ty)
    a = g[y0][x0] * (1 - tx) + g[y0][x1] * tx
    b = g[y1][x0] * (1 - tx) + g[y1][x1] * tx
    return a * (1 - ty) + b * ty

neb = bytearray()
for y in range(256):
    for x in range(256):
        n = (0.50 * vnoise(x, y, 0, 4) +
             0.28 * vnoise(x, y, 1, 8) +
             0.14 * vnoise(x, y, 2, 16) +
             0.08 * vnoise(x, y, 3, 32))
        if n < 0.44:
            neb.append(0)
        else:
            u = min(1.0, (n - 0.44) / 0.50)
            neb.append(192 + int((u ** 1.35) * 28))

out_p = "/home/malek69/freespace2-thea1200/fs2_game/data/sky_nebula.raw"
os.makedirs(os.path.dirname(out_p), exist_ok=True)
open(out_p, "wb").write(neb)
print("FRACTAL FBM NEBULA OK")
