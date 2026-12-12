#!/usr/bin/env python3
import os, re, struct, wave, io

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"

def read_vp(vp_name, target_lower=None):
    path = os.path.join(VP_DIR, vp_name)
    with open(path, "rb") as f:
        _, _, diroff, num = struct.unpack("<4sIII", f.read(16))
        f.seek(diroff)
        entries = []
        for _ in range(num):
            off, sz, nb, _ = struct.unpack("<II32sI", f.read(44))
            name = nb.split(b"\x00")[0].decode("ascii", "ignore")
            if target_lower is None:
                entries.append(name)
            elif name.lower() == target_lower:
                f.seek(off)
                return f.read(sz)
        return entries if target_lower is None else None

def convert_campaign():
    all_files = read_vp("Root_fs2.vp")
    sm_files = sorted([n for n in all_files if re.match(r"^sm1-\d+\.fs2$", n.lower())])[:10]
    print("Konwersja misji kampanii z Root_fs2.vp:", sm_files)

    asm = ["; ORYGINALNE MISJE KAMPANII FREESPACE 2 (WYEKSTRAHOWANE Z Root_fs2.vp)",
           "        section fs2_vp_camp,data_p", "        even"]
    title_ptrs, brief_ptrs, msg_ptrs, wave_ptrs = [], [], [], []

    for idx, fn in enumerate(sm_files):
        txt = read_vp("Root_fs2.vp", fn.lower()).decode("ascii", "ignore")
        m_title = re.search(r'\$Name:\s*XSTR\("([^"]+)"', txt)
        title = (m_title.group(1) if m_title else fn).upper()[:34]
        title = re.sub(r'[^A-Z0-9 \-]', ' ', title)

        # Wyciagnij pierwsza linie opisu odprawy lub celu
        m_obj = re.search(r'\$Objective:\s*XSTR\("([^"]+)"', txt)
        brief = (m_obj.group(1) if m_obj else "PRZECHWYCIC JEDNOSTKI SHIVAN").upper()[:38]
        brief = re.sub(r'[^A-Z0-9 \-]', ' ', brief)

        # Wyciagnij pierwsza wiadomosc radiowa z misji
        m_msg = re.search(r'\$Message:\s*XSTR\("([^"]+)"', txt)
        radio = (m_msg.group(1) if m_msg else "DOWODZTWO GTVA  UWAGA NA WROGA").upper()[:38]
        radio = re.sub(r'[^A-Z0-9 \-]', ' ', radio)

        # Parsowanie obiektow ($Name, $Ship class, $Position) -> max 14 jednostek na misje
        ships = []
        for blk in txt.split("$Name:")[1:]:
            lines = blk.splitlines()
            sname = lines[0].strip()
            if sname.startswith("XSTR") or sname == "Alpha 1":
                continue
            cls_m = re.search(r'\$Ship class:\s*([^\r\n;]+)', blk)
            pos_m = re.search(r'\$Position:\s*([-\d.]+),\s*([-\d.]+),\s*([-\d.]+)', blk)
            if cls_m and pos_m:
                scls = cls_m.group(1).strip().lower()
                px, py, pz = float(pos_m.group(1)), float(pos_m.group(2)), float(pos_m.group(3))
                # Mapowanie klas okretow na modele Aura3D (0=Mara, 1=Hercules, 2=Fenris, 3=Lucifer)
                if any(k in scls for k in ("lucifer", "demon", "ravana", "juggernaut")):
                    mtype, fac, hp = 3, 1, 25000
                elif any(k in scls for k in ("fenris", "leviathan", "orion", "deimos", "cruiser", "corvette")):
                    mtype, fac, hp = 2, (1 if scls.startswith("s") else 0), 10000
                elif any(k in scls for k in ("hercules", "apollo", "valkyrie", "myrmidon", "perseus", "ulysses", "gtf", "gtb")):
                    mtype, fac, hp = 1, 0, 885
                else:
                    mtype, fac, hp = 0, 1, 820
                # Normalizacja wspolrzednych swiata na skale silnika (clamp +-16000)
                ix = max(-14000, min(14000, int(px * 2.5)))
                iy = max(-4000, min(4000, int(py * 2.5)))
                iz = max(1400, min(14000, int(abs(pz) * 2.5) + 1600))
                ships.append((ix, iy, iz, mtype, fac, hp))
            if len(ships) >= 14:
                break

        # Dopelnij do 14 slotow eskadra jesli misja ma mniej zdefiniowanych obiektow
        while len(ships) < 14:
            k = len(ships)
            fac = 0 if k < 3 else 1
            mtype = 1 if fac == 0 else 0
            hp = 885 if fac == 0 else 820
            ships.append(((k - 7) * 520, ((k % 3) - 1) * 180, 2200 + k * 420, mtype, fac, hp))

        asm.append(f"vp_m{idx}_title: dc.b \"{title}\",0")
        asm.append(f"vp_m{idx}_brief: dc.b \"{brief}\",0")
        asm.append(f"vp_m{idx}_radio: dc.b \"{radio}\",0")
        asm.append("        even")
        asm.append(f"vp_m{idx}_ships:")
        for ix, iy, iz, mtype, fac, hp in ships:
            asm.append(f"        dc.w {ix},{iy},{iz},{mtype},{fac},{hp}")
        title_ptrs.append(f"vp_m{idx}_title")
        brief_ptrs.append(f"vp_m{idx}_brief")
        msg_ptrs.append(f"vp_m{idx}_radio")
        wave_ptrs.append(f"vp_m{idx}_ships")

    asm.append("        even")
    asm.append("vp_camp_titles: dc.l " + ",".join(title_ptrs))
    asm.append("vp_camp_briefs: dc.l " + ",".join(brief_ptrs))
    asm.append("vp_camp_radios: dc.l " + ",".join(msg_ptrs))
    asm.append("vp_camp_ships:  dc.l " + ",".join(wave_ptrs))
    asm.append("        section code,code")

    with open("fs2_game/fs2_campaign_vp.i", "w") as f:
        f.write("\n".join(asm) + "\n")
    print("Wygenerowano fs2_game/fs2_campaign_vp.i (10 misji z Root_fs2.vp)!")

if __name__ == "__main__":
    convert_campaign()
