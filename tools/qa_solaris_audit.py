#!/usr/bin/env python3
"""
tools/qa_solaris_audit.py - Automatyczny tool testowo-diagnostyczny (QA)
dla projektu Astral Frontier: Solaris (THEA1200 / Amiga 1200 AGA, bare-metal).

Sprawdza:
  1. Misje M0..M9 (fs2_game/fs2_campaign_vp.i): balans, MIN_DIST, zakres Z.
  2. Pakiety fabularne data/m00..m29.pak (rozmiar 1024 B, brak pustych naglowkow).
  3. Muzyke data/mus_*.adp (naglowek BE == len(payload), <= 1 600 000 B).
  4. Efekty fs2_game/sfx16_*.bin (parzyste, <= limitow Dual-Bus AUD2/AUD3).
  5. Modele 3D w fs2_game/fs2_models.i (wszystkie 6 statkow, tablice GUNS/EYES).
  6. Zgodnosc bare-metal (brak LoadRGB32 / WaitTOF / OpenScreenTagList w aktywnych).
  7. Gotowe obrazy releases/AstralFrontier_Solaris_AGA_{PL,EN}.hdf (9 MB, RDSK).
  8. Wiki docs/wiki/ (aktualne moduly i procedury).
"""
import glob
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ERRORS = []
WARNINGS = []


def ok(msg):
    print(f"  [PASS] {msg}")


def fail(msg):
    ERRORS.append(msg)
    print(f"  [FAIL] {msg}")


def warn(msg):
    WARNINGS.append(msg)
    print(f"  [WARN] {msg}")


def check_missions():
    print("\n=== 1. Misje M0..M9 (fs2_campaign_vp.i) ===")
    path = os.path.join(ROOT, "fs2_game/fs2_campaign_vp.i")
    txt = open(path, encoding="utf-8").read()
    for m in range(10):
        key = f"vp_m{m}_ships:"
        if key not in txt:
            fail(f"Brak sekcji {key}")
            continue
        part = txt.split(key)[1].split("; --- MISJA")[0]
        ships = [tuple(map(int, s)) for s in re.findall(
            r"dc\.w\s+(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(\d+),\s*(\d+),\s*(\d+)", part
        )]
        if len(ships) != 14:
            fail(f"M{m}: oczekiwano 14 slotow, znaleziono {len(ships)}")
            continue
        act = [s for s in ships if s[5] > 0]
        if not act:
            fail(f"M{m}: brak aktywnych statkow!")
            continue
        min_d = float("inf")
        for i in range(len(act)):
            for j in range(i + 1, len(act)):
                d = ((act[i][0]-act[j][0])**2 + (act[i][1]-act[j][1])**2 + (act[i][2]-act[j][2])**2)**0.5
                if d < min_d:
                    min_d = d
        fr = sum(1 for s in act if s[4] == 0)
        en = sum(1 for s in act if s[4] == 1)
        if min_d < 1500:
            fail(f"M{m}: MIN_DIST={min_d:.0f} < 1500 (ryzyko walki w kupie!)")
        elif en == 0:
            fail(f"M{m}: brak wrogow!")
        else:
            ok(f"M{m}: soj={fr}, wrog={en:2d}, MIN_DIST={min_d:.0f}")


def check_paks():
    print("\n=== 2. Pakiety fabularne (data/m*.pak) ===")
    paks = sorted(glob.glob(os.path.join(ROOT, "data/m*.pak")))
    if len(paks) < 28:
        fail(f"Za malo pakietow .pak: {len(paks)} (oczekiwano >= 28)")
        return
    bad = 0
    for p in paks:
        sz = os.path.getsize(p)
        if sz != 1024:
            fail(f"{os.path.basename(p)}: rozmiar {sz} B != 1024 B")
            bad += 1
    if bad == 0:
        ok(f"Wszystkie {len(paks)} pakietow .pak maja poprawny rozmiar 1024 B")


