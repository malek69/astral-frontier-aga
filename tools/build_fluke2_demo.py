#!/usr/bin/env python3
import argparse, math, os, shutil, subprocess, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_demo import mk_ico, mk_lha, mk_zip

def build_fluke2_palette():
    pal = np.zeros((256, 3), dtype=np.uint8)
    pal[0, :] = (3, 9, 16)
    # 1..4: Cyan -> Ice White (Front liter & Kadlub mysliwca)
    for i in range(4):
        u = i / 3.0
        pal[1 + i] = (int(30 + 225 * u), int(110 + 145 * u), int(190 + 65 * u))
    # 5..8: Ruby -> Solar Gold (Boki 3D & Dysze silników)
    for i in range(4):
        u = i / 3.0
        pal[5 + i] = (int(145 + 110 * u), int(35 + 205 * u), int(18 + 185 * u))
    # 9..12: Deep Emerald -> Acid Lime (Torus 3D)
    for i in range(4):
        u = i / 3.0
        pal[9 + i] = (int(18 + 200 * u), int(95 + 160 * u), int(85 + 140 * u))
    # 13..15: Electric Violet -> Neon Magenta (Geodesic Morph)
    for i in range(3):
        u = i / 2.0
        pal[13 + i] = (int(105 + 150 * u), int(28 + 175 * u), int(165 + 90 * u))
    return pal

def clip_poly(pts, xmin=34, ymin=26, xmax=285, ymax=229):
    def clip_edge(poly, side):
        if not poly:
            return list()
        out = list()
        ax, ay = poly[-1]
        for bx, by in poly:
            if side == 0:
                a_in, b_in = ax >= xmin, bx >= xmin
                ix, iy = xmin, ay + (by - ay) * (xmin - ax) / ((bx - ax) or 1e-9)
            elif side == 1:
                a_in, b_in = ax <= xmax, bx <= xmax
                ix, iy = xmax, ay + (by - ay) * (xmax - ax) / ((bx - ax) or 1e-9)
            elif side == 2:
                a_in, b_in = ay >= ymin, by >= ymin
                ix, iy = ax + (bx - ax) * (ymin - ay) / ((by - ay) or 1e-9), ymin
            else:
                a_in, b_in = ay <= ymax, by <= ymax
                ix, iy = ax + (bx - ax) * (ymax - ay) / ((by - ay) or 1e-9), ymax
            if b_in:
                if not a_in:
                    out.append((ix, iy))
                out.append((bx, by))
            elif a_in:
                out.append((ix, iy))
            ax, ay = bx, by
        return out

    poly = list((float(x), float(y)) for x, y in pts)
    for s in range(4):
        poly = clip_edge(poly, s)
    out = list()
    for x, y in poly:
        pt = (int(round(x)), int(round(y)))
        if not out or out[-1] != pt:
            out.append(pt)
    while len(out) >= 3 and out == out[-1]:
        out.pop()
    return out if len(out) >= 3 else list()

def rot_xyz(v, rx, ry, rz):
    x, y, z = v
    cy, sy = math.cos(ry), math.sin(ry)
    x, z = x * cy + z * sy, -x * sy + z * cy
    cx, sx = math.cos(rx), math.sin(rx)
    y, z = y * cx - z * sx, y * sx + z * cx
    cz, sz = math.cos(rz), math.sin(rz)
    x, y = x * cz - y * sz, x * sz + y * cz
    return (x, y, z)

def proj3d(v, dist=3.6, fov=225.0):
    x, y, z = v
    f = fov / max(0.4, dist + z)
    return (160.0 + x * f, 128.0 + y * f * 0.86, z)

def ensure_outward_faces(verts, faces):
    fixed = list()
    for idxs in faces:
        i0, i1, i2 = idxs[0], idxs[1], idxs[2]
        x0, y0, z0 = verts[i0]
        x1, y1, z1 = verts[i1]
        x2, y2, z2 = verts[i2]
        ux, uy, uz = x1 - x0, y1 - y0, z1 - z0
        vx, vy, vz = x2 - x0, y2 - y0, z2 - z0
        nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
        cx = sum(verts[i][0] for i in idxs) / len(idxs)
        cy = sum(verts[i][1] for i in idxs) / len(idxs)
        cz = sum(verts[i][2] for i in idxs) / len(idxs)
        if nx * cx + ny * cy + nz * cz < 0:
            fixed.append(tuple(reversed(idxs)))
        else:
            fixed.append(tuple(idxs))
    return tuple(fixed)

