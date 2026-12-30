#!/usr/bin/env python3
"""Konwerter wstawek / animacji cutscenek do formatu CDL1 (160x90 @ 10 FPS, XOR delta + LZ4).
Gotowy do streamingu z 32 MB dysku HDF na Amidze 1200 AGA.

Format pliku data/intro_cut.cdl:
  Header: b"CDL1" + width.u16 + height.u16 + fps.u8 + nframes.u16 (BE)
  Dla kazdej klatki (0 = keyframe, 1..N-1 = XOR z poprzednia klatka):
    comp_len.u32 (BE) + lz4_block(dane)
"""
import math
import os
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from pack_heads_lz4 import lz4_compress_block, lz4_decompress_block


def generate_warp_frames(w=160, h=90, nframes=30):
    """Generuje 30-klatkowa (3 s @ 10 FPS) animacje skoku nadprzestrzennego Solarisa."""
    frames = []
    cx, cy = w // 2, h // 2
    for fi in range(nframes):
        buf = bytearray(w * h)
        phase = fi * 0.45
        for y in range(h):
            dy = y - cy
            row = y * w
            for x in range(w):
                dx = x - cx
                r = math.sqrt(dx * dx + dy * dy) + 0.001
                ang = math.atan2(dy, dx)
                ring = math.sin(r * 0.35 - phase * 2.2)
                spoke = math.cos(ang * 8.0 + phase * 0.5)
                val = ring * 0.65 + spoke * 0.35
                if val > 0.65:
                    buf[row + x] = 158
                elif val > 0.35:
                    buf[row + x] = 154
                elif val > 0.05:
                    buf[row + x] = 136
                else:
                    buf[row + x] = 128
        frames.append(bytes(buf))
    return frames


def main():
    w, h, fps = 160, 90, 10
    frames = generate_warp_frames(w, h, 30)
    out = bytearray(b"CDL1")
    out += struct.pack(">HHBH", w, h, fps, len(frames))

    total_raw = 0
    prev = None
    dec_prev = None
    for fi, fr in enumerate(frames):
        payload = fr if prev is None else bytes(a ^ b for a, b in zip(fr, prev))
        comp = lz4_compress_block(payload)
        dec = lz4_decompress_block(comp, len(payload))
        restored = dec if dec_prev is None else bytes(a ^ b for a, b in zip(dec, dec_prev))
        assert restored == fr, f"Blad roundtrip klatki {fi}!"
        out += struct.pack(">I", len(comp)) + comp
        total_raw += len(fr)
        prev = fr
        dec_prev = restored

    out_path = os.path.join(ROOT, "data", "intro_cut.cdl")
    with open(out_path, "wb") as f:
        f.write(out)
    pct = 100.0 * len(out) / total_raw
    print(f"[CDL1 OK] {out_path}: {len(frames)} kl. ({w}x{h} @ {fps} FPS) | {total_raw} B -> {len(out)} B ({pct:.1f}%, roundtrip OK!)")


if __name__ == "__main__":
    main()
