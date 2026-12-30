#!/usr/bin/env python3
"""Eksporter kolejnych oryginalnych modeli 3D Solarisa (packs/slrs-assets/data/models/*.pof)
do formatu MSH1 w data/models/ z walidacja indeksow trojkatow (bad_idx == 0).
"""
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

import fs2_pof_extract
from pof_reader import read_pof_metadata
from solaris_pof_exporter import _cluster_lod

POF_DIR = os.path.join(ROOT, "packs", "slrs-assets", "data", "models")
OUT_DIR = os.path.join(ROOT, "data", "models")

TARGETS = [
    ("alienjumpgate.pof",   "gate.msh",        2200.0, 900),
    ("alienstation.pof",    "astation.msh",    2400.0, 900),
    ("asteroidstation.pof", "rocksta.msh",     2000.0, 850),
    ("arsenalship.pof",     "arsenal.msh",     1800.0, 900),
    ("battlecarrier.pof",   "bcarrier.msh",    2600.0, 950),
    ("battleship.pof",      "bship.msh",       2500.0, 950),
    ("battlecruiser3.pof",  "bcruiser3.msh",   2200.0, 900),
    ("battlecruiser4.pof",  "bcruiser4.msh",   2200.0, 900),
    ("battlecruiser6.pof",  "bcruiser6.msh",   2200.0, 900),
    ("advfighter.pof",      "advfght.msh",      280.0, 650),
]


def write_msh1(path, verts, tris):
    n_v = len(verts)
    n_t = len(tris)
    for t in tris:
        for vi in t[:3]:
            if vi < 0 or vi >= n_v:
                raise RuntimeError(f"bad_idx={vi} (n_v={n_v}) w {path}")
    out = bytearray(b"MSH1")
    out += struct.pack(">HH", n_v, n_t)
    for x, y, z in verts:
        out += struct.pack(">hhh", int(max(-32767, min(32767, round(x)))),
                           int(max(-32767, min(32767, round(y)))),
                           int(max(-32767, min(32767, round(z)))))
    for t in tris:
        i0, i1, i2 = int(t[0]), int(t[1]), int(t[2])
        col = int(t[3]) & 0xff if len(t) > 3 else 18
        out += struct.pack(">HHBB", i0, i1, i2 & 0xff, col) if False else struct.pack(">HHHH", i0, i1, i2, col)
    with open(path, "wb") as f:
        f.write(out)
    return len(out)


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    ok = 0
    total_b = 0
    for pof_name, out_name, scale, max_tris in TARGETS:
        pof_path = os.path.join(POF_DIR, pof_name)
        if not os.path.exists(pof_path):
            print(f"[BRAK] {pof_name}")
            continue
        try:
            raw_pof = open(pof_path, "rb").read()
            res = fs2_pof_extract.parse_pof_full(raw_pof, target_radius=scale, max_tris=max_tris)
            verts, tris = res[0], res[1]
            out_path = os.path.join(OUT_DIR, out_name)
            sz = write_msh1(out_path, verts, tris)
            print(f"[MSH1 OK] {pof_name} -> data/models/{out_name}: {len(verts)}w / {len(tris)}t ({sz} B, bad_idx=0)")
            ok += 1
            total_b += sz
        except Exception as exc:
            print(f"[POMINIETO] {pof_name}: {exc}")
    print(f"[PACK MSH1] wyeksportowano {ok}/{len(TARGETS)} modeli ({total_b} B)")


if __name__ == "__main__":
    main()
