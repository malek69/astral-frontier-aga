import http.server, json, os, socketserver, subprocess, sys, webbrowser
from wb_io import BASE, TEX_PATH, PAL_PATH, parse_models, save_state
from wb_importers import list_pack_assets, import_pof_to_slot, import_image_to_bank
from wb_subobjects import build_subobject

HTML_PATH = os.path.join(BASE, "tools/solaris_workbench.html")

def load_state():
    pal = list(open(PAL_PATH, "rb").read()) if os.path.exists(PAL_PATH) else [0]*768
    tex = list(open(TEX_PATH, "rb").read()) if os.path.exists(TEX_PATH) else [128]*(16*16384)
    return {"models": parse_models(), "pal": pal, "tex": tex, "assets": list_pack_assets()}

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
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.end_headers()
            self.wfile.write(open(HTML_PATH, "rb").read())

    def do_POST(self):
        data = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))).decode("utf-8"))
        if self.path == "/api/import_pof":
            self.send_json({"model": import_pof_to_slot(data["pof"], data["slot"], data.get("rad", 560), data.get("max_tris", 1800), data.get("bank", 0))})
        elif self.path == "/api/import_img":
            self.send_json({"tex": import_image_to_bank(data["img"], data.get("bank", 0))})
        elif self.path == "/api/subobject":
            self.send_json({"subobject": build_subobject(data.get("kind", "turret"), data.get("radius", 140), data.get("height", 38), data.get("bank", 2))})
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

def run_workbench(port=8766):
    webbrowser.open(f"http://127.0.0.1:{port}")
    print(f"[Solaris Workbench Modular] http://127.0.0.1:{port}")
    with ReuseTCPServer(("127.0.0.1", port), Handler) as srv:
        srv.serve_forever()