def render_shaded_mesh(verts, faces, rx, ry, rz, dist, fov, bank_front, bank_side, pulse, face_colors=None):
    rv = tuple(rot_xyz(v, rx, ry, rz) for v in verts)
    pv = tuple(proj3d(v, dist=dist, fov=fov) for v in rv)
    lx, ly, lz = -0.42, -0.55, -0.72
    draw_list = list()
    for idx_f, idxs in enumerate(faces):
        i0, i1, i2 = idxs[0], idxs[1], idxs[2]
        p0x, p0y, _ = pv[i0]
        p1x, p1y, _ = pv[i1]
        p2x, p2y, _ = pv[i2]
        cross = (p1x - p0x) * (p2y - p0y) - (p1y - p0y) * (p2x - p0x)
        if cross <= 0:
            continue
        x0, y0, vz0 = rv[i0]
        x1, y1, vz1 = rv[i1]
        x2, y2, vz2 = rv[i2]
        ux, uy, uz = x1 - x0, y1 - y0, vz1 - vz0
        vx, vy, vz = x2 - x0, y2 - y0, vz2 - vz0
        nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
        L = math.sqrt(nx * nx + ny * ny + nz * nz) or 1e-9
        lit = max(0.05, (nx * lx + ny * ly + nz * lz) / L)
        if face_colors and idx_f in face_colors:
            col = face_colors[idx_f]
        else:
            bank = bank_front if (idx_f % 2 == 0) else bank_side
            col = bank + min(3, int(lit * 3.5 + pulse * 0.5))
        poly_2d = tuple((pv[i][0], pv[i][1]) for i in idxs)
        cp = clip_poly(poly_2d)
        if cp:
            z_avg = sum(pv[i][2] for i in idxs) / len(idxs)
            draw_list.append((-z_avg, min(15, col), cp))
    draw_list.sort(key=lambda item: item[0])
    return list((col, cp) for _, col, cp in draw_list)

def build_title_boxes():
    glyphs = {
        "F": ((0,0,1,5), (1,0,3,1), (1,2,2.5,1)),
        "L": ((0,0,1,5), (1,4,3,1)),
        "U": ((0,0,1,5), (2,0,1,5), (1,4,1,1)),
        "K": ((0,0,1,5), (1,2,1,1), (2,0,1,2), (2,3,1,2)),
        "E": ((0,0,1,5), (1,0,2.5,1), (1,2,2,1), (1,4,2.5,1)),
        "2": ((0,0,3,1), (2,1,1,1), (0,2,3,1), (0,3,1,1), (0,4,3,1)),
    }
    word = ("F", "L", "U", "K", "E", "2")
    boxes = list()
    x_cur = -11.5
    for idx_ch, ch in enumerate(word):
        if idx_ch == 5:
            x_cur += 1.2
        for bx, by, bw, bh in glyphs[ch]:
            x0 = (x_cur + bx) * 0.22
            x1 = (x_cur + bx + bw) * 0.22
            y0 = (by - 2.5) * 0.26
            y1 = (by + bh - 2.5) * 0.26
            boxes.append((x0, y0, -0.16, x1, y1, 0.16))
        x_cur += 3.8
    return boxes

def make_torus_mesh(maj_seg=14, min_seg=8, R=1.18, r=0.44):
    verts = list()
    for i in range(maj_seg):
        u = (2.0 * math.pi * i) / maj_seg
        cu, su = math.cos(u), math.sin(u)
        for j in range(min_seg):
            v = (2.0 * math.pi * j) / min_seg
            cv, sv = math.cos(v), math.sin(v)
            rad = R + r * cv
            verts.append((rad * cu, r * sv, rad * su))
    faces = list()
    for i in range(maj_seg):
        ni = (i + 1) % maj_seg
        for j in range(min_seg):
            nj = (j + 1) % min_seg
            faces.append((i * min_seg + j, ni * min_seg + j, ni * min_seg + nj, i * min_seg + nj))
    return verts, faces

def make_viper_mesh():
    verts = (
        (0.0,  0.00, -2.05),    # 0: ostry dziob
        (-0.26, -0.14,  0.65),  # 1: kadlub gora-lewo
        ( 0.26, -0.14,  0.65),  # 2: kadlub gora-prawo
        ( 0.28,  0.12,  0.70),  # 3: kadlub dol-prawo
        (-0.28,  0.12,  0.70),  # 4: kadlub dol-lewo
        ( 0.0,  -0.25, -0.25),  # 5: szczyt kabiny
        (-0.26,  0.02, -0.15),  # 6: nasada lewego skrzydla przod
        (-1.62,  0.08,  0.72),  # 7: koncowka lewego skrzydla
        (-0.26,  0.04,  0.68),  # 8: nasada lewego skrzydla tyl
        ( 0.26,  0.02, -0.15),  # 9: nasada prawego skrzydla przod
        ( 1.62,  0.08,  0.72),  # 10: koncowka prawego skrzydla
        ( 0.26,  0.04,  0.68),  # 11: nasada prawego skrzydla tyl
        (-0.48, -0.58,  0.78),  # 12: lewy statecznik V
        ( 0.48, -0.58,  0.78),  # 13: prawy statecznik V
    )
    raw_faces = (
        (0, 5, 1), (0, 2, 5), (1, 5, 2),          # grzbiet i kabina
        (0, 1, 4), (0, 3, 2), (0, 4, 3),          # boki i spod kadluba
        (6, 7, 8), (6, 8, 7),                     # lewe skrzydlo (gora i dol)
        (9, 11, 10), (9, 10, 11),                 # prawe skrzydlo (gora i dol)
        (1, 12, 8), (1, 8, 12),                   # lewy statecznik ogonowy
        (2, 11, 13), (2, 13, 11),                 # prawy statecznik ogonowy
        (1, 2, 3, 4),                             # dysze silnikow z tylu (idx 14)
    )
    return verts, raw_faces

