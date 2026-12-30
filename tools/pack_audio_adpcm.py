#!/usr/bin/env python3
"""Pakowanie komunikatow glosowych 16-bit PCM BE (data/sfx16_*.bin)
do kompaktowego formatu ADP1 (IMA ADPCM 4:1, 4 bity/probke).

Format pliku data/sfx_pack.adp:
  Header: b"ADP1" + num_entries.u16 (BE)
  Dla kazdego klipu:
    name_len.u8 + name_ascii + num_samples.u32 (BE) + adpcm_len.u32 (BE) + adpcm_bytes
"""
import glob
import os
import struct

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA_DIR = os.path.join(ROOT, "data")

STEP_TABLE = [
    7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 19, 21, 23, 25, 28, 31,
    34, 37, 41, 45, 50, 55, 60, 66, 73, 80, 88, 97, 107, 118, 130, 143,
    157, 173, 190, 209, 230, 253, 279, 307, 337, 371, 408, 449, 494, 544, 598, 658,
    724, 796, 876, 963, 1060, 1166, 1282, 1411, 1552, 1707, 1878, 2066, 2272, 2499, 2749, 3024,
    3327, 3660, 4026, 4428, 4871, 5358, 5894, 6484, 7132, 7845, 8630, 9493, 10442, 11487, 12635, 13899,
    15289, 16818, 18500, 20350, 22385, 24623, 27086, 29794, 32767,
]
INDEX_TABLE = [-1, -1, -1, -1, 2, 4, 6, 8, -1, -1, -1, -1, 2, 4, 6, 8]


def encode_ima_adpcm(samples):
    predictor = 0
    index = 0
    out = bytearray()
    high_nibble = None
    for s in samples:
        step = STEP_TABLE[index]
        diff = s - predictor
        sign = 8 if diff < 0 else 0
        if sign:
            diff = -diff
        delta = 0
        vpdiff = step >> 3
        if diff >= step:
            delta |= 4
            diff -= step
            vpdiff += step
        step >>= 1
        if diff >= step:
            delta |= 2
            diff -= step
            vpdiff += step
        step >>= 1
        if diff >= step:
            delta |= 1
            vpdiff += step
        if sign:
            predictor -= vpdiff
        else:
            predictor += vpdiff
        if predictor > 32767:
            predictor = 32767
        elif predictor < -32768:
            predictor = -32768
        nibble = sign | delta
        index += INDEX_TABLE[nibble]
        if index < 0:
            index = 0
        elif index > 88:
            index = 88
        if high_nibble is None:
            high_nibble = nibble
        else:
            out.append((high_nibble << 4) | nibble)
            high_nibble = None
    if high_nibble is not None:
        out.append(high_nibble << 4)
    return bytes(out)


def decode_ima_adpcm(data, num_samples):
    predictor = 0
    index = 0
    out = []
    for b in data:
        for nibble in ((b >> 4) & 0x0f, b & 0x0f):
            if len(out) >= num_samples:
                return out
            step = STEP_TABLE[index]
            vpdiff = step >> 3
            if nibble & 4:
                vpdiff += step
            if nibble & 2:
                vpdiff += step >> 1
            if nibble & 1:
                vpdiff += step >> 2
            if nibble & 8:
                predictor -= vpdiff
            else:
                predictor += vpdiff
            if predictor > 32767:
                predictor = 32767
            elif predictor < -32768:
                predictor = -32768
            index += INDEX_TABLE[nibble]
            if index < 0:
                index = 0
            elif index > 88:
                index = 88
            out.append(predictor)
    return out


def main():
    files = sorted(glob.glob(os.path.join(DATA_DIR, "sfx16_*.bin")))
    if not files:
        raise SystemExit("Brak plikow data/sfx16_*.bin")

    out = bytearray(b"ADP1")
    out += struct.pack(">H", len(files))
    total_raw = 0
    total_comp = 0

    for fp in files:
        raw = open(fp, "rb").read()
        nsamp = len(raw) // 2
        samples = struct.unpack(f">{nsamp}h", raw[: nsamp * 2])
        adp = encode_ima_adpcm(samples)
        dec = decode_ima_adpcm(adp, nsamp)
        assert len(dec) == nsamp, f"Zla dlugosc po dekodowaniu: {fp}"
        name = os.path.basename(fp).encode("ascii")
        out += struct.pack(">B", len(name)) + name
        out += struct.pack(">II", nsamp, len(adp)) + adp
        total_raw += len(raw)
        total_comp += len(adp)
        print(f"[ADP1] {os.path.basename(fp)}: {len(raw)} B -> {len(adp)} B ({100.0*len(adp)/len(raw):.1f}%)")

    out_path = os.path.join(DATA_DIR, "sfx_pack.adp")
    with open(out_path, "wb") as f:
        f.write(out)
    print(f"[ADP1 OK] {out_path}: {total_raw} B -> {len(out)} B ({100.0*len(out)/total_raw:.1f}%, kompresja ~4:1!)")


if __name__ == "__main__":
    main()
