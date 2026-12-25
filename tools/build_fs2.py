import subprocess
import struct

def write_lha_archive(lha_path, base_dir):
    out = bytearray()
    for r_dir, dirs, files in os.walk(base_dir):
        dirs.sort()
        for fn in sorted(files):
            fp = os.path.join(r_dir, fn)
            rel = os.path.relpath(fp, base_dir).replace("/", "\\")
            data = open(fp, "rb").read()
            sz = len(data)
            crc = 0
            for b in data:
                crc ^= b
                for _ in range(8):
                    crc = (crc >> 1) ^ 0xA001 if (crc & 1) else (crc >> 1)
            name_b = rel.encode("ascii", "ignore")
            hdr = bytearray([0, 0])
            hdr.extend(b"-lh0-")
            hdr.extend(struct.pack("<I", sz))
            hdr.extend(struct.pack("<I", sz))
            hdr.extend(struct.pack("<I", 0x26210000))
            hdr.extend(b"\x20\x00")
            hdr.append(len(name_b))
            hdr.extend(name_b)
            hdr.extend(struct.pack("<H", crc))
            hdr[0] = len(hdr) - 2
            hdr[1] = sum(hdr[2:]) & 0xFF
            out.extend(hdr)
            out.extend(data)
    out.append(0)
    open(lha_path, "wb").write(out)

import argparse, os, re, shutil, subprocess, zipfile
def write_whdload_info(path, slave_name="AstralFrontier.slave"):
    # Minimalna ikona WHDLoad .info dla AmigaOS / THEA1200
    hdr = bytearray(78)
    hdr[0:2] = b"\xe3\x10"
    hdr[2:4] = b"\x00\x01"
    hdr[48] = 4  # WBDISK/WBPROJECT
    open(path, "wb").write(hdr)


def pad_hunk_bodies(exe_path):
    import struct
    raw = bytearray(open(exe_path, "rb").read())
    nh = struct.unpack(">I", raw[8:12])[0]
    hdr_sz = [struct.unpack(">I", raw[20+i*4:24+i*4])[0] & 0x3FFFFFFF for i in range(nh)]
    if nh >= 2:
        h1 = struct.unpack(">I", raw[24:28])[0] | 0x40000000
        raw[24:28] = struct.pack(">I", h1)
    out = bytearray(raw[:20+nh*4])
    pos = 20 + nh*4
    for h in range(nh):
        t = struct.unpack(">I", raw[pos:pos+4])[0]; pos += 4
        bsz = struct.unpack(">I", raw[pos:pos+4])[0]; pos += 4
        body = raw[pos:pos+bsz*4]; pos += bsz*4
        if (t & 0x3FFFFFFF) in (0x3E9, 0x3EA) and bsz < hdr_sz[h]:
            body += b"\x00" * ((hdr_sz[h] - bsz) * 4)
            bsz = hdr_sz[h]
        out += struct.pack(">II", t, bsz) + body
        while struct.unpack(">I", raw[pos:pos+4])[0] != 0x3F2:
            rt = struct.unpack(">I", raw[pos:pos+4])[0]; out += raw[pos:pos+4]; pos += 4
            if rt == 0x3EC:
                while True:
                    c = struct.unpack(">I", raw[pos:pos+4])[0]; out += raw[pos:pos+4]; pos += 4
                    if c == 0: break
                    out += raw[pos:pos+(c+1)*4]; pos += (c+1)*4
        out += raw[pos:pos+4]; pos += 4
    open(exe_path, "wb").write(out)

