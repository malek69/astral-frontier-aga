import os, re, shutil

BASE = os.path.expanduser("~/freespace2-thea1200")
MODELS_PATH = os.path.join(BASE, "fs2_game/fs2_models.i")
TEX_PATH = os.path.join(BASE, "fs2_game/fs2_texbank.bin")
PAL_PATH = os.path.join(BASE, "fs2_game/fs2_pal256_rgb24.bin")
NAMES = ["fs2_hercules", "fs2_mara", "fs2_fenris", "fs2_capital", "fs2_nephilim", "fs2_deimos"]

def parse_models():
    txt = open(MODELS_PATH, encoding="utf-8").read()
    models = {}
    for name in NAMES:
        vm = re.search(rf"{name}_verts:\s*\n((?:\s*dc\.w\s+[^\n]+\n)+)", txt)
        verts = [[int(x) for x in ln.replace("dc.w", "").split(",")[:3]] for ln in vm.group(1).strip().splitlines()] if vm else []
        tm = re.search(rf"{name}_mesh:\s*\n\s*dc\.w\s+\d+\s*\n((?:\s*dc\.w\s+[^\n]+\n)+)", txt)
        tris = []
        if tm:
            for ln in tm.group(1).strip().splitlines():
                p = [x.strip() for x in ln.replace("dc.w", "").split(",")]
                uv0, uv1, uv2 = int(p[3].replace("$", "0x"), 16), int(p[4].replace("$", "0x"), 16), int(p[5].replace("$", "0x"), 16)
                tris.append([int(p[0]), int(p[1]), int(p[2]), (uv0>>8)&127, uv0&127, (uv1>>8)&127, uv1&127, (uv2>>8)&127, uv2&127, int(p[6]), int(p[7])])
        models[name] = {"verts": verts, "tris": tris}
    return models

def save_state(payload):
    if os.path.exists(MODELS_PATH): shutil.copy2(MODELS_PATH, MODELS_PATH + ".bak")
    if os.path.exists(TEX_PATH): shutil.copy2(TEX_PATH, TEX_PATH + ".bak")
    txt = open(MODELS_PATH, encoding="utf-8").read()
    tail_idx = txt.find("\nfs2_type_fuel_pts:")
    tail = txt[tail_idx:] if tail_idx != -1 else ""
    out = ["; SOLARIS 3D WORKBENCH (Modular)", "        section fs2_meshes,data_p", "        even"]
    for name in NAMES:
        m = payload["models"][name]
        out += [f"{name}_vert_count equ {len(m['verts'])}", f"{name}_verts:"]
        out += [f"        dc.w    {int(round(x))},{int(round(y))},{int(round(z))}" for x, y, z in m["verts"]]
        out += [f"{name}_mesh:", f"        dc.w    {len(m['tris'])}"]
        for t in m["tris"]:
            uv0, uv1, uv2 = ((t[3]&127)<<8)|(t[4]&127), ((t[5]&127)<<8)|(t[6]&127), ((t[7]&127)<<8)|(t[8]&127)
            out.append(f"        dc.w    {t[0]},{t[1]},{t[2]},${uv0:04X},${uv1:04X},${uv2:04X},{t[9]},{t[10]}")
    open(MODELS_PATH, "w", encoding="utf-8").write("\n".join(out) + tail)
    if "tex" in payload: open(TEX_PATH, "wb").write(bytes(payload["tex"]))
