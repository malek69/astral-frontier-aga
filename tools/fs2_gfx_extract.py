#!/usr/bin/env python3
import glob, os, struct

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"
PAL_PATH = "demo_v1/pal256.bin"

def load_aga_palette(pal_path=PAL_PATH):
    raw = open(pal_path, "rb").read()
    pal = []
    for i in range(256):
        # Format 0, R, G, B
        r, g, b = raw[i*4 + 1], raw[i*4 + 2], raw[i*4 + 3]
        pal.append((r, g, b))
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

    # Dekodowanie RLE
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

def quantize_to_aga_320x256(w, h, pixels, pcx_pal, aga_pal):
    # Szybka tablica lookup 15-bit RGB (32x32x32 -> indeks palety AGA)
    lut = bytearray(32768)
    for r5 in range(32):
        r8 = (r5 << 3) | (r5 >> 2)
        for g5 in range(32):
            g8 = (g5 << 3) | (g5 >> 2)
            for b5 in range(32):
                b8 = (b5 << 3) | (b5 >> 2)
                best_i = 0
                best_d = 10**9
                for idx, (pr, pg, pb) in enumerate(aga_pal):
                    dr = r8 - pr
                    dg = g8 - pg
                    db = b8 - pb
                    d = dr*dr*2 + dg*dg*3 + db*db
                    if d < best_d:
                        best_d = d
                        best_i = idx
                lut[(r5 << 10) | (g5 << 5) | b5] = best_i

    bayer = (
        (-6, 2, -4, 4),
        (6, -2, 8, 0),
        (-3, 5, -5, 3),
        (7, -1, 5, -1),
    )
    out = bytearray(320 * 256)
    for y in range(256):
        sy = min(h - 1, (y * h) // 256)
        row_off = sy * w
        d_row = bayer[y & 3]
        for x in range(320):
            sx = min(w - 1, (x * w) // 320)
            r, g, b = pcx_pal[pixels[row_off + sx]]
            d = d_row[x & 3]
            r = max(0, min(255, r + d))
            g = max(0, min(255, g + d))
            b = max(0, min(255, b + d))
            out[y * 320 + x] = lut[((r >> 3) << 10) | ((g >> 3) << 5) | (b >> 3)]
    return bytes(out)

def build_procedural_bg(variant, aga_pal):
    out = bytearray(320 * 256)
    for y in range(256):
        for x in range(320):
            # Proceduralny hangar / konsola GTVA w barwach palety AGA
            if y < 34 or y > 218:
                out[y*320 + x] = 130 if ((x + y) & 3) else 134
            elif 34 <= y <= 36 or 216 <= y <= 218:
                out[y*320 + x] = 158
            elif variant == 0 and (x < 48 or x > 272):
                out[y*320 + x] = 132 if (y & 7) else 148
            else:
                out[y*320 + x] = 128 if ((x ^ y) & 1) else 0
    return bytes(out)

def extract_ui_screens(vp_dir=VP_DIR, force_fallback=False):
    aga_pal = load_aga_palette()
    targets = [
        ("fs2_game/fs2_bg_hall.bin", ("loadfighter06.pcx", "intel_shivans.pcx", "briefwin.pcx"), 0),
        ("fs2_game/fs2_bg_cmd.bin", ("commandbrief.pcx", "commandbrief-m.pcx"), 1),
        ("fs2_game/fs2_bg_brief.bin", ("brief.pcx", "brief-m.pcx"), 2),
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
                        converted = quantize_to_aga_320x256(w, h, px, ppal, aga_pal)
                        print(f"UI SCREEN OK: {cand} ({w}x{h}) -> {out_path} (320x256 AGA)")
                        break
        if converted is None:
            converted = build_procedural_bg(var_id, aga_pal)
            print(f"UI SCREEN FALLBACK OK: {out_path} (320x256 AGA)")
        with open(out_path, "wb") as f:
            f.write(converted)

if __name__ == "__main__":
    extract_ui_screens()
