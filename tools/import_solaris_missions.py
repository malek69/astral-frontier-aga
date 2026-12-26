#!/usr/bin/env python3
"""
Importer prawdziwych misji Solaris v3.0.2 (.fs2) do fs2_game/fs2_campaign_vp.i.
Parsuje #Objects w packs/slrs-core/data/missions/1.fs2 .. 10.fs2 (bez regex backtracking).
"""
import os
import re

SLRS_DIR = "packs/slrs-core/data/missions"
OUT_PATH = "fs2_game/fs2_campaign_vp.i"

BRIEFS = [
    "PATROL MGLAWICY DURIUS  WYKRYJ ZWIADOWCOW",
    "PRZELAM BLOKADE MYSLIWCOW I OSLON ARTEMIS",
    "ODEPRZYJ ATAK BUNTOWNIKOW NA KONWOJ FLOTY",
    "ZNISZCZ BOMBOWCE I KRAZOWNIK UDERZENIOWY",
    "PRZECHWYC ESKADRE CIENI PRZED SKOKIEM",
    "BRON WEZLA NADPRZESTRZENNEGO PRZED FALA",
    "ZNISZCZ ELITARNE ESKADRY I NISZCZYCIELE",
    "ROZBIJ FLOTE INWAZYJNA QAHTADNAN",
    "ELIMINACJA JEDNOSTKI DOWODZENIA WROGA",
    "OSTATECZNE STARCIE O PRZETRWANIE SOLARIS",
]

RADIOS = [
    "ARTEMIS  BRAK SYGNALOW NA RADARZE  OSTROZNIE",
    "ALPHA ONE  BLOKADA PRZED NAMI  PELNY CIAG",
    "DOWODZTWO  ZDRADA W SEKTORZE  CHRON KONWOJ",
    "BETA LEAD  BOMBOWCE NA KURSIE  POTRZEBNY OGIEN",
    "ARTEMIS  ZAKLOCENIA MGLAWICY  STRZELAC NA WIDOK",
    "KONTROLA  NOWE SYGNALY Z PODPRZESTRZENI",
    "ARTEMIS  TARCZE POD OGNIEM  NIE COFAC SIE",
    "FLOTA  WSZYSTKIE ESKADRY DO ATAKU  OGNIA",
    "WYWIAD  OKRET FLAGOWY ZIDENTYFIKOWANY",
    "ARTEMIS  CALA FLOTA NA POZYCJACH  POWODZENIA",
]


def map_ship_type(cls_name: str, team: str) -> tuple[int, int]:
    """Mapuje klase z ships.tbl Solarisa na (typ 0..6, bazowe HP)."""
    c = cls_name.lower()
    if "destroyer" in c or "carrier" in c or "dreadnought" in c:
        return (6, 1650)
    if "frigate" in c or "cruiser" in c:
        return (5, 1280)
    if "corvette" in c:
        return (3, 980)
    if "bomber" in c or "attack" in c or "striker" in c:
        return (4, 720)
    if "transport" in c or "shuttle" in c or "freighter" in c:
        return (2, 820)
    if "hostile" in team.lower():
        return (1, 520)
    return (0, 920)


