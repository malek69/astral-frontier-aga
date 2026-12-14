#!/usr/bin/env python3
import http.server, json, math, os, socketserver, subprocess, sys, webbrowser

BASE = os.path.expanduser("~/freespace2-thea1200")
TOOLS_DIR = os.path.join(BASE, "tools")
sys.path.insert(0, TOOLS_DIR)

import fs2_pof_extract
from pof_reader import read_pof_metadata

MODELS_PATH = os.path.join(BASE, "fs2_game/fs2_models.i")
TEX_PATH = os.path.join(BASE, "fs2_game/fs2_texbank.bin")
PAL_PATH = os.path.join(BASE, "fs2_game/fs2_pal256_rgb24.bin")
HTML_PATH = os.path.join(BASE, "tools/solaris_workbench.html")
PACKS_DIR = os.path.join(BASE, "packs")

NAMES = ["fs2_hercules", "fs2_mara", "fs2_fenris", "fs2_capital", "fs2_nephilim", "fs2_deimos"]

def list_pack_assets():
    pofs, imgs = [], []
    for search_dir in (PACKS_DIR, os.path.join(BASE, "assets_raw")):
        if not os.path.isdir(search_dir): continue
        for r, _, fs in os.walk(search_dir):
            for fn in sorted(fs):
                rel = os.path.relpath(os.path.join(r, fn), BASE)
                lo = fn.lower()
                if lo.endswith(".pof"): pofs.append(rel)
                elif lo.endswith((".dds", ".pcx", ".png", ".tga")): imgs.append(rel)
    return {"pofs": pofs, "imgs": imgs}

def import_pof_to_slot(rel_pof, slot_name, rad=560.0, max_tris=1800, bank_id=0):
    full_p = os.path.join(BASE, rel_pof)
    data = open(full_p, "rb").read()
    verts, tris = fs2_pof_extract.parse_pof_full(data, float(rad), int(max_tris), "gtva_f" if bank_id == 0 else "shivan_f")
    meta = read_pof_metadata(data)
    min_z = min(v[2] for v in verts) if verts else -400
    fixed_tris = []
    for i0, i1, i2, _, _, _, _, shade in tris:
        x0, y0, z0 = verts[i0]
        x1, y1, z1 = verts[i1]
        x2, y2, z2 = verts[i2]
        u0 = max(1, min(62, int(((x0 + rad) / (2.0 * rad)) * 61.0) + 1))
        v0 = max(1, min(62, int(((z0 + rad) / (2.0 * rad)) * 61.0) + 1))
        u1 = max(1, min(62, int(((x1 + rad) / (2.0 * rad)) * 61.0) + 1))
        v1 = max(1, min(62, int(((z1 + rad) / (2.0 * rad)) * 61.0) + 1))
        u2 = max(1, min(62, int(((x2 + rad) / (2.0 * rad)) * 61.0) + 1))
        v2 = max(1, min(62, int(((z2 + rad) / (2.0 * rad)) * 61.0) + 1))
        fixed_tris.append([i0, i2, i1, u0, v0, u2, v2, u1, v1, int(bank_id), int(shade)])

    if meta["fuel"]:
        f_min_z = min(t[2] for t in meta["fuel"])
        sc = (min_z * 0.96) / f_min_z if abs(f_min_z) > 1e-4 else 1.0
        for gx, gy, gz, gr in meta["fuel"]:
            nx, ny, nz = round(gx*sc), round(gy*sc), round(gz*sc)
            rc = max(14, min(46, round(gr*sc*0.55)))
            lc = max(75, min(200, round(gr*sc*2.3)))
            b = len(verts)
            verts += [[nx-rc,ny,nz],[nx+rc,ny,nz],[nx,ny+rc,nz],[nx,ny-rc,nz],[nx,ny,nz-lc]]
            for a, c in ((0,2),(2,1),(1,3),(3,0)):
                fixed_tris.append([b+a,b+c,b+4,16,16,16,16,16,16,3,15])
                fixed_tris.append([b+c,b+a,b+4,16,16,16,16,16,16,3,15])
    return {"verts": verts, "tris": fixed_tris}

def import_image_to_bank(rel_img, bank_id):
    from PIL import Image
    pal = list(open(PAL_PATH, "rb").read())
    im = Image.open(os.path.join(BASE, rel_img)).convert("RGB").resize((128, 128))
    tb = bytearray(open(TEX_PATH, "rb").read())
    # Kwantyzacja do zakresu stali Solaris (128..155) lub karmazynu Qahtadnan (160..190)
    rng = range(128, 156) if int(bank_id) == 0 else range(160, 191)
    px = im.load()
    for y in range(128):
        for x in range(128):
            r, g, b = px[x, y]
            best_i, best_d = 128, 10**9
            for idx in rng:
                dr, dg, db = r - pal[idx*3], g - pal[idx*3+1], b - pal[idx*3+2]
                d = dr*dr + dg*dg + db*db
                if d < best_d: best_d, best_i = d, idx
            tb[int(bank_id)*16384 + y*128 + x] = best_i
    open(TEX_PATH, "wb").write(tb)
    return list(tb)

