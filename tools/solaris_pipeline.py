#!/usr/bin/env python3
"""Zunifikowany walidator zasobow i konwersji Solarisa (Astral Frontier AGA).

Sprawdza jednym uruchomieniem:
  1. Wszystkie pakiety misji data/m00.pak..m28.pak (format SLRM, 1024 B)
  2. Modele dyskowe: shp_6.msh (MSH1), shp_7.msh (MSH1), intro_station.msh (SL3D)
  3. Tablice statkow vp_m0_ships..vp_m9_ships oraz vp_polygon_ships (po 14 wpisow!)
  4. Dostepnosc zrodel Solarisa w packs/slrs-core/data/
"""
import glob
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def check_missions():
    ok = 0
    bad = 0
    for i in range(29):
        p = os.path.join(ROOT, "data", f"m{i:02d}.pak")
        if not os.path.exists(p):
            print(f"[BRAK] data/m{i:02d}.pak")
            bad += 1
            continue
        d = open(p, "rb").read()
        if len(d) != 1024 or d[:4] != b"SLRM":
            print(f"[BAD] data/m{i:02d}.pak len={len(d)} magic={d[:4]!r}")
            bad += 1
        else:
            ok += 1
    print(f"[SLRM] misje poprawne: {ok}/29 (bledy: {bad})")
    return bad


def check_mesh(rel_path, magic):
    p = os.path.join(ROOT, rel_path)
    if not os.path.exists(p):
        print(f"[BRAK] {rel_path}")
        return 1
    d = open(p, "rb").read()
    if d[:4] != magic:
        print(f"[BAD] {rel_path}: magic={d[:4]!r} (oczekiwano {magic!r})")
        return 1
    nv, nt = struct.unpack(">HH", d[4:8])
    exp = 8 + nv * 6 + nt * 16
    ok = (len(d) == exp) or (magic == b"MSH1" and len(d) == exp + 2)
    status = "OK" if ok else f"ROZMIAR {len(d)} != {exp}"
    print(f"[{magic.decode()}] {rel_path}: {nv} w. / {nt} tr. ({len(d)} B) -> {status}")
    return 0 if ok else 1


def check_heads():
    bad = 0
    for fn in ("face_alpha.raw", "face_artemis.raw", "face_betty.raw"):
        p = os.path.join(ROOT, "data", fn)
        if not os.path.exists(p) or os.path.getsize(p) != 48 * 48:
            print(f"[BAD] data/{fn}")
            bad += 1
    print(f"[HEADS] portrety 48x48 AGA: {3 - bad}/3 (bledy: {bad})")
    return bad


def check_campaign_tables():
    p = os.path.join(ROOT, "fs2_game", "fs2_campaign_vp.i")
    txt = open(p, "r", encoding="utf-8").read()
    cur = None
    cnt = 0
    bad = 0
    checked = 0
    for line in txt.splitlines():
        m = re.match(r"^(vp_(?:m\d+|polygon)_ships):", line)
        if m:
            if cur is not None:
                checked += 1
                if cnt != 14:
                    print(f"[BAD] {cur}: {cnt} statkow (wymagane 14)")
                    bad += 1
            cur = m.group(1)
            cnt = 0
        elif line.startswith("vp_camp_"):
            if cur is not None:
                checked += 1
                if cnt != 14:
                    print(f"[BAD] {cur}: {cnt} statkow (wymagane 14)")
                    bad += 1
            cur = None
        elif cur and line.strip().startswith("dc.w "):
            cnt += 1
    if cur is not None:
        checked += 1
        if cnt != 14:
            print(f"[BAD] {cur}: {cnt} statkow (wymagane 14)")
            bad += 1
    print(f"[VP_SHIPS] sprawdzone tablice: {checked} (bledy: {bad})")
    return bad


def check_packs():
    core = os.path.join(ROOT, "packs", "slrs-core", "data")
    if not os.path.isdir(core):
        print("[INFO] packs/slrs-core/data niedostepny (opcjonalny)")
        return
    fs2 = len(glob.glob(os.path.join(core, "missions", "*.fs2")))
    vn = len(glob.glob(os.path.join(core, "fiction", "*.txt")))
    print(f"[SOLARIS SRC] misje .fs2: {fs2}, teksty VN/fiction: {vn}")


def main():
    errs = 0
    errs += check_missions()
    errs += check_mesh("data/shp_6.msh", b"MSH1")
    errs += check_mesh("data/shp_7.msh", b"MSH1")
    errs += check_mesh("data/intro_station.msh", b"MSH1")
    errs += check_campaign_tables()
    errs += check_heads()
    check_packs()
    if errs:
        print(f"WYNIK: BLEDY ({errs})")
        sys.exit(1)
    print("WYNIK: WSZYSTKIE ZASOBY SOLARISA OK!")


if __name__ == "__main__":
    main()
