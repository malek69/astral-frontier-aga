#!/usr/bin/env python3
import math, os, sys

BASE = os.path.expanduser("~/freespace2-thea1200")
TOOLS_DIR = os.path.join(BASE, "tools")
sys.path.insert(0, TOOLS_DIR)

import fs2_pof_extract
from pof_reader import read_pof_metadata
from texbank_builder import build_texbank_128

# TM-067: prawdziwa epicka skala Solaris / FreeSpace 2 (lotniskowiec 12x dluzszy od mysliwca!)
UNITS = [
    ("fs2_hercules", "cwfighter.pof",  260.0, 2000, 0),
    ("fs2_mara",     "hunter.pof",     250.0, 2000, 1),
    ("fs2_fenris",   "cwfrigate.pof", 1650.0, 4500, 0),
    ("fs2_capital",  "cwcarrier.pof", 2400.0, 4500, 0),
    ("fs2_nephilim", "bomber3.pof",    310.0, 2000, 1),
    ("fs2_deimos",   "corvette2.pof", 1550.0, 4500, 1),
]

FALLBACK_NOZZLES = {
    # TM-072: dopasowane do prawdziwej skali fs2_nephilim (rad=310, rufa ~-210!)
    "fs2_nephilim": [(-78, 12, -210, 18, 60), (78, 12, -210, 18, 60)],
}

