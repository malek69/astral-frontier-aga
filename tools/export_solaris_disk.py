#!/usr/bin/env python3
import argparse, os, re, struct

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
CORE_DIR = os.path.join(ROOT, "packs", "slrs-core", "data", "missions")
DATA_DIR = os.path.join(ROOT, "data")
FICTION_DIR = os.path.join(ROOT, "packs", "slrs-core", "data", "fiction")

PL_TRANS = str.maketrans({
    "Ą": "A", "Ć": "C", "Ę": "E", "Ł": "L", "Ń": "N", "Ó": "O", "Ś": "S", "Ź": "Z", "Ż": "Z",
    "ą": "A", "ć": "C", "ę": "E", "ł": "L", "ń": "N", "ó": "O", "ś": "S", "ź": "Z", "ż": "Z",
})

# Slownik tlumaczenia z zachowaniem nazw wlasnych (FNS Artemis, Task Force 55, Durius, Qahtadnan, Cavill, Ross...)
EN_TO_PL_PHRASES = [
    (r"\beyes in the dark\b", "OCZY W CIEMNOSCI"),
    (r"\bfirst strike\b", "PIERWSZE UDERZENIE"),
    (r"\bblack sun\b", "CZARNE SLONCE"),
    (r"\biron curtain\b", "ZELAZNA KURTYNA"),
    (r"\bdead reckoning\b", "NAWIGACJA ZLICZENIOWA"),
    (r"\bmission successful\b", "MISJA ZAKONCZONA SUKCESEM"),
    (r"\bmission failed\b", "MISJA NIEUDANA"),
    (r"\byour fighter has the ability to strafe\b", "TWOJ MYSLIWIEC POSIADA CIAG BOCZNY I WSTECZNY"),
    (r"\blight fighters are deadly\b", "LEKKIE MYSLIWCE SA ZABOJCZE W WALCE KOLOWEJ"),
    (r"\bprotect\b", "OSLANIAJ"),
    (r"\bdestroy\b", "ZNISZCZ"),
    (r"\bdefend\b", "BRON"),
    (r"\bescort\b", "ESKORTUJ"),
    (r"\bpatrol\b", "PATROLUJ"),
    (r"\bsector\b", "SEKTOR"),
    (r"\bconvoy\b", "KONWOJ"),
    (r"\bstation\b", "STACJE"),
    (r"\binstallation\b", "INSTALACJE"),
    (r"\bhostile\b", "WROGIE"),
    (r"\benemy\b", "WROGA"),
    (r"\bfleet\b", "FLOTE"),
    (r"\bsquadron\b", "ESKADRE"),
    (r"\bwing\b", "SKRZYDLO"),
    (r"\bweapons\b", "UZBROJENIE"),
    (r"\bshields\b", "TARCZE"),
    (r"\bhull\b", "KADLUB"),
    (r"\bengines\b", "SILNIKI"),
    (r"\bincoming\b", "NADCIAGA"),
    (r"\bjump\b", "SKOK"),
    (r"\bsubspace\b", "PODPRZESTRZEN"),
    (r"\bcommand\b", "DOWODZTWO"),
    (r"\boperation\b", "OPERACJA"),
    (r"\battack\b", "ATAK"),
    (r"\bambush\b", "ZASADZKA"),
    (r"\bvictory\b", "ZWYCIESTWO"),
    (r"\bprepare\b", "PRZYGOTUJ SIE"),
    (r"\bengage\b", "ZWIAZ WALKĄ"),
    (r"\bclear\b", "CZYSTO"),
    (r"\btarget\b", "CEL"),
    (r"\bfighters\b", "MYSLIWCE"),
    (r"\bbombers\b", "BOMBOWCE"),
    (r"\bcruiser\b", "KRAZOWNIK"),
    (r"\bcorvette\b", "KORWETE"),
    (r"\bcarrier\b", "LOTNISKOWIEC"),
    (r"\btransports\b", "TRANSPORTOWCE"),
    (r"\bwe are\b", "JESTESMY"),
    (r"\bthe\b", ""),
    (r"\band\b", "I"),
    (r"\bof\b", ""),
    (r"\bin\b", "W"),
    (r"\bto\b", "DO"),
    (r"\bfor\b", "DLA"),
    (r"\bwith\b", "Z"),
    (r"\bon\b", "NA"),
    (r"\bat\b", "PRZY"),
]

PL_BRIEF_FALLBACKS = [
    ["CAVILL: TASK FORCE 55 WCHODZI W SEKTOR DURIUS", "RAMLY: RADARY WYKRYLY ESKADRY QAHTADNAN UNION", "ROSS: OSLANIAJ FNS ARTEMIS I ZNISZCZ WROGA"],
    ["MCKEARNEY: WROGIE BOMBOWCE ZBLIZAJA SIE DO FLOTY", "MATELJAN: PRZECHWYC RAIDEROW ZANIM ODPALA RAKIETY", "ROSS: UTRZYMAJ POZYCJE PRZY FNS ARTEMIS"],
    ["CAVILL: WYkryto SYGNATURY OKRETOW QAHTADNAN", "RAMLY: KRAZOWNIK SINARUS PRZYGOTOWUJE SKOK", "ROSS: ZNISZCZ OSLONE MYSLIWCOW I WIEZYCZKI"],
]

