#!/usr/bin/env python3
import argparse, math, os, re, struct, subprocess, tempfile, zipfile
from fs2_pof_extract import parse_pof_full

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
GD = os.path.join(ROOT, "fs2_game")

def clean_hud_str(s, max_len=36):
    s = re.sub(r"[^A-Za-z0-9 ]+", " ", s).upper()
    s = re.sub(r"\s+", " ", s).strip()
    return s[:max_len] if s else "OPERACJA TAKTYCZNA"

def parse_fs2_mission(text, idx):
    m_name = re.search(r'\$Name:\s*XSTR\(\s*"([^"]+)"', text)
    title = clean_hud_str(m_name.group(1) if m_name else f"MISJA {idx+1}", 28)
    m_brief = re.search(r'\$(?:Briefing|Text):\s*XSTR\(\s*"([^"]+)"', text)
    brief = clean_hud_str(m_brief.group(1) if m_brief else "WYELIMINOWAC SILY WROGA", 36)
    radio = clean_hud_str(f"DOWODZTWO  {title}", 36)

    ships = []
    obj_sec = text.split("#Objects")[1].split("#")[0] if "#Objects" in text else ""
    for b in obj_sec.split("$Name:")[1:15]:
        mc = re.search(r'\$Class:\s*([^\r\n]+)', b)
        mp = re.search(r'\$Location:\s*([-\d.]+)\s*,\s*([-\d.]+)\s*,\s*([-\d.]+)', b)
        mt = re.search(r'\$Team:\s*([^\r\n]+)', b)
        cls = (mc.group(1) if mc else "").lower()
        team = (mt.group(1) if mt else "Hostile").lower()
        if mp:
            x = int(max(-4500, min(4500, float(mp.group(1)) * 1.5)))
            y = int(max(-600, min(600, float(mp.group(2)) * 0.5)))
            z = int(max(1800, min(7200, abs(float(mp.group(3))) * 0.8 + 1900)))
        else:
            k = len(ships)
            x, y, z = -2600 + k * 440, ((k % 3) - 1) * 180, 2000 + k * 340
        fac = 0 if ("friendly" in team or len(ships) < 2) else 1
        if fac == 0:
            stype = 0
        elif "destroyer" in cls or "capital" in cls:
            stype = 3
        elif "corvette" in cls or "frigate" in cls:
            stype = 5
        elif "cruiser" in cls:
            stype = 2
        elif "bomber" in cls:
            stype = 4
        else:
            stype = ((len(ships) - 2) % 5) + 1
        hp = 1600 if stype in (2, 3, 5) else (1050 if stype == 4 else 760)
        ships.append((x, y, z, stype, fac, hp))

    while len(ships) < 14:
        k = len(ships)
        fac = 0 if k < 2 else 1
        stype = 0 if fac == 0 else (((k - 2) % 5) + 1)
        ships.append((-2800 + k * 440, ((k % 3) - 1) * 180, 2000 + k * 340, stype, fac, 820))
    return title, brief, radio, ships[:14]

def collect_files(pack_path):
    files = {}
    if os.path.isdir(pack_path):
        for r, _, fns in os.walk(pack_path):
            for fn in fns:
                fp = os.path.join(r, fn)
                files[os.path.relpath(fp, pack_path)] = open(fp, "rb").read()
    elif pack_path.lower().endswith(".zip"):
        with zipfile.ZipFile(pack_path, "r") as zf:
            for name in zf.namelist():
                if not name.endswith("/"):
                    files[name] = zf.read(name)
    elif pack_path.lower().endswith(".vp"):
        with open(pack_path, "rb") as f:
            _, _, diroff, num = struct.unpack("<4sIII", f.read(16))
            f.seek(diroff)
            for off, sz, nb, _ in [struct.unpack("<II32sI", f.read(44)) for _ in range(num)]:
                name = nb.split(b"\x00")[0].decode("ascii", "ignore")
                if name and sz > 0:
                    f.seek(off)
                    files[name] = f.read(sz)
    return files

