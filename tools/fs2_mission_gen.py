import glob, os, re, struct

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"

PL_MAP = str.maketrans({
    "Ą": "A", "Ć": "C", "Ę": "E", "Ł": "L", "Ń": "N", "Ó": "O", "Ś": "S", "Ź": "Z", "Ż": "Z",
    "ą": "A", "ć": "C", "ę": "E", "ł": "L", "ń": "N", "ó": "O", "ś": "S", "ź": "Z", "ż": "Z",
})

def to_hud_ascii(text, max_len=36):
    cleaned = text.translate(PL_MAP).upper()
    cleaned = re.sub(r"[^A-Z0-9 ]+", " ", cleaned)
    cleaned = re.sub(r"\s+", " ", cleaned).strip()
    return cleaned[:max_len]

def extract_mission_pack():
    missions = list()
    for vp in sorted(glob.glob(os.path.join(VP_DIR, "*.vp"))):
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
                if name.lower().endswith(".fs2"):
                    f.seek(off)
                    raw = f.read(sz)
                    txt = raw.decode("cp1250", "ignore")
                    missions.append((name, os.path.basename(vp), txt))

    print(f"Znaleziono {len(missions)} oryginalnych plikow misji .fs2 w archiwach .vp")
    chosen = next(((n, v, t) for (n, v, t) in missions if "sm1-01" in n.lower()), next(iter(missions)) if missions else ("SM1-01.FS2", "Root_fs2.vp", ""))
    m_name, vp_name, m_txt = chosen

    m_title = re.search(r"\$Name:\s*(?:XSTR\(\s*\")?([^\"\r\n]+)", m_txt)
    m_brief = re.search(r"\$Briefing:.*?\$Текст|\$Briefing:.*?\$Text:\s*(?:XSTR\(\s*\")?([^\"\r\n]+)", m_txt, re.S)
    m_obj = re.search(r"\$Objective:\s*(?:XSTR\(\s*\")?([^\"\r\n]+)", m_txt)
    ships_found = re.findall(r"\$Name:\s*([^\r\n;]+)\s*\n\s*\$Class:\s*([^\r\n;]+)", m_txt)

    hud_title = to_hud_ascii(m_title.group(1) if m_title else "SEKTOR CAPELLA OBRONA GTVA", 34)
    hud_brief = to_hud_ascii(m_brief.group(1) if m_brief and m_brief.group(1) else "ESKADRY SHIVAN ATAKUJA KRAZOWNIK", 34)
    hud_obj = to_hud_ascii(m_obj.group(1) if m_obj else "CEL ZNISZCZ ZWIADOWCOW SHIVAN", 34)

    print(f"Wybrana misja: {m_name} ({vp_name}) -> Tytul: {hud_title} | Obiektow w pliku: {len(ships_found)}")

    asm = [
        "; ============================================================================",
        f"; DANE MISJI WYEKSTRAHOWANE Z ORYGINALNEGO PLIKU: {m_name} ({vp_name})",
        "; ============================================================================",
        f"fs2_ext_mission_title:  dc.b \"{hud_title}\",0",
        f"fs2_ext_mission_brief:  dc.b \"{hud_brief}\",0",
        f"fs2_ext_mission_obj:    dc.b \"{hud_obj}\",0",
        "        even",
    ]
    with open("fs2_game/fs2_mission_data.i", "w") as f:
        f.write("\n".join(asm) + "\n")

if __name__ == "__main__":
    extract_mission_pack()