def build_fs2(root, profile="thea1200", lang="pl"):
    rd = os.path.join(root, "releases")
    os.makedirs(rd, exist_ok=True)
    tmp_w = f"/tmp/_fs2_{profile}"
    shutil.rmtree(tmp_w, ignore_errors=True)
    gd, ed, dd = os.path.join(tmp_w, "fs2_game"), os.path.join(tmp_w, "engine"), os.path.join(tmp_w, "engine/sys_amiga")
    shutil.copytree(os.path.join(root, "fs2_game"), gd)
    shutil.copytree(os.path.join(root, "engine"), ed)
    shutil.copytree(os.path.join(root, "engine/sys_amiga"), dd, dirs_exist_ok=True)

    sl_p = os.path.join(ed, "whdload_slave.s")
    sl = open(sl_p).read().replace("dc.w 17,$1032", "dc.w 17,$1032").replace("dc.l $00400000", "dc.l $00780000")
    open(sl_p, "w").write(sl)

    pkg_name = "AstralFrontier_OpenSpace_AGA"
    stage = os.path.join(tmp_w, "stage")
    pkg = os.path.join(stage, pkg_name)
    os.makedirs(pkg, exist_ok=True)
    exe = os.path.join(pkg, "AstralFrontier")
    slv = os.path.join(pkg, f"{pkg_name}.slave")

    cpu = "-m68060" if profile == "060" else "-m68020"
    defs = ["-DFULL_RES", "-DWIDESCREEN_16_9"] if profile in ("thea1200", "060", "cleanroom") else []
    if profile == "060":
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

    if lang == "en":
        en_map = [
            ("XXV WIEK  LUDZKOSC WYRUSZYLA W KOSMOS NIE JAKO ZJEDNOCZONA RASA", "25TH CENTURY  HUMANITY DID NOT REACH THE STARS AS A UNITED RACE"),
            ("PO WIELKIEJ WOJNIE KOLONIE PRZYSIEGLY  NIGDY WIECEJ", "AFTER THE GREAT WAR THE COLONIES SWORE  NEVER AGAIN"),
            ("MINELO 40 LAT  FEDERACJA WYSYLA TASK FORCE 55 DO UKLADU DURIUS", "40 YEARS LATER  THE FEDERATION DISPATCHES TASK FORCE 55 TO DURIUS"),
            ("FNS ARTEMIS  KRAZOWNIK LOTNISKOWIEC PIATEJ FLOTY", "FNS ARTEMIS  FIFTH FLEET CRUISER CARRIER"),
            ("FNS ARTEMIS   PIATA FLOTA FEDERACJI SOLARIS", "FNS ARTEMIS   FIFTH FLEET ATLANTIC FEDERATION"),
            ("KPT GILES AHAB CAVILL   DOWODCA SKRZYDLA", "CAPT GILES AHAB CAVILL   WING LEADER CAG"),
            ("WITAJ NA POKLADZIE PORUCZNIKU ROSS", "WELCOME ABOARD LIEUTENANT ROSS"),
            ("SPACJA  LPM   PRZEJDZ DO HANGARU FNS ARTEMIS", "SPACE  LMB   ENTER FNS ARTEMIS HANGAR"),
            ("SPACJA  LPM   ODPRAWA KOMUNIKATORA FLOTY", "SPACE  LMB   FLEET COMMUNIQUE BRIEFING"),
            ("KLAWISZ 1     ZMIEN OPERACJE KAMPANII SOLARIS", "KEY 1         CYCLE SOLARIS CAMPAIGN OPERATION"),
            ("KLAWISZ 3     POWTORZ PRZELOT NAD FNS ARTEMIS", "KEY 3         REPLAY FNS ARTEMIS FLYBY"),
            ("RANGA: KADET SOLARIS", "RANK: SOLARIS CADET"),
            ("ODPRAWA TAKTYCZNA ESKADRY", "SQUADRON TACTICAL BRIEFING"),
            ("UZBROJENIE GLOWNE:", "PRIMARY WEAPON:"),
            ("UZBROJENIE DODATKOWE:", "SECONDARY WEAPON:"),
            ("SPACJA  LPM   START MISJI BOJOWEJ", "SPACE  LMB   LAUNCH COMBAT SORTIE"),
            ("SOLARIS AKT 1 UKONCZONY   SEKTOR ZABEZPIECZONY", "SOLARIS ACT I COMPLETE   SECTOR SECURED"),
            ("FNS ARTEMIS POWRACA DO BAZY FLOTY", "FNS ARTEMIS RETURNS TO FLEET BASE"),
            ("OPERACJA ZAKONCZONA SUKCESEM", "OPERATION ACCOMPLISHED"),
            ("WSZYSTKIE JEDNOSTKI WROGA ZNISZCZONE", "ALL HOSTILE FORCES DESTROYED"),
            ("WYNIK KONCOWY:", "FINAL SCORE:"),
            ("NACISNIJ SPACJE LUB LPM  NASTEPNA MISJA", "PRESS SPACE OR LMB  NEXT SORTIE"),
            ("KADET", "CADET"),
            ("PORUCZNIK", "LIEUTENANT"),
            ("KAPITAN", "CAPTAIN"),
            ("KOMANDOR", "COMMANDER"),
            ("ADMIRAL", "ADMIRAL"),
            ("KADET SOLARIS", "SOLARIS CADET"),
            ("PORUCZNIK FLOTY", "FLEET LIEUTENANT"),
            ("KAPITAN ESKADRY", "SQUADRON CAPTAIN"),
            ("KOMANDOR TASK FORCE", "TASK FORCE COMMANDER"),
            ("ADMIRAL FLOTY", "FLEET ADMIRAL"),
            ("CIAG SILNIKA", "THROTTLE"),
            ("PODSYS", "SUBSYS"),
            ("KADLUB GLOWNY", "MAIN HULL"),
            ("DYSTANS CELU", "TARGET DIST"),
            ("TARCZE VIPER DEFENDER", "VIPER DEFENDER SHIELDS"),
            ("ATAKUJ MOJ CEL", "ATTACK MY TARGET"),
            ("ZESTRZELENIA", "KILLS"),
            ("AKT I SOLARIS", "ACT I SOLARIS"),
            ("AKT II BLACK SUN", "ACT II BLACK SUN"),
            ("AKT III ALBION", "ACT III ALBION"),
            ("DZIALKA", "PRIMARY"),
            ("RAKIETY", "SECONDARY"),
            ("KOMUNIKATOR FLOTY SOLARIS   TRANSKRYPT VN", "SOLARIS FLEET COMMUNIQUE   VN TRANSCRIPT"),
            ("CELE OPERACJI TASK FORCE 55", "TASK FORCE 55 MISSION OBJECTIVES"),
            ("SPACJA  LPM   KOLEJNA STRONA DIALOGU VN", "SPACE  LMB   NEXT VN DIALOGUE PAGE"),
            ("ENTER         NATYCHMIASTOWY START MISJI BOJOWEJ", "ENTER         LAUNCH COMBAT SORTIE NOW"),
            ("TARCZE:", "SHIELDS:"),
            ("KADLUB:", "HULL:"),
            ("PREDKOSC:", "SPEED:"),
            ("ENERGIA:", "ENERGY:"),
            ("CEL:", "TARGET:"),
            ("BRAK CELU", "NO TARGET"),
            ("RAKIETY:", "MISSILES:"),
            ("WYNIK:", "SCORE:"),
            ("FALA:", "WAVE:"),
        ]
        for fn in os.listdir(gd):
            if fn.endswith((".s", ".i")):
                fp = os.path.join(gd, fn)
                txt = open(fp, "r", encoding="utf-8", errors="ignore").read()
                for src_w, dst_w in en_map:
                    txt = txt.replace(f'"{src_w}"', f'"{dst_w}"')
                open(fp, "w", encoding="utf-8").write(txt)

    obj = exe + ".o"
    obj = exe + ".o"
    subprocess.run(["vasmm68k_mot", cpu, *defs, "-Fhunk", "-nosym", "-I.", "-I../engine", "-I../demo_v1", "freespace2.s", "-o", obj], cwd=gd, check=True)
    ld_f = obj + ".ld"; open(ld_f, "w").write('SECTIONS { .text : { *(code) *(rom_p) *(data) *(fs2_meshes) *(vec_ctrl) *(fastram_bss) *(aura_bss) *(fastram_zbuf) *(fs2_hw_data) *(hud_data_p) *(fs2_bss) *(fs2_hud_vars) *(fs2_cockpit_mesh) *(fs2_vp_camp) *(sintab10_p) *(fs2_tex_src) *(sintab_p) *(ipc_p) } .chip : { *(chip_mod) } }\n'); subprocess.run(["vlink", "-bamigahunk", "-gc-empty", "-s", "-T", ld_f, obj, "-o", exe], check=True); os.remove(ld_f)
    os.remove(obj)
    pad_hunk_bodies(exe)
    subprocess.run(["vasmm68k_mot", "-m68020", "-Fhunkexe", "-kick1hunks", "-pic", "-no-opt", "-nosym", "-I.", "whdload_slave.s", "-o", slv], cwd=ed, check=True)
    os.chmod(exe, 0o755)
    if os.path.exists(os.path.join(root, "README.txt")):
        shutil.copy2(os.path.join(root, "README.txt"), os.path.join(pkg, "README.txt"))
    for d_src in (os.path.join(root, "data"), os.path.join(gd, "data")):
        if os.path.isdir(d_src):
            shutil.copytree(d_src, os.path.join(pkg, "data"), dirs_exist_ok=True)

    tt = (f"SLAVE={pkg_name}.slave", "NoMMU", "Cache")
    write_whdload_info(os.path.join(pkg, f"{pkg_name}.info"), tt)
    write_whdload_info(os.path.join(stage, f"{pkg_name}.info"), tt)

    sfx = lang.upper()
    zip_path = os.path.join(rd, f"AstralFrontier_Solaris_AGA_{sfx}_FSUAE.zip")
    if os.path.exists(zip_path): os.remove(zip_path)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("S/startup-sequence", f"stack 65536\ncd {pkg_name}\nAstralFrontier\n")
        for r_dir, dirs, files in os.walk(stage):
            dirs.sort()
            for fn in sorted(files):
                fp = os.path.join(r_dir, fn)
                zf.write(fp, os.path.relpath(fp, stage))
    lha_path = os.path.join(rd, f"AstralFrontier_Solaris_AGA_{sfx}.lha")
    if os.path.exists(lha_path): os.remove(lha_path)
    write_lha_archive(lha_path, stage)
    hdf_path = os.path.join(rd, f"AstralFrontier_Solaris_AGA_{sfx}.hdf")
    write_bootable_hdf(hdf_path, stage, pkg_name)
    shutil.rmtree(tmp_w, ignore_errors=True)
    print(f"BUILD OK [{profile} / {sfx}]:\n  ZIP: {zip_path}\n  LHA: {lha_path}\n  HDF: {hdf_path}")

