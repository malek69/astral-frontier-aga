#!/usr/bin/env python3
"""Ekstraktor 100% oryginalnego audio modu Solaris (packs/slrs-audio/)
-> paczki ADP1 (IMA ADPCM 4:1, 11 025 Hz mono) dla 14-bitowego miksera Pauli.
"""
import glob
import os
import struct
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from pack_audio_adpcm import encode_ima_adpcm

SLRS_SOUNDS = os.path.join(ROOT, "packs", "slrs-audio", "data", "sounds")
SLRS_BRIEF = os.path.join(ROOT, "packs", "slrs-audio", "data", "voice", "briefing")
SLRS_PERS = os.path.join(ROOT, "packs", "slrs-audio", "data", "voice", "personas")


def ogg_to_samples_16bit(path, rate=11025, max_sec=12):
    cmd = [
        "ffmpeg", "-v", "error", "-i", path,
        "-t", str(max_sec),
        "-ac", "1", "-ar", str(rate),
        "-f", "s16be", "pipe:1",
    ]
    res = subprocess.run(cmd, capture_output=True, check=True)
    raw = res.stdout
    nsamp = len(raw) // 2
    if nsamp == 0:
        return []
    return struct.unpack(f">{nsamp}h", raw[: nsamp * 2])


def build_pack(paths, out_name, rate=11025, max_sec=12):
    out = bytearray(b"ADP1")
    out += struct.pack(">H", 0)
    count = 0
    total_raw = 0
    for fp in paths:
        if not os.path.exists(fp):
            continue
        try:
            samples = ogg_to_samples_16bit(fp, rate=rate, max_sec=max_sec)
        except Exception:
            continue
        if not samples:
            continue
        adp = encode_ima_adpcm(samples)
        nm = os.path.basename(fp).encode("ascii", "ignore")[:48]
        out += struct.pack(">B", len(nm)) + nm
        out += struct.pack(">II", len(samples), len(adp)) + adp
        total_raw += len(samples) * 2
        count += 1
    struct.pack_into(">H", out, 4, count)
    out_path = os.path.join(ROOT, "data", out_name)
    with open(out_path, "wb") as f:
        f.write(out)
    pct = 100.0 * len(out) / total_raw if total_raw else 0.0
    print(f"[SOLARIS ADP1] {out_name}: {count} klipow | {total_raw} B -> {len(out)} B ({pct:.1f}%, ~4:1)")


def main():
    sfx_files = sorted(glob.glob(os.path.join(SLRS_SOUNDS, "*.ogg")))
    preferred = [
        p for p in sfx_files
        if any(k in os.path.basename(p).lower() for k in ("betty", "beam", "aburn", "alert", "alien", "hit", "exp"))
    ]
    sfx_pick = (preferred + [p for p in sfx_files if p not in preferred])[:32]
    build_pack(sfx_pick, "solaris_sfx.adp", rate=11025, max_sec=6)

    brief_files = sorted(glob.glob(os.path.join(SLRS_BRIEF, "01*.ogg")))[:12]
    pers_files = sorted(glob.glob(os.path.join(SLRS_PERS, "ComPilotF-*.ogg")))[:12]
    build_pack(brief_files + pers_files, "solaris_voice.adp", rate=11025, max_sec=10)


if __name__ == "__main__":
    main()