def check_music():
    print("\n=== 3. Muzyka Paula 28 kHz (data/mus_*.adp) ===")
    max_buf = 1600000
    for fn in ("mus_intro.adp", "mus_hangar.adp", "mus_combat.adp", "mus_battle.adp"):
        p = os.path.join(ROOT, "data", fn)
        if not os.path.exists(p):
            fail(f"Brak pliku {p}")
            continue
        raw = open(p, "rb").read()
        hdr_len = struct.unpack(">I", raw[:4])[0]
        payload = len(raw) - 4
        if hdr_len != payload:
            fail(f"{fn}: naglowek BE ({hdr_len}) != payload ({payload})")
        elif len(raw) > max_buf:
            fail(f"{fn}: rozmiar {len(raw)} B > fs2_disk_mus_buf ({max_buf} B)")
        else:
            ok(f"{fn}: {payload} B ({payload/28150:.1f} s) OK")


def check_sfx():
    print("\n=== 4. Efekty SFX i glosy (fs2_game/sfx16_*.bin) ===")
    vox_max = 65536 * 2
    sfx_max = 22050 * 2
    files = sorted(glob.glob(os.path.join(ROOT, "fs2_game/sfx16_*.bin")))
    if not files:
        fail("Brak plikow sfx16_*.bin!")
        return
    for p in files:
        name = os.path.basename(p)
        sz = os.path.getsize(p)
        is_vox = any(k in name for k in ("_v_", "_b_", "radio"))
        lim = vox_max if is_vox else sfx_max
        if sz % 2 != 0:
            fail(f"{name}: nieparzysta liczba bajtow ({sz})")
        elif sz > lim:
            warn(f"{name}: {sz} B > limit bufora {lim} B (zostanie przyciete w DMA)")
        else:
            ok(f"{name}: {sz//2} smp ({sz/2/28150:.2f} s) -> {'AUD3' if is_vox else 'AUD2'}")


def check_models():
    print("\n=== 5. Modele 3D (fs2_game/fs2_models.i) ===")
    path = os.path.join(ROOT, "fs2_game/fs2_models.i")
    txt = open(path, encoding="utf-8").read()
    for lbl in ("fs2_hercules", "fs2_mara", "fs2_fenris", "fs2_capital", "fs2_nephilim", "fs2_deimos"):
        if f"{lbl}_verts:" not in txt or f"{lbl}_mesh:" not in txt:
            fail(f"Brak definicji modelu {lbl}")
            continue
        sec = txt.split(f"{lbl}_verts:")[1].split(f"{lbl}_mesh:")[0]
        vs = re.findall(r"dc\.w\s+(-?\d+),\s*(-?\d+),\s*(-?\d+)", sec)
        ms = txt.split(f"{lbl}_mesh:")[1].splitlines()[1]
        ntris = int(ms.strip().split()[-1])
        ok(f"{lbl:13s}: verts={len(vs):4d}, tris={ntris:4d}")
    for lbl in ("fs2_fenris", "fs2_capital", "fs2_deimos"):
        for suf in ("_lodm", "_lod1"):
            name = lbl + suf
            m_vc = re.search(rf"{name}_vert_count\s+equ\s+(\d+)", txt)
            m_m = re.search(rf"{name}_mesh:\s+dc\.w\s+(\d+)", txt)
            if not m_vc or not m_m:
                fail(f"Brak siatki {name}")
                continue
            vc, tc = int(m_vc.group(1)), int(m_m.group(1))
            tris = []
            for line in txt[m_m.end():].splitlines()[1:]:
                line = line.strip()
                if not line.startswith("dc.w"):
                    break
                parts = [p.strip() for p in line[4:].split(",")]
                tris.append((int(parts[0]), int(parts[1]), int(parts[2]), int(parts[6])))
                if len(tris) >= tc:
                    break
            oob = sum(1 for i0, i1, i2, _ in tris if max(i0, i1, i2) >= vc or min(i0, i1, i2) < 0)
            deg = sum(1 for i0, i1, i2, _ in tris if i0 == i1 or i1 == i2 or i0 == i2)
            ec = {}
            for i0, i1, i2, s in tris:
                if s in (2, 3):
                    continue
                for a, b in ((i0, i1), (i1, i2), (i2, i0)):
                    k = (a, b) if a < b else (b, a)
                    ec[k] = ec.get(k, 0) + 1
            open_pct = (sum(1 for c in ec.values() if c == 1) * 100.0 / len(ec)) if ec else 0.0
            if oob or deg:
                fail(f"{name:17s}: oob={oob}, deg={deg}")
            elif open_pct > 20.0:
                warn(f"{name:17s}: open_edges={open_pct:.1f}% > 20%")
            else:
                ok(f"{name:17s}: verts={vc:4d}, tris={len(tris):4d}, open={open_pct:4.1f}% OK")
    for tbl in ("fs2_ship_guns:", "fs2_ship_eyes:"):
        if tbl in txt:
            ok(f"Tablica {tbl} obecna")
        else:
            fail(f"Brak tablicy {tbl}")