def load_state():
    txt = open(MODELS_PATH, encoding="utf-8").read()
    pal = list(open(PAL_PATH, "rb").read())
    tex = list(open(TEX_PATH, "rb").read())
    models = {}
    for idx, name in enumerate(NAMES):
        vi = txt.find(f"{name}_verts:") + len(f"{name}_verts:\n")
        mi = txt.find(f"{name}_mesh:")
        nxt = txt.find(f"\n{NAMES[idx+1]}_vert_count", mi) if idx + 1 < len(NAMES) else txt.find("\nfs2_type_fuel_pts:", mi)
        verts = [[int(x) for x in l.split()[1].split(",")] for l in txt[vi:mi].splitlines() if l.strip()]
        tris = []
        for l in txt[mi:nxt].splitlines()[2:]:
            if "$" in l and "dc.w" in l:
                p = l.strip().split()[1].split(",")
                u0, v0 = int(p[3][1:3], 16), int(p[3][3:5], 16)
                u1, v1 = int(p[4][1:3], 16), int(p[4][3:5], 16)
                u2, v2 = int(p[5][1:3], 16), int(p[5][3:5], 16)
                tris.append([int(p[0]), int(p[1]), int(p[2]), u0, v0, u1, v1, u2, v2, int(p[6]), int(p[7])])
        models[name] = {"verts": verts, "tris": tris}
        guns_map, eyes_map = {}, {}
    gi = txt.find("fs2_ship_guns:")
    ei = txt.find("fs2_ship_eyes:")
    if gi != -1 and ei != -1:
        g_pts = [[int(x) for x in l.split()[1].split(",")] for l in txt[gi:ei].splitlines() if l.strip().startswith("dc.w")]
        e_pts = [[int(x) for x in l.split()[1].split(",")] for l in txt[ei:].splitlines() if l.strip().startswith("dc.w")]
        for idx, name in enumerate(NAMES):
            guns_map[name] = g_pts[idx*4:(idx+1)*4]
            eyes_map[name] = e_pts[idx] if idx < len(e_pts) else [0, 0, 0]
    return {"models": models, "pal": pal, "tex": tex, "packs": list_pack_assets(), "guns": guns_map, "eyes": eyes_map}

def save_state(payload):
    import shutil
    if os.path.exists(MODELS_PATH): shutil.copy2(MODELS_PATH, MODELS_PATH + ".bak")
    if os.path.exists(TEX_PATH): shutil.copy2(TEX_PATH, TEX_PATH + ".bak")
    txt = open(MODELS_PATH, encoding="utf-8").read()
    tail_idx = txt.find("\nfs2_type_fuel_pts:")
    tail = txt[tail_idx:]
    out = ["; SOLARIS 3D WORKBENCH — zapisano z narzedzia WWW", "        section fs2_meshes,data_p", "        even"]
    for name in NAMES:
        m = payload["models"][name]
        verts, tris = m["verts"], m["tris"]
        out += [f"{name}_vert_count equ {len(verts)}", f"{name}_verts:"]
        out += [f"        dc.w    {int(round(x))},{int(round(y))},{int(round(z))}" for x, y, z in verts]
        out += [f"{name}_mesh:", f"        dc.w    {len(tris)}"]
        for t in tris:
            uv0, uv1, uv2 = ((t[3]&127)<<8)|(t[4]&127), ((t[5]&127)<<8)|(t[6]&127), ((t[7]&127)<<8)|(t[8]&127)
            out.append(f"        dc.w    {t[0]},{t[1]},{t[2]},${uv0:04X},${uv1:04X},${uv2:04X},{t[9]},{t[10]}")
    open(MODELS_PATH, "w", encoding="utf-8").write("\n".join(out) + tail)
    if "tex" in payload:
        open(TEX_PATH, "wb").write(bytes(payload["tex"]))

class Handler(http.server.BaseHTTPRequestHandler):
    def send_json(self, obj):
        body = json.dumps(obj).encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/api/state":
            self.send_json(load_state())
        else:
            html = open(HTML_PATH, "rb").read()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.end_headers()
            self.wfile.write(html)

    def do_POST(self):
        ln = int(self.headers.get("Content-Length", 0))
        data = json.loads(self.rfile.read(ln).decode("utf-8"))
        if self.path == "/api/import_pof":
            m = import_pof_to_slot(data["pof"], data["slot"], data.get("rad", 560), data.get("max_tris", 1800), data.get("bank", 0))
            self.send_json({"model": m})
        elif self.path == "/api/import_img":
            tex = import_image_to_bank(data["img"], data.get("bank", 0))
            self.send_json({"tex": tex})
        elif self.path == "/api/save":
            save_state(data)
            self.send_json({"ok": True})
        elif self.path == "/api/build":
            save_state(data)
            subprocess.run([sys.executable, os.path.join(BASE, "tools/build_fs2.py"), "--profile", "thea1200", "--lang", "pl"], cwd=BASE, check=True)
            subprocess.run([sys.executable, os.path.join(BASE, "tools/build_fs2.py"), "--profile", "thea1200", "--lang", "en"], cwd=BASE, check=True)
            subprocess.Popen(["bash", "-c", f"pkill -9 -f fs-uae 2>/dev/null || true; {BASE}/run_fs2.sh"])
            self.send_json({"ok": True})

    def log_message(self, *args): pass

class ReuseTCPServer(socketserver.TCPServer):
    allow_reuse_address = True

if __name__ == "__main__":
    port = 8766
    webbrowser.open(f"http://127.0.0.1:{port}")
    print(f"[Solaris Workbench] Dziala pod http://127.0.0.1:{port}")
    with ReuseTCPServer(("127.0.0.1", port), Handler) as srv:
        srv.serve_forever()
