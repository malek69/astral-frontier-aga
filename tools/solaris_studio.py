#!/usr/bin/env python3
import http.server, json, os, re, socketserver, subprocess, sys, webbrowser

BASE = os.path.expanduser("~/freespace2-thea1200")
MODELS_PATH = os.path.join(BASE, "fs2_game/fs2_models.i")
TEX_PATH = os.path.join(BASE, "fs2_game/fs2_texbank.bin")
PAL_PATH = os.path.join(BASE, "fs2_game/fs2_pal256_rgb24.bin")
HTML_PATH = os.path.join(BASE, "tools/solaris_studio.html")

NAMES = ["fs2_hercules", "fs2_mara", "fs2_fenris", "fs2_capital", "fs2_nephilim", "fs2_deimos"]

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
    return {"models": models, "pal": pal, "tex": tex}

def save_state(payload):
    txt = open(MODELS_PATH, encoding="utf-8").read()
    tail_idx = txt.find("\nfs2_type_fuel_pts:")
    tail = txt[tail_idx:]
    out = ["; SOLARIS 3D FLEET — zapisano przez Solaris Studio WWW", "        section fs2_meshes,data_p", "        even"]
    for name in NAMES:
        m = payload["models"][name]
        verts, tris = m["verts"], m["tris"]
        out += [f"{name}_vert_count equ {len(verts)}", f"{name}_verts:"]
        out += [f"        dc.w    {int(x)},{int(y)},{int(z)}" for x, y, z in verts]
        out += [f"{name}_mesh:", f"        dc.w    {len(tris)}"]
        for t in tris:
            uv0, uv1, uv2 = (t[3]<<8)|t[4], (t[5]<<8)|t[6], (t[7]<<8)|t[8]
            out.append(f"        dc.w    {t[0]},{t[1]},{t[2]},${uv0:04X},${uv1:04X},${uv2:04X},{t[9]},{t[10]}")
    open(MODELS_PATH, "w", encoding="utf-8").write("\n".join(out) + tail)
    if "tex" in payload:
        open(TEX_PATH, "wb").write(bytes(payload["tex"]))

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/api/state":
            body = json.dumps(load_state()).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(body)
        else:
            html = open(HTML_PATH, "rb").read()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.end_headers()
            self.wfile.write(html)

    def do_POST(self):
        ln = int(self.headers.get("Content-Length", 0))
        data = json.loads(self.rfile.read(ln).decode("utf-8"))
        save_state(data)
        if self.path == "/api/build":
            subprocess.run([sys.executable, os.path.join(BASE, "tools/build_fs2.py"), "--profile", "thea1200", "--lang", "pl"], cwd=BASE, check=True)
            subprocess.Popen(["bash", "-c", f"pkill -9 -f fs-uae 2>/dev/null || true; {BASE}/run_fs2.sh"])
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(b'{"ok":true}')

    def log_message(self, *args): pass

if __name__ == "__main__":
    port = 8765
    webbrowser.open(f"http://127.0.0.1:{port}")
    print(f"[Solaris Studio] Otwarto http://127.0.0.1:{port} (Ctrl+C aby zamknac)")
    with socketserver.TCPServer(("127.0.0.1", port), Handler) as srv:
        srv.serve_forever()
