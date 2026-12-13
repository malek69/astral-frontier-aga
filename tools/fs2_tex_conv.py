import os, re, subprocess, sys

BASE = os.path.expanduser("~/freespace2-thea1200")
TOOLS_DIR = os.path.join(BASE, "tools")

# 1. Wygeneruj 4-strefowa mega-teksture atlasowa 64x64 (Blachy + Szyba kabiny + Dysze silnikow + Iluminatory okien)
tb_p = os.path.join(BASE, "fs2_game/fs2_texbank.bin")
tb = bytearray(open(tb_p, "rb").read())

# Slot 0 (Solaris): czysta 28-stopniowa rampa stali 128..146 + grafit 224 (zero fioletu, zero zieleni!)
for y in range(64):
    for x in range(64):
        if x < 32 and y < 32:
            # Strefa A (0..31, 0..31): Plyty pancerza, ostre spawy, nity i pas taktyczny
            lx, ly = x & 7, y & 7
            c = 146 if ((x // 8 + y // 8) & 1) else 142
            if lx == 0 or ly == 0: c = 131
            elif lx == 1 or ly == 1: c = 146
            elif lx in (2, 6) and ly in (2, 6): c = 133
            if 12 <= y <= 15: c = 146
        elif x >= 32 and y < 32:
            # Strefa B (32..63, 0..31): Ciemne szklo owiewki kabiny z ukosnym blaskiem
            ux, uy = x - 32, y
            c = 128
            if ux in (0, 31) or uy in (0, 31): c = 128
            elif abs((ux - 6) - uy) <= 1: c = 144
            elif abs((ux - 10) - uy) == 0: c = 146
        elif x < 32 and y >= 32:
            # Strefa C (0..31, 32..63): Dysze silnikow i wylot plazmy
            ux, uy = x - 16, y - 48
            r2 = ux*ux + uy*uy
            if r2 <= 36: c = 146
            elif r2 <= 81: c = 142
            elif r2 <= 144: c = 134
            else: c = 128
        else:
            # Strefa D (32..63, 32..63): Poszycie z oknami iluminatorow okretow
            lx, ly = x & 7, y & 7
            c = 140 if ((x // 8 + y // 8) & 1) else 137
            if lx == 0 or ly == 0: c = 130
            if ly in (3, 4) and lx in (2, 5): c = 146
        tb[y*64 + x] = c

# Slot 1 (Qahtadnan): karmazynowo-grafitowy atlas 4-strefowy (Blachy + Wizjer + Dysze ognia + Iluminatory)
for y in range(64):
    for x in range(64):
        if x < 32 and y < 32:
            lx, ly = x & 7, y & 7
            c = 172 if ((x // 8 + y // 8) & 1) else 168
            if lx == 0 or ly == 0: c = 161
            elif lx == 1 or ly == 1: c = 178
            if 12 <= y <= 15: c = 186
        elif x >= 32 and y < 32:
            ux, uy = x - 32, y
            c = 160
            if ux in (0, 31) or uy in (0, 31): c = 128
            elif abs((ux - 6) - uy) <= 1: c = 188
        elif x < 32 and y >= 32:
            ux, uy = x - 16, y - 48
            r2 = ux*ux + uy*uy
            c = 190 if r2 <= 49 else (182 if r2 <= 110 else 224)
        else:
            lx, ly = x & 7, y & 7
            c = 166
            if lx == 0 or ly == 0: c = 160
            if ly in (3, 4) and lx in (2, 5): c = 188
        tb[4096 + y*64 + x] = c

open(tb_p, "wb").write(tb)

# 2. W tools/fs2_pof_extract.py wycinaj odpowiednia cwiartke mega-tekstury dla kazdego trojkata (Kabina / Silniki / Kadlub / Okna)!
p = os.path.join(TOOLS_DIR, "fs2_pof_extract.py")
s = open(p, encoding="utf-8").read()

atlas_uv_code = """        cx_t, cy_t, cz_t = (x0+x1+x2)/3.0, (y0+y1+y2)/3.0, (z0+z1+z2)/3.0
        # Wybor cwiartki mega-tekstury 64x64 na podstawie polozenia i normalnej sciany:
        if target_radius < 650.0 and cy_t < -target_radius * 0.02 and cz_t > -target_radius * 0.15 and abs(cx_t) < target_radius * 0.18 and ny < -0.30:
            # Cwiartka B (32..63, 0..31): Ciemna szklana owiewka kabiny mysliwca
            u_off, v_off = 32, 0
        elif cz_t < -target_radius * 0.65 and nz < -0.60 and abs(cx_t) < target_radius * 0.35:
            # Cwiartka C (0..31, 32..63): Dysze silnikow na rufie
            u_off, v_off = 0, 32
        elif target_radius >= 650.0 and abs(nx) > 0.55 and abs(cy_t) < target_radius * 0.35:
            # Cwiartka D (32..63, 32..63): Burty okretow liniowych z iluminatorami okien
            u_off, v_off = 32, 32
        else:
            # Cwiartka A (0..31, 0..31): Glowny pancerz, blachy, spawy i pas taktyczny
            u_off, v_off = 0, 0

        u0 = u_off + max(1, min(30, int(((x0 + target_radius) / (2.0 * target_radius)) * 31.0)))
        v0 = v_off + max(1, min(30, int(((z0 + target_radius) / (2.0 * target_radius)) * 31.0)))
        u1 = u_off + max(1, min(30, int(((x1 + target_radius) / (2.0 * target_radius)) * 31.0)))
        v1 = v_off + max(1, min(30, int(((z1 + target_radius) / (2.0 * target_radius)) * 31.0)))
        u2 = u_off + max(1, min(30, int(((x2 + target_radius) / (2.0 * target_radius)) * 31.0)))
        v2 = v_off + max(1, min(30, int(((z2 + target_radius) / (2.0 * target_radius)) * 31.0)))"""

s = re.sub(r"        u0 = max\(0.*?v2 = max\(0[^\n]*", atlas_uv_code, s, count=1, flags=re.S)
open(p, "w", encoding="utf-8").write(s)

sys.path.insert(0, TOOLS_DIR)
import importlib, fs2_pof_extract
importlib.reload(fs2_pof_extract)
pof_map = {fn.lower(): os.path.join(r, fn) for r, _, fs in os.walk(os.path.join(BASE, "packs/slrs-assets")) for fn in fs if fn.lower().endswith(".pof")}
units = [("fs2_hercules",["cwfighter.pof"],540.0,1800,0),("fs2_mara",["hunter.pof"],520.0,1800,1),("fs2_fenris",["cwfrigate.pof"],920.0,1600,0),("fs2_capital",["cwcarrier.pof"],1200.0,1600,0),("fs2_nephilim",["bomber3.pof"],620.0,1600,1),("fs2_deimos",["corvette2.pof"],960.0,1600,1)]
out = ["; SOLARIS: MEGA-TEKSTURA ATLASOWA 64x64 (BLACHY + SZYBA KABINY + DYSZE + OKNA)", "        section fs2_meshes,data_p", "        even"]
for lbl, cands, rad, mt, bid in units:
    vr, tr = fs2_pof_extract.parse_pof_full(open(pof_map[cands[0]], "rb").read(), rad, mt, "gtva_f" if bid == 0 else "shivan_f")
    out += [f"{lbl}_vert_count equ {len(vr)}", f"{lbl}_verts:"] + [f"        dc.w    {x},{y},{z}" for x, y, z in vr]
    out += [f"{lbl}_mesh:", f"        dc.w    {len(tr)}"] + [f"        dc.w    {t[0]},{t[2]},{t[1]},${t[3]:04x},${t[4]:04x},${t[5]:04x},{t[6]},{t[7]}" for t in tr]
out += ["fs2_type_fuel_pts:", "        dcb.w   36,0"]
open(os.path.join(BASE, "fs2_game/fs2_models.i"), "w").write("\n".join(out) + "\n")
print("[OK] Wygenerowano mega-teksture atlasowa 64x64 i wycieto ja na kabiny, silniki, okna i blachy!")

subprocess.run([sys.executable, os.path.join(BASE, "tools/build_fs2.py"), "--lang", "pl"], cwd=BASE, check=True)
subprocess.run([sys.executable, os.path.join(BASE, "tools/build_fs2.py"), "--lang", "en"], cwd=BASE, check=True)
