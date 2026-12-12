#!/usr/bin/env python3
import math, os, random, struct

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
GD = os.path.join(ROOT, "fs2_game")

def gen_textures():
    random.seed(42)
    bank = bytearray()
    # Slot 0: Solaris Steel/Cobalt Hull (indeksy 132..156)
    for y in range(64):
        for x in range(64):
            seam = -4 if (x % 16 == 0 or y % 16 == 0) else (2 if (x % 16 == 1 or y % 16 == 1) else 0)
            rivet = 3 if ((x % 16 in (2, 13)) and (y % 16 in (2, 13))) else 0
            grain = random.randint(-1, 1)
            val = max(131, min(157, 144 + seam + rivet + grain))
            bank.append(val)
    # Slot 1: Solaris Heavy Cruiser Armor (indeksy 130..155)
    for y in range(64):
        for x in range(64):
            grid = -5 if (x % 32 == 0 or y % 8 == 0) else 0
            stripe = 4 if (26 <= x <= 30) else 0
            val = max(129, min(156, 141 + grid + stripe + random.randint(-1, 1)))
            bank.append(val)
    # Slot 2: Kryon Crimson Organic Armor (indeksy 162..188)
    for y in range(64):
        for x in range(64):
            wave = int(5 * math.sin(x * 0.35 + math.sin(y * 0.25) * 2.0))
            rib = -4 if ((x + y // 2) % 12 == 0) else 0
            val = max(161, min(189, 174 + wave + rib + random.randint(-1, 1)))
            bank.append(val)
    # Slot 3: Subspace / Reactor Core (indeksy 196..222)
    for y in range(64):
        for x in range(64):
            dx, dy = x - 32, y - 32
            dist = math.sqrt(dx * dx + dy * dy)
            val = max(195, min(223, int(220 - dist * 0.7)))
            bank.append(val)
    open(os.path.join(GD, "fs2_texbank.bin"), "wb").write(bank)

def gen_nebula():
    neb = bytearray()
    for y in range(256):
        for x in range(256):
            nx = x * (2.0 * math.pi / 256.0)
            ny = y * (2.0 * math.pi / 256.0)
            v = (math.sin(nx * 2 + math.cos(ny * 2)) +
                 0.5 * math.cos(ny * 3 - math.sin(nx * 2)) +
                 0.25 * math.sin((nx + ny) * 4))
            t = max(0.0, min(1.0, (v + 1.5) / 3.0))
            if t < 0.38:
                neb.append(0)
            else:
                u = (t - 0.38) / 0.62
                neb.append(192 + int(u * 26))
    os.makedirs(os.path.join(GD, "data"), exist_ok=True)
    open(os.path.join(GD, "data", "sky_nebula.raw"), "wb").write(neb)

def write_pcm(name, samples):
    b = bytearray(((max(-127, min(127, int(s))) + 256) & 0xff) for s in samples)
    if len(b) % 2:
        b.append(0)
    open(os.path.join(GD, name), "wb").write(b)

def gen_audio():
    random.seed(101)
    # Pulse Mk.I Laser (8400 bajtow)
    write_pcm("sfx_laser.pcm", [
        115 * math.exp(-i / 1800.0) * math.sin(2 * math.pi * i * (950 - 650 * (i / 8400.0)) / 28000.0)
        for i in range(8400)
    ])
    # Plasma Mk.II (9600 bajtow)
    write_pcm("sfx_prom.pcm", [
        120 * math.exp(-i / 2400.0) * (0.7 * math.sin(2 * math.pi * i * (520 - 340 * (i / 9600.0)) / 28000.0) +
        0.3 * math.sin(2 * math.pi * i * 1040 / 28000.0))
        for i in range(9600)
    ])
    # Stinger Missile (12800 bajtow)
    write_pcm("sfx_msl.pcm", [
        (95 * math.exp(-i / 5200.0) * (random.uniform(-0.7, 0.7) + 0.4 * math.sin(2 * math.pi * i * 260 / 28000.0)))
        for i in range(12800)
    ])
    # Explosion 3D (18000 bajtow)
    lp = 0.0
    boom = []
    for i in range(18000):
        lp = 0.85 * lp + 0.15 * random.uniform(-127, 127)
        boom.append(lp * 2.2 * math.exp(-i / 5800.0))
    write_pcm("sfx_boom.pcm", boom)

    # Otwarte sygnaly taktyczne komunikacji eskadry Solaris (kanaly głosowe AUD2)
    def chime(freqs, dur):
        out = []
        seg = dur // len(freqs)
        for idx, f in enumerate(freqs):
            for i in range(seg):
                env = math.sin(math.pi * i / seg)
                out.append(95 * env * math.sin(2 * math.pi * i * f / 11025.0))
        return out

    write_pcm("sfx_v_eng.pcm", chime([523, 659, 784], 9000))
    write_pcm("sfx_v_kil.pcm", chime([659, 880, 1046], 7000))
    write_pcm("sfx_v_vic.pcm", chime([523, 659, 784, 1046], 11000))
    write_pcm("sfx_v_alr.pcm", chime([880, 440, 880, 440], 8000))

if __name__ == "__main__":
    gen_textures()
    gen_nebula()
    gen_audio()
    print("OPENSPACE ASSETS GENERATED OK")
