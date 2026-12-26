import os, struct

def read_pof_metadata(data):
    """Odczytuje FUEL (silniki), GPNT/TGUN (dzialka), EYE (kamera) i liczbe poziomow LOD z .pof."""
    pos = 8
    meta = {"fuel": [], "guns": [], "eye": None, "lods": 1}
    while pos + 8 <= len(data):
        cid = data[pos:pos+4]
        clen = struct.unpack("<I", data[pos+4:pos+8])[0]
        chunk = data[pos+8:pos+8+clen]
        if cid == b"HDR2" and len(chunk) >= 56:
            lods = struct.unpack("<I", chunk[52:56])[0]
            if 1 <= lods <= 8:
                meta["lods"] = lods
        elif cid == b"EYE " and len(chunk) >= 28:
            # POF spec: num_eyes(4), sobj_number(4), sobj_parent(4), offset(12), normal(12)
            off = 4
            if len(chunk) >= 36:
                ex, ey, ez = struct.unpack("<fff", chunk[off+8:off+20])
            else:
                ex, ey, ez = struct.unpack("<fff", chunk[4:16])
            meta["eye"] = (round(ex, 2), round(ey, 2), round(ez, 2))
        elif cid == b"FUEL" and len(chunk) >= 4:
            nbanks = struct.unpack("<I", chunk[:4])[0]
            off = 4
            for _ in range(nbanks):
                if off + 8 > len(chunk): break
                nglows = struct.unpack("<I", chunk[off:off+4])[0]
                slen = struct.unpack("<I", chunk[off+4:off+8])[0]
                off += 8 + slen
                for _ in range(nglows):
                    if off + 28 > len(chunk): break
                    gx, gy, gz, _, _, _, gr = struct.unpack("<fffffff", chunk[off:off+28])
                    off += 28
                    meta["fuel"].append((gx, gy, gz, gr))
        elif cid in (b"GPNT", b"TGUN") and len(chunk) >= 4:
            nbanks = struct.unpack("<I", chunk[:4])[0]
            off = 4
            for _ in range(nbanks):
                if cid == b"TGUN":
                    # POF spec: barrel_sobj(4), base_sobj(4), normal(12), num_firing_points(4) = 24 B!
                    if off + 24 > len(chunk): break
                    _, _, _, _, _, nguns = struct.unpack("<IIfffI", chunk[off:off+24])
                    off += 24
                    for _ in range(nguns):
                        if off + 12 > len(chunk): break
                        gx, gy, gz = struct.unpack("<fff", chunk[off:off+12])
                        off += 12
                        meta["guns"].append((gx, gy, gz))
                    continue
                else:
                    if off + 4 > len(chunk): break
                    nguns = struct.unpack("<I", chunk[off:off+4])[0]
                    off += 4
                for _ in range(nguns):
                    if off + 24 > len(chunk): break
                    gx, gy, gz, _, _, _ = struct.unpack("<ffffff", chunk[off:off+24])
                    off += 24
                    meta["guns"].append((gx, gy, gz))
        pos += 8 + clen
    return meta

if __name__ == "__main__":
    base = os.path.expanduser("~/freespace2-thea1200/packs/slrs-assets")
    pmap = {f.lower(): os.path.join(r, f) for r, _, fs in os.walk(base) for f in fs if f.lower().endswith(".pof")}
    for fn in ("cwfighter.pof", "hunter.pof", "cwfrigate.pof", "cwcarrier.pof", "bomber3.pof", "corvette2.pof"):
        m = read_pof_metadata(open(pmap[fn], "rb").read())
        print(f"{fn:14s}: LODs={m['lods']}, EYE={m['eye']}, FUEL={len(m['fuel'])}, GUNS={len(m['guns'])}")