def write_bootable_hdf(hdf_path, stage_dir, pkg_name):
    if os.path.exists(hdf_path):
        os.remove(hdf_path)
    total_bytes = 0
    for r_dir, _, files in os.walk(stage_dir):
        for fn in files:
            if len(fn) <= 30:
                total_bytes += os.path.getsize(os.path.join(r_dir, fn))
    img_mb = max(8, int((total_bytes * 1.25) // (1024 * 1024)) + 2)
    with open(hdf_path, "wb") as f:
        f.truncate(img_mb * 1024 * 1024)

    startup_tmp = os.path.join(stage_dir, "_startup_tmp")
    with open(startup_tmp, "w", newline="\n") as f:
        f.write(f"stack 65536\ncd {pkg_name}\nAstralFrontier\n")

    try:
        cmds = [
            "xdftool", hdf_path,
            "format", "AstralFrontier", "ffs",
            "+", "boot", "install",
            "+", "makedir", "S",
            "+", "write", startup_tmp, "S/startup-sequence",
        ]
        for r_dir, dirs, files in os.walk(stage_dir):
            dirs[:] = [d for d in sorted(dirs) if len(d) <= 30]
            rel_dir = os.path.relpath(r_dir, stage_dir)
            if rel_dir != ".":
                amiga_dir = rel_dir.replace(os.sep, "/")
                cmds.extend(["+", "makedir", amiga_dir])
            for fn in sorted(files):
                if fn == "_startup_tmp" or len(fn) > 30:
                    continue
                fp = os.path.join(r_dir, fn)
                amiga_fp = os.path.relpath(fp, stage_dir).replace(os.sep, "/")
                cmds.extend(["+", "write", fp, amiga_fp])

        subprocess.run(cmds, check=True, stdout=subprocess.DEVNULL)
    finally:
        if os.path.exists(startup_tmp):
            os.remove(startup_tmp)

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", choices=("standard", "thea1200", "060", "cleanroom"), default="thea1200")
    ap.add_argument("--lang", choices=("pl", "en", "all"), default="all")
    args = ap.parse_args()
    root = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    langs = ("pl", "en") if args.lang == "all" else (args.lang,)
    for lg in langs:
        build_fs2(root, args.profile, lg)
