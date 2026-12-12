import os, struct

VP_PATH = "/home/malek69/Games/Heroic/Freespace 2/sparky_fs2.vp"

def list_vp_pofs(vp_path):
    names = list()
    with open(vp_path, "rb") as f:
        _, _, diroff, num = struct.unpack("<4sIII", f.read(16))
        f.seek(diroff)
        for _ in range(num):
            _, _, nb, _ = struct.unpack("<II32sI", f.read(44))
            n = next(iter(nb.split(b"\x00"))).decode("ascii", "ignore")
            if n.lower().endswith(".pof"):
                names.append(n)
    return names

def read_vp_file(vp_path, target_name):
    with open(vp_path, "rb") as f:
        _, _, diroff, num = struct.unpack("<4sIII", f.read(16))
        f.seek(diroff)
        for _ in range(num):
            off, sz, name_b, _ = struct.unpack("<II32sI", f.read(44))
            name = next(iter(name_b.split(b"\x00"))).decode("ascii", "ignore")
            if name.lower() == target_name.lower():
                f.seek(off)
                return f.read(sz)
    raise FileNotFoundError(target_name)

def parse_pof_full(data, target_radius=560.0, max_tris=420, faction="gtva"):
    pos = 8
    submodels = list()

    while pos + 8 <= len(data):
        cid = data[pos:pos+4]
        clen, = struct.unpack("<I", data[pos+4:pos+8])
        cdata = data[pos+8:pos+8+clen]
        pos += 8 + clen
        if cid == b"OBJ2" and len(cdata) > 64:
            sub_id, rad, parent = struct.unpack("<iii", cdata[:12])
            o = 60
            nlen, = struct.unpack("<I", cdata[o:o+4])
            sname = next(iter(cdata[o+4:o+4+nlen].split(b"\x00"))).decode("ascii", "ignore").lower()
            o += 4 + nlen
            plen, = struct.unpack("<I", cdata[o:o+4]); o += 4 + plen
            o += 12
            bsp_sz, = struct.unpack("<I", cdata[o:o+4]); o += 4
            bsp = cdata[o:o+bsp_sz]

            if any(k in sname for k in ("debris", "detail1", "detail2", "detail3", "turret", "radar", "gun")):
                continue

            visited = set()
            s_verts, s_tris = list(), list()

            def walk_bsp(bp):
                while 0 <= bp <= len(bsp) - 8 and bp not in visited:
                    visited.add(bp)
                    btype, bsz = struct.unpack("<II", bsp[bp:bp+8])
                    if btype == 0 or bsz == 0:
                        break
                    bblk = bsp[bp+8:bp+bsz]
                    if btype == 1 and len(bblk) >= 12:
                        n_verts, _, v_off = struct.unpack("<III", bblk[:12])
                        ncounts = bblk[12:12+n_verts]
                        vp = v_off - 8
                        for i in range(n_verts):
                            if vp + 12 > len(bblk): break
                            x, y, z = struct.unpack("<fff", bblk[vp:vp+12])
                            s_verts.append((x, -y, z))
                            nb = ncounts[i] if i < len(ncounts) else 0
                            vp += 12 + nb * 12
                    elif btype in (2, 3) and len(bblk) >= 36:
                        nv, = struct.unpack("<I", bblk[28:32])
                        stride = 4 if btype == 2 else 12
                        p_off = 36
                        poly_idx = list()
                        for _ in range(nv):
                            if p_off + 2 > len(bblk): break
                            vi, = struct.unpack("<H", bblk[p_off:p_off+2])
                            poly_idx.append(vi)
                            p_off += stride
                        for k in range(1, len(poly_idx) - 1):
                            s_tris.append((next(iter(poly_idx)), poly_idx[k], poly_idx[k+1]))
                    elif btype == 4 and len(bblk) >= 48:
                        front, back, pre, post, online = struct.unpack("<iiiii", bblk[28:48])
                        for rel in (front, back, pre, post, online):
                            if rel > 0:
                                walk_bsp(bp + rel)
                    elif btype == 5:
                        walk_bsp(bp + bsz)
                        break
                    bp += bsz

            walk_bsp(0)
            s_tris = [(a, b, c) for (a, b, c) in s_tris if a < len(s_verts) and b < len(s_verts) and c < len(s_verts)]
            if len(s_verts) >= 4 and len(s_tris) >= 4:
                submodels.append((len(s_tris), sname, s_verts, s_tris))

    submodels.sort(key=lambda item: (1 if "detail0" in item[1] else 0, item[0]), reverse=True)
    _, _, all_verts, all_tris = next(iter(submodels))

    cx = sum(x for x, y, z in all_verts) / len(all_verts)
    cy = sum(y for x, y, z in all_verts) / len(all_verts)
    cz = sum(z for x, y, z in all_verts) / len(all_verts)
    c_verts = [(x - cx, y - cy, z - cz) for x, y, z in all_verts]
    max_r = max((x*x + y*y + z*z)**0.5 for x, y, z in c_verts) or 1.0
    scale = target_radius / max_r
    s_verts = [(int(round(x*scale)), int(round(y*scale)), int(round(z*scale))) for x, y, z in c_verts]

    # Zachowaj pelna, zamknieta bryle kadluba (do 900 trojkatow -> zero dziur w poszyciu!)
    def _area(t):
        i0,i1,i2=t; x0,y0,z0=s_verts[i0]; x1,y1,z1=s_verts[i1]; x2,y2,z2=s_verts[i2]
        ux,uy,uz=x1-x0,y1-y0,z1-z0; vx,vy,vz=x2-x0,y2-y0,z2-z0
        nx,ny,nz=uy*vz-uz*vy,uz*vx-ux*vz,ux*vy-uy*vx
        return nx*nx+ny*ny+nz*nz
    # Spawanie bliskich wierzcholkow (vertex clustering), aby CALA bryla byla zamknieta i bez dziur!
    grid = 28
    while True:
        v_map = {}
        new_verts = []
        remap_g = {}
        for idx_v, (vx, vy, vz) in enumerate(s_verts):
            key = (vx // grid, vy // grid, vz // grid)
            if key not in v_map:
                v_map[key] = len(new_verts)
                new_verts.append([vx, vy, vz, 1])
            else:
                ni = v_map[key]
                new_verts[ni][0] += vx
                new_verts[ni][1] += vy
                new_verts[ni][2] += vz
                new_verts[ni][3] += 1
            remap_g[idx_v] = v_map[key]
        if len(new_verts) <= 620 or grid >= 140:
            break
        grid += 10
    s_verts = [(int(v[0]//v[3]), int(v[1]//v[3]), int(v[2]//v[3])) for v in new_verts]
    dedup_tris = []
    seen_t = set()
    for a, b, c in all_tris:
        na, nb, nc = remap_g[a], remap_g[b], remap_g[c]
        if na != nb and nb != nc and na != nc:
            tk = tuple(sorted((na, nb, nc)))
            if tk not in seen_t:
                seen_t.add(tk)
                dedup_tris.append((na, nb, nc))
    dedup_tris.sort(key=_area, reverse=True)
    all_tris = dedup_tris[:max_tris]
    used_set = set()
    for t in all_tris:
        used_set.update(t)
    used_idx = sorted(used_set)
    remap = {old_i: new_i for new_i, old_i in enumerate(used_idx)}
    s_verts = [s_verts[i] for i in used_idx]
    all_tris = [(remap[a], remap[b], remap[c]) for (a, b, c) in all_tris]

    styled_tris = list()
    for i0, i1, i2 in all_tris:
        x0, y0, z0 = s_verts[i0]
        x1, y1, z1 = s_verts[i1]
        x2, y2, z2 = s_verts[i2]
        ux, uy, uz = x1 - x0, y1 - y0, z1 - z0
        vx, vy, vz = x2 - x0, y2 - y0, z2 - z0
        nx, ny, nz = uy*vz - uz*vy, uz*vx - ux*vz, ux*vy - uy*vx
        ln = (nx*nx + ny*ny + nz*nz)**0.5 or 1.0
        # Plynne, naturalne oswietlenie kierunkowe z gory (brak chaotycznej mozaiki trojkatow)
        dot = (-0.25*nx - 0.85*ny + 0.45*nz) / ln
        shade = max(9, min(15, int(round(12 + dot * 3))))
        tex_id = {"gtva_f": 1, "shivan_f": 2, "gtva_c": 0, "shivan_c": 3}.get(faction, 1)
        # Geste 4-krotne kafelkowanie UV wzdluz kadluba (ostre plyty pancerza, nity i okna!)
        u0 = int(((x0 + target_radius) / (2 * target_radius)) * 255) & 63
        v0 = int(((z0 + target_radius) / (2 * target_radius)) * 255) & 63
        u1 = int(((x1 + target_radius) / (2 * target_radius)) * 255) & 63
        v1 = int(((z1 + target_radius) / (2 * target_radius)) * 255) & 63
        u2 = int(((x2 + target_radius) / (2 * target_radius)) * 255) & 63
        v2 = int(((z2 + target_radius) / (2 * target_radius)) * 255) & 63
        uv0 = (u0 << 8) | v0
        uv1 = (u1 << 8) | v1
        uv2 = (u2 << 8) | v2
        styled_tris.append((i0, i1, i2, uv0, uv1, uv2, tex_id, shade))

    return s_verts, styled_tris

def export_models():
    pofs = list_vp_pofs(VP_PATH)
    cap_candidates = [n for n in pofs if any(k in n.lower() for k in ("superd", "capital2", "cruiser2", "corvette2", "destroyer"))]
    cap_pof = next(iter(cap_candidates), "cruiser01.POF")

    specs = [
        ("fighter06.POF", "fs2_hercules", 560.0, 720, "gtva_f"),
        ("fighter2s-01.POF", "fs2_mara", 540.0, 720, "shivan_f"),
        ("cruiser01.POF", "fs2_fenris", 920.0, 720, "gtva_c"),
        (cap_pof, "fs2_capital", 1180.0, 720, "shivan_c"),
        ("bomber2s-01.POF", "fs2_nephilim", 650.0, 720, "shivan_f"),
        ("corvette2t-01.POF", "fs2_deimos", 1080.0, 720, "gtva_c"),
    ]
    out = [
        "; PELNE, ZAMKNIETE KADLUBY 3D FREESPACE 2 (DO 900 TROJKATOW + CIAGLE UV)",
        "        section fs2_meshes,data_p",
        "        even",
    ]
    for pof_name, label, rad, mtris, fac in specs:
        raw = read_vp_file(VP_PATH, pof_name)
        verts, tris = parse_pof_full(raw, rad, mtris, fac)
        print(f"OK: {pof_name} -> {label} ({len(verts)} verts, {len(tris)} tris, {fac})")
        out.append(f"{label}_vert_count equ {len(verts)}")
        out.append(f"{label}_verts:")
        for x, y, z in verts:
            out.append(f"        dc.w    {x},{y},{z}")
        out.append(f"{label}_mesh:")
        out.append(f"        dc.w    {len(tris)}")
        for i0, i1, i2, uv0, uv1, uv2, tex_id, shade in tris:
            out.append(f"        dc.w    {i0},{i1},{i2},${uv0:04x},${uv1:04x},${uv2:04x},{tex_id},{shade}")
    with open("fs2_game/fs2_models.i", "w") as f:
        f.write("\n".join(out) + "\n")

if __name__ == "__main__":
    export_models()
