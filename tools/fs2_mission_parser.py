#!/usr/bin/env python3
"""
Uniwersalny parser misji FreeSpace 2 Open (.fs2) dla silnika OpenSpace AGA.
Odczytuje:
  - #Objects: $Name, $Class, $Team/IFF, $Position (x, y, z)
  - #Wings: sklad eskadr i fale posilkow
  - #Events: warunki SEXP i komunikaty misji
"""
import os, re

def parse_fs2_mission(filepath):
    txt = open(filepath, encoding="latin1", errors="ignore").read()
    objects = []
    # Wyciągnij sekcję #Objects
    m_obj = re.search(r"#Objects(.*?)(?=#Wings|#Events|#Goals|#End|\Z)", txt, re.S)
    if m_obj:
        blocks = m_obj.group(1).split("$Name:")
        for b in blocks[1:]:
            lines = [l.strip() for l in b.splitlines() if l.strip()]
            name = lines[0] if lines else "Ship"
            cls_m = re.search(r"\$Class:\s*(.+)", b)
            pos_m = re.search(r"\$Position:\s*\(\s*([-0-9.]+)\s*,\s*([-0-9.]+)\s*,\s*([-0-9.]+)\s*\)", b)
            iff_m = re.search(r"\$(?:IFF|Team):\s*(.+)", b)
            ship_cls = cls_m.group(1).strip() if cls_m else "Fighter"
            pos = tuple(float(pos_m.group(i)) for i in (1, 2, 3)) if pos_m else (0.0, 0.0, 0.0)
            iff = iff_m.group(1).strip() if iff_m else "Friendly"
            objects.append({"name": name, "class": ship_cls, "pos": pos, "iff": iff})

    wings = []
    m_wng = re.search(r"#Wings(.*?)(?=#Events|#Goals|#Waypoints|#End|\Z)", txt, re.S)
    if m_wng:
        for wb in m_wng.group(1).split("$Name:")[1:]:
            wname = wb.splitlines()[0].strip()
            waves_m = re.search(r"\$Waves:\s*(\d+)", wb)
            ships_m = re.search(r"\$Ships:\s*\((.*?)\)", wb, re.S)
            members = re.findall(r'"([^"]+)"', ships_m.group(1)) if ships_m else []
            wings.append({"name": wname, "waves": int(waves_m.group(1)) if waves_m else 1, "ships": members})

    events = []
    m_evt = re.search(r"#Events(.*?)(?=#Goals|#Waypoints|#Messages|#End|\Z)", txt, re.S)
    if m_evt:
        for eb in m_evt.group(1).split("$Formula:")[1:]:
            ename_m = re.search(r"\+Name:\s*(.+)", eb)
            events.append(ename_m.group(1).strip() if ename_m else "Event")

    return {"file": os.path.basename(filepath), "objects": objects, "wings": wings, "events": events}

if __name__ == "__main__":
    base = os.path.expanduser("~/freespace2-thea1200/packs")
    fs2_files = sorted(os.path.join(r, f) for r, _, fs in os.walk(base) for f in fs if f.lower().endswith(".fs2"))
    print(f"Znaleziono {len(fs2_files)} plikow misji .fs2 w paczkach:")
    for fp in fs2_files[:10]:
        res = parse_fs2_mission(fp)
        print(f"  - {res['file']:24s}: Obiekty={len(res['objects']):2d}, Skrzydla={len(res['wings']):2d}, Zdarzenia={len(res['events']):2d}")
        for o in res["objects"][:4]:
            print(f"      * {o['name']} [{o['class']}] ({o['iff']}) pos={o['pos']}")