def clean_txt(s, max_len):
    s = s.translate(PL_TRANS)
    s = re.sub(r"\$[a-zA-Z0-9_]+", " ", s)
    s = re.sub(r"[^A-Za-z0-9 .,:-]+", " ", s).upper()
    s = re.sub(r"\s+", " ", s).strip()
    return s[:max_len]

def translate_to_pl(text, max_len):
    t = text.lower()
    for pat, rep in EN_TO_PL_PHRASES:
        t = re.sub(pat, rep, t)
    return clean_txt(t, max_len)

def pad_cstr(s, size):
    b = clean_txt(s, size - 1).encode("ascii", errors="ignore")
    return b + b"\x00" * (size - len(b))

def parse_vn_lines(idx, lang):
    vn_fp = os.path.join(FICTION_DIR, f"m{idx+1}_vn.txt")
    if not os.path.exists(vn_fp):
        return PL_BRIEF_FALLBACKS[idx % len(PL_BRIEF_FALLBACKS)] if lang == "pl" else []
    raw = open(vn_fp, "rb").read().decode("utf-8", errors="ignore")
    out = []
    for m in re.finditer(r'^(Cavill|Ramly|McKearney|Mateljan|Ross|Narrator)[:\s]+"?([^"\r\n]+)"?', raw, re.M):
        spk = m.group(1).upper()
        body = translate_to_pl(m.group(2), 48) if lang == "pl" else clean_txt(m.group(2), 48)
        txt = clean_txt(f"{spk}: {body}", 62)
        if txt and len(txt) > 8:
            out.append(txt)
    if len(out) < 3:
        return PL_BRIEF_FALLBACKS[idx % len(PL_BRIEF_FALLBACKS)] if lang == "pl" else ["CAVILL: TASK FORCE 55 ENTERING SECTOR DURIUS", "RAMLY: QAHTADNAN RAIDERS DETECTED ON RADAR", "ROSS: DEFEND FNS ARTEMIS AND CLEAR HOSTILES"]
    return out[:3]

def parse_xstr_list(text, tag, default_lines, lang):
    idx = text.find(tag)
    if idx == -1:
        return default_lines
    sub = text[idx:idx + 2200]
    found = []
    for m in re.finditer(r'XSTR\(\s*"([^"]+)"', sub):
        raw_s = m.group(1).strip()
        if not raw_s or raw_s.lower() == "nothing":
            continue
        line = translate_to_pl(raw_s, 62) if lang == "pl" else clean_txt(raw_s, 62)
        if line:
            found.append(line)
    res = found[:3]
    while len(res) < 3:
        res.append(default_lines[len(res)])
    return res

def parse_ships(text):
    ships = []
    obj_sec = text.split("#Objects")[1].split("#")[0] if "#Objects" in text else ""
    blocks = obj_sec.split("$Name:")[1:]
    p0 = (0.0, 0.0, 0.0)
    if blocks:
        mp0 = re.search(r'\$Location:\s*([-\d.]+)\s*,\s*([-\d.]+)\s*,\s*([-\d.]+)', blocks[0])
        if mp0:
            p0 = (float(mp0.group(1)), float(mp0.group(2)), float(mp0.group(3)))

    for b in blocks[1:11]:
        mc = re.search(r'\$Class:\s*([^\r\n]+)', b)
        mp = re.search(r'\$Location:\s*([-\d.]+)\s*,\s*([-\d.]+)\s*,\s*([-\d.]+)', b)
        mt = re.search(r'\$Team:\s*([^\r\n]+)', b)
        mh = re.search(r'\+Initial Hull:\s*(\d+)', b)
        cls = (mc.group(1) if mc else "").lower()
        team = (mt.group(1) if mt else "Hostile").lower()
        if mp:
            x = int(max(-9500, min(9500, (float(mp.group(1)) - p0[0]) * 2.2)))
            y = int(max(-650, min(650, (float(mp.group(2)) - p0[1]) * 1.4)))
            z = int(max(-9500, min(11500, (float(mp.group(3)) - p0[2]) * 2.2)))
            if abs(x) < 650 and abs(z) < 1100:
                z = 1250 + len(ships) * 180
        else:
            k = len(ships)
            x, y, z = -1800 + k * 320, ((k % 3) - 1) * 160, 1400 + k * 280

        fac = 0 if "friendly" in team else 1
        if any(w in cls for w in ("destroyer", "carrier", "battlecruiser", "station", "base", "hub")):
            stype = 3
        elif any(w in cls for w in ("corvette", "frigate", "cruiser", "cutter", "refinery")):
            stype = 2 if fac == 0 else 5
        elif any(w in cls for w in ("bomber", "gunship")):
            stype = 4
        else:
            stype = 0 if fac == 0 else 1

        base_hp = int(mh.group(1)) * 16 if (mh and stype in (2, 3, 5)) else (int(mh.group(1)) * 8 if mh else 760)
        ships.append((x, y, z, stype, fac, max(320, min(2400, base_hp))))

    hostiles = [s for s in ships if s[4] == 1 and s[5] > 0]
    if not hostiles:
        for w_i in range(4):
            stype = 4 if w_i == 3 else 1
            ships.append((-900 + w_i * 600, ((w_i % 2) * 2 - 1) * 160, 3200 + w_i * 550, stype, 1, 760))

    while len(ships) < 14:
        ships.append((0, 0, 0, 0, 0, 0))
    return ships[:14]

