#!/usr/bin/env python3
import math, random
import numpy as np

def generate_procedural_palette(seed=1):
    rng = random.Random(int(seed))
    pal = np.zeros((256, 3), dtype=np.uint8)
    pal[0, :] = (rng.randint(2, 10), rng.randint(2, 12), rng.randint(14, 30))
    for bank in range(4):
        base_h = (rng.random() + bank * 0.27) % 1.0
        for i in range(4 if bank < 3 else 3):
            u = 0.25 + 0.75 * (i / 3.0)
            r = int(255 * u * (0.5 + 0.5 * math.cos(2 * math.pi * (base_h + 0.0))))
            g = int(255 * u * (0.5 + 0.5 * math.cos(2 * math.pi * (base_h + 0.33))))
            b = int(255 * u * (0.5 + 0.5 * math.cos(2 * math.pi * (base_h + 0.67))))
            pal[1 + bank * 4 + i] = (max(10, min(255, r)), max(10, min(255, g)), max(10, min(255, b)))
    return pal

def make_torus_knot(p=2, q=3, segs=36, tube_r=0.26):
    verts, faces = [], []
    sides = 5
    for i in range(segs):
        u = (2.0 * math.pi * i) / segs
        r = 0.85 + 0.35 * math.cos(q * u)
        cx, cy, cz = r * math.cos(p * u), r * math.sin(p * u), 0.45 * math.sin(q * u)
        tx = -p * r * math.sin(p * u) - q * 0.35 * math.sin(q * u) * math.cos(p * u)
        ty =  p * r * math.cos(p * u) - q * 0.35 * math.sin(q * u) * math.sin(p * u)
        tz =  q * 0.45 * math.cos(q * u)
        tl = math.sqrt(tx*tx + ty*ty + tz*tz) or 1.0
        tx, ty, tz = tx/tl, ty/tl, tz/tl
        nx, ny, nz = -ty, tx, 0.0
        nl = math.sqrt(nx*nx + ny*ny) or 1.0
        nx, ny = nx/nl, ny/nl
        bx, by, bz = ty*nz - tz*ny, tz*nx - tx*nz, tx*ny - ty*nx
        for j in range(sides):
            v = (2.0 * math.pi * j) / sides
            cv, sv = math.cos(v) * tube_r, math.sin(v) * tube_r
            verts.append((cx + nx*cv + bx*sv, cy + ny*cv + by*sv, cz + nz*cv + bz*sv))
    for i in range(segs):
        ni = (i + 1) % segs
        for j in range(sides):
            nj = (j + 1) % sides
            faces.append((i*sides + j, ni*sides + j, ni*sides + nj, i*sides + nj))
    return tuple(verts), tuple(faces)

def make_super_crystal(spikes=6, twist=0.6):
    verts = [(0.0, -1.45, 0.0), (0.0, 1.45, 0.0)]
    rings = 3
    for r_i in range(rings):
        y = -0.75 + 0.75 * r_i
        base_r = 1.05 if r_i == 1 else 0.65
        for s in range(spikes * 2):
            ang = (2.0 * math.pi * s) / (spikes * 2) + y * twist
            rad = base_r * (1.35 if s % 2 == 0 else 0.55)
            verts.append((math.cos(ang) * rad, y, math.sin(ang) * rad))
    n_ring = spikes * 2
    faces = []
    for s in range(n_ring):
        ns = (s + 1) % n_ring
        faces.append((0, 2 + ns, 2 + s))
        for r_i in range(rings - 1):
            a, b = 2 + r_i * n_ring + s, 2 + r_i * n_ring + ns
            c, d = 2 + (r_i + 1) * n_ring + ns, 2 + (r_i + 1) * n_ring + s
            faces.append((a, b, c, d))
        faces.append((1, 2 + (rings - 1) * n_ring + s, 2 + (rings - 1) * n_ring + ns))
    return tuple(verts), tuple(faces)

def make_terrain_wave(phase=0.0, grid=7, amp=0.45):
    verts, faces = [], []
    for gz in range(grid):
        for gx in range(grid):
            x = -1.5 + (3.0 * gx) / (grid - 1)
            z = -1.5 + (3.0 * gz) / (grid - 1)
            y = 0.25 + amp * math.sin(x * 2.2 + phase) * math.cos(z * 2.2 - phase * 0.8)
            verts.append((x, y, z))
    for gz in range(grid - 1):
        for gx in range(grid - 1):
            a = gz * grid + gx
            faces.append((a, a + 1, a + grid + 1, a + grid))
    return tuple(verts), tuple(faces)


GLYPHS_5X5 = {
    "A": ("01110","10001","11111","10001","10001"), "B": ("11110","10001","11110","10001","11110"),
    "C": ("01111","10000","10000","10000","01111"), "D": ("11110","10001","10001","10001","11110"),
    "E": ("11111","10000","11110","10000","11111"), "F": ("11111","10000","11110","10000","10000"),
    "G": ("01111","10000","10111","10001","01111"), "H": ("10001","10001","11111","10001","10001"),
    "I": ("11111","00100","00100","00100","11111"), "K": ("10001","10010","11100","10010","10001"),
    "L": ("10000","10000","10000","10000","11111"), "M": ("10001","11011","10101","10001","10001"),
    "N": ("10001","11001","10101","10011","10001"), "O": ("01110","10001","10001","10001","01110"),
    "P": ("11110","10001","11110","10000","10000"), "R": ("11110","10001","11110","10010","10001"),
    "S": ("01111","10000","01110","00001","11110"), "T": ("11111","00100","00100","00100","00100"),
    "U": ("10001","10001","10001","10001","01110"), "V": ("10001","10001","10001","01010","00100"),
    "W": ("10001","10001","10101","11011","10001"), "X": ("10001","01010","00100","01010","10001"),
    "Y": ("10001","01010","00100","00100","00100"), "Z": ("11111","00010","00100","01000","11111"),
    "0": ("01110","10011","10101","11001","01110"), "1": ("00100","01100","00100","00100","01110"),
    "2": ("11110","00001","01110","10000","11111"), "3": ("11110","00001","01110","00001","11110"),
    "4": ("10010","10010","11111","00010","00010"), "5": ("11111","10000","11110","00001","11110"),
    "6": ("01110","10000","11110","10001","01110"), "7": ("11111","00010","00100","01000","01000"),
    "8": ("01110","10001","01110","10001","01110"), "9": ("01110","10001","01111","00001","01110"),
    "-": ("00000","00000","01110","00000","00000"), "!": ("00100","00100","00100","00000","00100"),
}

def make_custom_text_3d(text="AMIGA"):
    clean = "".join(ch for ch in str(text).upper() if ch in GLYPHS_5X5 or ch == " ")[:8] or "AMIGA"
    boxes = list()
    cw = 0.34
    step = 0.055
    x_cur = -(len(clean) * cw) * 0.5
    for ch in clean:
        if ch != " ":
            rows = GLYPHS_5X5[ch]
            for ry, row in enumerate(rows):
                for rx, bit in enumerate(row):
                    if bit == "1":
                        bx0 = x_cur + rx * step
                        by0 = -0.16 + ry * 0.065
                        boxes.append((bx0, by0, -0.14, bx0 + step * 0.94, by0 + 0.06, 0.14))
        x_cur += cw
    return tuple(boxes)

if __name__ == "__main__":
    kv, kf = make_torus_knot(3, 5)
    cv, cf = make_super_crystal(7, 0.8)
    print(f"OK: proc_3d_gen -> Knot={len(kv)}v/{len(kf)}f, Crystal={len(cv)}v/{len(cf)}f")
