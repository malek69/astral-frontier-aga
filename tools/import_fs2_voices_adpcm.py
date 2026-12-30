#!/usr/bin/env python3
"""Ekstraktor prawdziwych efektow dzwiekowych i alarmow FreeSpace 2 (sparky_fs2.vp)
-> paczka ADP1 (IMA ADPCM 4:1) dla 14-bitowego miksera Pauli na Amidze.
"""
import io
import os
import struct
import sys
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from import_fs2_heads import VP_PATH, read_vp_file
from pack_audio_adpcm import encode_ima_adpcm, decode_ima_adpcm

TARGET_WAVS = [
    "Alert_1.wav", "Alert_2.wav", "Alert_3.wav",
    "Ast_lghit.wav", "Ast_smhit.wav",
    "BS_AntiFtr.wav", "BS_LRed.wav", "BS_SRed.wav",
    "BS_dwn_1.wav", "BS_dwn_2.wav", "BS_dwn_3.wav",
    "BS_up_1.wav", "BS_up_1.5.wav",
    "BT_AntiFtr.wav", "BT_BFGreen.wav", "BT_BGreen.wav",
    "BT_LTerSlash.wav", "BT_SGreen.wav", "BT_TerSlash.wav",
    "BT_dwn_1.wav", "BT_dwn_2.wav", "BT_dwn_3.wav",
    "BT_dwn_4.wav", "BT_dwn_5.wav",
]


def wav_bytes_to_16bit_mono(raw):
    with wave.open(io.BytesIO(raw), "rb") as wf:
        ch = wf.getnchannels()
        sw = wf.getsampwidth()
        n = wf.getnframes()
        data = wf.readframes(n)
    if sw == 1:
        samples = [((b - 128) << 8) for b in data]
    elif sw == 2:
        samples = list(struct.unpack(f"<{len(data)//2}h", data))
    else:
        return []
    if ch > 1:
        samples = samples[::ch]
    return samples


def main():
    if not os.path.exists(VP_PATH):
        raise SystemExit(f"Brak pliku VP: {VP_PATH}")

    out = bytearray(b"ADP1")
    out += struct.pack(">H", 0)  # placeholder na liczbe klipow
    count = 0
    total_raw = 0
    total_comp = 0

    for nm in TARGET_WAVS:
        raw = read_vp_file(VP_PATH, nm)
        if not raw:
            continue
        try:
            samples = wav_bytes_to_16bit_mono(raw)
        except Exception:
            continue
        if not samples:
            continue
        adp = encode_ima_adpcm(samples)
        dec = decode_ima_adpcm(adp, len(samples))
        assert len(dec) == len(samples)
        name_b = nm.encode("ascii")
        out += struct.pack(">B", len(name_b)) + name_b
        out += struct.pack(">II", len(samples), len(adp)) + adp
        total_raw += len(samples) * 2
        total_comp += len(adp)
        count += 1

    struct.pack_into(">H", out, 4, count)
    out_path = os.path.join(ROOT, "data", "fs2_sfx_pack.adp")
    with open(out_path, "wb") as f:
        f.write(out)
    pct = 100.0 * len(out) / total_raw if total_raw else 0.0
    print(f"[FS2 ADP1 OK] {out_path}: {count} klipow | {total_raw} B -> {len(out)} B ({pct:.1f}%, ~4:1!)")


if __name__ == "__main__":
    main()