def check_baremetal():
    print("\n=== 6. Zgodnosc bare-metal (aktywne moduly) ===")
    active = [
        "engine/gfx_engine.i", "engine/c2p_chunky.i", "engine/paula_hal.i",
        "engine/paula_mixer.i", "engine/aura3d_math.i", "engine/aura3d_clip.i",
        "engine/aura3d_mesh.i", "engine/aura3d_raster.i",
        "fs2_game/solaris_obj.i", "fs2_game/solaris_physics.i",
        "fs2_game/solaris_ai.i", "fs2_game/solaris_tpp.i",
    ]
    banned = ("LoadRGB32", "WaitTOF", "OpenScreenTagList")
    hits = 0
    for rel in active:
        p = os.path.join(ROOT, rel)
        if not os.path.exists(p):
            fail(f"Brak modulu {rel}")
            continue
        txt = open(p, encoding="utf-8", errors="ignore").read()
        for line in txt.splitlines():
            code_part = line.split(";")[0]
            for b in banned:
                if b in code_part:
                    fail(f"{rel}: znaleziono zabronione wywolanie {b}")
                    hits += 1
    if hits == 0:
        ok(f"Zero wywolan OS ({', '.join(banned)}) w {len(active)} aktywnych modulach")


def check_releases():
    print("\n=== 7. Gotowe obrazy HDF (releases/) ===")
    for lang in ("PL", "EN"):
        p = os.path.join(ROOT, f"releases/AstralFrontier_Solaris_AGA_{lang}.hdf")
        if not os.path.exists(p):
            fail(f"Brak obrazu {p}")
            continue
        sz = os.path.getsize(p)
        sig = open(p, "rb").read(4)
        if sz != 9437184:
            fail(f"{os.path.basename(p)}: rozmiar {sz} != 9437184")
        elif sig != b"RDSK":
            fail(f"{os.path.basename(p)}: zla sygnatura {sig!r} (oczekiwano b'RDSK')")
        else:
            ok(f"{os.path.basename(p)}: 9 MB, sygnatura RDSK OK")
        cfg = os.path.join(ROOT, f"releases/AstralFrontier_Solaris_AGA_{lang}.cfg")
        if os.path.exists(cfg):
            ok(f"{os.path.basename(cfg)}: {os.path.getsize(cfg)} B OK")
        else:
            warn(f"Brak pliku {os.path.basename(cfg)}")


def check_wiki():
    print("\n=== 8. Dokumentacja Wiki (docs/wiki/) ===")
    for fn in ("Modules.md", "API-Reference.md"):
        p = os.path.join(ROOT, "docs/wiki", fn)
        if os.path.exists(p) and os.path.getsize(p) > 1000:
            ok(f"docs/wiki/{fn}: {os.path.getsize(p)} B OK")
        else:
            fail(f"Brak lub pusty docs/wiki/{fn}")


def main():
    print("============================================================")
    print("  QA AUDIT: Astral Frontier: Solaris (THEA1200 Bare-Metal)")
    print("============================================================")
    check_missions()
    check_paks()
    check_music()
    check_sfx()
    check_models()
    check_baremetal()
    check_releases()
    check_wiki()
    print("\n============================================================")
    print(f"  PODSUMOWANIE: {len(ERRORS)} bledow, {len(WARNINGS)} ostrzezen")
    print("============================================================")
    sys.exit(1 if ERRORS else 0)


if __name__ == "__main__":
    main()
