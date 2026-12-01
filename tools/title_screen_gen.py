#!/usr/bin/env python3
import argparse, math, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFont

def render_procedural_title(title="AMIGA 1200", subtitle="VECTOR ENGINE v1.2", seed=2026):
    rng = random.Random(int(seed))
    w, h = 320, 256
    arr = np.zeros((h, w, 3), dtype=np.uint8)

    # Niebo gradientowe + horyzont
    yy = np.arange(h, dtype=np.float32)[:, None]
    sky_t = np.clip(yy / 155.0, 0.0, 1.0)
    arr[:, :, 0] = (4 + sky_t * 36).astype(np.uint8)
    arr[:, :, 1] = (4 + sky_t * 14).astype(np.uint8)
    arr[:, :, 2] = (24 + sky_t * 92).astype(np.uint8)

    # Podloze + perspektywiczna siatka
    gnd = np.clip((yy - 155.0) / 100.0, 0.0, 1.0)
    mask_g = (yy >= 155)
    arr[:, :, 0] = np.where(mask_g, (12 + gnd * 48).astype(np.uint8), arr[:, :, 0])
    arr[:, :, 1] = np.where(mask_g, (4 + gnd * 10).astype(np.uint8), arr[:, :, 1])
    arr[:, :, 2] = np.where(mask_g, (34 + gnd * 84).astype(np.uint8), arr[:, :, 2])

    img = Image.fromarray(arr, mode="RGB")
    drw = ImageDraw.Draw(img)

    # Gwiazdy
    for _ in range(75):
        sx, sy = rng.randint(4, 315), rng.randint(4, 148)
        b = rng.randint(140, 255)
        drw.point((sx, sy), fill=(b, b, min(255, b + 20)))

    # Swiecaca planeta / slonce na horyzoncie
    cx, cy, rad = 160, 132, 46
    for r in range(rad, 0, -1):
        u = 1.0 - (r / float(rad))
        col = (int(120 + u * 135), int(30 + u * 180), int(140 + u * 90))
        drw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=col)

    # Siatka perspektywiczna na dole
    for y_row in (162, 172, 185, 202, 224, 250):
        drw.line((0, y_row, 319, y_row), fill=(56, 189, 248))
    for k in range(-8, 9):
        drw.line((160 + k * 14, 155, 160 + k * 52, 255), fill=(168, 85, 247))

    # Ramka tytulowa + tekst z cieniem 3D
    drw.rectangle((22, 44, 298, 122), fill=(10, 16, 42), outline=(56, 189, 248), width=2)
    drw.rectangle((26, 48, 294, 118), outline=(244, 114, 182), width=1)
    t_up = str(title).upper()[:24]
    s_up = str(subtitle).upper()[:34]
    tx = max(32, 160 - len(t_up) * 4)
    sx = max(32, 160 - len(s_up) * 3)
    drw.text((tx + 2, 64), t_up, fill=(0, 0, 0))
    drw.text((tx, 62), t_up, fill=(255, 255, 255))
    drw.text((sx, 90), s_up, fill=(125, 211, 252))
    drw.text((88, 236), "PRESS FIRE OR LMB", fill=(253, 224, 71))
    return img

def image_to_aga_bitplanes(img_or_path, out_inc_path, preview_png=""):
    if isinstance(img_or_path, str):
        im = Image.open(img_or_path).convert("RGB").resize((320, 256), Image.Resampling.LANCZOS)
    else:
        im = img_or_path.convert("RGB").resize((320, 256), Image.Resampling.LANCZOS)

    q = im.quantize(colors=256, method=Image.Quantize.MEDIANCUT)
    if preview_png:
        os.makedirs(os.path.dirname(os.path.abspath(preview_png)), exist_ok=True)
        q.convert("RGB").save(preview_png)

    raw_pal = q.getpalette()[:256 * 3]
    pal_rgb = [(raw_pal[i*3], raw_pal[i*3+1], raw_pal[i*3+2]) for i in range(256)]
    idx = np.array(q, dtype=np.uint8)  # (256, 320)

    # Konwersja 320x256 chunky -> 8 bitplanow AGA (8 x 10240 bajtow)
    bits = np.unpackbits(idx[:, :, None], axis=2)[:, :, ::-1]  # (256, 320, 8), bit 0..7
    bpls = bytearray()
    for p in range(8):
        packed = np.packbits(bits[:, :, p], axis=1)  # (256, 40)
        bpls.extend(packed.tobytes())

    lines = ["    even", "title_pal256:"]
    for r, g, b in pal_rgb:
        lines.append(f"    dc.l ${(r<<16)|(g<<8)|b:06x}")
    lines.append("    section title_chip,data_c")
    lines.append("    cnop 0,8")
    lines.append("title_bpl_data:")
    for off in range(0, len(bpls), 16):
        chunk = bpls[off:off+16]
        lines.append("    dc.b " + ",".join(f"${b:02x}" for b in chunk))
    open(out_inc_path, "w", encoding="utf-8").write("\n".join(lines) + "
")
    return out_inc_path

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--png", default="", help="Opcjonalny wlasny obrazek PNG/JPG")
    ap.add_argument("--title", default="AMIGA 1200")
    ap.add_argument("--subtitle", default="VECTOR ENGINE v1.2")
    ap.add_argument("--seed", type=int, default=2026)
    ap.add_argument("--out", default="src/title_screen_aga.i")
    ap.add_argument("--preview", default="screenshots/title_preview.png")
    args = ap.parse_args()
    src = args.png if (args.png and os.path.isfile(args.png)) else render_procedural_title(args.title, args.subtitle, args.seed)
    print("OK:", image_to_aga_bitplanes(src, args.out, args.preview))
