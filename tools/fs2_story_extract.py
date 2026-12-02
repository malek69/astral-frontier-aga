#!/usr/bin/env python3
import glob, os, re, struct

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"

PL_MAP = str.maketrans({
    "Ą": "A", "Ć": "C", "Ę": "E", "Ł": "L", "Ń": "N", "Ó": "O", "Ś": "S", "Ź": "Z", "Ż": "Z",
    "ą": "A", "ć": "C", "ę": "E", "ł": "L", "ń": "N", "ó": "O", "ś": "S", "ź": "Z", "ż": "Z",
})

def clean_line(txt, max_len=36):
    s = txt.translate(PL_MAP).upper()
    s = re.sub(r"\$[A-Z0-9_]+", " ", s)
    s = re.sub(r"[^A-Z0-9 ]+", " ", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s[:max_len]

def wrap_lines(txt, width=35, max_lines=5):
    words = clean_line(txt, 450).split()
    lines = []
    cur = ""
    for w in words:
        if len(cur) + len(w) + (1 if cur else 0) <= width:
            cur = (cur + " " + w).strip()
        else:
            if cur:
                lines.append(cur)
            cur = w[:width]
            if len(lines) >= max_lines:
                break
    if cur and len(lines) < max_lines:
        lines.append(cur)
    while len(lines) < max_lines:
        lines.append(" ")
    return lines[:max_lines]

def read_vp_entry(vp_dir, target_lower):
    if not os.path.isdir(vp_dir):
        return None
    for vp in sorted(glob.glob(os.path.join(vp_dir, "*.vp"))):
        with open(vp, "rb") as f:
            hdr = f.read(16)
            if hdr[:4] != b"VPVP":
                continue
            _, _, diroff, num = struct.unpack("<4sIII", hdr)
            f.seek(diroff)
            for _ in range(num):
                ent = f.read(44)
                if len(ent) < 44:
                    break
                off, sz, nb, _ = struct.unpack("<II32sI", ent)
                name = next(iter(nb.split(b"\x00"))).decode("ascii", "ignore")
                if name.lower() == target_lower:
                    f.seek(off)
                    return f.read(sz)
    return None

def parse_tstrings(raw_bytes):
    if not raw_bytes:
        return {}
    txt = raw_bytes.decode("cp1250", "ignore")
    mapping = {}
    for m in re.finditer(r"(\d+)\s*,\s*\"([^\"]*)\"", txt):
        mapping[int(m.group(1))] = m.group(2)
    return mapping

def resolve_xstr(block_txt, tstrings):
    m = re.search(r"XSTR\(\s*\"([^\"]*)\"\s*,\s*(-?\d+)\s*\)", block_txt, re.S)
    if m:
        en_txt, idx = m.group(1), int(m.group(2))
        return tstrings.get(idx, en_txt)
    m2 = re.search(r"\"([^\"]+)\"", block_txt)
    return m2.group(1) if m2 else block_txt

def parse_campaign_missions(fc2_raw):
    default_list = [
        "sm1-01.fs2", "sm1-02.fs2", "sm1-03.fs2", "sm1-04.fs2", "sm1-05.fs2",
        "sm1-06.fs2", "sm1-07.fs2", "sm1-08.fs2", "sm1-09.fs2", "sm1-10.fs2"
    ]
    if not fc2_raw:
        return default_list
    txt = fc2_raw.decode("cp1250", "ignore")
    found = re.findall(r"\$Name:\s*([A-Za-z0-9_\-]+\.fs2)", txt, re.I)
    out = []
    for fn in found:
        low = fn.lower()
        if low not in out:
            out.append(low)
        if len(out) >= 10:
            break
    while len(out) < 10:
        out.append(default_list[len(out)])
    return out[:10]

def extract_mission_texts(vp_dir, fname, tstrings, fallback_spec):
    title, cmd_txt, mis_txt, obj1, obj2, vic = fallback_spec
    raw = None if not vp_dir else read_vp_entry(vp_dir, fname.lower())
    if raw:
        mt = raw.decode("cp1250", "ignore")
        m_nm = re.search(r"#Mission Info.*?\$Name:\s*(.*?)(?:\n|\r)", mt, re.S | re.I)
        if m_nm:
            resolved_title = clean_line(resolve_xstr(m_nm.group(1), tstrings), 28)
            if resolved_title:
                title = resolved_title

        m_cb = re.search(r"#Command Briefing(.*?)(?:\n#|\Z)", mt, re.S | re.I)
        if m_cb:
            m_tx = re.search(r"\$Text:\s*(.*?)\$end_multi_text", m_cb.group(1), re.S | re.I)
            if m_tx:
                cmd_txt = resolve_xstr(m_tx.group(1), tstrings)

        m_mb = re.search(r"#Briefing(.*?)(?:\n#|\Z)", mt, re.S | re.I)
        if m_mb:
            m_tx = re.search(r"\$Text:\s*(.*?)\$end_multi_text", m_mb.group(1), re.S | re.I)
            if m_tx:
                mis_txt = resolve_xstr(m_tx.group(1), tstrings)

    return {
        "title": clean_line(title, 28),
        "cmd": wrap_lines(cmd_txt, 35, 5),
        "mis": wrap_lines(mis_txt, 35, 5),
        "obj1": clean_line(obj1, 34),
        "obj2": clean_line(obj2, 34),
        "vic": clean_line(vic, 34),
    }

def build_story_assets(vp_dir=VP_DIR, force_fallback=False):
    active_vp = None if force_fallback else vp_dir
    tstrings = {} if force_fallback else parse_tstrings(read_vp_entry(vp_dir, "tstrings.tbl"))
    fc2_raw = None if force_fallback else read_vp_entry(vp_dir, "freespace2.fc2")
    mission_files = parse_campaign_missions(fc2_raw)

    fallbacks = [
        ("MISJA 1 SEKTOR CAPELLA",
         "DOWODZTWO GTVA SEKTOR CAPELLA WYKRYTO OBECNOSC ESKADR SHIVAN W POBLIZU KRAZOWNIKA GTC FENRIS",
         "TWOIM ZADANIEM JEST PRZECHWYCENIE ZWIADOWCOW SF MARA I OBRONA JEDNOSTEK SOJUSZNICZYCH",
         "CEL ZNISZCZ ZWIADOWCOW SHIVAN", "CEL ZNISZCZ OKRET SD LUCIFER", "SEKTOR CAPELLA ZABEZPIECZONY"),
        ("MISJA 2 KONWOJ OMEGA",
         "WYWIAD GTVA ALARMUJE ZE GRUPA UDERZENIOWA SHIVAN ZBLIZA SIE DO WEZLA PODPRZESTRZENNEGO",
         "OCHRONA KRAZOWNIKA FENRIS PRZED FALA BOMBOWCOW ORAZ KRAZOWNIKIEM SZTURMOWYM SHIVAN",
         "CEL ODPARCIE FALI UDERZENIOWEJ", "CEL ZNISZCZ KRAZOWNIKI SHIVAN", "KONWOJ OMEGA DOTARL DO CELU"),
        ("MISJA 3 SZTURM NA FLOTE",
         "GLOWNE SILY SHIVAN PRZEKROCZYLY BRAME NADPRZESTRZENNA CZAS NA DECYDUJACE UDERZENIE GTVA",
         "ZMASOWANY ATAK NA FLOTE WROGA ZNISZCZ ESKADRY OSLONY ORAZ DWA NISZCZYCIELE SHIVAN",
         "CEL PRZELAM OBRONE MYSLIWCOW", "CEL ZNISZCZ FLOTE NISZCZYCIELI", "FLOTA SHIVAN ROZBITA ZWYCIESTWO"),
        ("MISJA 4 ZASADZKA W MGLAWICY",
         "ROZDZIAL DRUGI ROZPOCZETY ELITARNE ESKADRY SHIVAN ZATAKOWALY Z GLEBI MGLAWICY",
         "WSPIERAJ ESKADRE ALFA W OCHRONIE KRAZOWNIKA FENRIS I PRZECHWYC JEDNOSTKE DOWODZENIA WROGA",
         "CEL ZNISZCZ ESKADRE ZASADZKI", "CEL ZNISZCZ OKRET DOWODZENIA", "MGLAWICA OCZYSZCZONA Z SIL WROGA"),
        ("MISJA 5 OBRONA WEZLA SKOKU",
         "FLOTA SHIVAN PRZEPROWADZA KONTRATAK NA KLUCZOWY WEZEL PODPRZESTRZENNY GTVA",
         "UTRZYMAJ POZYCJE WOKOL KRAZOWNIKA FENRIS I ZNISZCZ CIEZKIE KRAZOWNIKI SZTURMOWE SHIVAN",
         "CEL POWSTRZYMAJ BOMBOWCE SHIVAN", "CEL ZNISZCZ KRAZOWNIKI SZTURMOWE", "WEZEL SKOKU OBRONIONY PRZEZ GTVA"),
        ("MISJA 6 BITWA O BRAME CAPELLA",
         "OSTATECZNE STARCIE O PRZETRWANIE SOJUSZU GTVA CALA FLOTA WCHODZI DO WALKI",
         "ZNISZCZ ELITARNE MYSLIWCE OSLONY ORAZ DWA SUPERNISZCZYCIELE SHIVAN ZANIM DOJDZIE DO SKOKU",
         "CEL ZNISZCZ ELITE MYSLIWCOW", "CEL ZNISZCZ SUPERNISZCZYCIELE", "BRAMA CAPELLA OCALONA CHWALA GTVA"),
        ("MISJA 7 UDERZENIE W KONWOJ",
         "ROZDZIAL TRZECI KONTROFENSYWA GTVA KORWETA DEIMOS I KRAZOWNIK FENRIS RUSZAJA DO ATAKU",
         "OSLANIAJ KORWETE GTCV DEIMOS PRZED BOMBOWCAMI NEPHILIM I ZNISZCZ NISZCZYCIEL SHIVAN",
         "CEL ZNISZCZ BOMBOWCE NEPHILIM", "CEL ZNISZCZ NISZCZYCIEL WROGA", "KONWOJ SHIVAN ROZBITY PRZEZ GTVA"),
        ("MISJA 8 PATROL W PASIE ASTEROID",
         "WYKRYTO TAJNA BAZE WYPADOWA SHIVAN NA SKRAJU SYSTEMU PRZEPROWADZ ZWIAD BOJOWY",
         "PRZECHWYC ESKADRE SZTURMOWA NEPHILIM I ZNISZCZ DWA KRAZOWNIKI LINIOWE WROGA",
         "CEL ZNISZCZ ESKADRE SZTURMOWA", "CEL ZNISZCZ KRAZOWNIKI LINIOWE", "PAS ASTEROID OCZYSZCZONY"),
        ("MISJA 9 OBRONA KORWETY DEIMOS",
         "KORWETA GTCV DEIMOS ZOSTALA OTOCZONA PRZEZ CIEZKIE BOMBOWCE SHIVAN NATYCHMIASTOWA ODSIECZ",
         "ODPARCIE ZMASOWANEGO NALOTU NEPHILIM ORAZ ZNISZCZENIE DWOCH OKRETOW FLAGOWYCH SHIVAN",
         "CEL OCHRONA KORWETY DEIMOS", "CEL ZNISZCZ OKRETY FLAGOWE", "KORWETA DEIMOS OCALONA"),
        ("MISJA 10 FINAL WOJNY CAPELLA",
         "DECYDUJACA BITWA KAMPANII WSZYSTKIE JEDNOSTKI GTVA WCHODZA DO OSTATECZNEGO NATARCIA",
         "ZNISZCZ ELITARNA GARDE SHIVAN ORAZ OBA SUPERNISZCZYCIELE ZANIM ZAMKNA BRAME CAPELLA",
         "CEL PRZELAM GARDE SHIVAN", "CEL ZNISZCZ SUPERNISZCZYCIELE", "KAMPANIA UKONCZONA POKOJ W GTVA"),
    ]

    missions_data = [
        extract_mission_texts(active_vp, mission_files[i], tstrings, fallbacks[i])
        for i in range(10)
    ]

    asm = [
        "; ============================================================================",
        "; MODUL FABULARNY KAMPANII FREESPACE 2 (10 MISJI: SM1-01 .. SM1-10)",
        "; ============================================================================",
        "        section code,code",
        "        even",
        "fs2_camp_titles:",
        "        dc.l    " + ",".join(f"fs2_m{i}_title" for i in range(10)),
        "fs2_camp_cmd_ptrs:",
    ]
    for m_idx in range(10):
        asm.append("        dc.l    " + ",".join(f"fs2_m{m_idx}_cmd{l}" for l in range(5)))
    asm.append("fs2_camp_mis_ptrs:")
    for m_idx in range(10):
        asm.append("        dc.l    " + ",".join(f"fs2_m{m_idx}_mis{l}" for l in range(5)))
    asm.append("fs2_camp_obj1_ptrs:")
    asm.append("        dc.l    " + ",".join(f"fs2_m{i}_obj1" for i in range(10)))
    asm.append("fs2_camp_obj2_ptrs:")
    asm.append("        dc.l    " + ",".join(f"fs2_m{i}_obj2" for i in range(10)))
    asm.append("fs2_camp_vic_ptrs:")
    asm.append("        dc.l    " + ",".join(f"fs2_m{i}_vic" for i in range(10)))

    for m_idx, md in enumerate(missions_data):
        asm.append(f"fs2_m{m_idx}_title:  dc.b \"{md['title']}\",0")
        for l_idx, ln in enumerate(md["cmd"]):
            asm.append(f"fs2_m{m_idx}_cmd{l_idx}:   dc.b \"{ln}\",0")
        for l_idx, ln in enumerate(md["mis"]):
            asm.append(f"fs2_m{m_idx}_mis{l_idx}:   dc.b \"{ln}\",0")
        asm.append(f"fs2_m{m_idx}_obj1:   dc.b \"{md['obj1']}\",0")
        asm.append(f"fs2_m{m_idx}_obj2:   dc.b \"{md['obj2']}\",0")
        asm.append(f"fs2_m{m_idx}_vic:    dc.b \"{md['vic']}\",0")

    asm.append("        even")
    with open("fs2_game/fs2_story_data.i", "w") as f:
        f.write("\n".join(asm) + "\n")
    print(f"STORY CAMPAIGN 10 MISSIONS OK: {mission_files} -> fs2_game/fs2_story_data.i")

if __name__ == "__main__":
    build_story_assets()