def _cluster_lod(verts, hull_tris, keep_fx, target_tris):
    """Szczelny LOD metoda Vertex Clustering (Rossignac-Borrel) — zero dziur w kadlubie!"""
    hull_v_idx = sorted({vi for t in hull_tris for vi in t[:3]})
    if not hull_v_idx:
        return [], list(keep_fx)
    xs = [verts[i][0] for i in hull_v_idx]
    ys = [verts[i][1] for i in hull_v_idx]
    zs = [verts[i][2] for i in hull_v_idx]
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)
    min_z, max_z = min(zs), max(zs)
    span = max(max_x - min_x, max_y - min_y, max_z - min_z, 1)
    goal = max(80, target_tris - len(keep_fx))

    def build_for_cell(cell):
        buckets = {}
        v_to_b = {}
        for vi in hull_v_idx:
            x, y, z = verts[vi]
            key = (int((x - min_x) // cell), int((y - min_y) // cell), int((z - min_z) // cell))
            v_to_b[vi] = key
            if key not in buckets:
                buckets[key] = [0, 0, 0, 0]
            b = buckets[key]
            b[0] += x; b[1] += y; b[2] += z; b[3] += 1
        out_tris = []
        seen = set()
        for t in hull_tris:
            k0, k1, k2 = v_to_b[t[0]], v_to_b[t[1]], v_to_b[t[2]]
            if k0 == k1 or k1 == k2 or k0 == k2:
                continue
            fk = tuple(sorted((k0, k1, k2)))
            if fk in seen:
                continue
            seen.add(fk)
            out_tris.append((k0, k1, k2, t[3], t[4], t[5], t[6], t[7]))
        return buckets, out_tris

    lo, hi = 1.0, float(span) * 0.5
    best = None
    for _ in range(18):
        mid = (lo + hi) * 0.5
        b, ot = build_for_cell(mid)
        if best is None or abs(len(ot) - goal) < abs(len(best[1]) - goal):
            best = (b, ot)
        if len(ot) > goal:
            lo = mid
        else:
            hi = mid
    buckets, out_tris = best

    # Mapuj klastry na nowe indeksy wierzcholkow
    used_keys = sorted({k for t in out_tris for k in t[:3]})
    k_to_idx = {}
    lod_verts = []
    for k in used_keys:
        sx, sy, sz, cnt = buckets[k]
        k_to_idx[k] = len(lod_verts)
        lod_verts.append((round(sx / cnt), round(sy / cnt), round(sz / cnt)))
    lod_tris = [
        (k_to_idx[t[0]], k_to_idx[t[1]], k_to_idx[t[2]], t[3], t[4], t[5], t[6], t[7])
        for t in out_tris
    ]

    # Doklej dysze silników (slot=3) i szyby (slot=2) w oryginalnych współrzędnych
    fx_used = sorted({vi for t in keep_fx for vi in t[:3]})
    fx_map = {}
    for old_vi in fx_used:
        fx_map[old_vi] = len(lod_verts)
        lod_verts.append(verts[old_vi])
    for t in keep_fx:
        lod_tris.append((fx_map[t[0]], fx_map[t[1]], fx_map[t[2]], t[3], t[4], t[5], t[6], t[7]))

    return lod_verts, lod_tris


def export_all():
    pof_map = {
        fn.lower(): os.path.join(r, fn)
        for r, _, fs in os.walk(os.path.join(BASE, "packs/slrs-assets"))
        for fn in fs if fn.lower().endswith(".pof")
    }
    build_texbank_128(os.path.join(BASE, "fs2_game/fs2_texbank.bin"))

    out = ["; SOLARIS 3D FLEET — wygenerowano przez tools/solaris_pof_exporter.py", "        section fs2_meshes,data_p", "        even"]
    guns_tbl = ["fs2_ship_guns:"]
    eyes_tbl = ["fs2_ship_eyes:"]

    for lbl, fn, rad, max_tris, bank_id in UNITS:
        data = open(pof_map[fn], "rb").read()
        verts, tris = fs2_pof_extract.parse_pof_full(data, rad, max_tris, "gtva_f" if bank_id == 0 else "shivan_f")
        meta = read_pof_metadata(data)
        min_z, max_z = min(v[2] for v in verts), max(v[2] for v in verts)

        fixed_tris = []
        for i0, i1, i2, _, _, _, _, shade in tris:
            x0, y0, z0 = verts[i0]
            x1, y1, z1 = verts[i1]
            x2, y2, z2 = verts[i2]
            ux, uy, uz = x1 - x0, y1 - y0, z1 - z0
            vx, vy, vz = x2 - x0, y2 - y0, z2 - z0
            nx, ny, nz = uy*vz - uz*vy, uz*vx - ux*vz, ux*vy - uy*vx
            nl = math.sqrt(nx*nx + ny*ny + nz*nz) or 1.0
            nx, ny, nz = nx/nl, ny/nl, nz/nl
            cx, cy, cz = (x0+x1+x2)/3.0, (y0+y1+y2)/3.0, (z0+z1+z2)/3.0

            u_min, u_max, v_min, v_max, slot = 1, 62, 1, 62, bank_id
            if abs(cx) > rad * 0.38:
                u_min, u_max = 65, 126  # pasy taktyczne TF-55 / bojowe na skrzydlach
            if lbl in ("fs2_fenris", "fs2_capital", "fs2_deimos") and abs(nx) > 0.55 and abs(cy) < rad * 0.25:
                v_min, v_max = 65, 126  # iluminatory okienne na burtach okretow

            if lbl == "fs2_hercules" and abs(cx) < 34 and cy > 44 and 15 < cz < 140: slot = 2
            elif lbl == "fs2_mara" and abs(cx) < 40 and cy > 38 and 40 < cz < 200: slot = 2
            elif lbl == "fs2_nephilim" and abs(cx) < 52 and cy > 55 and 60 < cz < 230: slot = 2

            u0 = u_min + max(0, min(u_max - u_min, int(((x0 + rad) / (2.0 * rad)) * (u_max - u_min))))
            v0 = v_min + max(0, min(v_max - v_min, int(((z0 + rad) / (2.0 * rad)) * (v_max - v_min))))
            u1 = u_min + max(0, min(u_max - u_min, int(((x1 + rad) / (2.0 * rad)) * (u_max - u_min))))
            v1 = v_min + max(0, min(v_max - v_min, int(((z1 + rad) / (2.0 * rad)) * (v_max - v_min))))
            u2 = u_min + max(0, min(u_max - u_min, int(((x2 + rad) / (2.0 * rad)) * (u_max - u_min))))
            v2 = v_min + max(0, min(v_max - v_min, int(((z2 + rad) / (2.0 * rad)) * (v_max - v_min))))
            fixed_tris.append((i0, i2, i1, (u0<<8)|v0, (u2<<8)|v2, (u1<<8)|v1, slot, shade))

        if meta["fuel"]:
            f_min_z = min(t[2] for t in meta["fuel"])
            sc = (min_z * 0.96) / f_min_z if abs(f_min_z) > 1e-4 else 1.0
            nozzles = [(round(gx*sc), round(gy*sc), round(gz*sc), max(14, min(46, round(gr*sc*0.55))), max(75, min(200, round(gr*sc*2.3)))) for gx, gy, gz, gr in meta["fuel"]]
        else:
            # TM-061: gdy model nie ma chunku FUEL (np. bomber3.pof), oszacuj skale z zasiegu GUNS!
            g_max_z = max((abs(t[2]) for t in meta["guns"]), default=0.0)
            sc = (max_z * 0.82) / g_max_z if g_max_z > 1e-4 else 1.0
            nozzles = FALLBACK_NOZZLES.get(lbl, [])

        base_v = len(verts)
        for nx, ny, nz, rc, lc in nozzles:
            verts += [(nx-rc, ny, nz), (nx+rc, ny, nz), (nx, ny+rc, nz), (nx, ny-rc, nz), (nx, ny, nz-lc)]
        for k in range(len(nozzles)):
            b = base_v + k * 5
            for a, c in ((0, 2), (2, 1), (1, 3), (3, 0)):
                fixed_tris.append((b+a, b+c, b+4, 0x1010, 0x1010, 0x1010, 3, 15))
                fixed_tris.append((b+c, b+a, b+4, 0x1010, 0x1010, 0x1010, 3, 15))

        sg = [(round(gx*sc), round(gy*sc), round(gz*sc)) for gx, gy, gz in meta["guns"][:4]] or [(0, 0, int(max_z*0.85))]
        while len(sg) < 4: sg.append(sg[len(sg) % len(sg)])
        for gx, gy, gz in sg[:4]: guns_tbl.append(f"        dc.w    {gx},{gy},{gz}")

        ex, ey, ez = meta["eye"] or (0.0, 0.0, 0.0)
        eyes_tbl.append(f"        dc.w    {round(ex*sc)},{round(ey*sc)},{round(ez*sc)}")

        out += [f"{lbl}_vert_count equ {len(verts)}", f"{lbl}_verts:"] + [f"        dc.w    {x},{y},{z}" for x, y, z in verts]
        out += [f"{lbl}_mesh:", f"        dc.w    {len(fixed_tris)}"] + [f"        dc.w    {t[0]},{t[1]},{t[2]},${t[3]:04X},${t[4]:04X},${t[5]:04X},{t[6]},{t[7]}" for t in fixed_tris]
        print(f"[EXPORT] {lbl:13s}: verts={len(verts):4d}, tris={len(fixed_tris):4d}, FUEL={len(nozzles)}, GUNS={len(meta['guns'])}")

        # v2.0.7: szczelne LOD_MID i LOD1 metoda Vertex Clustering (zero dziur w kadlubie!)
        if lbl in ("fs2_fenris", "fs2_capital", "fs2_deimos"):
            keep_fx = [t for t in fixed_tris if t[6] in (2, 3)]
            hull_tris = [t for t in fixed_tris if t[6] not in (2, 3)]
            lod_verts, lod_tris = _cluster_lod(verts, hull_tris, keep_fx, 260)
            out += [f"{lbl}_lod1_vert_count equ {len(lod_verts)}", f"{lbl}_lod1_verts:"] + [f"        dc.w    {x},{y},{z}" for x, y, z in lod_verts]
            out += [f"{lbl}_lod1_mesh:", f"        dc.w    {len(lod_tris)}"] + [f"        dc.w    {t[0]},{t[1]},{t[2]},${t[3]:04X},${t[4]:04X},${t[5]:04X},{t[6]},{t[7]}" for t in lod_tris]
            mid_verts, mid_tris = _cluster_lod(verts, hull_tris, keep_fx, 850)
            out += [f"{lbl}_lodm_vert_count equ {len(mid_verts)}", f"{lbl}_lodm_verts:"] + [f"        dc.w    {x},{y},{z}" for x, y, z in mid_verts]
            out += [f"{lbl}_lodm_mesh:", f"        dc.w    {len(mid_tris)}"] + [f"        dc.w    {t[0]},{t[1]},{t[2]},${t[3]:04X},${t[4]:04X},${t[5]:04X},{t[6]},{t[7]}" for t in mid_tris]
            print(f"[LODM  ] {lbl:13s}: verts={len(mid_verts):4d}, tris={len(mid_tris):4d} (szczelny clustering, oszczednosc {100-len(mid_tris)*100//len(fixed_tris)}%)")
            print(f"[LOD1  ] {lbl:13s}: verts={len(lod_verts):4d}, tris={len(lod_tris):4d} (w tym silniki/szyby={len(keep_fx)}, oszczednosc {100-len(lod_tris)*100//len(fixed_tris)}%)")

    out += ["fs2_type_fuel_pts:", "        dcb.w   36,0"] + guns_tbl + eyes_tbl
    open(os.path.join(BASE, "fs2_game/fs2_models.i"), "w", encoding="utf-8").write("\n".join(out) + "\n")
    print("[OK] Zapisano fs2_models.i!")

if __name__ == "__main__":
    export_all()
