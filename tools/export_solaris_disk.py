#!/usr/bin/env python3
import os, re, struct

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CORE_DIR = os.path.join(ROOT, "packs", "slrs-core", "data", "missions")
DATA_DIR = os.path.join(ROOT, "data")
FICTION_DIR = os.path.join(ROOT, "packs", "slrs-core", "data", "fiction")

def parse_vn_lines(idx):
    vn_fp = os.path.join(FICTION_DIR, f"m{idx+1}_vn.txt")
    if not os.path.exists(vn_fp):
        return []
    raw = open(vn_fp, "rb").read().decode("utf-8", errors="ignore")
    out = []
    for m in re.finditer(r'^(Cavill|Ramly|McKearney|Mateljan|Narrator)\s+"([^"]+)"', raw, re.M):
        spk = m.group(1).upper()
        txt = clean_txt(f"{spk}: {m.group(2)}", 62)
        if txt:
            out.append(txt)
    return out[:3]


def clean_txt(s, max_len):
    s = re.sub(r"\$[a-zA-Z0-9_]+", " ", s)
    s = re.sub(r"[^A-Za-z0-9 .,:-]+", " ", s).upper()
    s = re.sub(r"\s+", " ", s).strip()
    return s[:max_len]

def pad_cstr(s, size):
    b = clean_txt(s, size - 1).encode("ascii", errors="ignore")
    return b + b"\x00" * (size - len(b))

def parse_xstr_list(text, tag, default_lines):
    idx = text.find(tag)
    if idx == -1:
        return default_lines
    sub = text[idx:idx + 2500]
    found = [clean_txt(m.group(1), 62) for m in re.finditer(r'XSTR\(\s*"([^"]+)"', sub) if clean_txt(m.group(1), 62)]
    res = found[:3]
    while len(res) < 3:
        res.append(default_lines[len(res)])
    return res

def parse_ships(text):
    ships = []
    obj_sec = text.split("#Objects")[1].split("#")[0] if "#Objects" in text else ""
    for b in obj_sec.split("$Name:")[1:15]:
        mc = re.search(r'\$Class:\s*([^\r\n]+)', b)
        mp = re.search(r'\$Location:\s*([-\d.]+)\s*,\s*([-\d.]+)\s*,\s*([-\d.]+)', b)
        mt = re.search(r'\$Team:\s*([^\r\n]+)', b)
        cls = (mc.group(1) if mc else "").lower()
        team = (mt.group(1) if mt else "Hostile").lower()
        if mp:
            x = int(max(-4200, min(4200, float(mp.group(1)) * 1.2)))
            y = int(max(-550, min(550, float(mp.group(2)) * 0.5)))
            z = int(max(1800, min(7000, abs(float(mp.group(3))) * 0.8 + 1900)))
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
    return ships[:14]

def export_missions():
    os.makedirs(DATA_DIR, exist_ok=True)
    if not os.path.isdir(CORE_DIR):
        print("Brak katalogu:", CORE_DIR)
        return
    nat = lambda s: [int(t) if t.isdigit() else t.lower() for t in re.split(r'(\d+)', s)]
    fs2_files = sorted([f for f in os.listdir(CORE_DIR) if f.lower().endswith(".fs2") and not f.lower().endswith("a.fs2")], key=nat)[:30]
    for idx, fn in enumerate(fs2_files):
        raw = open(os.path.join(CORE_DIR, fn), "rb").read().decode("utf-8", errors="ignore")
        m_name = re.search(r'\$Name:\s*XSTR\(\s*"([^"]+)"', raw)
        title = f"{idx+1}. " + (clean_txt(m_name.group(1), 26) if m_name else f"OPERACJA {idx+1}")
        act = "AKT I  SOLARIS" if idx < 10 else ("AKT II  BLACK SUN" if idx < 20 else "AKT III  ALBION")
        vn = parse_vn_lines(idx)
        brief = vn if len(vn) == 3 else parse_xstr_list(raw, "#Briefing", ["FNS ARTEMIS TASK FORCE 55 DURIUS", "WYELIMINOWAC SILY QAHTADNAN UNION", "OSLANIAJ KRĄZOWNIK FNS ARTEMIS"])
        debrief = parse_xstr_list(raw, "#Debriefing", ["OPERACJA ZAKONCZONA SUKCESEM", "FLOTA FEDERACJI UTRZYMALA SEKTOR", "DOBRA ROBOTA PORUCZNIKU ROSS"])
        radio = f"DOWODZTWO  {clean_txt(m_name.group(1) if m_name else fn, 20)}"
        ships = parse_ships(raw)

        pkt = bytearray(b"SLRM")
        pkt += pad_cstr(title, 32)
        pkt += pad_cstr(act, 32)
        for line in brief:
            pkt += pad_cstr(line, 64)
        for line in debrief:
            pkt += pad_cstr(line, 64)
        pkt += pad_cstr(radio, 32)
        for x, y, z, stype, fac, hp in ships:
            pkt += struct.pack(">hhhhhh", x, y, z, stype, fac, hp)
        pkt += b"\x00" * (1024 - len(pkt))
        out_fp = os.path.join(DATA_DIR, f"m{idx:02d}.pak")
        open(out_fp, "wb").write(pkt[:1024])
    print(f"WYEKSPORTOWANO {len(fs2_files)} MISJI SOLARIS DO data/m00.pak .. data/m{len(fs2_files)-1:02d}.pak")

if __name__ == "__main__":
    export_missions()
