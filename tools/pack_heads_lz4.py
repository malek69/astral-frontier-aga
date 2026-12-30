#!/usr/bin/env python3
"""Pakuje 9 klatek gadajacych glow (face_*.raw) blokowym LZ4 (zgodny z engine/aura3d_lz4.i).

Format LZ4 block (bez frame header):
  token: [lit_len_hi:4 | match_len_hi:4] (match_len min = 4)
  uzycie: python3 tools/pack_heads_lz4.py
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAMES = [
    "face_alpha.raw", "face_alpha_f1.raw", "face_alpha_f2.raw",
    "face_artemis.raw", "face_artemis_f1.raw", "face_artemis_f2.raw",
    "face_betty.raw", "face_betty_f1.raw", "face_betty_f2.raw",
]


def lz4_compress_block(src: bytes) -> bytes:
    n = len(src)
    out = bytearray()
    ht = {}
    i = 0
    anchor = 0

    def emit_literals(lits: bytes, match_len_field: int = 0):
        ll = len(lits)
        tok = (min(ll, 15) << 4) | min(match_len_field, 15)
        out.append(tok)
        if ll >= 15:
            rem = ll - 15
            while rem >= 255:
                out.append(255)
                rem -= 255
            out.append(rem)
        out.extend(lits)

    while i + 4 <= n - 5:
        key = src[i:i + 4]
        prev = ht.get(key)
        ht[key] = i
        if prev is not None and 0 < i - prev <= 65535 and src[prev:prev + 4] == key:
            ml = 4
            while i + ml < n - 5 and src[prev + ml] == src[i + ml]:
                ml += 1
            emit_literals(src[anchor:i], ml - 4)
            off = i - prev
            out.append(off & 0xFF)
            out.append((off >> 8) & 0xFF)
            if ml - 4 >= 15:
                rem = (ml - 4) - 15
                while rem >= 255:
                    out.append(255)
                    rem -= 255
                out.append(rem)
            i += ml
            anchor = i
        else:
            i += 1

    emit_literals(src[anchor:], 0)
    return bytes(out)


def lz4_decompress_block(src: bytes, out_len: int) -> bytes:
    out = bytearray()
    i = 0
    n = len(src)
    while i < n:
        tok = src[i]
        i += 1
        ll = tok >> 4
        if ll == 15:
            while True:
                b = src[i]
                i += 1
                ll += b
                if b != 255:
                    break
        out.extend(src[i:i + ll])
        i += ll
        if len(out) >= out_len or i >= n:
            break
        off = src[i] | (src[i + 1] << 8)
        i += 2
        ml = (tok & 15) + 4
        if ml == 19:
            while True:
                b = src[i]
                i += 1
                ml += b
                if b != 255:
                    break
        for _ in range(ml):
            out.append(out[-off])
    return bytes(out[:out_len])


def main():
    raw = b"".join(open(os.path.join(ROOT, "data", fn), "rb").read() for fn in NAMES)
    packed = lz4_compress_block(raw)
    check = lz4_decompress_block(packed, len(raw))
    assert check == raw, "Blad weryfikacji roundtrip LZ4!"
    out_path = os.path.join(ROOT, "data", "faces_pack.lz4")
    open(out_path, "wb").write(packed)
    ratio = 100.0 * len(packed) / len(raw)
    print(f"[LZ4] data/faces_pack.lz4: {len(raw)} B -> {len(packed)} B ({ratio:.1f}% rozmiaru, oszczednosc {len(raw) - len(packed)} B, roundtrip OK!)")


if __name__ == "__main__":
    main()
