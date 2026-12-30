#!/usr/bin/env python3
"""Ekstraktor i konwerter prawdziwych gadajacych glow FreeSpace 2 (Head-*.ani)
z sparky_fs2.vp -> raw 48x48 w palecie AGA (fs2_game/fs2_pal256_rgb24.bin).

Uzycie:
  python3 tools/import_fs2_heads.py
"""
import os
import struct

VP_PATH = "/home/malek69/Games/Heroic/Freespace 2/sparky_fs2.vp"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAL_PATH = os.path.join(ROOT, "fs2_game", "fs2_pal256_rgb24.bin")
OUT_DIR = os.path.join(ROOT, "data")

TARGETS = [
    ("Head-TP1a.ani", "face_alpha.raw"),    # skrzydlowy Alpha
    ("Head-CM1a.ani", "face_artemis.raw"),  # oficer FNS Artemis
    ("Head-BSHa.ani", "face_betty.raw"),    # dowodztwo / Betty
]


def read_vp_file(vp_path, target):
    with open(vp_path, "rb") as f:
        sig, ver, diroff, n = struct.unpack("<4sIII", f.read(16))
        if sig != b"VPVP":
            raise RuntimeError("Nieprawidlowy plik VP")
        f.seek(diroff)
        for _ in range(n):
            off, sz, name, ts = struct.unpack("<II32sI", f.read(44))
            nm = name.split(b"\0")[0].decode("ascii", "ignore")
            if nm.lower() == target.lower():
                f.seek(off)
                return f.read(sz)
    return None


def decode_ani_frames(data, indices=(0, 4, 8)):
    """Dekoduje wybrane klatki z FS2 .ANI ver 2 (RLE + delta skip val=254)."""
    w = struct.unpack_from("<H", data, 9)[0]
    h = struct.unpack_from("<H", data, 11)[0]
    nframes = struct.unpack_from("<H", data, 4)[0]
    rle_esc = data[15]
    pal = [(data[16 + i * 3], data[17 + i * 3], data[18 + i * 3]) for i in range(256)]
    key_r, key_g, key_b = data[6], data[7], data[8]
    total = w * h
    n = len(data)

    # Klatka 0 (naglowek keyframe: 784B + 12B meta + 1B flaga = 797!)
    pos = 797
    buf = bytearray()
    i = pos
    while len(buf) < total and i < n:
        b = data[i]
        i += 1
        if b == rle_esc:
            if i + 1 >= n:
                break
            cnt = data[i]
            val = data[i + 1]
            i += 2
            buf.extend([val] * (cnt + 1))
        else:
            buf.append(b)
    if len(buf) < total:
        raise RuntimeError(f"Nie udalo sie zdekodowac klatki 0 ({w}x{h})")
    buf = bytearray(buf[:total])
    pos = i
    want = set(indices)
    out = {}
    if 0 in want:
        out[0] = bytes(buf)

    # Kolejne klatki delta RLE (0x00 bajt flagi + RLE z skip=0xfe)
    for fi in range(1, min(nframes, max(indices) + 1)):
        if pos >= n:
            break
        if data[pos] == 0:
            pos += 1
        pix = 0
        while pix < total and pos < n:
            b = data[pos]
            pos += 1
            if b == rle_esc:
                if pos + 1 >= n:
                    break
                cnt = data[pos] + 1
                val = data[pos + 1]
                pos += 2
                if val == 254:  # skip
                    pix += cnt
                else:
                    end = min(total, pix + cnt)
                    buf[pix:end] = [val] * (end - pix)
                    pix = end
            else:
                # W FS2 .ANI ver 2 pojedynczy bajt 254 (0xFE) to takze SKIP 1 piksela!
                if b != 254:
                    buf[pix] = b
                pix += 1
        if fi in want:
            out[fi] = bytes(buf)

    return w, h, pal, (key_r, key_g, key_b), [out.get(k, out[0]) for k in indices]


def load_aga_pal(path):
    raw = open(path, "rb").read()
    return [(raw[i * 3], raw[i * 3 + 1], raw[i * 3 + 2]) for i in range(256)]


def nearest_color(r, g, b, pal):
    best_i = 0
    best_d = 1 << 30
    for idx, (pr, pg, pb) in enumerate(pal):
        dr = r - pr
        dg = g - pg
        db = b - pb
        d = dr * dr + dg * dg + db * db
        if d < best_d:
            best_d = d
            best_i = idx
    return best_i


def convert_to_48x48(w, h, src_pal, key_rgb, pixels, dst_pal):
    # Wykadruj srodek 120x120 z 160x120 zeby glowa wypelniala 48x48
    crop_x = (w - h) // 2
    out = bytearray(48 * 48)
    cache = {}
    for dy in range(48):
        sy = (dy * h) // 48
        for dx in range(48):
            sx = crop_x + (dx * h) // 48
            pi = pixels[sy * w + sx]
            r, g, b = src_pal[pi]
            if (r, g, b) == key_rgb:
                out[dy * 48 + dx] = 132  # ciemne tlo panelu MFD
                continue
            if pi not in cache:
                cache[pi] = nearest_color(r, g, b, dst_pal)
            out[dy * 48 + dx] = cache[pi]
    return bytes(out)


def main():
    if not os.path.exists(VP_PATH):
        raise SystemExit(f"Brak pliku: {VP_PATH}")
    dst_pal = load_aga_pal(PAL_PATH)
    os.makedirs(OUT_DIR, exist_ok=True)
    game_data = os.path.join(ROOT, "fs2_game", "data")
    os.makedirs(game_data, exist_ok=True)
    for ani_name, out_name in TARGETS:
        raw = read_vp_file(VP_PATH, ani_name)
        if not raw:
            print(f"[BRAK] {ani_name}")
            continue
        w, h, src_pal, key_rgb, frames = decode_ani_frames(raw, (0, 4, 8))
        base = out_name[:-4]
        suffixes = ("", "_f1", "_f2")
        for sfx, fr in zip(suffixes, frames):
            img48 = convert_to_48x48(w, h, src_pal, key_rgb, fr, dst_pal)
            fn = f"{base}{sfx}.raw"
            open(os.path.join(OUT_DIR, fn), "wb").write(img48)
            open(os.path.join(game_data, fn), "wb").write(img48)
        d01 = sum(a != b for a, b in zip(frames[0], frames[1]))
        d02 = sum(a != b for a, b in zip(frames[0], frames[2]))
        print(f"[OK] {ani_name} ({w}x{h}) -> 3 klatki {base}{{,_f1,_f2}}.raw (delta f1={d01} px, f2={d02} px)")


if __name__ == "__main__":
    main()
