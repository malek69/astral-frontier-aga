#!/usr/bin/env python3
import argparse, json, os, shutil, subprocess, sys, urllib.request

HOST = "https://fsnebula.org"
REPO_URL = HOST + "/storage/repo.json"
PACK_DIR = "/home/malek69/freespace2-thea1200/packs"
UA = {"User-Agent": "Knossos/0.14.3"}

def http_get(url):
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=120) as resp:
        return resp.read()

def fetch_pack(mod_query="solaris", auto_import=True):
    os.makedirs(PACK_DIR, exist_ok=True)
    print("Pobieranie indeksu FSNebula...")
    data = json.loads(http_get(REPO_URL).decode("utf-8", errors="ignore"))
    mods = data.get("mods", data if isinstance(data, list) else [])
    matches = [
        m for m in mods
        if mod_query.lower() in m.get("id", "").lower()
        or mod_query.lower() in m.get("title", "").lower()
    ]
    if not matches:
        print("Nie znaleziono moda:", mod_query)
        sys.exit(1)

    mod = matches[-1]
    print(f"Wybrano mod: {mod.get('title')} (v{mod.get('version')})")

    candidates = []
    for pkg in mod.get("packages", []):
        pname = pkg.get("name", "").lower()
        if any(skip in pname for skip in ("movie", "cutscene", "voice", "hi-res", "hires", "4k")):
            continue
        for f in pkg.get("files", []):
            fn = f.get("filename", "")
            urls = f.get("urls", [])
            sz = f.get("filesize", 0)
            if urls and fn.lower().endswith((".7z", ".zip", ".vp")) and sz > 1_000_000:
                is_models = any(k in fn.lower() or k in pname for k in ("asset", "model", "ship", "pof", "music", "sound", "audio"))
                score = 0 if is_models else 1
                candidates.append((score, sz, fn, urls[0]))

    if not candidates:
        print("Brak odpowiednich plikow modeli/zasobow w tym modzie.")
        sys.exit(1)

    candidates.sort(key=lambda x: (x[0], x[1]))
    _, sz, fn, url = candidates[0]
    dst = os.path.join(PACK_DIR, fn)
    if not os.path.exists(dst):
        print(f"Pobieranie {fn} ({sz / (1024*1024):.1f} MB)...")
        open(dst, "wb").write(http_get(url))
        print("Pobrano:", dst)
    else:
        print("Uzywam pobranego pliku:", dst)

    target_for_import = dst
    if dst.lower().endswith(".7z"):
        ext_dir = os.path.join(PACK_DIR, os.path.splitext(fn)[0])
        shutil.rmtree(ext_dir, ignore_errors=True)
        os.makedirs(ext_dir, exist_ok=True)
        subprocess.run(["7z", "x", "-y", f"-o{ext_dir}", dst], check=True)
        target_for_import = ext_dir

    if auto_import:
        imp = os.path.join(os.path.dirname(__file__), "import_mod_pack.py")
        subprocess.run(["python3", imp, target_for_import], check=True)

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("mod", nargs="?", default="solaris")
    args = ap.parse_args()
    fetch_pack(args.mod)
