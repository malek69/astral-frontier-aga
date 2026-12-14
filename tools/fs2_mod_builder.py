#!/usr/bin/env python3
"""
OpenSpace AGA Engine — Uniwersalny Kompilator Paczek Modow FreeSpace 2 Open.
Uzycie:
  python3 tools/fs2_mod_builder.py --pack solaris --profile thea1200
"""
import argparse, os, shutil, subprocess, sys, zipfile

BASE = os.path.expanduser("~/freespace2-thea1200")
TOOLS = os.path.join(BASE, "tools")
REL = os.path.join(BASE, "releases")

def run_step(script_name, extra_args=None):
    cmd = [sys.executable, os.path.join(TOOLS, script_name)] + (extra_args or [])
    print(f"\n>>> URUCHAMIAM: {' '.join(cmd)}")
    subprocess.run(cmd, cwd=BASE, check=True)

def pack_lha(tag):
    zpath = os.path.join(REL, f"AstralFrontier_Solaris_AGA_{tag}_THEA1200.zip")
    lpath = os.path.join(REL, f"AstralFrontier_Solaris_AGA_{tag}.lha")
    tmp_dir = f"/tmp/_lha_pack_{tag}"
    shutil.rmtree(tmp_dir, ignore_errors=True)
    os.makedirs(tmp_dir, exist_ok=True)
    with zipfile.ZipFile(zpath, "r") as zf:
        zf.extractall(tmp_dir)
    if os.path.exists(lpath):
        os.remove(lpath)
    subprocess.run(["lha", "aq", lpath, *os.listdir(tmp_dir)], cwd=tmp_dir, check=True)
    shutil.rmtree(tmp_dir, ignore_errors=True)
    print(f"[OK] Spakowano archiwum Amiga LHA: {lpath}")

def main():
    ap = argparse.ArgumentParser(description="Universal FS2 Open Mod -> Amiga AGA Builder")
    ap.add_argument("--profile", default="thea1200", choices=["a1200", "thea1200"])
    ap.add_argument("--skip-models", action="store_true", help="Pomin re-eksport modeli .POF (zachowaj edycje z Workbench)")
    ap.add_argument("--skip-audio", action="store_true", help="Pomin ponowna konwersje audio .OGG")
    args = ap.parse_args()

    run_step("fs2_ai_extract.py")
    if not args.skip_models:
        run_step("solaris_pof_exporter.py")
    if not args.skip_audio:
        run_step("solaris_audio_import.py")

    for lang, tag in (("en", "EN"), ("pl", "PL")):
        run_step("export_solaris_disk.py", ["--lang", lang])
        run_step("build_fs2.py", ["--profile", args.profile, "--lang", lang])
        if args.profile == "thea1200":
            pack_lha(tag)

    print("\n========================================================")
    print(" GOTOWE! Kompletna kompilacja moda zakonczona sukcesem.")
    print("========================================================")

if __name__ == "__main__":
    main()
