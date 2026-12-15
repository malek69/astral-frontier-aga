import os, sys
from wb_io import BASE, TEX_PATH, PAL_PATH

TOOLS_DIR = os.path.join(BASE, "tools")
if TOOLS_DIR not in sys.path: sys.path.insert(0, TOOLS_DIR)
import fs2_pof_extract
from pof_reader import read_pof_metadata

def list_pack_assets():
    pofs, imgs = [], []
    for sd in (os.path.join(BASE, "packs"), os.path.join(BASE, "assets_raw")):
        if not os.path.isdir(sd): continue
        for r, _, fs in os.walk(sd):
            for fn in sorted(fs):
                rel = os.path.relpath(os.path.join(r, fn), BASE)
                lo = fn.lower()
                if lo.endswith(".pof"): pofs.append(rel)
                elif lo.endswith((".dds", ".pcx", ".png", ".tga")): imgs.append(rel)
    return {"pofs": pofs, "imgs": imgs}

def import_pof_to_slot(rel_pof, slot_name, rad=560.0, max_tris=1800, bank_id=0):
    data = open(os.path.join(BASE, rel_pof), "rb").read()
    verts, tris = fs2_pof_extract.parse_pof_full(data, float(rad), int(max_tris), "gtva_f" if bank_id == 0 else "shivan_f")
    meta = read_pof_metadata(data)
    min_z = min(v[2] for v in verts) if verts else -400
    fixed_tris = []
    for i0, i1, i2, _, _, _, _, shade in tris:
        uvs = [max(1, min(62, int(((verts[idx][ax] + rad) / (2.0 * rad)) * 61.0) + 1)) for idx in (i0, i2, i1) for ax in (0, 2)]
        fixed_tris.append([i0, i2, i1] + uvs + [int(bank_id), int(shade)])
    if meta["fuel"]:
        f_min_z = min(t[2] for t in meta["fuel"])
        sc = (min_z * 0.96) / f_min_z if abs(f_min_z) > 1e-4 else 1.0
        for gx, gy, gz, gr in meta["fuel"]:
            nx, ny, nz = round(gx*sc), round(gy*sc), round(gz*sc)
            rc, lc = max(14, min(46, round(gr*sc*0.55))), max(75, min(200, round(gr*sc*2.3)))
            b = len(verts)
            verts += [[nx-rc,ny,nz],[nx+rc,ny,nz],[nx,ny+rc,nz],[nx,ny-rc,nz],[nx,ny,nz-lc]]
            for a, c in ((0,2),(2,1),(1,3),(3,0)):
                fixed_tris += [[b+a,b+c,b+4,16,16,16,16,16,16,3,15], [b+c,b+a,b+4,16,16,16,16,16,16,3,15]]
    return {"verts": verts, "tris": fixed_tris}

def import_image_to_bank(rel_img, bank_id):
    from PIL import Image
    pal = list(open(PAL_PATH, "rb").read())
    im = Image.open(os.path.join(BASE, rel_img)).convert("RGB").resize((128, 128))
    tb = bytearray(open(TEX_PATH, "rb").read())
    rng = range(128, 156) if int(bank_id) == 0 else range(160, 191)
    px, off = im.load(), int(bank_id) * 16384
    for y in range(128):
        for x in range(128):
            r, g, b = px[x, y]
            tb[off + y*128 + x] = min(rng, key=lambda i: (r-pal[i*3])**2 + (g-pal[i*3+1])**2 + (b-pal[i*3+2])**2)
    return list(tb)