def import_pack(pack_path, build=True):
    files = collect_files(pack_path)
    pofs = {k: v for k, v in files.items() if k.lower().endswith(".pof") and not any(x in os.path.basename(k).lower() for x in ("ast", "debris", "wreck", "sub"))}
    fs2s = {k: v for k, v in files.items() if k.lower().endswith(".fs2") and not os.path.basename(k).lower().endswith("a.fs2")}
    print(f"Skanowanie '{os.path.basename(pack_path)}': {len(pofs)} POF, {len(fs2s)} MISJI .FS2")

    if fs2s:
        nat = lambda s: [int(t) if t.isdigit() else t.lower() for t in re.split(r'(\d+)', os.path.basename(s))]
        m_keys = sorted(fs2s.keys(), key=nat)[:10]
        while len(m_keys) < 10: m_keys.append(m_keys[-1])
        camp = ["; KAMPANIA Z PLIKOW .FS2", "        section fs2_vp_camp,data_p", "        even"]
        for i, mk in enumerate(m_keys):
            title, brief, radio, ships = parse_fs2_mission(fs2s[mk].decode("utf-8", errors="ignore"), i)
            print(f"  -> Misja {i+1}: {os.path.basename(mk)} => {title}")
            camp.extend([f'vp_m{i}_title: dc.b "{title}",0', f'vp_m{i}_brief: dc.b "{brief}",0', f'vp_m{i}_radio: dc.b "{radio}",0', "        even", f"vp_m{i}_ships:"])
            camp.extend([f"        dc.w {x},{y},{z},{st},{fac},{hp}" for x, y, z, st, fac, hp in ships])
        camp.append("        even")
        for tag, suf in [("vp_camp_titles", "title"), ("vp_camp_briefs", "brief"), ("vp_camp_radios", "radio"), ("vp_camp_ships", "ships")]:
            camp.append(f"{tag}: dc.l " + ",".join(f"vp_m{i}_{suf}" for i in range(10)))
        camp.append("        section code,code")
        open(os.path.join(GD, "fs2_campaign_vp.i"), "w").write("\n".join(camp) + "\n")

    slots = [
        ("fs2_hercules", ["fighter", "interceptor", "viper", "falcon", "herc", "apollo"], 560.0, 1000, "gtva_f"),
        ("fs2_mara",     ["scout", "raider", "mara", "dragon", "drone", "fighter2"],        540.0, 1050, "shivan_f"),
        ("fs2_fenris",   ["fenris", "leviathan", "cruiser", "battlecruiser", "frigate"],    920.0, 1150, "gtva_c"),
        ("fs2_capital",  ["lucifer", "sathanas", "destroyer", "capital", "star"],          1180.0, 1150, "shivan_c"),
        ("fs2_nephilim", ["nephilim", "seraphim", "bomber", "shaitan"],                     650.0, 950, "shivan_f"),
        ("fs2_deimos",   ["corvette", "frigate", "deimos", "aeolus", "carrier"],           1080.0, 1120, "gtva_c"),
    ]
    all_k = sorted(pofs.keys())
    if all_k:
        out = ["; MODELE 3D Z PACZKI", "        section fs2_meshes,data_p", "        even"]
        for idx, (lbl, kws, rad, mtris, fac) in enumerate(slots):
            sel = next((k for kw in kws for k in all_k if kw in os.path.basename(k).lower()), all_k[idx % len(all_k)])
            v_raw, t_raw = parse_pof_full(pofs[sel], rad, mtris, fac)
            print(f"  -> Model {lbl}: {os.path.basename(sel)} ({len(t_raw)} trojkatow)")
            out.extend([f"{lbl}_vert_count equ {len(v_raw)}", f"{lbl}_verts:"])
            out.extend([f"        dc.w    {x},{y},{z}" for x, y, z in v_raw])
            out.extend([f"{lbl}_mesh:", f"        dc.w    {len(t_raw)}"])
            for i0, i1, i2, uv0, uv1, uv2, tid, sh in t_raw:
                u0, u1, u2 = (((uv0>>8)&63)*2)<<8|((uv0&63)*2), (((uv1>>8)&63)*2)<<8|((uv1&63)*2), (((uv2>>8)&63)*2)<<8|((uv2&63)*2)
                out.append(f"        dc.w    {i0},{i2},{i1},${u0:04x},${u1:04x},${u2:04x},{tid},{sh}")
        open(os.path.join(GD, "fs2_models.i"), "w").write("\n".join(out) + "\n")

    if build:
        subprocess.run(["python3", os.path.join(ROOT, "tools", "build_fs2.py")], check=True)

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("pack", nargs="?", default=os.path.join(ROOT, "packs"))
    args = ap.parse_args()
    import_pack(args.pack)