def parse_mission(idx: int):
    path = os.path.join(SLRS_DIR, f"{idx}.fs2")
    text = open(path, encoding="utf-8", errors="ignore").read()
    m_title = re.search(r'\$Name:\s*XSTR\("([^"]+)"', text)
    title = (m_title.group(1).upper() if m_title else f"SOLARIS M{idx}")
    title = re.sub(r'[^A-Z0-9 ]+', ' ', title).strip()[:30]

    i0 = text.find("#Objects")
    i1 = text.find("#Wings", i0 if i0 >= 0 else 0)
    blk = text[i0:i1] if (i0 >= 0 and i1 > i0) else ""

    ships = []
    for chunk in blk.split("$Name:")[1:]:
        mc = re.search(r"\$Class:\s*([^\r\n]+)", chunk)
        mt = re.search(r"\$Team:\s*([^\r\n]+)", chunk)
        mp = re.search(r"\$Location:\s*([-\d.]+),\s*([-\d.]+),\s*([-\d.]+)", chunk)
        if not (mc and mt and mp):
            continue
        cls_name = mc.group(1).strip()
        team = mt.group(1).strip()
        if cls_name.lower() in ("player", "none"):
            continue
        x, y, z = float(mp.group(1)), float(mp.group(2)), float(mp.group(3))
        fac = 1 if "hostile" in team.lower() else 0
        stype, hp = map_ship_type(cls_name, team)
        # Skalowanie HP wg numeru misji (1..10)
        hp = int(hp * (0.85 + 0.08 * (idx - 1)))
        ships.append((x, y, z, stype, fac, hp))

    # Normalizacja pozycji do strefy walki gry: X in [-2400..2400], Y in [-260..260], Z in [1800..6400]
    if not ships:
        raise RuntimeError(f"Brak obiektow w {path}")

    # TM-062: realistyczna progresja trudnosci jak w Solaris / FreeSpace 2:
    #   M0 (patrol): 3 sojusznikow vs 4 zwiadowcow (czytelny start!)
    #   M1: 3 vs 5, M2: 3 vs 6, ..., wyzsze misje: do 2 vs 12 + okrety liniowe
    friends = [s for s in ships if s[4] == 0]
    enemies = [s for s in ships if s[4] == 1]
    enemies.sort(key=lambda s: -s[3])  # najpierw destroyer/frigate/corvette/bomber

    if idx == 1:
        n_fr, n_en = 3, 4
    elif idx == 2:
        n_fr, n_en = 3, 5
    elif idx == 3:
        n_fr, n_en = 3, 6
    elif idx <= 5:
        n_fr, n_en = 2, 8
    else:
        n_fr, n_en = 2, 12

    selected = friends[:n_fr] + enemies[:n_en]
    # Nieaktywne sloty maja HP=0 (nie spawnuja sie w walce!)
    while len(selected) < 14:
        selected.append((0.0, 0.0, 9999.0, 1, 1, 0))
    selected = selected[:14]

    active = [s for s in selected if s[5] > 0]
    xs = [s[0] for s in active]
    ys = [s[1] for s in active]
    zs = [s[2] for s in active]
    cx, cy, cz = sum(xs)/len(xs), sum(ys)/len(ys), sum(zs)/len(zs)
    span = max(max(xs)-min(xs), max(ys)-min(ys), max(zs)-min(zs), 1.0)
    scale = 6800.0 / span

    out = []
    for x, y, z, stype, fac, hp in selected:
        if hp <= 0:
            out.append([0, 0, 9999, stype, fac, 0])
            continue
        nx = max(-2800.0, min(2800.0, (x - cx) * scale))
        ny = max(-360.0, min(360.0, (y - cy) * scale))
        if fac == 0:
            nz = max(1400.0, min(2600.0, 1900.0 + (z - cz) * scale * 0.25))
        else:
            nz = max(3200.0, min(6800.0, 4800.0 + (z - cz) * scale * 0.45))
        out.append([nx, ny, nz, stype, fac, hp])

    # Deterministyczna relaksacja sfer TYLKO dla aktywnych statkow (hp > 0)
    import math
    for _ in range(40):
        moved = False
        for i in range(len(out)):
            if out[i][5] <= 0:
                continue
            for j in range(i + 1, len(out)):
                if out[j][5] <= 0:
                    continue
                ri = 1500.0 if out[i][3] in (2, 3, 5, 6) else 950.0
                rj = 1500.0 if out[j][3] in (2, 3, 5, 6) else 950.0
                min_d = ri + rj
                dx = out[i][0] - out[j][0]
                dy = out[i][1] - out[j][1]
                dz = out[i][2] - out[j][2]
                d = math.sqrt(dx*dx + dy*dy + dz*dz)
                if d < min_d:
                    if d < 1.0:
                        dx, dy, dz, d = 1.0, 0.2, 0.5, 1.14
                    push = (min_d - d) * 0.52
                    nx, ny, nz = dx / d, dy / d, dz / d
                    out[i][0] += nx * push
                    out[i][1] = max(-420.0, min(420.0, out[i][1] + ny * push * 0.4))
                    out[i][2] = max(1400.0, min(7800.0, out[i][2] + nz * push))
                    out[j][0] -= nx * push
                    out[j][1] = max(-420.0, min(420.0, out[j][1] - ny * push * 0.4))
                    out[j][2] = max(1400.0, min(7800.0, out[j][2] - nz * push))
                    moved = True
        if not moved:
            break

    return title, len(ships), [(int(s[0]), int(s[1]), int(s[2]), s[3], s[4], s[5]) for s in out]


def main():
    lines = [
        "; KAMPANIA SOLARIS v3.0.2 (WYEKSTRAHOWANA Z ORYGINALNYCH 1.fs2 .. 10.fs2)",
        "        section fs2_vp_camp,data_p",
        "        even",
    ]
    for i in range(10):
        title, raw_cnt, ships = parse_mission(i + 1)
        print(f"M{i} ({i+1}.fs2): {title} | obiektow zrodlowych: {raw_cnt} | wyeksportowano: {len(ships)}")
        lines.append(f"; --- MISJA {i} ({i+1}.fs2, {raw_cnt} obiektow zrodlowych) ---")
        lines.append(f'vp_m{i}_title: dc.b "{title}",0')
        lines.append(f'vp_m{i}_brief: dc.b "{BRIEFS[i]}",0')
        lines.append(f'vp_m{i}_radio: dc.b "{RADIOS[i]}",0')
        lines.append("        even")
        lines.append(f"vp_m{i}_ships:")
        for nx, ny, nz, stype, fac, hp in ships:
            lines.append(f"        dc.w {nx},{ny},{nz},{stype},{fac},{hp}")
        lines.append("")

    lines.append("        even")
    lines.append("vp_camp_titles: dc.l " + ",".join(f"vp_m{i}_title" for i in range(10)))
    lines.append("vp_camp_briefs: dc.l " + ",".join(f"vp_m{i}_brief" for i in range(10)))
    lines.append("vp_camp_radios: dc.l " + ",".join(f"vp_m{i}_radio" for i in range(10)))
    lines.append("vp_camp_ships: dc.l " + ",".join(f"vp_m{i}_ships" for i in range(10)))
    lines.append("        section code,code")
    lines.append("")
    open(OUT_PATH, "w", encoding="utf-8").write("\n".join(lines))
    print("Zapisano:", OUT_PATH)


if __name__ == "__main__":
    main()
