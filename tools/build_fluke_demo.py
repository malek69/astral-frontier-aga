#!/usr/bin/env python3
import argparse, math, os, shutil, subprocess, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_demo import mk_ico, mk_lha, mk_zip

def build_fluke_palette():
    pal = np.zeros((256, 3), dtype=np.uint8)
    pal[0, :] = (6, 8, 24)
    # 1..4: Cyan -> Ice White
    for i in range(4):
        u = i / 3.0
        pal[1 + i] = (int(25 + 230 * u), int(105 + 150 * u), int(185 + 70 * u))
    # 5..8: Royal Purple -> Hot Magenta
    for i in range(4):
        u = i / 3.0
        pal[5 + i] = (int(110 + 145 * u), int(25 + 175 * u), int(165 + 90 * u))
    # 9..12: Ruby -> Solar Gold
    for i in range(4):
        u = i / 3.0
        pal[9 + i] = (int(145 + 110 * u), int(40 + 200 * u), int(18 + 185 * u))
    # 13..15: Deep Emerald -> Acid Lime
    for i in range(3):
        u = i / 2.0
        pal[13 + i] = (int(20 + 205 * u), int(100 + 155 * u), int(85 + 140 * u))
    return pal

def clip_poly(pts, xmin=2, ymin=2, xmax=317, ymax=251):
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

    poly = [(float(x), float(y)) for x, y in pts]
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