def get_campaign_mission_list():
    fc2 = os.path.join(CORE_DIR, "slrs-r3.fc2")
    if os.path.exists(fc2):
        raw = open(fc2, "rb").read().decode("utf-8", errors="ignore")
        names = re.findall(r'\$Filename:\s*([^\r\n]+)', raw)
        files = [n.strip() for n in names if os.path.exists(os.path.join(CORE_DIR, n.strip()))]
        if files:
            return files[:30]
    nat = lambda s: [int(t) if t.isdigit() else t.lower() for t in re.split(r'(\d+)', s)]
    return sorted([f for f in os.listdir(CORE_DIR) if f.lower().endswith(".fs2") and not f.lower().endswith("a.fs2")], key=nat)[:30]

def export_missions(lang="pl"):
    os.makedirs(DATA_DIR, exist_ok=True)
    if not os.path.isdir(CORE_DIR):
        print("Brak katalogu:", CORE_DIR)
        return
    fs2_files = get_campaign_mission_list()
    for idx, fn in enumerate(fs2_files):
        raw = open(os.path.join(CORE_DIR, fn), "rb").read().decode("utf-8", errors="ignore")
        m_name = re.search(r'\$Name:\s*XSTR\(\s*"([^"]+)"', raw)
        raw_title = m_name.group(1) if m_name else f"OPERATION {idx+1}"
        t_clean = translate_to_pl(raw_title, 26) if lang == "pl" else clean_txt(raw_title, 26)
        title = f"{idx+1}. {t_clean}"
        if lang == "pl":
            act = "AKT I  SOLARIS" if idx < 10 else ("AKT II  BLACK SUN" if idx < 20 else "AKT III  ALBION")
            def_brief = PL_BRIEF_FALLBACKS[idx % len(PL_BRIEF_FALLBACKS)]
            def_debrief = ["OPERACJA ZAKONCZONA SUKCESEM", "FLOTA SOLARIS UTRZYMALA SEKTOR DURIUS", "DOBRA ROBOTA PORUCZNIKU ROSS"]
            radio = f"DOWODZTWO  {t_clean[:20]}"
        else:
            act = "ACT I  SOLARIS" if idx < 10 else ("ACT II  BLACK SUN" if idx < 20 else "ACT III  ALBION")
            def_brief = ["FNS ARTEMIS TASK FORCE 55 DURIUS", "ELIMINATE QAHTADNAN UNION FORCES", "ESCORT CRUISER FNS ARTEMIS"]
            def_debrief = ["OPERATION COMPLETED SUCCESSFULLY", "SOLARIS FLEET SECURED SECTOR DURIUS", "GOOD WORK LIEUTENANT ROSS"]
            radio = f"COMMAND  {t_clean[:22]}"

        vn = parse_vn_lines(idx, lang)
        brief = vn if len(vn) == 3 else parse_xstr_list(raw, "#Briefing", def_brief, lang)
        debrief = parse_xstr_list(raw, "#Debriefing", def_debrief, lang)
        ships = parse_ships(raw)

        pkt = bytearray(b"SLRM")
        pkt += pad_cstr(title, 32)
        pkt += pad_cstr(act, 32)
        for line in debrief: pkt += pad_cstr(line, 64)
        for line in brief: pkt += pad_cstr(line, 64)
        pkt += pad_cstr(radio, 32)
        for x, y, z, stype, fac, hp in ships:
            pkt += struct.pack(">hhhhhh", x, y, z, stype, fac, hp)
        pkt += b"\x00" * (1024 - len(pkt))
        open(os.path.join(DATA_DIR, f"m{idx:02d}.pak"), "wb").write(pkt[:1024])
    print(f"[OK] Wyeksportowano {len(fs2_files)} misji z kampanii slrs-r3.fc2 ({lang.upper()})")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--lang", default="pl", choices=["pl", "en"])
    args = ap.parse_args()
    export_missions(args.lang)
