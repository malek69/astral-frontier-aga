#!/usr/bin/env python3
import glob, os, random, struct

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"

def build_fs2_aga_palette(out_pal="fs2_game/fs2_pal256.bin"):
    """Tworzy dedykowana palete 256 kolorow AGA dla FreeSpace 2 (RGB32 format: 0, R, G, B)."""
    pal = []
    # 0: czysta czern kosmosu
    pal.append((0, 0, 0))
    # 1..127: 127 kolorow zbalansowanej przestrzeni RGB dla oryginalnych ekranow .PCX z gry
    for i in range(1, 128):
        r = int(((i * 7) % 8) * 255 / 7)
        g = int(((i // 8) % 4) * 255 / 3)
        b = int(((i // 32) % 4) * 255 / 3)
        pal.append((r, g, b))
    # 128..159: rampa stalowo-blekitna GTVA (kadluby Fenris/Hercules/Deimos + HUD)
    for i in range(32):
        t = i / 31.0
        r = int(10 + t * 175)
        g = int(20 + t * 215)
        b = int(42 + t * 213)
        pal.append((r, g, b))
    # 160..191: rampa szkarlatno-pomaranczowo-zlota Shivan (Mara/Lucifer/Nephilim + eksplozje)
    for i in range(32):
        t = i / 31.0
        if t < 0.65:
            u = t / 0.65
            r = int(18 + u * 215)
            g = int(6 + u * 45)
            b = int(8 + u * 32)
        else:
            u = (t - 0.65) / 0.35
            r = int(233 + u * 22)
            g = int(51 + u * 185)
            b = int(40 + u * 90)
        pal.append((r, g, b))
    # 192..223: rampa purpurowo-indygo mglawic podprzestrzennych
    for i in range(32):
        t = i / 31.0
        r = int(14 + t * 165)
        g = int(8 + t * 95)
        b = int(32 + t * 215)
        pal.append((r, g, b))
    # 224..255: rampa srebrzysto-biala refleksow i wiazek energetycznych (255 = czysta biel)
    for i in range(32):
        t = i / 31.0
        v = int(40 + t * 215)
        pal.append((v, v, min(255, v + 8)))

    raw = bytearray()
    for r, g, b in pal:
        raw.extend((0, r, g, b))
    with open(out_pal, "wb") as f:
        f.write(raw)
    return pal

def decode_pcx_8bit(raw):
    if len(raw) < 128 + 769 or raw[0] != 0x0A:
        return None
    xmin, ymin, xmax, ymax = struct.unpack_from("<HHHH", raw, 4)
    w = xmax - xmin + 1
    h = ymax - ymin + 1
    bpl = struct.unpack_from("<H", raw, 66)[0]
    if raw[-769] != 0x0C:
        return None
    pcx_pal = [(raw[-768 + i*3], raw[-768 + i*3 + 1], raw[-768 + i*3 + 2]) for i in range(256)]
    src = memoryview(raw)[128:-769]
    idx = 0
    n = len(src)
    pixels = bytearray(w * h)
    for y in range(h):
        row = bytearray()
        while len(row) < bpl and idx < n:
            b = src[idx]
            idx += 1
            if (b & 0xC0) == 0xC0:
                cnt = b & 0x3F
                if idx < n:
                    val = src[idx]
                    idx += 1
                    row.extend(bytes((val,)) * cnt)
            else:
                row.append(b)
        pixels[y*w : (y+1)*w] = row[:w]
    return w, h, pixels, pcx_pal

def read_vp_file(vp_dir, target_lower):
    if not os.path.isdir(vp_dir):
        return None
    for vp in sorted(glob.glob(os.path.join(vp_dir, "*.vp"))):
        with open(vp, "rb") as f:
            hdr = f.read(16)
            if hdr[:4] != b"VPVP":
                continue
            _, _, diroff, num = struct.unpack("<4sIII", hdr)
            f.seek(diroff)
            for _ in range(num):
                ent = f.read(44)
                if len(ent) < 44:
                    break
                off, sz, nb, _ = struct.unpack("<II32sI", ent)
                name = next(iter(nb.split(b"\x00"))).decode("ascii", "ignore")
                if name.lower() == target_lower:
                    f.seek(off)
                    return f.read(sz)
    return None

def build_rgb_lut(aga_pal, idx_range=range(256)):
    lut = bytearray(32768)
    cand = [(i, aga_pal[i]) for i in idx_range]
    for r5 in range(32):
        r8 = (r5 << 3) | (r5 >> 2)
        for g5 in range(32):
            g8 = (g5 << 3) | (g5 >> 2)
            for b5 in range(32):
                b8 = (b5 << 3) | (b5 >> 2)
                best_i = 0
                best_d = 10**9
                for idx, (pr, pg, pb) in cand:
                    dr = r8 - pr
                    dg = g8 - pg
                    db = b8 - pb
                    d = dr*dr*2 + dg*dg*3 + db*db
                    if d < best_d:
                        best_d = d
                        best_i = idx
                lut[(r5 << 10) | (g5 << 5) | b5] = best_i
    return lut

def quantize_image(w, h, pixels, pcx_pal, lut, out_w, out_h):
    bayer = ((-5, 2, -3, 4), (5, -2, 7, 0), (-3, 4, -4, 3), (6, -1, 4, -1))
    out = bytearray(out_w * out_h)
    for y in range(out_h):
        sy = min(h - 1, (y * h) // out_h)
        row_off = sy * w
        d_row = bayer[y & 3]
        for x in range(out_w):
            sx = min(w - 1, (x * w) // out_w)
            r, g, b = pcx_pal[pixels[row_off + sx]]
            d = d_row[x & 3]
            r = max(0, min(255, r + d))
            g = max(0, min(255, g + d))
            b = max(0, min(255, b + d))
            out[y * out_w + x] = lut[((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3)]
    return bytes(out)

def build_procedural_bg(variant):
    import math
    rng = random.Random(2026 + variant)
    out = bytearray(320 * 256)
    for y in range(256):
        for x in range(320):
            neb = math.sin(x * 0.025 + variant) + math.cos(y * 0.032)
            c = 0
            if neb > 1.1:
                c = 194 if variant == 1 else 129
            elif neb > 0.45:
                c = 192 if variant == 1 else 128
            out[y*320 + x] = c
    for _ in range(140):
        sx = rng.randint(4, 315)
        sy = rng.randint(4, 140)
        out[sy*320 + sx] = rng.choice((156, 159, 255))

    if variant == 0:
        for y in range(18, 138):
            hw = int((y - 16) * 0.48)
            for x in range(160 - hw, 160 + hw + 1):
                if 0 <= x < 320:
                    shade = 152 if abs(x - 160) < hw // 3 else (138 if (x + y) & 1 else 144)
                    if abs(x - 160) in (hw, hw - 1):
                        shade = 158
                    out[y*320 + x] = shade
        for y in range(38, 66):
            cw = max(2, 10 - abs(y - 52) // 2)
            for x in range(160 - cw, 160 + cw + 1):
                out[y*320 + x] = 130 if (y & 1) else 159
        for y in range(16, 138):
            for x in range(26, 62):
                out[y*320 + x] = 134 if (y % 12) else 156
            for x in range(258, 294):
                out[y*320 + x] = 134 if (y % 12) else 156
    elif variant == 1:
        for y in range(16, 136):
            for x in range(24, 296):
                if (x % 24 == 0) or (y % 24 == 0):
                    out[y*320 + x] = 131
        for dx in range(-95, 96):
            wy = 44 + abs(dx) // 5
            th = max(2, 14 - abs(dx) // 8)
            for dy in range(-th, th + 1):
                if 0 <= wy + dy < 256:
                    out[(wy + dy)*320 + 160 + dx] = 156 if abs(dy) < th - 1 else 255
    else:
        for x in range(20, 300):
            out[12*320 + x] = 158
            out[140*320 + x] = 158
    return bytes(out)

def build_procedural_texbank():
    bank = bytearray(4 * 4096)
    # Slot 0: GTC Fenris
    for y in range(64):
        for x in range(64):
            c = 148 if ((x ^ y) & 32) else 154
            if (x & 15) <= 1 or (y & 15) <= 1: c = 130
            elif (y & 15) in (8, 9) and (x & 15) in (6, 7, 8): c = 190 if (x & 16) else 255
            bank[0*4096 + y*64 + x] = c
    # Slot 1: GTF Hercules
    for y in range(64):
        for x in range(64):
            c = 155
            if 10 <= x <= 18 or 45 <= x <= 53: c = 132
            elif (x & 15) == 0 or (y & 15) <= 1: c = 130
            bank[1*4096 + y*64 + x] = c
    # Slot 2: SF Mara
    for y in range(64):
        for x in range(64):
            d = (x + y) & 15
            c = 178 if d <= 7 else 184
            if d <= 1 or ((x - y) & 15) <= 1: c = 162
            elif d == 8: c = 255 if (y & 4) else 190
            bank[2*4096 + y*64 + x] = c
    # Slot 3: SD Lucifer
    for y in range(64):
        for x in range(64):
            c = 174 if ((x ^ y) & 16) else 182
            if (x & 15) <= 1 or (y & 15) <= 1: c = 162
            elif (y & 15) in (7, 8, 9) and (x & 15) in (6, 7, 8, 9): c = 255 if (y & 15) == 8 else 190
            bank[3*4096 + y*64 + x] = c
    return bytes(bank)

def extract_ui_screens(vp_dir=VP_DIR, force_fallback=False):
    aga_pal = build_fs2_aga_palette()
    full_lut = build_rgb_lut(aga_pal, range(256))
    gtva_lut = build_rgb_lut(aga_pal, list(range(128, 160)) + [255])
    shiv_lut = build_rgb_lut(aga_pal, list(range(167, 192)) + [255])

    os.makedirs("fs2_game/data", exist_ok=True)
    targets = [
        ("fs2_game/data/bg_hall.raw", ("loadfighter06.pcx", "intel_shivans.pcx"), 0),
        ("fs2_game/data/bg_cmd.raw", ("commandbrief.pcx", "commandbrief-m.pcx"), 1),
        ("fs2_game/data/bg_brief.raw", ("brief.pcx", "brief-m.pcx"), 2),
        ("fs2_game/data/bg_win.raw", ("briefwin.pcx", "debrief-m.pcx", "loadfighter06.pcx"), 0),
        ("fs2_game/data/bg_intel.raw", ("intel_shivans.pcx", "loadfighter2s-02.pcx", "commandbrief.pcx"), 1),
    ]
    for out_path, candidates, var_id in targets:
        converted = None
        if not force_fallback:
            for cand in candidates:
                raw = read_vp_file(vp_dir, cand.lower())
                if raw:
                    dec = decode_pcx_8bit(raw)
                    if dec:
                        w, h, px, ppal = dec
                        converted = quantize_image(w, h, px, ppal, full_lut, 320, 256)
                        print(f"UI SCREEN OK: {cand} ({w}x{h}) -> {out_path} (FS2 AGA PAL)")
                        break
        if converted is None:
            converted = build_procedural_bg(var_id)
            print(f"UI SCREEN FALLBACK OK: {out_path}")
        with open(out_path, "wb") as f:
            f.write(converted)

    # Ekstrakcja prawdziwych tekstur poszycia .PCX na modele 3D (uv_tex_bank: 4 x 64x64)
    tex_bank = bytearray(build_procedural_texbank())
    if not force_fallback:
        tex_specs = [
            (0, ("cruiser01a.pcx", "cruiser01b.pcx", "tile1.pcx"), gtva_lut),
            (1, ("fighter06a.pcx", "fighter06b.pcx", "tile2.pcx"), gtva_lut),
            (2, ("fighter2s-01a.pcx", "shiv01.pcx", "tile3.pcx"), shiv_lut),
            (3, ("capital2s-01a.pcx", "shiv02.pcx", "tile4.pcx"), shiv_lut),
        ]
        for slot_i, cands, t_lut in tex_specs:
            for cand in cands:
                raw = read_vp_file(vp_dir, cand.lower())
                if raw:
                    dec = decode_pcx_8bit(raw)
                    if dec:
                        w, h, px, ppal = dec
                        t64 = quantize_image(w, h, px, ppal, t_lut, 64, 64)
                        tex_bank[slot_i*4096 : (slot_i+1)*4096] = t64
                        print(f"3D HULL TEX OK: {cand} ({w}x{h}) -> slot {slot_i} (64x64)")
                        break
    with open("fs2_game/fs2_texbank.bin", "wb") as f:
        f.write(tex_bank)

    # Ekstrakcja panoramicznej mglawicy kosmicznej 256x256 (Neb01.pcx -> data/sky_nebula.raw)
    neb_lut = build_rgb_lut(aga_pal, [0] + list(range(192, 207)) + list(range(128, 138)))
    neb_raw = None
    if not force_fallback:
        for cand in ("neb01.pcx", "neb02.pcx", "dneb01.pcx"):
            raw = read_vp_file(vp_dir, cand)
            if raw:
                dec = decode_pcx_8bit(raw)
                if dec:
                    w, h, px, ppal = dec
                    neb_raw = quantize_image(w, h, px, ppal, neb_lut, 256, 256)
                    print(f"SPACE NEBULA OK: {cand} ({w}x{h}) -> fs2_game/data/sky_nebula.raw (256x256 AGA)")
                    break
    if neb_raw is None:
        import math
        nb = bytearray(256 * 256)
        pal_neb = [0, 0, 192, 193, 194, 196, 129, 131]
        for y in range(256):
            for x in range(256):
                v = (math.sin(x * 0.049) + math.cos(y * 0.049) + math.sin((x + y) * 0.0245))
                idx = max(0, min(7, int((v + 3.0) * 1.3)))
                nb[y*256 + x] = pal_neb[idx]
        neb_raw = bytes(nb)
        print("SPACE NEBULA FALLBACK OK: fs2_game/data/sky_nebula.raw (256x256 AGA)")
    with open("fs2_game/data/sky_nebula.raw", "wb") as f:
        f.write(neb_raw)

if __name__ == "__main__":
    extract_ui_screens()
