#!/usr/bin/env python3
import argparse, os, struct
import numpy as np

MOODS = {
    "briefing": (b"ORBITAL BRIEFING", (428, 428, 214, 428, 508, 508, 254, 508), (214, 180, 160, 143, 160, 180, 214, 254), 6),
    "action":   (b"ACTION INTERCEPT", (320, 160, 320, 160, 285, 143, 285, 143), (160, 135, 120, 107, 120, 135, 160, 180), 4),
    "suspense": (b"DEEP ANOMALY",     (570, 570, 508, 508, 640, 640, 570, 508), (285, 254, 240, 214, 240, 254, 285, 320), 7),
    "victory":  (b"SECTOR VICTORY",   (360, 285, 240, 180, 320, 254, 214, 160), (180, 143, 120, 90,  160, 127, 107, 80),  5),
}

def generate_mod(out_path, mood="briefing"):
    m_title, bass_periods, lead_periods, spd = MOODS.get(mood, MOODS["briefing"])
    s1 = (np.sin(np.linspace(0, 2 * np.pi, 64, endpoint=False)) * 90 +
          np.sign(np.sin(np.linspace(0, 2 * np.pi, 64, endpoint=False))) * 30).astype(np.int8).tobytes()
    s2 = np.where(np.arange(64) < 24, 88, -88).astype(np.int8).tobytes()
    t3 = np.arange(512, dtype=np.float64) / 512.0
    s3 = (np.sin(2 * np.pi * (3.0 + 18.0 * np.exp(-t3 * 6.0)) * t3) * np.exp(-t3 * 4.5) * 115).astype(np.int8).tobytes()
    samples = (
        (b"SYNTH BASS".ljust(22, b"\x00"), len(s1) // 2, 0, 62, 0, len(s1) // 2, s1),
        (b"CYBER LEAD".ljust(22, b"\x00"), len(s2) // 2, 0, 52, 0, len(s2) // 2, s2),
        (b"PULSE KICK".ljust(22, b"\x00"), len(s3) // 2, 0, 64, 0, 1, s3),
    )
    hdr = bytearray(m_title.ljust(20, b"\x00"))
    for idx in range(31):
        if idx < len(samples):
            nm, wlen, ft, vol, rpt, rlen, _ = samples[idx]
            hdr += nm + struct.pack(">HBBHH", wlen, ft, vol, rpt, rlen)
        else:
            hdr += b"\x00" * 22 + struct.pack(">HBBHH", 0, 0, 0, 0, 1)
    pat_order = bytearray(128)
    pat_order[0:2] = b"\x00\x01"
    hdr += struct.pack("BB", 2, 127) + bytes(pat_order) + b"M.K."

    pat_data = bytearray()
    for pat_idx in range(2):
        for row in range(64):
            bp = bass_periods[(row // 4 + pat_idx * 2) % 8] if (row % 2 == 0) else 0
            bs = 1 if bp else 0
            pat_data += struct.pack(">BBBB", (bs & 0xF0) | ((bp >> 8) & 0x0F), bp & 0xFF, ((bs & 0x0F) << 4) | (0x0F if row == 0 else 0), spd if row == 0 else 0)
            lp = lead_periods[(row // 2 + pat_idx) % 8] if (row % 4 == 0) else 0
            ls = 2 if lp else 0
            pat_data += struct.pack(">BBBB", (ls & 0xF0) | ((lp >> 8) & 0x0F), lp & 0xFF, (ls & 0x0F) << 4, 0)
            kp = 320 if (row % 4 == 0) else 0
            ks = 3 if kp else 0
            pat_data += struct.pack(">BBBB", (ks & 0xF0) | ((kp >> 8) & 0x0F), kp & 0xFF, (ks & 0x0F) << 4, 0)
            ap = lead_periods[(row + 3) % 8] * 2 if (row % 8 == 4) else 0
            asmp = 2 if ap else 0
            pat_data += struct.pack(">BBBB", (asmp & 0xF0) | ((ap >> 8) & 0x0F), ap & 0xFF, ((asmp & 0x0F) << 4) | 0x0C, 28 if ap else 0)
    open(out_path, "wb").write(bytes(hdr) + bytes(pat_data) + s1 + s2 + s3)
    return out_path

def generate_sfx_bank(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    t_b = np.arange(160, dtype=np.float64) / 160.0
    open(os.path.join(out_dir, "sfx_blip.raw"), "wb").write((np.where((t_b * 18.0) % 1.0 < 0.5, 1.0, -1.0) * np.exp(-t_b * 5.0) * 110).astype(np.int8).tobytes())
    t_a = np.arange(2400, dtype=np.float64) / 2400.0
    freq_a = np.where((t_a * 6.0) % 1.0 < 0.5, 28.0, 42.0)
    open(os.path.join(out_dir, "sfx_alert.raw"), "wb").write((np.sin(2 * np.pi * freq_a * t_a) * np.exp(-t_a * 1.4) * 118).astype(np.int8).tobytes())
    rng = np.random.default_rng(77)
    t_w = np.arange(3200, dtype=np.float64) / 3200.0
    open(os.path.join(out_dir, "sfx_whoosh.raw"), "wb").write((rng.uniform(-1.0, 1.0, 3200) * (np.sin(np.pi * t_w) ** 1.4) * 115).astype(np.int8).tobytes())

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--mood", choices=tuple(MOODS.keys()), default="briefing")
    ap.add_argument("--out", default="/tmp/generated.mod")
    args = ap.parse_args()
    print("OK:", generate_mod(args.out, args.mood))
