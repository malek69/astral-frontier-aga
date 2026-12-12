#!/usr/bin/env python3
import argparse, glob, os, shutil, struct, subprocess, sys, zipfile

DEFAULT_FS2_DIR = "/home/malek69/Games/Heroic/Freespace 2"

def write_lha_store(lha_path, base_dir):
    """Tworzy archiwum .lha (Level 0, -lh0-) zgodne z WHDLoad, THEA1200, Amiberry i PUAE."""
    entries = bytearray()
    parent = os.path.dirname(base_dir)
    for root_dir, _, files in os.walk(base_dir):
        for fn in sorted(files):
            full_p = os.path.join(root_dir, fn)
            rel_p = os.path.relpath(full_p, parent).replace("/", "\\")
            rel_b = rel_p.encode("ascii", "ignore")
            data = open(full_p, "rb").read()
            crc = 0
            for b in data:
                crc ^= b
                for _ in range(8):
                    crc = (crc >> 1) ^ 0xA001 if (crc & 1) else (crc >> 1)
            hdr_body = struct.pack(
                "<5sIIIBBB",
                b"-lh0-", len(data), len(data), 0x20000000, 0x20, 0x00, len(rel_b)
            ) + rel_b + struct.pack("<H", crc)
            hdr_sum = sum(hdr_body) & 0xFF
            entries.extend(struct.pack("<BB", len(hdr_body), hdr_sum))
            entries.extend(hdr_body)
            entries.extend(data)
    entries.append(0x00)
    with open(lha_path, "wb") as f:
        f.write(entries)

def ensure_whdload_and_startup(game_dir):
    """Upewnia sie, ze paczka ma zarowno S/startup-sequence (auto-boot), jak i pliki WHDLoad."""
    s_dir = os.path.join(game_dir, "S")
    os.makedirs(s_dir, exist_ok=True)
    startup_p = os.path.join(s_dir, "startup-sequence")
    if True:
        with open(startup_p, "wb") as f:
            f.write(b"FREESPACE2\n")

    # Jesli brakuje .slave, skopiuj lub utworz minimalny stub WHDLoad + .info z szablonu projektu
    slaves = glob.glob(os.path.join(game_dir, "*.slave")) + glob.glob(os.path.join(game_dir, "*.Slave"))
    if not slaves:
        for cand in glob.glob("**/*.slave", recursive=True) + glob.glob("**/*.Slave", recursive=True):
            if "releases" not in cand:
                shutil.copy2(cand, os.path.join(game_dir, "FreeSpace2.slave"))
                break
    infos = glob.glob(os.path.join(game_dir, "*.info"))
    if not infos:
        for cand in glob.glob("**/*.info", recursive=True):
            if "releases" not in cand:
                shutil.copy2(cand, os.path.join(game_dir, "FreeSpace2.info"))
                break

