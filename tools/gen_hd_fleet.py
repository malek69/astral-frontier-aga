#!/usr/bin/env python3
import math, os

GD = "/home/malek69/freespace2-thea1200/fs2_game"

def make_ship_mesh(kind, rad, tex_hull, tex_glow):
    verts, tris = [], []
    # Generuje wielosekcyjny kadlub 3D (dziob -> kabina -> skrzydla/gondole -> silniki)
    rings = 14
    segs = 12
    for r in range(rings + 1):
        t = r / rings
        z = (t - 0.5) * 2.0 * rad
        # Profil szerokosci i wysokosci kadluba
        if kind == "fighter":
            w = math.sin(t * math.pi) ** 0.65 * (0.42 if t > 0.35 else 0.18)
            h = math.sin(t * math.pi) ** 0.75 * (0.16 if t > 0.4 else 0.10)
        elif kind == "bomber":
            w = math.sin(t * math.pi) ** 0.55 * 0.55
            h = math.sin(t * math.pi) ** 0.60 * 0.28
        else:  # cruiser / capital
            w = (0.24 + 0.14 * math.sin(t * math.pi * 3)) * (math.sin(t * math.pi) ** 0.35)
            h = (0.20 + 0.08 * math.cos(t * math.pi * 4)) * (math.sin(t * math.pi) ** 0.35)
        for s in range(segs):
            ang = (s / segs) * 2.0 * math.pi
            vx = math.cos(ang) * w * rad
            vy = math.sin(ang) * h * rad
            # Skrzydla dla mysliwcow i bombowcow
            if kind in ("fighter", "bomber") and 0.45 <= t <= 0.78 and s in (0, 6):
                vx *= 2.35
                vy -= 0.06 * rad
            # Gorna pletwa / mostek dowodzenia
            if s == 3 and 0.55 <= t <= 0.80:
                vy += (0.18 if kind == "fighter" else 0.24) * rad
            verts.append((int(vx), int(vy), int(z)))

    for r in range(rings):
        for s in range(segs):
            sn = (s + 1) % segs
            i0 = r * segs + s
            i1 = r * segs + sn
            i2 = (r + 1) * segs + sn
            i3 = (r + 1) * segs + s
            u0 = int((s / segs) * 127)
            u1 = int(((s + 1) / segs) * 127)
            v0 = int((r / rings) * 127)
            v1 = int(((r + 1) / rings) * 127)
            tid = tex_glow if r == 0 else tex_hull
            sh = 13 if (s in (2, 3, 4)) else (8 if s in (8, 9, 10) else 10)
            tris.append((i0, i1, i2, (u0 << 8) | v0, (u1 << 8) | v0, (u1 << 8) | v1, tid, sh))
            tris.append((i0, i2, i3, (u0 << 8) | v0, (u1 << 8) | v1, (u0 << 8) | v1, tid, sh))
    return verts, tris

specs = [
    ("fs2_hercules", "fighter", 560.0, 0, 3),
    ("fs2_mara",     "fighter", 540.0, 2, 3),
    ("fs2_fenris",   "cruiser", 920.0, 1, 3),
    ("fs2_capital",  "capital", 1180.0, 2, 3),
    ("fs2_nephilim", "bomber",  650.0, 2, 3),
    ("fs2_deimos",   "cruiser", 1080.0, 1, 3),
]

out = ["; FLOTA HD 3D ASTRAL FRONTIER OPENSPACE (GLADKIE KADLUBY + SILNIKI PLAZMOWE)", "        section fs2_meshes,data_p", "        even"]
for lbl, kind, rad, th, tg in specs:
    verts, tris = make_ship_mesh(kind, rad, th, tg)
    out.append(f"{lbl}_vert_count equ {len(verts)}")
    out.append(f"{lbl}_verts:")
    for x, y, z in verts:
        out.append(f"        dc.w    {x},{y},{z}")
    out.append(f"{lbl}_mesh:")
    out.append(f"        dc.w    {len(tris)}")
    for i0, i1, i2, uv0, uv1, uv2, tid, sh in tris:
        out.append(f"        dc.w    {i0},{i1},{i2},${uv0:04x},${uv1:04x},${uv2:04x},{tid},{sh}")

open(os.path.join(GD, "fs2_models.i"), "w").write("\n".join(out) + "\n")
print("HD FLEET MESHES GENERATED OK")