def make_geodesic_morph():
    phi = (1.0 + math.sqrt(5.0)) * 0.5
    raw_v = (
        (-1,  phi, 0), ( 1,  phi, 0), (-1, -phi, 0), ( 1, -phi, 0),
        ( 0, -1,  phi), ( 0,  1,  phi), ( 0, -1, -phi), ( 0,  1, -phi),
        ( phi, 0, -1), ( phi, 0,  1), (-phi, 0, -1), (-phi, 0,  1),
    )
    sphere_v = list()
    spike_v = list()
    for idx, (x, y, z) in enumerate(raw_v):
        L = math.sqrt(x*x + y*y + z*z)
        nx, ny, nz = x / L, y / L, z / L
        sphere_v.append((nx * 1.25, ny * 1.25, nz * 1.25))
        s_mul = 1.68 if (idx % 2 == 0) else 0.72
        spike_v.append((nx * s_mul, ny * s_mul, nz * s_mul))
    raw_faces = (
        (0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11),
        (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
        (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9),
        (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1),
    )
    return sphere_v, spike_v, ensure_outward_faces(sphere_v, raw_faces)

def generate_fluke2_frames(num_frames=600):
    title_boxes = build_title_boxes()
    torus_v, torus_f = make_torus_mesh()
    viper_v, viper_f = make_viper_mesh()
    sph_v, spk_v, geo_f = make_geodesic_morph()
    rng = np.random.default_rng(1200)
    stars = tuple((float(rng.uniform(-2.6, 2.6)), float(rng.uniform(-1.9, 1.9)), float(rng.uniform(0.5, 5.5))) for _ in range(20))
    frames = list()

    for f in range(num_frames):
        t = f / 50.0
        beat = t * (136.0 / 60.0)
        pulse = math.exp(-(beat % 1.0) * 5.2)
        act = f // 150
        lt = (f % 150) / 150.0
        polys = list()

        if act == 0:
            # AKT 1: Wektorowe Intro 3D "FLUKE 2"
            zoom_in = max(0.0, (1.0 - lt * 3.2)) ** 2 * 6.0
            rx = math.sin(t * 2.1) * 0.42
            ry = math.sin(t * 1.5) * 0.56
            rz = math.cos(t * 1.7) * 0.16
            box_faces = ((0,1,2,3), (5,4,7,6), (4,0,3,7), (1,5,6,2), (4,5,1,0), (3,2,6,7))
            all_faces = list()
            for x0, y0, z0, x1, y1, z1 in title_boxes:
                bv = (
                    (x0,y0,z0), (x1,y0,z0), (x1,y1,z0), (x0,y1,z0),
                    (x0,y0,z1), (x1,y0,z1), (x1,y1,z1), (x0,y1,z1)
                )
                rv = tuple(rot_xyz(v, rx, ry, rz) for v in bv)
                pv = tuple(proj3d(v, dist=3.55 + zoom_in, fov=225.0) for v in rv)
                for f_i, idxs in enumerate(box_faces):
                    p0x, p0y, _ = pv[idxs[0]]
                    p1x, p1y, _ = pv[idxs[1]]
                    p2x, p2y, _ = pv[idxs[2]]
                    cross = (p1x-p0x)*(p2y-p0y) - (p1y-p0y)*(p2x-p0x)
                    if cross <= 0:
                        continue
                    cp = clip_poly(tuple((pv[i][0], pv[i][1]) for i in idxs))
                    if cp:
                        z_avg = sum(pv[i][2] for i in idxs) / 4.0 - (0.08 if f_i == 0 else 0.0)
                        col = 4 if f_i == 0 else (5 + (f_i % 4))
                        all_faces.append((-z_avg, col, cp))
            all_faces.sort(key=lambda it: it[0])
            polys = list((col, cp) for _, col, cp in all_faces)

        elif act == 1:
            # AKT 2: 3D Cyber Torus
            sc = 1.0 + 0.14 * pulse
            sv = tuple((x * sc, y * sc, z * sc) for x, y, z in torus_v)
            polys = render_shaded_mesh(sv, torus_f, t * 2.0, t * 2.5, t * 1.15, 3.45, 225.0, 9, 1, pulse)

        elif act == 2:
            # AKT 3: Viper Starfighter 3D w polu gwiazd wektorowych
            for sx, sy, sz0 in stars:
                sz = ((sz0 - t * 5.2) % 5.0) + 0.45
                px = 160.0 + (sx * 180.0) / sz
                py = 128.0 + (sy * 160.0) / sz
                sr = max(1.5, 4.2 / sz)
                sp = clip_poly(((px-sr, py-sr), (px+sr, py-sr), (px+sr, py+sr), (px-sr, py+sr)))
                if sp:
                    polys.append((4 if sz < 2.2 else 2, sp))

            bank_roll = math.sin(t * 2.4) * 0.85 + ((lt - 0.45) * 11.4 if lt > 0.45 else 0.0)
            pitch = math.cos(t * 2.7) * 0.30
            yaw = math.sin(t * 1.6) * 0.45
            thruster_col = 8 if pulse > 0.45 else 6
            ship_polys = render_shaded_mesh(
                viper_v, viper_f, pitch, yaw, bank_roll, 3.05, 240.0, 1, 5, pulse,
                face_colors={0: 4, 1: 4, 2: 3, 6: 3, 7: 6, 8: 3, 9: 6, 10: 7, 11: 7, 12: 7, 13: 7, 14: thruster_col}
            )
            polys.extend(ship_polys)

        else:
            # AKT 4: 3D Geodesic Sphere <-> Spike-Corona Morph
            u = 0.5 - 0.5 * math.cos(lt * math.pi * 4.0)
            mv = tuple(
                (ax + (bx - ax) * u, ay + (by - ay) * u, az + (bz - az) * u)
                for (ax, ay, az), (bx, by, bz) in zip(sph_v, spk_v)
            )
            polys = render_shaded_mesh(mv, geo_f, t * 2.1, t * 2.65, t * 1.35, 3.4, 230.0, 13, 5, pulse)

        frames.append(polys)
    return frames

def generate_stereo_audio(out_l, out_r, hz=10813.7, duration_sec=12.0):
    n = min(130048, (int(round(hz * duration_sec)) // 4) * 4)
    t = np.arange(n, dtype=np.float64) / hz
    bpm = 136.0
    beat = t * (bpm / 60.0)
    b_frac = beat % 1.0
    step16 = np.floor(beat * 4.0).astype(np.int32)
    s_frac = (beat * 4.0) % 1.0
    bar = (step16 // 16) % 4

    kick = 0.42 * np.exp(-b_frac * 15.0) * np.sin(2.0 * np.pi * (46.0 + 145.0 * np.exp(-b_frac * 32.0)) * b_frac / (bpm / 60.0))
    roots = np.array((82.41, 65.41, 73.42, 61.74), dtype=np.float64)
    bass_f = roots[bar] * np.where((step16 % 2) == 1, 2.0, 1.0)
    bass_ph = np.cumsum(bass_f / hz) % 1.0
    bass = 0.28 * (2.0 * bass_ph - 1.0) * np.exp(-s_frac * 3.8)

    rng = np.random.default_rng(2028)
    noise_l = rng.uniform(-1.0, 1.0, n)
    noise_r = rng.uniform(-1.0, 1.0, n)
    is_fill = (bar == 3) & ((step16 % 16) >= 12)
    snare_gate = (((step16 % 8) == 4) | is_fill).astype(np.float64)
    snare_env = 0.25 * snare_gate * np.exp(-s_frac * 12.5)
    hat_env = 0.09 * ((step16 % 2) == 1).astype(np.float64) * np.exp(-s_frac * 28.0)

    arp_ratios = np.array((1.0, 1.189, 1.498, 2.0, 1.782, 1.498, 1.189, 1.0), dtype=np.float64)
    arp_f = roots[bar] * 2.0 * arp_ratios[step16 % 8]
    arp_ph = np.cumsum(arp_f / hz) % 1.0
    arp_raw = 0.25 * np.where(arp_ph < 0.42, 1.0, -1.0) * np.exp(-s_frac * 5.2)
    pan = 0.5 + 0.46 * np.sin(2.0 * np.pi * 0.55 * t)
    arp_l = arp_raw * (1.0 - pan) * 1.75
    arp_r = arp_raw * pan * 1.75

    pad_l = 0.13 * (np.sin(2.0 * np.pi * roots[bar] * 3.995 * t) + np.sin(2.0 * np.pi * roots[bar] * 6.005 * t))
    pad_r = 0.13 * (np.sin(2.0 * np.pi * roots[bar] * 4.005 * t) + np.sin(2.0 * np.pi * roots[bar] * 5.995 * t))

    fade = np.linspace(0.0, 1.0, 128)
    for out_path, sig in ((out_l, kick * 0.9 + bass * 1.15 + snare_env * noise_l + hat_env * noise_l * 1.3 + arp_l + pad_l),
                          (out_r, kick * 0.9 + bass * 0.65 + snare_env * noise_r * 0.8 + hat_env * noise_r * 0.5 + arp_r * 1.15 + pad_r)):
        mix = np.clip(sig, -0.95, 0.95)
        mix[:128] *= fade
        mix[-128:] *= fade[::-1]
        open(out_path, "wb").write(np.round(mix * 124.0).astype(np.int8).tobytes())
    return n

ASM_MAIN = """CUSTOM equ $dff000
BPL_SIZE equ 40*256
    machine 68020
    section code,code
start:
    movem.l d0-a6,-(sp)
    bsr.w   sys_takeover_aga8
    tst.l   d0
    beq.w   exit_program
    bsr.w   load_aga_256_palette
    bsr.w   setup_paula_stereo
    move.l  #0,vbl_tick
mainloop:
    lea     chunky_buf+(24*320),a0
    move.w  #(320*208/16)-1,d0
    moveq   #0,d1
.cl_lp:
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    dbf     d0,.cl_lp

    moveq   #0,d0
    move.w  frame_idx(pc),d0
    move.w  fluke_frame_count,d1
    cmp.w   d1,d0
    blo.s   .f_ok
    moveq   #0,d0
    clr.w   frame_idx
.f_ok:
    addq.w  #1,frame_idx
    lea     fluke_frame_table,a1
    lsl.l   #2,d0
    move.l  (a1,d0.l),a2
    moveq   #0,d4
    moveq   #0,d5
    bsr.w   af_play_eon_scene

    bsr.w   c2p_fast_32
    bsr.w   wait_vbl
    btst    #6,$bfe001
    beq.s   shutdown
    cmp.b   #$75,$bfec01
    bne.w   mainloop
shutdown:
    bsr.w   sys_restore
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts

    even
disp_bpl1:   dc.l 0
disp_bpl2:   dc.l 0
disp_bpl3:   dc.l 0
disp_bpl4:   dc.l 0
disp_bpl5:   dc.l 0
disp_bpl6:   dc.l 0
disp_bpl7:   dc.l 0
disp_bpl8:   dc.l 0
draw_bpl1:   dc.l 0
draw_bpl2:   dc.l 0
draw_bpl3:   dc.l 0
draw_bpl4:   dc.l 0
draw_bpl5:   dc.l 0
draw_bpl6:   dc.l 0
draw_bpl7:   dc.l 0
draw_bpl8:   dc.l 0

sys_takeover_aga8:
    movem.l d0-d7/a0-a6,-(sp)
    move.l  4.w,a6
    lea     .get_vbr(pc),a5
    jsr     -30(a6)
    move.l  d0,vbr_base
    jsr     -132(a6)
    lea     $dff000,a5
    move.w  #$7fff,$096(a5)
    move.w  #$7fff,$09a(a5)
    move.w  #$7fff,$09c(a5)
    lea     bpl_buf_a,a0
    lea     disp_bpl1(pc),a1
    moveq   #7,d0
.sa_lp:
    move.l  a0,(a1)+
    adda.l  #BPL_SIZE,a0
    dbf     d0,.sa_lp
    lea     bpl_buf_b,a0
    lea     draw_bpl1(pc),a1
    moveq   #7,d0
.sb_lp:
    move.l  a0,(a1)+
    adda.l  #BPL_SIZE,a0
    dbf     d0,.sb_lp
    bsr.w   swap_buffers_aga8
    move.l  #copper_list,$080(a5)
    move.w  d0,$088(a5)
    move.w  #$83d0,$096(a5)
    move.l  vbr_base(pc),a0
    move.l  #vbl_irq_handler,$6c(a0)
    move.w  #$c020,$09a(a5)
    movem.l (sp)+,d0-d7/a0-a6
    moveq   #1,d0
    rts
.get_vbr:
    movec   vbr,d0
    rte

sys_restore:
    lea     $dff000,a5
    move.w  #$7fff,$09a(a5)
    move.w  #$7fff,$096(a5)
    move.l  4.w,a6
    jsr     -138(a6)
    rts

wait_vbl:
    move.b  #1,swap_ready
.wv:tst.b   swap_ready
    bne.s   .wv
    rts

swap_buffers_aga8:
    movem.l d0-d2/a0-a3,-(sp)
    lea     disp_bpl1(pc),a0
    lea     draw_bpl1(pc),a1
    lea     cop_bpls,a2
    lea     $dff0e0,a3
    moveq   #7,d2
.sw_lp:
    move.l  (a0),d0
    move.l  (a1),d1
    move.l  d1,(a0)+
    move.l  d0,(a1)+
    move.l  d1,(a3)+
    move.w  d1,6(a2)
    swap    d1
    move.w  d1,2(a2)
    addq.l  #8,a2
    dbf     d2,.sw_lp
    movem.l (sp)+,d0-d2/a0-a3
    rts

vbl_irq_handler:
    movem.l d0-d2/a0-a1/a5,-(sp)
    lea     $dff000,a5
    move.w  $01e(a5),d0
    btst    #5,d0
    beq.w   .vexit
    addq.l  #1,vbl_tick
    ; Wybierz motyw Coppera wg aktu (frame_idx / 150)
    moveq   #0,d0
    move.w  frame_idx(pc),d0
    divu.w  #150,d0
    and.l   #$0003,d0
    mulu.w  #14,d0
    lea     cop_themes(pc),a0
    add.l   d0,a0
    lea     cop_rast_start,a1
    moveq   #5,d1
.ct_lp:
    move.w  (a0)+,2(a1)
    addq.l  #8,a1
    dbf     d1,.ct_lp
    tst.b   swap_ready
    beq.s   .vack
    bsr.w   swap_buffers_aga8
    clr.b   swap_ready
.vack:
    move.w  #$0020,$09c(a5)
.vexit:
    movem.l (sp)+,d0-d2/a0-a1/a5
    rte

setup_paula_stereo:
    bset    #1,$bfe001
    lea     $dff000,a5
    move.w  #$000f,$096(a5)
    move.l  #pcm_left_start,$0a0(a5)
    move.l  #pcm_right_start,$0b0(a5)
    move.l  #pcm_right_start,$0c0(a5)
    move.l  #pcm_left_start,$0d0(a5)
    move.w  #(pcm_left_end-pcm_left_start)/2,$0a4(a5)
    move.w  #(pcm_right_end-pcm_right_start)/2,$0b4(a5)
    move.w  #(pcm_right_end-pcm_right_start)/2,$0c4(a5)
    move.w  #(pcm_left_end-pcm_left_start)/2,$0d4(a5)
    move.w  #PAULA_PER,$0a6(a5)
    move.w  #PAULA_PER,$0b6(a5)
    move.w  #PAULA_PER,$0c6(a5)
    move.w  #PAULA_PER,$0d6(a5)
    move.w  #46,$0a8(a5)
    move.w  #46,$0b8(a5)
    move.w  #46,$0c8(a5)
    move.w  #46,$0d8(a5)
    move.w  #$820f,$096(a5)
    rts

load_aga_256_palette:
    movem.l d0-d7/a0-a2,-(sp)
    lea     $dff000,a1
    move.w  #$0080,$096(a1)
    lea     fluke_pal256,a0
    moveq   #0,d7
.bk_lp:
    move.w  d7,d5
    ror.w   #3,d5
    or.w    #$0020,d5
    move.w  d5,$106(a1)
    lea     $180(a1),a2
    moveq   #31,d4
.hi_lp:
    move.l  (a0)+,d0
    move.l  d0,d1
    swap    d1
    and.w   #$ff,d1
    move.w  d0,d2
    lsr.w   #8,d2
    and.w   #$ff,d2
    move.w  d0,d3
    and.w   #$ff,d3
    and.w   #$f0,d1
    lsl.w   #4,d1
    and.w   #$f0,d2
    or.w    d2,d1
    lsr.w   #4,d3
    or.w    d3,d1
    move.w  d1,(a2)+
    dbf     d4,.hi_lp
    or.w    #$0200,d5
    move.w  d5,$106(a1)
    suba.w  #128,a0
    lea     $180(a1),a2
    moveq   #31,d4
.lo_lp:
    move.l  (a0)+,d0
    move.l  d0,d1
    swap    d1
    and.w   #$ff,d1
    move.w  d0,d2
    lsr.w   #8,d2
    and.w   #$ff,d2
    move.w  d0,d3
    and.w   #$ff,d3
    and.w   #$0f,d1
    lsl.w   #8,d1
    and.w   #$0f,d2
    lsl.w   #4,d2
    or.w    d2,d1
    and.w   #$0f,d3
    or.w    d3,d1
    move.w  d1,(a2)+
    dbf     d4,.lo_lp
    addq.w  #1,d7
    cmp.w   #8,d7
    blt.w   .bk_lp
    move.w  #$0c20,$106(a1)
    move.w  #$8080,$096(a1)
    movem.l (sp)+,d0-d7/a0-a2
    rts

c2p_fast_32:
    movem.l d0-d7/a0-a5,-(sp)
    lea     chunky_buf+(24*320)+32,a0
    move.l  draw_bpl1(pc),a1
    move.l  draw_bpl2(pc),a2
    move.l  draw_bpl3(pc),a3
    move.l  draw_bpl4(pc),a4
    add.l   #(24*40)+4,a1
    add.l   #(24*40)+4,a2
    add.l   #(24*40)+4,a3
    add.l   #(24*40)+4,a4
    lea     c2p_lut32(pc),a5
    move.w  #207,d6
.row_lp:
    moveq   #31,d7
.blk:
    move.l  (a0),d2
    or.l    4(a0),d2
    bne.s   .nz8
    addq.l  #8,a0
    clr.b   (a1)+
    clr.b   (a2)+
    clr.b   (a3)+
    clr.b   (a4)+
    dbf     d7,.blk
    bra.s   .next_row
.nz8:
    moveq   #0,d2
    move.b  (a0)+,d2
    move.l  (a5,d2.w*4),d0

    moveq   #0,d2
    move.b  (a0)+,d2
    add.l   d0,d0
    or.l    (a5,d2.w*4),d0

    moveq   #0,d2
    move.b  (a0)+,d2
    add.l   d0,d0
    or.l    (a5,d2.w*4),d0

    moveq   #0,d2
    move.b  (a0)+,d2
    add.l   d0,d0
    or.l    (a5,d2.w*4),d0

    moveq   #0,d2
    move.b  (a0)+,d2
    add.l   d0,d0
    or.l    (a5,d2.w*4),d0

    moveq   #0,d2
    move.b  (a0)+,d2
    add.l   d0,d0
    or.l    (a5,d2.w*4),d0

    moveq   #0,d2
    move.b  (a0)+,d2
    add.l   d0,d0
    or.l    (a5,d2.w*4),d0

    moveq   #0,d2
    move.b  (a0)+,d2
    add.l   d0,d0
    or.l    (a5,d2.w*4),d0

    move.b  d0,(a1)+
    lsr.w   #8,d0
    move.b  d0,(a2)+
    swap    d0
    move.b  d0,(a3)+
    lsr.w   #8,d0
    move.b  d0,(a4)+
    dbf     d7,.blk
.next_row:
    lea     64(a0),a0
    addq.l  #8,a1
    addq.l  #8,a2
    addq.l  #8,a3
    addq.l  #8,a4
    dbf     d6,.row_lp
    movem.l (sp)+,d0-d7/a0-a5
    rts

    even
c2p_lut32:
    dc.l $00000000,$00000001,$00000100,$00000101,$00010000,$00010001,$00010100,$00010101
    dc.l $01000000,$01000001,$01000100,$01000101,$01010000,$01010001,$01010100,$01010101
    dc.l $00000000,$00000001,$00000100,$00000101,$00010000,$00010001,$00010100,$00010101
    dc.l $01000000,$01000001,$01000100,$01000101,$01010000,$01010001,$01010100,$01010101

    even
cop_themes:
    dc.w    $0011,$0022,$0033,$0144,$0033,$0022,$0011
    dc.w    $0100,$0210,$0311,$0521,$0311,$0210,$0100
    dc.w    $0002,$0014,$0026,$0138,$0026,$0014,$0002
    dc.w    $0102,$0204,$0306,$0418,$0306,$0204,$0102
vbl_tick:   dc.l 0
vbr_base:   dc.l 0
frame_idx:  dc.w 0
swap_ready: dc.b 0,0

    include "eon_poly_player.i"

    section fluke_dat,data_p
    include "fluke2_data.i"

    section cop_chip,data_c
    even
copper_list:
    dc.w    $0106,$0c20
    dc.w    $0180,$0001
    dc.w    $01fc,$0001
    dc.w    $008e,$2c81
    dc.w    $0090,$2cc1
    dc.w    $0092,$0038
    dc.w    $0094,$00c8
    dc.w    $0108,$0000
    dc.w    $010a,$0000
    dc.w    $0102,$0000
    dc.w    $0104,$0024
cop_bpls:
    dc.w    $00e0,0,$00e2,0
    dc.w    $00e4,0,$00e6,0
    dc.w    $00e8,0,$00ea,0
    dc.w    $00ec,0,$00ee,0
    dc.w    $00f0,0,$00f2,0
    dc.w    $00f4,0,$00f6,0
    dc.w    $00f8,0,$00fa,0
    dc.w    $00fc,0,$00fe,0
    dc.w    $0100,$0210
cop_rast_start:
    dc.w    $2c07,$fffe,$0180,$0011
    dc.w    $5407,$fffe,$0180,$0022
    dc.w    $7c07,$fffe,$0180,$0033
    dc.w    $a407,$fffe,$0180,$0144
    dc.w    $cc07,$fffe,$0180,$0033
    dc.w    $f407,$fffe,$0180,$0022
    dc.w    $ffdf,$fffe
    dc.w    $1407,$fffe,$0180,$0011
    dc.w    $ffff,$fffe

    section bpl_chip,bss_c
bpl_buf_a:  ds.b BPL_SIZE*8
bpl_buf_b:  ds.b BPL_SIZE*8

    section audio_chip,data_c
    cnop    0,4
pcm_left_start:
    incbin  "fluke2_audio_l.raw"
pcm_left_end:
    cnop    0,4
pcm_right_start:
    incbin  "fluke2_audio_r.raw"
pcm_right_end:

    section vec_data,data_p
RECIP_TABLE_PLACEHOLDER

    section vec_fast,bss_p
af_dyn_poly:    ds.w 128
chunky_buf:     ds.b 320*256
"""

def init_recip_asm():
    vals = list(("0",)) + list(str((1 << 16) // dy) for dy in range(1, 516))
    lines = list(("recip_table_32:",))
    for i in range(0, len(vals), 16):
        lines.append("    dc.l " + ",".join(vals[i:i+16]))
    return "\n".join(lines)

def build_profile(repo, od, profile):
    sd = f"/tmp/_fluke2_{profile}"
    shutil.rmtree(sd, ignore_errors=True)
    shutil.copytree(os.path.join(repo, "src"), sd)

    per = 328
    hz_r = 3546895.0 / per
    print(f"[*] Budowanie FLUKE II — Clean 3D Geometry [{profile}] | 600 kl. @ 50 FPS | Stereo={hz_r:.1f}Hz...", flush=True)

    generate_stereo_audio(os.path.join(sd, "fluke2_audio_l.raw"), os.path.join(sd, "fluke2_audio_r.raw"), hz=hz_r, duration_sec=12.0)

    ep_p = os.path.join(sd, "eon_poly_player.i")
    raw_ep = next(iter(open(ep_p).read().partition("af_draw_aw_briefing:"))).replace("af_dyn_poly(pc)", "af_dyn_poly")
    old_div = """        move.w  8(sp),d0                ; x2
        move.w  4(sp),d2                ; x1
        sub.w   d2,d0                   ; x2 - x1
        swap    d0
        clr.w   d0
        divs.l  d7,d0                   ; step_short_bot (d0.l)"""
    new_mul = """        cmp.w   #512,d7
        ble.s   .dy3
        move.w  #512,d7
.dy3:   move.l  (a3,d7.w*4),d2
        move.w  8(sp),d0
        sub.w   4(sp),d0
        ext.l   d0
        muls.l  d2,d0
        move.w  4(sp),d2"""
    raw_ep = raw_ep.replace(old_div, new_mul, 1)
    open(ep_p, "w").write(raw_ep)

    main_asm = ASM_MAIN.replace("PAULA_PER", str(per)).replace("RECIP_TABLE_PLACEHOLDER", init_recip_asm())
    open(os.path.join(sd, "fluke2_main.s"), "w").write(main_asm)
    shutil.copy2("/tmp/_fluke2_data_shared.i", os.path.join(sd, "fluke2_data.i"))

    exe = os.path.join(od, "FLUKE2_A1200")
    cpu = "-m68060" if profile == "060" else "-m68020"
    defs = ("-DFULL_RES", "-DM68060") if profile == "060" else ("-DFULL_RES",)
    subprocess.run(("vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-kick1hunks", "-nosym", "-I.", "fluke2_main.s", "-o", exe), cwd=sd, check=True)
    os.chmod(exe, 0o755)

    sfx = "_060" if profile == "060" else ("_THEA1200" if profile == "thea1200" else "_020")
    fn_d = f"Fluke2_AGA{sfx}"
    pr = os.path.join(od, f"_tmp_fluke2_{profile}")
    shutil.rmtree(pr, ignore_errors=True)
    pd = os.path.join(pr, fn_d)
    os.makedirs(pd, exist_ok=True)
    shutil.copy2(exe, os.path.join(pd, "FLUKE2_A1200"))

    sl = open(os.path.join(sd, "whdload_slave.s")).read()
    sl = sl.replace("{DEMO_TITLE}", f"FLUKE II - The Sequel v1.1.3 [{profile}]")
    sl = sl.replace("{DEMO_CREDITS}", "malek69 & Gemini AI (2026) | 3D AGA Stereo Sequel")
    sl = sl.replace("{EXE_NAME}", "FLUKE2_A1200")
    ss = os.path.join(pr, "slave.s")
    open(ss, "w").write(sl)
    subprocess.run(("vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym", ss, "-o", os.path.join(pd, f"{fn_d}.slave")), check=True)
    os.remove(ss)

    open(os.path.join(pr, f"{fn_d}.info"), "wb").write(mk_ico(4, "WHDLoad", (f"SLAVE={fn_d}.slave", "NoMMU")))
    open(os.path.join(pd, f"{fn_d}.info"), "wb").write(mk_ico(4, "WHDLoad", (f"SLAVE={fn_d}.slave", "NoMMU")))
    os.makedirs(os.path.join(pr, "S"), exist_ok=True)
    open(os.path.join(pr, "S/startup-sequence"), "w").write(f"cd {fn_d}\nFLUKE2_A1200\n")

    mk_lha(os.path.join(od, f"{fn_d}.lha"), pr)
    mk_zip(os.path.join(od, f"{fn_d}_FSUAE.zip"), pr)
    shutil.rmtree(pr)
    shutil.rmtree(sd, ignore_errors=True)
    print(f"[OK] {fn_d}.lha | {fn_d}_FSUAE.zip", flush=True)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", choices=("standard", "thea1200", "060", "all"), default="all")
    args = ap.parse_args()
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    od = os.path.join(repo, "releases/v1.1.3")
    os.makedirs(od, exist_ok=True)

    pal = build_fluke2_palette()
    frames = generate_fluke2_frames(600)

    dlines = list(("    even", "fluke_pal256:"))
    for r, g, b in pal:
        dlines.append(f"    dc.l ${(int(r)<<16)|(int(g)<<8)|int(b):06x}")
    dlines.append(f"fluke_frame_count: dc.w {len(frames)}")
    dlines.append("fluke_frame_table:")
    for i in range(len(frames)):
        dlines.append(f"    dc.l f2_f{i}")
    for i, polys in enumerate(frames):
        dlines.append(f"f2_f{i}:")
        for col, pts in polys:
            dlines.append(f"    dc.w {col},{len(pts)}," + ",".join(f"{x},{y}" for x, y in pts))
        dlines.append("    dc.w -1")
    open("/tmp/_fluke2_data_shared.i", "w").write("\n".join(dlines) + "\n")

    profs = ("standard", "thea1200", "060") if args.profile == "all" else (args.profile,)
    for p in profs:
        build_profile(repo, od, p)
    os.remove("/tmp/_fluke2_data_shared.i")

if __name__ == "__main__":
    main()
