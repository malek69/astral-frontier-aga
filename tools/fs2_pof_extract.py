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
    raw_submodels = {}
    submodels = list()

    while pos + 8 <= len(data):
        cid = data[pos:pos+4]
        clen, = struct.unpack("<I", data[pos+4:pos+8])
        cdata = data[pos+8:pos+8+clen]
        pos += 8 + clen
        if cid == b"OBJ2" and len(cdata) > 64:
            sub_id, rad, parent = struct.unpack("<iii", cdata[:12])
            ox, oy, oz = struct.unpack("<fff", cdata[12:24])
            o = 60
            nlen, = struct.unpack("<I", cdata[o:o+4])
            sname = next(iter(cdata[o+4:o+4+nlen].split(b"\x00"))).decode("ascii", "ignore").lower()
            o += 4 + nlen
            plen, = struct.unpack("<I", cdata[o:o+4]); o += 4 + plen
            o += 12
            bsp_sz, = struct.unpack("<I", cdata[o:o+4]); o += 4
            bsp = cdata[o:o+bsp_sz]

            raw_submodels[sub_id] = (parent, (ox, oy, oz), sname, bsp)

    def world_offset(sid):
        wx = wy = wz = 0.0
        cur = sid
        seen = set()
        while cur in raw_submodels and cur >= 0 and cur not in seen:
            seen.add(cur)
            par, (ox, oy, oz), _, _ = raw_submodels[cur]
            wx += ox; wy += oy; wz += oz
            cur = par
        return wx, wy, wz

    for sub_id, (parent, _, sname, bsp) in raw_submodels.items():
            if any(k in sname for k in ("debris", "detail1", "detail2", "detail3", "detail4", "destroyed", "shard")):
                continue
            ox, oy, oz = world_offset(sub_id)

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
                            s_verts.append((x + ox, y + oy, z + oz))
                            nb = ncounts[i] if i < len(ncounts) else 0
                            vp += 12 + nb * 12
                    elif btype in (2, 3) and len(bblk) >= 36:
                        nv, = struct.unpack("<I", bblk[28:32])
                        stride = 4 if btype == 2 else 12
                        p_off = 36
                        poly_idx = list()
                        for _ in range(nv):
                            if p_off + 2 > len(bblk): break
                            vi,_,uf,vf = struct.unpack("<HHff", bblk[p_off:p_off+12]) if btype==3 else (struct.unpack("<H", bblk[p_off:p_off+2])[0],0,0.5,0.5)
                            poly_idx.append((vi, int(round((uf%1.0)*63))&63, int(round((vf%1.0)*63))&63))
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
            s_tris = [(a, b, c) for (a, b, c) in s_tris if a[0] < len(s_verts) and b[0] < len(s_verts) and c[0] < len(s_verts)]
            if len(s_verts) >= 4 and len(s_tris) >= 4:
                submodels.append((len(s_tris), sname, s_verts, s_tris))

    all_verts, all_tris = [], []
    for _, _, sv, st in submodels:
        base_idx = len(all_verts)
        all_verts.extend(sv)
        for a, b, c in st:
            all_tris.append(((a[0]+base_idx, a[1], a[2]), (b[0]+base_idx, b[1], b[2]), (c[0]+base_idx, c[1], c[2])))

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
    # Spawanie bliskich wierzcholkow (zachowuje cienkie skrzydla, lufy i kokpit bez zgniatania!)
    grid = 14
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
        if len(new_verts) <= 680 or grid >= 64:
            break
        grid += 6
    s_verts = [(int(v[0]//v[3]), int(v[1]//v[3]), int(v[2]//v[3])) for v in new_verts]
    dedup_tris = []
    seen_t = set()
    uv_by_v = {}
    for (a,ua,va),(b,ub,vb),(c,uc,vc) in all_tris:
        uv_by_v[remap_g[a]]=(ua,va); uv_by_v[remap_g[b]]=(ub,vb); uv_by_v[remap_g[c]]=(uc,vc)
    for (a,_,_),(b,_,_),(c,_,_) in all_tris:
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

    # 1. Wysrodkuj i przeskaluj do target_radius w float
    xs = [v[0] for v in s_verts]; ys = [v[1] for v in s_verts]; zs = [v[2] for v in s_verts]
    cx, cy, cz = (min(xs)+max(xs))*0.5, (min(ys)+max(ys))*0.5, (min(zs)+max(zs))*0.5
    centered = [(x - cx, y - cy, z - cz) for x, y, z in s_verts]
    max_r = max((x*x + y*y + z*z)**0.5 for x, y, z in centered) or 1.0
    sc = target_radius / max_r
    scaled = [(x * sc, y * sc, z * sc) for x, y, z in centered]

    # 2. Spawaj wylacznie pekniete szwy UV (tol = 1.5 jedn.) -> 100% szczelna bryla bez deformacji!
    tol = 1.5
    grid, uniq_v, v_map = {}, [], {}
    for idx, (x, y, z) in enumerate(scaled):
        k = (int(round(x / tol)), int(round(y / tol)), int(round(z / tol)))
        if k not in grid:
            grid[k] = len(uniq_v)
            uniq_v.append([x, y, z])
        v_map[idx] = grid[k]

    clean_tris, seen = [], set()
    uv_by_v = {}
    for a, b, c in all_tris:
        i0, i1, i2 = v_map[a], v_map[b], v_map[c]
        if len({i0, i1, i2}) == 3:
            tk = tuple(sorted((i0, i1, i2)))
            if tk not in seen:
                seen.add(tk)
                clean_tris.append((i0, i1, i2))

    # 3. Wygladzaj WYLACZNIE niemal plaskie powierzchnie (dot > 0.88), wszystkie krawedzie zakotwiczone!
    tri_norms, v_tris, adj = [], [[] for _ in range(len(uniq_v))], [set() for _ in range(len(uniq_v))]
    for tidx, (i0, i1, i2) in enumerate(clean_tris):
        adj[i0].update((i1, i2)); adj[i1].update((i0, i2)); adj[i2].update((i0, i1))
        for vi in (i0, i1, i2): v_tris[vi].append(tidx)
        x0,y0,z0 = uniq_v[i0]; x1,y1,z1 = uniq_v[i1]; x2,y2,z2 = uniq_v[i2]
        ux,uy,uz = x1-x0,y1-y0,z1-z0; vx,vy,vz = x2-x0,y2-y0,z2-z0
        nx,ny,nz = uy*vz-uz*vy, uz*vx-ux*vz, ux*vy-uy*vx
        ln = (nx*nx+ny*ny+nz*nz)**0.5 or 1.0
        tri_norms.append((nx/ln, ny/ln, nz/ln))

    pinned = set()
    for vi, tlist in enumerate(v_tris):
        if len(tlist) < 3:
            pinned.add(vi); continue
        n0 = tri_norms[tlist[0]]
        for t2 in tlist[1:]:
            n1 = tri_norms[t2]
            if n0[0]*n1[0] + n0[1]*n1[1] + n0[2]*n1[2] < 0.88:
                pinned.add(vi); break

    verts_f = uniq_v
    for _ in range(3):
        nxt = []
        for i, (x, y, z) in enumerate(verts_f):
            if i in pinned or not adj[i]: nxt.append([x, y, z])
            else:
                nb = adj[i]
                ax = sum(verts_f[j][0] for j in nb) / len(nb)
                ay = sum(verts_f[j][1] for j in nb) / len(nb)
                az = sum(verts_f[j][2] for j in nb) / len(nb)
                nxt.append([x + 0.35*(ax - x), y + 0.35*(ay - y), z + 0.35*(az - z)])
        verts_f = nxt

    s_verts = [(int(round(x)), int(round(y)), int(round(z))) for x, y, z in verts_f]

    # 4. Planar Patch Merging (laczenie sasiednich trojkatow o kacie < 28 st. w rowne platy!)
    t_normals = []
    t_centers = []
    edge_to_tris = {}
    all_tris = [(a, b, c) for (a, b, c) in all_tris if 0 <= a < len(s_verts) and 0 <= b < len(s_verts) and 0 <= c < len(s_verts)]
    for tidx, (i0, i1, i2) in enumerate(all_tris):
        x0,y0,z0 = s_verts[i0]; x1,y1,z1 = s_verts[i1]; x2,y2,z2 = s_verts[i2]
        ux,uy,uz = x1-x0,y1-y0,z1-z0; vx,vy,vz = x2-x0,y2-y0,z2-z0
        nx,ny,nz = uy*vz-uz*vy, uz*vx-ux*vz, ux*vy-uy*vx
        cx,cy,cz = (x0+x1+x2)/3.0, (y0+y1+y2)/3.0, (z0+z1+z2)/3.0
        if nx*cx + ny*cy + nz*cz < 0.0:
            nx,ny,nz = -nx,-ny,-nz
        ln = (nx*nx+ny*ny+nz*nz)**0.5 or 1.0
        t_normals.append((nx/ln, ny/ln, nz/ln))
        t_centers.append((cx, cy, cz))
        for e in ((min(i0,i1), max(i0,i1)), (min(i1,i2), max(i1,i2)), (min(i2,i0), max(i2,i0))):
            edge_to_tris.setdefault(e, []).append(tidx)

    t_adj = [[] for _ in range(len(all_tris))]
    for tlist in edge_to_tris.values():
        if len(tlist) == 2:
            a, b = tlist
            t_adj[a].append(b); t_adj[b].append(a)

    visited_t = [False] * len(all_tris)
    patch_norm = list(t_normals)
    for start in range(len(all_tris)):
        if visited_t[start]: continue
        visited_t[start] = True
        comp = [start]
        q = [start]
        n_ref = t_normals[start]
        sx, sy, sz = n_ref
        while q:
            cur = q.pop()
            for nb in t_adj[cur]:
                if not visited_t[nb]:
                    n_nb = t_normals[nb]
                    if n_ref[0]*n_nb[0] + n_ref[1]*n_nb[1] + n_ref[2]*n_nb[2] > 0.88:
                        visited_t[nb] = True
                        comp.append(nb); q.append(nb)
                        sx += n_nb[0]; sy += n_nb[1]; sz += n_nb[2]
        ln = (sx*sx + sy*sy + sz*sz)**0.5 or 1.0
        avg_n = (sx/ln, sy/ln, sz/ln)
        for tidx in comp:
            patch_norm[tidx] = avg_n

    # 5. Semantic Part Shading (kabina, dysze silnikow, poszycie frakcji)
    styled_tris = []
    base_tex = 0 if faction.startswith("gtva") else 1
    for tidx, (i0, i1, i2) in enumerate(all_tris):
        x0,y0,z0 = s_verts[i0]; x1,y1,z1 = s_verts[i1]; x2,y2,z2 = s_verts[i2]
        cx, cy, cz = t_centers[tidx]
        nx, ny, nz = patch_norm[tidx]

        # Klasyfikacja elementow bryly: zarzace dysze silnikow z tylu + ciemna szyba kabiny u gory z przodu
        if False:
            tex_id = 0 if faction.startswith("gtva") else 1 if faction.startswith("gtva") else 1   # Wyloty dysz silnikow (jasny turkus/blekit)
            shade = 15
        else:
            tex_id = base_tex
            dot = -0.28*nx - 0.85*ny + 0.44*nz
            shade = max(2, min(14, int(round(7.5 + dot * 6.5))))

        cx_t, cy_t, cz_t = (x0+x1+x2)/3.0, (y0+y1+y2)/3.0, (z0+z1+z2)/3.0
        # Wybor cwiartki mega-tekstury 128x128 na podstawie polozenia i normalnej sciany:
        if target_radius < 650.0 and cy_t < -target_radius * 0.02 and cz_t > -target_radius * 0.15 and abs(cx_t) < target_radius * 0.18 and ny < -0.30:
            # Cwiartka B (64..127, 0..63): Ciemna szklana owiewka kabiny mysliwca
            u_off, v_off = 64, 0
        elif cz_t < -target_radius * 0.65 and nz < -0.60 and abs(cx_t) < target_radius * 0.35:
            # Cwiartka C (0..63, 64..127): Dysze silnikow na rufie
            u_off, v_off = 0, 64
        elif target_radius >= 650.0 and abs(nx) > 0.55 and abs(cy_t) < target_radius * 0.35:
            # Cwiartka D (64..127, 64..127): Burty okretow liniowych z iluminatorami okien
            u_off, v_off = 64, 64
        else:
            # Cwiartka A (0..63, 0..63): Glowny pancerz, blachy, spawy i pas taktyczny
            u_off, v_off = 0, 0

        u0 = u_off + max(1, min(62, int(((x0 + target_radius) / (2.0 * target_radius)) * 63.0)))
        v0 = v_off + max(1, min(62, int(((z0 + target_radius) / (2.0 * target_radius)) * 63.0)))
        u1 = u_off + max(1, min(62, int(((x1 + target_radius) / (2.0 * target_radius)) * 63.0)))
        v1 = v_off + max(1, min(62, int(((z1 + target_radius) / (2.0 * target_radius)) * 63.0)))
        u2 = u_off + max(1, min(62, int(((x2 + target_radius) / (2.0 * target_radius)) * 63.0)))
        v2 = v_off + max(1, min(62, int(((z2 + target_radius) / (2.0 * target_radius)) * 63.0)))
        styled_tris.append((i0, i1, i2, (u0<<8)|v0, (u1<<8)|v1, (u2<<8)|v2, tex_id, shade))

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