def make_icosahedron():
    phi = (1.0 + math.sqrt(5.0)) * 0.5
    raw_v = (
        (-1,  phi, 0), ( 1,  phi, 0), (-1, -phi, 0), ( 1, -phi, 0),
        ( 0, -1,  phi), ( 0,  1,  phi), ( 0, -1, -phi), ( 0,  1, -phi),
        ( phi, 0, -1), ( phi, 0,  1), (-phi, 0, -1), (-phi, 0,  1),
    )
    verts = tuple((x / math.sqrt(x*x + y*y + z*z), y / math.sqrt(x*x + y*y + z*z), z / math.sqrt(x*x + y*y + z*z)) for x, y, z in raw_v)
    faces = (
        (0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11),
        (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
        (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9),
        (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1),
    )
    return verts, faces

def rot_xyz(v, rx, ry, rz):
    x, y, z = v
    cy, sy = math.cos(ry), math.sin(ry)
    x, z = x * cy + z * sy, -x * sy + z * cy
    cx, sx = math.cos(rx), math.sin(rx)
    y, z = y * cx - z * sx, y * sx + z * cx
    cz, sz = math.cos(rz), math.sin(rz)
    x, y = x * cz - y * sz, x * sz + y * cz
    return (x, y, z)

def generate_fluke_frames(num_frames=720):
    cx, cy = 160.0, 128.0
    ico_v, ico_f = make_icosahedron()
    frames = list()

    for f in range(num_frames):
        t = (f / 50.0) * 1.12
        beat = t * (128.0 / 60.0)
        pulse = math.exp(-(beat % 1.0) * 5.0)
        act = f // 120  # 6 aktow po 250 klatek (5.0 s kazdy = 30.0 s)
        polys = list()

        if act == 0:
            # Akt 1: Prismatic Kaleidoscope + Orbiting Satellites
            arms = 12
            for layer in range(3, 0, -1):
                r_out = (26 + layer * 24) * (0.92 + 0.14 * pulse)
                r_in = r_out * 0.44
                rot = t * (0.95 if layer % 2 == 0 else -1.25) + layer * 0.22
                base_col = 1 if layer % 2 == 0 else 5
                for k in range(arms):
                    a0 = rot + (2.0 * math.pi * k) / arms
                    a1 = a0 + math.pi / arms
                    a2 = a0 + 2.0 * math.pi / arms
                    pts = clip_poly((
                        (cx, cy),
                        (cx + math.cos(a0) * r_in, cy + math.sin(a0) * r_in * 0.86),
                        (cx + math.cos(a1) * r_out, cy + math.sin(a1) * r_out * 0.86),
                        (cx + math.cos(a2) * r_in, cy + math.sin(a2) * r_in * 0.86),
                    ))
                    if pts:
                        polys.append((min(31, base_col + (k % 3)), pts))
            # Orbitujace krysztaly wokol mandali
            for s in range(6):
                ang = t * 1.4 + s * math.pi / 3.0
                sx = cx + math.cos(ang) * 124.0
                sy = cy + math.sin(ang) * 102.0
                sr = 9.0 + 4.0 * pulse
                sp = clip_poly(tuple((sx + math.cos(ang + q * math.pi / 2) * sr, sy + math.sin(ang + q * math.pi / 2) * sr * 0.86) for q in range(4)))
                if sp:
                    polys.append((23, sp))

        elif act == 1:
            # Akt 2: Hyperspace Vortex Tunnel + Core Pulsar
            rings = 9
            z_off = (t * 2.6) % 1.0
            for idx in range(rings):
                depth = (rings - idx - z_off) / rings
                if depth <= 0.08:
                    continue
                rad = min(122.0, (98.0 / (depth * 2.0 + 0.45)) * (0.93 + 0.10 * pulse))
                rot = t * 0.95 + depth * 1.4
                col = (9 + int((1.0 - depth) * 3)) if (idx % 2 == 0) else (13 + int((1.0 - depth) * 2))
                r_in = rad * 0.72
                for s in range(8):
                    a0 = rot + (2.0 * math.pi * s) / 8.0 + 0.05
                    a1 = rot + (2.0 * math.pi * (s + 1)) / 8.0 - 0.05
                    seg = clip_poly((
                        (cx + math.cos(a0) * r_in, cy + math.sin(a0) * r_in * 0.86),
                        (cx + math.cos(a0) * rad,  cy + math.sin(a0) * rad * 0.86),
                        (cx + math.cos(a1) * rad,  cy + math.sin(a1) * rad * 0.86),
                        (cx + math.cos(a1) * r_in, cy + math.sin(a1) * r_in * 0.86),
                    ))
                    if seg:
                        polys.append((min(31, col + (s % 2)), seg))
            core_r = 12.0 + 7.0 * pulse
            core = clip_poly(tuple((cx + math.cos(k * math.pi / 4) * core_r, cy + math.sin(k * math.pi / 4) * core_r * 0.86) for k in range(8)))
            if core:
                polys.append((8, core))

        elif act == 2:
            # Akt 3: 3D Light-Sourced Icosahedron na tle wirujacej aury
            aura_r = 98.0 + 18.0 * pulse
            for k in range(8):
                a0 = -t * 0.75 + k * math.pi / 4.0
                am = a0 + math.pi / 8.0
                a1 = a0 + math.pi / 4.0
                ap = clip_poly((
                    (cx, cy),
                    (cx + math.cos(a0) * aura_r * 0.55, cy + math.sin(a0) * aura_r * 0.55 * 0.86),
                    (cx + math.cos(am) * aura_r, cy + math.sin(am) * aura_r * 0.86),
                    (cx + math.cos(a1) * aura_r * 0.55, cy + math.sin(a1) * aura_r * 0.55 * 0.86),
                ))
                if ap:
                    polys.append((5 + (k % 3), ap))

            sc = 1.28 + 0.20 * pulse
            rx, ry, rz = t * 1.75, t * 2.25, t * 1.05
            rv = tuple(rot_xyz((x * sc, y * sc, z * sc), rx, ry, rz) for x, y, z in ico_v)
            pv = tuple((cx + x * (215.0 / (3.4 + z)), cy + y * (215.0 / (3.4 + z)) * 0.86) for x, y, z in rv)
            faces_3d = list()
            for idx_f, (i0, i1, i2) in enumerate(ico_f):
                p0, p1, p2 = pv[i0], pv[i1], pv[i2]
                cross = (p1[0] - p0[0]) * (p2[1] - p0[1]) - (p1[1] - p0[1]) * (p2[0] - p0[0])
                if cross <= 0:
                    continue
                ux, uy, uz = rv[i1][0] - rv[i0][0], rv[i1][1] - rv[i0][1], rv[i1][2] - rv[i0][2]
                vx, vy, vz = rv[i2][0] - rv[i0][0], rv[i2][1] - rv[i0][1], rv[i2][2] - rv[i0][2]
                nx, ny, nz = uy*vz - uz*vy, uz*vx - ux*vz, ux*vy - uy*vx
                L = math.sqrt(nx*nx + ny*ny + nz*nz) or 1e-9
                lit = max(0.0, (-nx * 0.45 - ny * 0.55 - nz * 0.70) / L)
                bank = 1 if (idx_f % 2 == 0) else 9
                col = bank + min(3, int(lit * 3.5 + pulse * 0.5))
                cp = clip_poly((p0, p1, p2))
                if cp:
                    faces_3d.append((-(rv[i0][2] + rv[i1][2] + rv[i2][2]), col, cp))
            faces_3d.sort(key=lambda it: it)
            for _, col, cp in faces_3d:
                polys.append((col, cp))

        elif act == 3:
            # Akt 4: Cyber Trench Run (przelot 3D nad szachownica i miedzy pylonami!)
            sun_r = 32.0 + 7.0 * pulse
            sun_cp = clip_poly(tuple((cx + math.cos(k * math.pi / 6.0) * sun_r, 114.0 + math.sin(k * math.pi / 6.0) * sun_r * 0.86) for k in range(12)))
            if sun_cp:
                polys.append((12, sun_cp))

            z_scroll = (t * 6.5) % 1.0
            for iz in range(6, -1, -1):
                z0 = 0.65 + (iz + (1.0 - z_scroll)) * 0.78
                z1 = z0 + 0.78
                y0 = 124.0 + 92.0 / z0
                y1 = 124.0 + 92.0 / z1
                for ix in range(-3, 3):
                    x00 = cx + (ix * 135.0) / z0
                    x10 = cx + ((ix + 1) * 135.0) / z0
                    x11 = cx + ((ix + 1) * 135.0) / z1
                    x01 = cx + (ix * 135.0) / z1
                    q = clip_poly(((x01, y1), (x11, y1), (x10, y0), (x00, y0)))
                    if q:
                        checker = ((ix + iz + int(t * 4.5)) % 2)
                        col = (1 + min(3, 6 - iz)) if checker == 0 else (5 + min(3, 6 - iz))
                        polys.append((min(16, col), q))

            for iz in range(4, -1, -1):
                zp = 0.8 + (iz + (1.0 - z_scroll)) * 0.98
                h_pylon = (110.0 + 22.0 * pulse) / zp
                w_pylon = 24.0 / zp
                y_bot = 124.0 + 92.0 / zp
                y_top = y_bot - h_pylon
                for side in (-1.0, 1.0):
                    xc = cx + side * (162.0 / zp)
                    pq = clip_poly(((xc - w_pylon, y_top), (xc + w_pylon, y_top), (xc + w_pylon, y_bot), (xc - w_pylon, y_bot)))
                    if pq:
                        polys.append((9 + min(3, 4 - iz), pq))

        elif act == 4:
            # Akt 5: Op-Art Chromatic Matrix
            cols_g, rows_g = 6, 5
            cw, ch = 312.0 / cols_g, 240.0 / rows_g
            for gy in range(rows_g):
                for gx in range(cols_g):
                    px = 4.0 + (gx + 0.5) * cw
                    py = 6.0 + (gy + 0.5) * ch
                    wave = math.sin(t * 5.0 + gx * 0.7 + gy * 0.9)
                    rx = cw * (0.46 + 0.14 * wave)
                    ry = ch * (0.46 - 0.14 * wave)
                    pts = clip_poly(((px, py - ry), (px + rx, py), (px, py + ry), (px - rx, py)))
                    if pts:
                        bank = ((gx + gy + int(beat)) % 4) * 4
                        col = max(1, min(15, bank + 1 + int(3 * (0.5 + 0.5 * wave))))
                        polys.append((max(1, min(31, col)), pts))

        else:
            # Akt 6: Supernova Rosette + 3D DNA Helix Finale
            petals = 12
            for layer in range(3, 0, -1):
                rad = (24 + layer * 24) * (0.90 + 0.15 * pulse)
                rot = t * (1.55 if layer % 2 else -1.85)
                for p in range(petals):
                    a0 = rot + (2.0 * math.pi * p) / petals
                    am = a0 + math.pi / petals
                    a1 = a0 + 2.0 * math.pi / petals
                    pts = clip_poly((
                        (cx, cy),
                        (cx + math.cos(a0) * rad * 0.58, cy + math.sin(a0) * rad * 0.58 * 0.86),
                        (cx + math.cos(am) * rad, cy + math.sin(am) * rad * 0.86),
                        (cx + math.cos(a1) * rad * 0.58, cy + math.sin(a1) * rad * 0.58 * 0.86),
                    ))
                    if pts:
                        col = ((layer * 4 + p * 2) % 14) + 1
                        polys.append((min(15,  col), pts))

        frames.append(polys)
    return frames

def generate_stereo_audio(out_l, out_r, hz=8672.1, duration_sec=15.0):
    # Prawdziwe 2-kanalowe STEREO Paula DMA (lewy = AUD0/AUD3, prawy = AUD1/AUD2, po < 131070 B na kanal!)
    n = min(130048, (int(round(hz * duration_sec)) // 4) * 4)
    t = np.arange(n, dtype=np.float64) / hz
    bpm = 128.0
    beat = t * (bpm / 60.0)
    b_frac = beat % 1.0
    step16 = np.floor(beat * 4.0).astype(np.int32)
    s_frac = (beat * 4.0) % 1.0
    bar = (step16 // 16) % 4

    # Centrum (lewy + prawy): Stopa 909 + Bas
    kick = 0.40 * np.exp(-b_frac * 15.0) * np.sin(2.0 * np.pi * (44.0 + 135.0 * np.exp(-b_frac * 32.0)) * b_frac / (bpm / 60.0))
    roots = np.array((110.0, 87.31, 130.81, 98.0))
    bass_f = roots[bar] * np.where((step16 % 4) == 2, 2.0, 1.0)
    bass_ph = np.cumsum(bass_f / hz) % 1.0
    bass = 0.25 * (2.0 * bass_ph - 1.0) * np.exp(-s_frac * 4.0)

    # Stereo Perkusja (werbel i hi-hat lekko rozstawione L/R)
    rng = np.random.default_rng(2026)
    noise_l = rng.uniform(-1.0, 1.0, n)
    noise_r = rng.uniform(-1.0, 1.0, n)
    snare_env = 0.23 * ((step16 % 8) == 4).astype(np.float64) * np.exp(-s_frac * 13.0)
    hat_env = 0.08 * ((step16 % 2) == 1).astype(np.float64) * np.exp(-s_frac * 28.0)

    # Stereo Arpeggio Ping-Pong (krazy pomiedzy lewym a prawym kanalem!)
    arp_ratios = np.array((1.0, 1.5, 2.0, 1.5, 1.2, 1.5, 2.0, 2.4))
    arp_f = roots[bar] * 2.0 * arp_ratios[step16 % 8]
    arp_ph = np.cumsum(arp_f / hz) % 1.0
    arp_raw = 0.24 * np.where(arp_ph < 0.35, 1.0, -1.0) * np.exp(-s_frac * 5.8)
    pan = 0.5 + 0.45 * np.sin(2.0 * np.pi * 0.4 * t)
    arp_l = arp_raw * (1.0 - pan) * 1.4
    arp_r = arp_raw * pan * 1.4

    # Szeroki Stereo Supersaw Pad (odstrojony L vs R)
    pad_l = 0.13 * (np.sin(2.0 * np.pi * roots[bar] * 1.997 * t) + np.sin(2.0 * np.pi * roots[bar] * 3.004 * t))
    pad_r = 0.13 * (np.sin(2.0 * np.pi * roots[bar] * 2.003 * t) + np.sin(2.0 * np.pi * roots[bar] * 2.996 * t))

    fade = np.linspace(0.0, 1.0, 128)
    for out_path, sig in ((out_l, kick + bass + snare_env * noise_l + hat_env * noise_l * 1.2 + arp_l + pad_l),
                          (out_r, kick + bass + snare_env * noise_r + hat_env * noise_r * 0.7 + arp_r + pad_r)):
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
    lea     chunky_buf,a0
    move.w  #(320*256/16)-1,d0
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
    movem.l d0-d1/a0/a5,-(sp)
    lea     $dff000,a5
    move.w  $01e(a5),d0
    btst    #5,d0
    beq.s   .vexit
    addq.l  #1,vbl_tick
    tst.b   swap_ready
    beq.s   .vack
    bsr.w   swap_buffers_aga8
    clr.b   swap_ready
.vack:
    move.w  #$0020,$09c(a5)
.vexit:
    movem.l (sp)+,d0-d1/a0/a5
    rte

setup_paula_stereo:
    bset    #1,$bfe001
    lea     $dff000,a5
    move.w  #$000f,$096(a5)
    ; Amiga Paula Hardware Stereo: AUD0 + AUD3 = Lewy kanal, AUD1 + AUD2 = Prawy kanal!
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
    move.w  #44,$0a8(a5)
    move.w  #44,$0b8(a5)
    move.w  #44,$0c8(a5)
    move.w  #44,$0d8(a5)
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
    lea     chunky_buf,a0
    move.l  draw_bpl1(pc),a1
    move.l  draw_bpl2(pc),a2
    move.l  draw_bpl3(pc),a3
    move.l  draw_bpl4(pc),a4
    lea     c2p_lut32(pc),a5
    move.w  #(320*256/8)-1,d7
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
    bra.s   .c2p_end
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
.c2p_end:
    movem.l (sp)+,d0-d7/a0-a5
    rts

    even
c2p_lut32:
    dc.l $00000000,$00000001,$00000100,$00000101,$00010000,$00010001,$00010100,$00010101
    dc.l $01000000,$01000001,$01000100,$01000101,$01010000,$01010001,$01010100,$01010101
    dc.l $00000000,$00000001,$00000100,$00000101,$00010000,$00010001,$00010100,$00010101
    dc.l $01000000,$01000001,$01000100,$01000101,$01010000,$01010001,$01010100,$01010101

    even
vbl_tick:   dc.l 0
vbr_base:   dc.l 0
frame_idx:  dc.w 0
swap_ready: dc.b 0,0

    include "eon_poly_player.i"

    section fluke_dat,data_p
    include "fluke_data.i"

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
    dc.w    $2c07,$fffe,$0180,$0002
    dc.w    $4807,$fffe,$0180,$0013
    dc.w    $6807,$fffe,$0180,$0104
    dc.w    $8807,$fffe,$0180,$0205
    dc.w    $a807,$fffe,$0180,$0306
    dc.w    $c807,$fffe,$0180,$0205
    dc.w    $e807,$fffe,$0180,$0104
    dc.w    $ffdf,$fffe
    dc.w    $0807,$fffe,$0180,$0013
    dc.w    $2007,$fffe,$0180,$0002
    dc.w    $ffff,$fffe

    section bpl_chip,bss_c
bpl_buf_a:  ds.b BPL_SIZE*8
bpl_buf_b:  ds.b BPL_SIZE*8

    section audio_chip,data_c
    cnop    0,4
pcm_left_start:
    incbin  "fluke_audio_l.raw"
pcm_left_end:
    cnop    0,4
pcm_right_start:
    incbin  "fluke_audio_r.raw"
pcm_right_end:

    section vec_data,data_p
RECIP_TABLE_PLACEHOLDER

    section vec_fast,bss_p
af_dyn_poly:    ds.w 128
chunky_buf:     ds.b 320*256
"""

def init_recip_asm():
    vals = ["0"] + [str((1 << 16) // dy) for dy in range(1, 516)]
    lines = ["recip_table_32:"]
    for i in range(0, len(vals), 16):
        lines.append("    dc.l " + ",".join(vals[i:i+16]))
    return "\n".join(lines)

def build_profile(repo, od, profile):
    sd = f"/tmp/_fluke_stereo_{profile}"
    shutil.rmtree(sd, ignore_errors=True)
    shutil.copytree(os.path.join(repo, "src"), sd)

    per = 409  # 3546895 / 409 = 8672.1 Hz * 15s = 130048 B x 2 kanaly Stereo = 260 KB Chip RAM
    hz_r = 3546895.0 / per
    print(f"[*] Budowanie Altair - Fluke Tribute STEREO 6-Act [{profile}] | 50 FPS PAL | Stereo={hz_r:.1f}Hz...", flush=True)

    generate_stereo_audio(os.path.join(sd, "fluke_audio_l.raw"), os.path.join(sd, "fluke_audio_r.raw"), hz=hz_r, duration_sec=15.0)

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
    open(os.path.join(sd, "fluke_main.s"), "w").write(main_asm)
    shutil.copy2("/tmp/_fluke_data_shared.i", os.path.join(sd, "fluke_data.i"))

    exe = os.path.join(od, "FLUKE_A1200")
    cpu = "-m68060" if profile == "060" else "-m68020"
    defs = ["-DFULL_RES", "-DM68060"] if profile == "060" else ["-DFULL_RES"]
    subprocess.run(("vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-kick1hunks", "-nosym", "-I.", "fluke_main.s", "-o", exe), cwd=sd, check=True)
    os.chmod(exe, 0o755)

    sfx = "_060" if profile == "060" else ("_THEA1200" if profile == "thea1200" else "_020")
    fn_d = f"FlukeA1200_AGA{sfx}"
    pr = os.path.join(od, f"_tmp_fluke_{profile}")
    shutil.rmtree(pr, ignore_errors=True)
    pd = os.path.join(pr, fn_d)
    os.makedirs(pd, exist_ok=True)
    shutil.copy2(exe, os.path.join(pd, "FLUKE_A1200"))

    sl = open(os.path.join(sd, "whdload_slave.s")).read()
    sl = sl.replace("{DEMO_TITLE}", f"Altair - Fluke Tribute STEREO v1.1.3 [{profile}]")
    sl = sl.replace("{DEMO_CREDITS}", "malek69 & Gemini AI (2026) | 50FPS AGA Stereo Engine")
    sl = sl.replace("{EXE_NAME}", "FLUKE_A1200")
    ss = os.path.join(pr, "slave.s")
    open(ss, "w").write(sl)
    subprocess.run(("vasmm68k_mot", cpu, *defs, "-Fhunkexe", "-nosym", ss, "-o", os.path.join(pd, f"{fn_d}.slave")), check=True)
    os.remove(ss)

    open(os.path.join(pr, f"{fn_d}.info"), "wb").write(mk_ico(4, "WHDLoad", (f"SLAVE={fn_d}.slave", "NoMMU")))
    open(os.path.join(pd, f"{fn_d}.info"), "wb").write(mk_ico(4, "WHDLoad", (f"SLAVE={fn_d}.slave", "NoMMU")))
    os.makedirs(os.path.join(pr, "S"), exist_ok=True)
    open(os.path.join(pr, "S/startup-sequence"), "w").write(f"cd {fn_d}\nFLUKE_A1200\n")

    mk_lha(os.path.join(od, f"{fn_d}.lha"), pr)
    mk_zip(os.path.join(od, f"{fn_d}_FSUAE.zip"), pr)
    shutil.rmtree(pr)
    shutil.rmtree(sd, ignore_errors=True)
    print(f"[OK] {fn_d}.lha | {fn_d}_FSUAE.zip", flush=True)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--profile", choices=("standard", "thea1200", "060", "all"), default="thea1200")
    args = ap.parse_args()
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    od = os.path.join(repo, "releases/v1.1.3")
    os.makedirs(od, exist_ok=True)

    pal = build_fluke_palette()
    frames = generate_fluke_frames(720)

    dlines = ["    even", "fluke_pal256:"]
    for r, g, b in pal:
        dlines.append(f"    dc.l ${(int(r)<<16)|(int(g)<<8)|int(b):06x}")
    dlines.append(f"fluke_frame_count: dc.w {len(frames)}")
    dlines.append("fluke_frame_table:")
    for i in range(len(frames)):
        dlines.append(f"    dc.l fluke_f{i}")
    for i, polys in enumerate(frames):
        dlines.append(f"fluke_f{i}:")
        for col, pts in polys:
            dlines.append(f"    dc.w {col},{len(pts)}," + ",".join(f"{x},{y}" for x, y in pts))
        dlines.append("    dc.w -1")
    open("/tmp/_fluke_data_shared.i", "w").write("\n".join(dlines) + "\n")

    profs = ["standard", "thea1200", "060"] if args.profile == "all" else [args.profile]
    for p in profs:
        build_profile(repo, od, p)
    os.remove("/tmp/_fluke_data_shared.i")

if __name__ == "__main__":
    main()
