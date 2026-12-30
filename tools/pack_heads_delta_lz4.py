#!/usr/bin/env python3
"""Pakowanie pelnych 15-klatkowych animacji gadajacych glow FS2 (Head-*.ani)
z sparky_fs2.vp do bezstratnego formatu HDC1 (XOR delta + LZ4).

Format pliku data/faces_delta.lz4:
  Header: b"HDC1" + num_heads.u16 (BE)
  Dla kazdej glowy:
    w.u8 (=48), h.u8 (=48), nframes.u16 (BE)
    Dla kazdej klatki (0 = pelna, 1..N-1 = XOR z poprzednia klatka):
      comp_len.u32 (BE) + lz4_block(dane)
"""
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from import_fs2_heads import (
    VP_PATH,
    PAL_PATH,
    TARGETS,
    read_vp_file,
    decode_ani_frames,
    load_aga_pal,
    convert_to_48x48,
)
from pack_heads_lz4 import lz4_compress_block, lz4_decompress_block


ALL_HEADS = [
    ("Head-BSHa.ani", "bsh"),
    ("Head-CM1a.ani", "cm1"),
    ("Head-CM2a.ani", "cm2"),
    ("head-cm3a.ani", "cm3"),
    ("head-cm4a.ani", "cm4"),
    ("head-cm5a.ani", "cm5"),
    ("Head-TP1a.ani", "tp1"),
    ("Head-TP2a.ani", "tp2"),
    ("Head-TP3a.ani", "tp3"),
    ("Head-TP4a.ani", "tp4"),
    ("head-TP5a.ani", "tp5"),
    ("head-TP6a.ani", "tp6"),
    ("head-TP7a.ani", "tp7"),
    ("head-TP8a.ani", "tp8"),
    ("Head-VCa.ani", "vc1"),
    ("Head-VC2a.ani", "vc2"),
    ("Head-VP1a.ani", "vp1"),
    ("Head-VP2a.ani", "vp2"),
]


def main():
    if not os.path.exists(VP_PATH):
        raise SystemExit(f"Brak pliku VP: {VP_PATH}")
    dst_pal = load_aga_pal(PAL_PATH)
    out = bytearray(b"HDC1")
    out += struct.pack(">H", len(ALL_HEADS))

    total_raw = 0
    total_comp = 0
    total_frames = 0

    for ani_name, out_name in ALL_HEADS:
        raw_ani = read_vp_file(VP_PATH, ani_name)
        if not raw_ani:
            print(f"[BRAK] {ani_name}")
            continue
        nframes = struct.unpack_from("<H", raw_ani, 4)[0]
        indices = tuple(range(min(15, nframes)))
        try:
            w, h, src_pal, key_rgb, frames = decode_ani_frames(raw_ani, indices)
        except Exception as exc:
            print(f"[POMINIETO] {ani_name}: {exc}")
            continue

        out += struct.pack(">BBH", 48, 48, len(frames))
        prev = None
        head_raw = 0
        head_comp = 0
        dec_prev = None

        for fi, fr in enumerate(frames):
            img48 = convert_to_48x48(w, h, src_pal, key_rgb, fr, dst_pal)
            if prev is None:
                payload = img48
            else:
                payload = bytes(a ^ b for a, b in zip(img48, prev))
            comp = lz4_compress_block(payload)
            # Weryfikacja roundtrip bit-do-bitu!
            dec = lz4_decompress_block(comp, len(payload))
            restored = dec if dec_prev is None else bytes(a ^ b for a, b in zip(dec, dec_prev))
            assert restored == img48, f"Blad roundtrip {ani_name} klatka {fi}!"

            out += struct.pack(">I", len(comp)) + comp
            head_raw += len(img48)
            head_comp += len(comp)
            prev = img48
            dec_prev = restored
            total_frames += 1

        pct = 100.0 * head_comp / head_raw if head_raw else 0.0
        print(f"[HDC1] {ani_name}: {len(frames)} kl. | {head_raw} B -> {head_comp} B ({pct:.1f}%)")
        total_raw += head_raw
        total_comp += head_comp

    out_path = os.path.join(ROOT, "data", "faces_delta.lz4")
    with open(out_path, "wb") as f:
        f.write(out)
    pct_all = 100.0 * len(out) / total_raw if total_raw else 0.0
    print(
        f"[HDC1 OK] {out_path}: {total_frames} klatek | "
        f"{total_raw} B -> {len(out)} B ({pct_all:.1f}%, oszczednosc {total_raw - len(out)} B)"
    )


if __name__ == "__main__":
    main()