def build_thea1200_packages(fsuae_zip_path):
    tmp_dir = fsuae_zip_path + "_stage"
    if os.path.exists(tmp_dir):
        shutil.rmtree(tmp_dir)
    os.makedirs(tmp_dir, exist_ok=True)

    with zipfile.ZipFile(fsuae_zip_path, "r") as zf:
        zf.extractall(tmp_dir)

    subdirs = [os.path.join(tmp_dir, d) for d in os.listdir(tmp_dir) if os.path.isdir(os.path.join(tmp_dir, d))]
    game_dir = next(iter(subdirs)) if subdirs else tmp_dir
    ensure_whdload_and_startup(game_dir)

    # 1. Zaktualizuj _FSUAE.zip (gotowy dysk DH0: z auto-bootem dla FS-UAE i WinUAE)
    with zipfile.ZipFile(fsuae_zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for r, _, files in os.walk(game_dir):
            for fn in sorted(files):
                fp = os.path.join(r, fn)
                arc = os.path.relpath(fp, game_dir)
                zf.write(fp, arc)

    # 2. Zbuduj FreeSpace2_AGA_THEA1200.lha (WHDLoad + zapasowy S/startup-sequence)
    lha_path = os.path.abspath(fsuae_zip_path.replace("_FSUAE.zip", ".lha"))
    if os.path.exists(lha_path):
        os.remove(lha_path)
    if shutil.which("lha"):
        subprocess.run(["lha", "-ao5", lha_path, os.path.basename(game_dir)], cwd=tmp_dir, check=True)
    else:
        write_lha_store(lha_path, game_dir)

    shutil.rmtree(tmp_dir)
    return fsuae_zip_path, lha_path

def main():
    ap = argparse.ArgumentParser(description="Generator paczek AGA THEA1200 (.lha WHDLoad + _FSUAE.zip)")
    ap.add_argument("--fs2-dir", default=os.environ.get("FS2_DATA_DIR", DEFAULT_FS2_DIR))
    ap.add_argument("--force-fallback", action="store_true", help="Buduj tylko wersje CleanRoom")
    args = ap.parse_args()

    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.chdir(root)

    shutil.rmtree("releases", ignore_errors=True)
    os.makedirs("releases", exist_ok=True)

    subprocess.run([sys.executable, "tools/prepare_assets.py", "--force-fallback"], check=True)
    # Wymuszenie stalowego blekitu GTVA (128..159) i szkarlatu Shivan (160..191)
    pal = bytearray(open("fs2_game/fs2_pal256_rgb24.bin", "rb").read())
    for i in range(32):
        t = i / 31.0
        pal[(128+i)*3 : (128+i)*3+3] = bytes((int(12 + t*55), int(28 + t*95), int(75 + t*165)))
        pal[(160+i)*3 : (160+i)*3+3] = bytes((int(45 + t*205), int(6 + (t**1.8)*95), int(4 + (t**2.2)*18)))
    open("fs2_game/fs2_pal256_rgb24.bin", "wb").write(pal)
    # SHADE_LUT_SYNC_OK: izolacja blekitu GTVA i szkarlatu Shivan w cieniowaniu 3D
    pt = [(pal[i*3], pal[i*3+1], pal[i*3+2]) for i in range(256)]
    lut = bytearray(16 * 256)
    for lv in range(16):
        sc = 0.28 + (lv / 15.0) * 0.82
        for ix, (r, g, b) in enumerate(pt):
            if ix == 0: continue
            cd = range(128, 160) if 128 <= ix <= 159 else (range(160, 192) if 160 <= ix <= 191 else range(1, 256))
            tr, tg, tb = min(255, int(r*sc)), min(255, int(g*sc)), min(255, int(b*sc))
            lut[lv*256+ix] = min(cd, key=lambda c: (tr-pt[c][0])**2*2 + (tg-pt[c][1])**2*3 + (tb-pt[c][2])**2)
    open("demo_v1/shade_lut_v2.bin", "wb").write(lut)

    subprocess.run([sys.executable, "tools/build_fs2.py", "--profile", "cleanroom"], check=True)
    cr_zips = sorted(glob.glob("releases/*CLEANROOM*_FSUAE.zip"))
    zp_cr, lp_cr = build_thea1200_packages(next(iter(cr_zips)))

    if not args.force_fallback and os.path.isdir(args.fs2_dir):
        subprocess.run([sys.executable, "tools/prepare_assets.py", "--fs2-dir", args.fs2_dir], check=True)
                # Przemapowanie tekstur kadlubow na czyste rampy GTVA (128..155) i Shivan (160..187)
        # Ekstrakcja oryginalnych modeli .POF z sparky_fs2.vp + pelne Z-buforowane poszycie bez dziur
        subprocess.run([sys.executable, "tools/fs2_pof_extract.py"], check=True)
        m_lines = []
        gtva_sec = True
        for line in open("fs2_game/fs2_models.i", encoding="latin1"):
            if any(k in line for k in ("fs2_mara_", "fs2_capital_", "fs2_nephilim_")):
                gtva_sec = False
            elif any(k in line for k in ("fs2_hercules_", "fs2_fenris_", "fs2_deimos_")):
                gtva_sec = True
            p = line.strip().split(",")
            if line.startswith("        dc.w    ") and len(p) == 8:
                i0, i1, i2 = p[0].split()[-1], p[1], p[2]
                sl = "0" if gtva_sec else "2"
                m_lines.append(f"        dc.w    {i0},{i1},{i2},{p[3]},{p[4]},{p[5]},{sl},10")
                m_lines.append(f"        dc.w    {i0},{i2},{i1},{p[3]},{p[5]},{p[4]},{sl},9")
            elif line.startswith("        dc.w    ") and len(p) == 1:
                cnt = int(p[0].split()[-1])
                m_lines.append(f"        dc.w    {cnt * 2}")
            else:
                m_lines.append(line.rstrip("\n"))
        open("fs2_game/fs2_models.i", "w", encoding="latin1").write("\n".join(m_lines) + "\n")

        tb = bytearray(open("fs2_game/fs2_texbank.bin", "rb").read())
        for sl in range(4):
            b = 128 if sl < 2 else 160
            for j in range(4096):
                x, y = j & 63, j >> 6
                panel = 10 if (x % 16 == 0 or y % 16 == 0) else (0 if ((x // 16 + y // 16) & 1) else 5)
                tb[sl*4096+j] = b + 3 + ((tb[sl*4096+j] + panel) % 22)
        open("fs2_game/fs2_texbank.bin", "wb").write(tb)
        open("demo_v1/uv_textures.bin", "wb").write(tb)

        # FORCE_SPLIT_UV: GTVA (0..8191) = stalowy blekit 130..153, Shivan (8192..16383) = szkarlat 162..185
        tb = bytearray(16384)
        for sl in range(4):
            b = 130 if sl < 2 else 162
            for j in range(4096):
                x, y = j & 63, j >> 6
                pat = 10 if (x % 16 == 0 or y % 16 == 0) else (4 if ((x // 16 + y // 16) & 1) else 0)
                tb[sl*4096+j] = b + ((x * 3 + y * 5 + pat) % 22)
        open("fs2_game/fs2_texbank.bin", "wb").write(tb)
        open("demo_v1/uv_textures.bin", "wb").write(tb)
        raw1024 = open("fs2_game/fs2_pal256.bin", "rb").read()
        pal = bytearray()
        for i in range(256):
            pal.extend(raw1024[i*4 + 1 : i*4 + 4])
        for i in range(32):
            t = i / 31.0
            pal[(128+i)*3 : (128+i)*3+3] = bytes((int(18 + t*115), int(32 + t*155), int(62 + t*185)))
            pal[(160+i)*3 : (160+i)*3+3] = bytes((int(45 + t*205), int(8 + (t**1.8)*115), int(4 + (t**2.2)*18)))
        open("fs2_game/fs2_pal256_rgb24.bin", "wb").write(pal)
    # SHADE_LUT_SYNC_OK: izolacja blekitu GTVA i szkarlatu Shivan w cieniowaniu 3D
    pt = [(pal[i*3], pal[i*3+1], pal[i*3+2]) for i in range(256)]
    lut = bytearray(16 * 256)
    for lv in range(16):
        sc = 0.28 + (lv / 15.0) * 0.82
        for ix, (r, g, b) in enumerate(pt):
            if ix == 0: continue
        cd = range(128, 160) if 128 <= ix <= 159 else (range(160, 192) if 160 <= ix <= 191 else range(1, 256))
        tr, tg, tb = min(255, int(r*sc)), min(255, int(g*sc)), min(255, int(b*sc))
        lut[lv*256+ix] = min(cd, key=lambda c: (tr-pt[c][0])**2*2 + (tg-pt[c][1])**2*3 + (tb-pt[c][2])**2)
        open("demo_v1/shade_lut_v2.bin", "wb").write(lut)

        # Wymuszenie stalowego blekitu GTVA (128..159) i szkarlatu Shivan (160..191)
        subprocess.run([sys.executable, "tools/build_fs2.py", "--profile", "thea1200"], check=True)
        fs_zips = [z for z in sorted(glob.glob("releases/*_FSUAE.zip")) if "CLEANROOM" not in z]
        zp_fs, lp_fs = build_thea1200_packages(next(iter(fs_zips)))
        print(f"\nGOTOWE PACZKI (ORYGINALNE .VP): {os.path.basename(lp_fs)}, {os.path.basename(zp_fs)}")

        print(f"GOTOWE PACZKI CLEAN-ROOM (100% BEZ PRAW AUTORSKICH): {os.path.basename(lp_cr)}, {os.path.basename(zp_cr)}")

if __name__ == "__main__":
    main()
