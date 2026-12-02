import argparse, os, re, shutil, subprocess, zipfile
from build_demo import write_whdload_info

def build_fs2(root, profile="thea1200"):
    rd = os.path.join(root, "releases")
    os.makedirs(rd, exist_ok=True)
    tmp_w = f"/tmp/_fs2_{profile}"
    shutil.rmtree(tmp_w, ignore_errors=True)
    gd, ed, dd = os.path.join(tmp_w, "fs2_game"), os.path.join(tmp_w, "engine"), os.path.join(tmp_w, "demo_v1")
    shutil.copytree(os.path.join(root, "fs2_game"), gd)
    shutil.copytree(os.path.join(root, "engine"), ed)
    shutil.copytree(os.path.join(root, "demo_v1"), dd)

    sl_p = os.path.join(ed, "whdload_slave.s")
    sl = open(sl_p).read().replace("dc.w 17,$0024", "dc.w 17,$0026").replace("dc.l $00400000", "dc.l $00780000")
    open(sl_p, "w").write(sl)

    pkg_name = f"FreeSpace2_AGA_{profile.upper()}"
    stage = os.path.join(tmp_w, "stage")
    pkg = os.path.join(stage, pkg_name)
    os.makedirs(pkg, exist_ok=True)
    exe = os.path.join(pkg, "FREESPACE2")
    slv = os.path.join(pkg, f"{pkg_name}.slave")

    cpu = "-m68060" if profile in ("thea1200", "060", "cleanroom") else "-m68020"
    defs = ["-DFULL_RES"] if profile in ("thea1200", "060", "cleanroom") else []
    if profile in ("thea1200", "060", "cleanroom"):
        defs.append("-DM68060")

    if profile == "cleanroom":
        tr_map = [
            ("FREESPACE 2", "ASTRAL FRONTIER"),
            ("GTVA", "SOLARIS"),
            ("SHIVANIE", "KRYONIE"),
            ("SHIVAN", "KRYON"),
            ("GTC FENRIS", "VALKYRIE"),
            ("FENRIS", "VALKYRIE"),
            ("GTF HERCULES", "FALCON"),
            ("HERCULES", "FALCON"),
            ("SF MARA", "VIPER"),
            ("SD LUCIFER", "LEVIATHAN"),
            ("LUCIFER", "LEVIATHAN"),
            ("NEPHILIM", "HORNET"),
            ("DEIMOS", "TITAN"),
            ("CAPELLA", "VEGA"),
            ("SUBACH HL7", "PULSE MK1"),
            ("PROMETHEUS R", "PLASMA MK2"),
            ("MX50", "STINGER"),
            ("HORNET", "STRIKER"),
        ]
        for fn in os.listdir(gd):
            if fn.endswith((".s", ".i")):
                fp = os.path.join(gd, fn)
                txt = open(fp, "r", encoding="utf-8", errors="ignore").read()
                for src_w, dst_w in tr_map:
                    txt = txt.replace(f'"{src_w}"', f'"{dst_w}"')
                    txt = re.sub(r'("[^"]*?)\b' + re.escape(src_w) + r'\b([^"]*?")', lambda m: m.group(1) + dst_w + m.group(2), txt)
                open(fp, "w", encoding="utf-8").write(txt)

    subprocess.run(["vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-kick1hunks", "-nosym", "-I.", "-I../engine", "-I../demo_v1", "freespace2.s", "-o", exe], cwd=gd, check=True)
    subprocess.run(["vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym", "-I.", "whdload_slave.s", "-o", slv], cwd=ed, check=True)
    os.chmod(exe, 0o755)
    if os.path.exists(os.path.join(root, "README.txt")):
        shutil.copy2(os.path.join(root, "README.txt"), os.path.join(pkg, "README.txt"))
    data_src = os.path.join(gd, "data")
    if os.path.isdir(data_src):
        shutil.copytree(data_src, os.path.join(pkg, "data"), dirs_exist_ok=True)

    tt = (f"SLAVE={pkg_name}.slave", "NoMMU")
    write_whdload_info(os.path.join(pkg, f"{pkg_name}.info"), tt)
    write_whdload_info(os.path.join(stage, f"{pkg_name}.info"), tt)
    os.makedirs(os.path.join(stage, "S"), exist_ok=True)
    with open(os.path.join(stage, "S", "startup-sequence"), "w") as f:
        f.write(f"cd {pkg_name}\nFREESPACE2\n")

    zip_path = os.path.join(rd, f"{pkg_name}_FSUAE.zip")
    if os.path.exists(zip_path): os.remove(zip_path)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        for r_dir, dirs, files in os.walk(stage):
            dirs.sort()
            for fn in sorted(files):
                fp = os.path.join(r_dir, fn)
                zf.write(fp, os.path.relpath(fp, stage))
    shutil.rmtree(tmp_w, ignore_errors=True)
    print(f"BUILD OK [{profile}]: {zip_path}")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", choices=("standard", "thea1200", "060", "cleanroom"), default="thea1200")
    args = ap.parse_args()
    root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    build_fs2(root, args.profile)
