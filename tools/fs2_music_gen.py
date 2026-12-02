#!/usr/bin/env python3
import math, os, random, struct

# Okresy ProTracker PAL dla oktaw 1..3 (C-1 .. B-3)
PERIODS = {
    "C-1": 856, "D-1": 762, "E-1": 678, "F-1": 640, "G-1": 570, "A-1": 508, "B-1": 453,
    "C-2": 428, "D-2": 381, "E-2": 339, "F-2": 320, "G-2": 285, "A-2": 254, "B-2": 226,
    "C-3": 214, "D-3": 190, "E-3": 170, "F-3": 160, "G-3": 143, "A-3": 127, "B-3": 113,
}

def make_samples():
    rng = random.Random(1999)
    # Sample 1: Gleboki bas syntezatorowy GTVA (loopowany, 2048 B)
    s1 = bytearray()
    for i in range(2048):
        ph = (i % 64) / 64.0
        val = 0.65 * math.sin(2 * math.pi * ph) + 0.35 * (2.0 * ph - 1.0)
        s1.append(int(max(-127, min(127, val * 112))) & 0xFF)

    # Sample 2: Kosmiczny pad / smyczki (loopowany, 4096 B)
    s2 = bytearray()
    for i in range(4096):
        ph1 = (i % 64) / 64.0
        ph2 = (i % 64) / 64.0 + 0.08 * math.sin(2 * math.pi * i / 4096.0)
        val = 0.55 * math.sin(2 * math.pi * ph1) + 0.45 * math.sin(4 * math.pi * ph2)
        s2.append(int(max(-127, min(127, val * 96))) & 0xFF)

    # Sample 3: Arpeggio kosmiczne FM (jednorazowy z zanikiem, 2048 B)
    s3 = bytearray()
    for i in range(2048):
        t = i / 2048.0
        env = math.exp(-t * 3.5)
        ph = (i % 32) / 32.0
        mod = math.sin(4 * math.pi * ph) * 0.6
        val = math.sin(2 * math.pi * ph + mod) * env
        s3.append(int(max(-127, min(127, val * 115))) & 0xFF)

    # Sample 4: Perkusja bojowa (Kick + Snare w jednym samplu, 2048 B)
    s4 = bytearray()
    lp = 0.0
    for i in range(2048):
        t = i / 2048.0
        freq = 135.0 * math.exp(-t * 14.0) + 38.0
        kick = math.sin(2 * math.pi * freq * t) * math.exp(-t * 5.5)
        lp = 0.65 * lp + 0.35 * rng.uniform(-1.0, 1.0)
        snare = lp * math.exp(-t * 9.0) * 0.45
        val = (kick * 0.85 + snare) * 122.0
        s4.append(int(max(-127, min(127, val))) & 0xFF)

    return [
        ("GTVA BASS", bytes(s1), 64, 1, 0, len(s1)),
        ("NEBULA PAD", bytes(s2), 54, 1, 0, len(s2)),
        ("CAPELLA ARP", bytes(s3), 58, 0, 0, 2),
        ("BATTLE DRUM", bytes(s4), 62, 0, 0, 2),
    ]

def encode_cell(smp, note, fx=0, param=0):
    per = PERIODS.get(note, 0) if note else 0
    b0 = (smp & 0xF0) | ((per >> 8) & 0x0F)
    b1 = per & 0xFF
    b2 = ((smp & 0x0F) << 4) | (fx & 0x0F)
    b3 = param & 0xFF
    return bytes((b0, b1, b2, b3))

def build_fs2_mod(out_path="fs2_game/fs2_theme.mod"):
    samples = make_samples()
    # 4 patterny kosmiczne w D-moll (kanal 0 = Lewy AUD0, kanal 1 = Prawy AUD1; kanaly 2,3 = wolne dla SFX/glosow!)
    chords = [
        ("D-1", "A-2", ["D-2", "F-2", "A-2", "D-3"]),
        ("B-1", "F-2", ["B-1", "D-2", "F-2", "B-2"]),
        ("G-1", "D-2", ["G-1", "B-1", "D-2", "G-2"]),
        ("A-1", "E-2", ["A-1", "C-2", "E-2", "A-2"]),
    ]
    patterns = []
    for p_idx in range(4):
        pat = bytearray()
        for row in range(64):
            bar = row // 16
            step = row % 16
            bass_n, pad_n, arp_notes = chords[(bar + p_idx) % 4]

            # Kanal 0 (AUD0 - Lewy): Bas GTVA + Perkusja bojowa
            if step in (0, 8):
                c0 = encode_cell(4, "C-2")
            elif step in (2, 4, 6, 10, 12, 14):
                c0 = encode_cell(1, bass_n)
            else:
                c0 = encode_cell(0, None)

            # Kanal 1 (AUD1 - Prawy): Kosmiczny Pad + Arpeggio Capella
            if step == 0:
                c1 = encode_cell(2, pad_n, 0xC, 52 if p_idx < 2 else 60)
            elif step in (4, 6, 8, 10, 12, 14) and p_idx >= 1:
                an = arp_notes[(step // 2) % 4]
                c1 = encode_cell(3, an)
            else:
                c1 = encode_cell(0, None)

            # Kanaly 2 i 3: puste w module (zarezerwowane dla glosow pilotow AUD2 i broni AUD3)
            pat.extend(c0 + c1 + encode_cell(0, None) + encode_cell(0, None))
        patterns.append(bytes(pat))

    hdr = bytearray()
    hdr.extend(b"FREESPACE 2 AGA THEME".ljust(20, b"\x00"))
    for idx in range(31):
        if idx < len(samples):
            nm, data, vol, loop_on, l_start, l_len = samples[idx]
            hdr.extend(nm.encode("ascii").ljust(22, b"\x00"))
            hdr.extend(struct.pack(">HBBHH", len(data) // 2, 0, vol, l_start // 2, l_len // 2))
        else:
            hdr.extend(b"\x00" * 22)
            hdr.extend(struct.pack(">HBBHH", 0, 0, 0, 0, 1))

    order = [0, 1, 2, 3] + [0] * 124
    hdr.extend(struct.pack("BB", 4, 127))
    hdr.extend(bytes(order))
    hdr.extend(b"M.K.")

    with open(out_path, "wb") as f:
        f.write(hdr)
        for p in patterns:
            f.write(p)
        for _, data, _, _, _, _ in samples:
            f.write(data)
    print(f"MUSIC MOD OK: {out_path} ({os.path.getsize(out_path)//1024} KB, 4 patterny D-moll stereo AUD0+AUD1)")

if __name__ == "__main__":
    build_fs2_mod()
