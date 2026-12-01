#!/usr/bin/env python3
import argparse, json, math, os, shutil, struct, subprocess, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_demo import mk_ico, mk_lha, mk_zip
import build_fluke2_demo as f2
import audio_conv as ac

DEFAULT_PROJECT = {
    "title": "AMIGA 1200 VECTOR SHOWCASE",
    "mod_path": "",
    "profile": "thea1200",
    "cues": [
        {
            "scene": "title3d",
            "duration_sec": 3.5,
            "sfx": "whoosh",
            "line1": "VECTOR ENGINE: 50.00 FPS PAL READY.",
            "line2": "DUAL PIPELINE: HI-RES & EON COLOR.",
            "line3": "[FIRE / LMB] NEXT   [ESC] SKIP"
        },
        {
            "scene": "viper3d",
            "duration_sec": 4.0,
            "sfx": "alert",
            "line1": "3D POLYGON & COPPER RASTER ACTIVE.",
            "line2": "PAULA 4CH MOD + SFX SYNCHRONIZED.",
            "line3": "[FIRE / LMB] NEXT   [ESC] SKIP"
        },
        {
            "scene": "geodesic3d",
            "duration_sec": 4.0,
            "sfx": "blip",
            "line1": "INTER-ENGINE IPC PROTOCOL READY.",
            "line2": "PRESS FIRE OR LMB TO CONTINUE.",
            "line3": "[FIRE / LMB] LAUNCH MISSION"
        }
    ]
}

def generate_builtin_mod(out_path, mood="briefing"):
    mood_cfg = {
        "briefing": (b"ORBITAL BRIEFING", (428, 428, 214, 428, 508, 508, 254, 508), (214, 180, 160, 143, 160, 180, 214, 254), 6),
        "action":   (b"ACTION INTERCEPT", (320, 160, 320, 160, 285, 143, 285, 143), (160, 135, 120, 107, 120, 135, 160, 180), 4),
        "suspense": (b"DEEP ANOMALY",     (570, 570, 508, 508, 640, 640, 570, 508), (285, 254, 240, 214, 240, 254, 285, 320), 7),
        "victory":  (b"SECTOR VICTORY",   (360, 285, 240, 180, 320, 254, 214, 160), (180, 143, 120, 90,  160, 127, 107, 80),  5),
    }
    m_title, bass_periods, lead_periods, spd = mood_cfg.get(mood, mood_cfg["briefing"])
    # Generuje poprawny 4-kanalowy plik ProTracker M.K. (.MOD) z 3 samplami (Bass, Lead, Kick/Snare)
    title = m_title.ljust(20, b"\x00")
    # Sample 1: Bass (64 bytes loop), Sample 2: Lead Pulse (64 bytes loop), Sample 3: Kick/Perc (512 bytes one-shot)
    s1 = (np.sin(np.linspace(0, 2 * np.pi, 64, endpoint=False)) * 90 +
          np.sign(np.sin(np.linspace(0, 2 * np.pi, 64, endpoint=False))) * 30).astype(np.int8).tobytes()
    s2 = np.where(np.arange(64) < 24, 85, -85).astype(np.int8).tobytes()
    t3 = np.arange(512, dtype=np.float64) / 512.0
    s3 = (np.sin(2 * np.pi * (3.0 + 18.0 * np.exp(-t3 * 6.0)) * t3) * np.exp(-t3 * 4.5) * 115).astype(np.int8).tobytes()
    samples = (
        (b"SYNTH BASS".ljust(22, b"\x00"), len(s1) // 2, 0, 62, 0, len(s1) // 2, s1),
        (b"CYBER LEAD".ljust(22, b"\x00"), len(s2) // 2, 0, 48, 0, len(s2) // 2, s2),
        (b"PULSE KICK".ljust(22, b"\x00"), len(s3) // 2, 0, 64, 0, 1, s3),
    )
    hdr = bytearray(title)
    for idx in range(31):
        if idx < len(samples):
            nm, wlen, ft, vol, rpt, rlen, _ = samples[idx]
            hdr += nm + struct.pack(">HBBHH", wlen, ft, vol, rpt, rlen)
        else:
            hdr += b"\x00" * 22 + struct.pack(">HBBHH", 0, 0, 0, 0, 1)

    song_len = 2
    pat_order = bytearray(128)
    pat_order[0:2] = b"\x00\x01"
    hdr += struct.pack("BB", song_len, 127) + bytes(pat_order) + b"M.K."

    # 2 patterny x 64 wiersze x 4 kanaly x 4 bajty
    pat_data = bytearray()

    for pat_idx in range(2):
        for row in range(64):
            # Ch 0: Bass
            bp = bass_periods[(row // 4 + pat_idx * 2) % 8] if (row % 2 == 0) else 0
            bs = 1 if bp else 0
            pat_data += struct.pack(">BBBB", (bs & 0xF0) | ((bp >> 8) & 0x0F), bp & 0xFF, (bs & 0x0F) << 4, 0)
            # Ch 1: Lead
            lp = lead_periods[(row // 2 + pat_idx) % 8] if (row % 4 == 0) else 0
            ls = 2 if lp else 0
            pat_data += struct.pack(">BBBB", (ls & 0xF0) | ((lp >> 8) & 0x0F), lp & 0xFF, (ls & 0x0F) << 4, 0)
            # Ch 2: Kick/Perc
            kp = 320 if (row % 4 == 0) else 0
            ks = 3 if kp else 0
            pat_data += struct.pack(">BBBB", (ks & 0xF0) | ((kp >> 8) & 0x0F), kp & 0xFF, (ks & 0x0F) << 4, 0)
            # Ch 3: Sub-arp (wolny dla SFX gdy leci dialog!)
            ap = lead_periods[(row + 3) % 8] * 2 if (row % 8 == 4) else 0
            asmp = 2 if ap else 0
            pat_data += struct.pack(">BBBB", (asmp & 0xF0) | ((ap >> 8) & 0x0F), ap & 0xFF, ((asmp & 0x0F) << 4) | 0x0C, 28 if ap else 0)

    blob = bytes(hdr) + bytes(pat_data) + s1 + s2 + s3
    open(out_path, "wb").write(blob)

def generate_sfx_samples(out_dir):
    # 1. Blip maszyny do pisania (160 bajtow)
    t_b = np.arange(160, dtype=np.float64) / 160.0
    blip = (np.where((t_b * 18.0) % 1.0 < 0.5, 1.0, -1.0) * np.exp(-t_b * 5.0) * 110).astype(np.int8).tobytes()
    open(os.path.join(out_dir, "sfx_blip.raw"), "wb").write(blip)

    # 2. Tactical Alert (2400 bajtow)
    t_a = np.arange(2400, dtype=np.float64) / 2400.0
    freq_a = np.where((t_a * 6.0) % 1.0 < 0.5, 28.0, 42.0)
    alert = (np.sin(2 * np.pi * freq_a * t_a) * np.exp(-t_a * 1.4) * 118).astype(np.int8).tobytes()
    open(os.path.join(out_dir, "sfx_alert.raw"), "wb").write(alert)

    # 3. Warp Whoosh (3200 bajtow)
    rng = np.random.default_rng(77)
    t_w = np.arange(3200, dtype=np.float64) / 3200.0
    env_w = np.sin(np.pi * t_w) ** 1.4
    whoosh = (rng.uniform(-1.0, 1.0, 3200) * env_w * 115).astype(np.int8).tobytes()
    open(os.path.join(out_dir, "sfx_whoosh.raw"), "wb").write(whoosh)

def generate_scene_frames_for_cues(cues):
    title_boxes = f2.build_title_boxes()
    torus_v, torus_f = f2.make_torus_mesh()
    viper_v, viper_f = f2.make_viper_mesh()
    sph_v, spk_v, geo_f = f2.make_geodesic_morph()
    rng = np.random.default_rng(1200)
    stars = tuple((float(rng.uniform(-2.6, 2.6)), float(rng.uniform(-1.9, 1.9)), float(rng.uniform(0.5, 5.5))) for _ in range(20))

    frames = list()
    cue_table = list()
    f_idx = 0

    for c_i, cue in enumerate(cues):
        n_f = max(25, int(round(float(cue.get("duration_sec", 3.5)) * 50.0)))
        sc_name = cue.get("scene", "title3d")
        sfx_name = cue.get("sfx", "none")
        sfx_id = {"none": 0, "blip": 1, "alert": 2, "whoosh": 3}.get(sfx_name, 0)
        cue_table.append((f_idx, f_idx + n_f, c_i, sfx_id))

        for k in range(n_f):
            t = f_idx / 50.0
            lt = k / float(n_f)
            pulse = math.exp(-((t * 2.2) % 1.0) * 5.0)
            polys = list()

            if sc_name == "knot3d":
                kv, kf = pg.make_torus_knot(int(cue.get("p", 2)), int(cue.get("q", 3)))
                polys = f2.render_shaded_mesh(kv, kf, t * 1.8, t * 2.3, t * 1.1, 3.6, 210.0, 1, 9, pulse)
            elif sc_name == "crystal3d":
                cv, cf = pg.make_super_crystal(int(cue.get("spikes", 6)), float(cue.get("twist", 0.6)))
                polys = f2.render_shaded_mesh(cv, cf, t * 1.9, t * 2.5, t * 1.2, 3.5, 215.0, 5, 13, pulse)
            elif sc_name == "terrain3d":
                tv, tf = pg.make_terrain_wave(phase=t * 3.2, amp=float(cue.get("amp", 0.45)))
                polys = f2.render_shaded_mesh(tv, tf, 0.55, t * 1.1, 0.0, 3.8, 210.0, 13, 1, pulse)
            elif sc_name == "text3d":
                c_boxes = pg.make_custom_text_3d(cue.get("text3d", "AMIGA"))
                rx, ry, rz = math.sin(t * 1.9) * 0.36, math.sin(t * 1.4) * 0.52, math.cos(t * 1.5) * 0.14
                box_faces = ((0,1,2,3), (5,4,7,6), (4,0,3,7), (1,5,6,2), (4,5,1,0), (3,2,6,7))
                all_faces = list()
                for x0, y0, z0, x1, y1, z1 in c_boxes:
                    bv = ((x0,y0-0.18,z0), (x1,y0-0.18,z0), (x1,y1-0.18,z0), (x0,y1-0.18,z0),
                          (x0,y0-0.18,z1), (x1,y0-0.18,z1), (x1,y1-0.18,z1), (x0,y1-0.18,z1))
                    rv = tuple(f2.rot_xyz(v, rx, ry, rz) for v in bv)
                    pv = tuple(f2.proj3d(v, dist=3.75, fov=215.0) for v in rv)
                    for f_i, idxs in enumerate(box_faces):
                        i0, i1, i2, _ = idxs
                        p0x, p0y, _ = pv[i0]
                        p1x, p1y, _ = pv[i1]
                        p2x, p2y, _ = pv[i2]
                        if (p1x-p0x)*(p2y-p0y) - (p1y-p0y)*(p2x-p0x) <= 0:
                            continue
                        cp = f2.clip_poly(tuple((pv[i], pv[i]) for i in idxs), ymin=18, ymax=175)
                        if cp:
                            z_avg = sum(pv[i] for i in idxs) / 4.0 - (0.08 if f_i == 0 else 0.0)
                            all_faces.append((-z_avg, 4 if f_i == 0 else (5 + (f_i % 4)), cp))
                all_faces.sort(key=lambda it: it)
                polys = list((col, cp) for _, col, cp in all_faces)
            elif sc_name == "torus3d":
                sc = 1.0 + 0.12 * pulse
                sv = tuple((x * sc, y * sc - 0.18, z * sc) for x, y, z in torus_v)
                polys = f2.render_shaded_mesh(sv, torus_f, t * 2.0, t * 2.5, t * 1.15, 3.65, 210.0, 9, 1, pulse)
            elif sc_name == "viper3d":
                for sx, sy, sz0 in stars:
                    sz = ((sz0 - t * 4.8) % 5.0) + 0.45
                    px = 160.0 + (sx * 180.0) / sz
                    py = 104.0 + (sy * 130.0) / sz
                    sr = max(1.5, 4.0 / sz)
                    sp = f2.clip_poly(((px-sr, py-sr), (px+sr, py-sr), (px+sr, py+sr), (px-sr, py+sr)), ymin=18, ymax=175)
                    if sp:
                        polys.append((4 if sz < 2.2 else 2, sp))
                bank_roll = math.sin(t * 2.3) * 0.85
                pitch = math.cos(t * 2.6) * 0.28 - 0.15
                yaw = math.sin(t * 1.5) * 0.45
                thr = 8 if pulse > 0.45 else 6
                polys.extend(f2.render_shaded_mesh(
                    viper_v, viper_f, pitch, yaw, bank_roll, 3.25, 220.0, 1, 5, pulse,
                    face_colors={0: 4, 1: 4, 2: 3, 6: 3, 7: 6, 8: 3, 9: 6, 10: 7, 11: 7, 12: 7, 13: 7, 14: thr}
                ))
            elif sc_name == "geodesic3d":
                u = 0.5 - 0.5 * math.cos(lt * math.pi * 4.0)
                mv = tuple((ax + (bx - ax) * u, ay + (by - ay) * u - 0.18, az + (bz - az) * u)
                           for (ax, ay, az), (bx, by, bz) in zip(sph_v, spk_v))
                polys = f2.render_shaded_mesh(mv, geo_f, t * 2.1, t * 2.65, t * 1.35, 3.55, 215.0, 13, 5, pulse)
            else:
                # Domyslnie: title3d (uniesione lekko wyzej nad oknem narratora)
                rx = math.sin(t * 1.9) * 0.36
                ry = math.sin(t * 1.4) * 0.52
                rz = math.cos(t * 1.5) * 0.14
                box_faces = ((0,1,2,3), (5,4,7,6), (4,0,3,7), (1,5,6,2), (4,5,1,0), (3,2,6,7))
                all_faces = list()
                for x0, y0, z0, x1, y1, z1 in title_boxes:
                    bv = ((x0,y0-0.24,z0), (x1,y0-0.24,z0), (x1,y1-0.24,z0), (x0,y1-0.24,z0),
                          (x0,y0-0.24,z1), (x1,y0-0.24,z1), (x1,y1-0.24,z1), (x0,y1-0.24,z1))
                    rv = tuple(f2.rot_xyz(v, rx, ry, rz) for v in bv)
                    pv = tuple(f2.proj3d(v, dist=3.75, fov=215.0) for v in rv)
                    for f_i, idxs in enumerate(box_faces):
                        i0, i1, i2, _ = idxs
                        p0x, p0y, _ = pv[i0]
                        p1x, p1y, _ = pv[i1]
                        p2x, p2y, _ = pv[i2]
                        if (p1x-p0x)*(p2y-p0y) - (p1y-p0y)*(p2x-p0x) <= 0:
                            continue
                        cp = f2.clip_poly(tuple((pv[i][0], pv[i][1]) for i in idxs), ymin=18, ymax=175)
                        if cp:
                            z_avg = sum(pv[i][2] for i in idxs) / 4.0 - (0.08 if f_i == 0 else 0.0)
                            col = 4 if f_i == 0 else (5 + (f_i % 4))
                            all_faces.append((-z_avg, col, cp))
                all_faces.sort(key=lambda it: it)
                polys = list((col, cp) for _, col, cp in all_faces)

            frames.append(polys)
            f_idx += 1

    return frames, cue_table

CUTSCENE_ASM = """CUSTOM equ $dff000
BPL_SIZE equ 40*256
    machine 68020
    section code,code
start:
    movem.l d0-a6,-(sp)
    bsr.w   sys_takeover_aga8
    tst.l   d0
    beq.w   exit_program
    bsr.w   load_aga_256_palette
    bsr.w   pt_init
    clr.w   pt_master_vol
    clr.w   cine_bar_h
    move.w  #24,cine_bar_target
    move.l  #0,vbl_tick
    move.w  #-1,active_cue

mainloop:
    ; Plynny fade-in glosnosci .MOD (0 -> 64) wraz z wjazdem pasow kinowych
    cmp.w   #64,pt_master_vol
    bge.s   .vol_max
    addq.w  #2,pt_master_vol
.vol_max:
    ; Szybkie czyszczenie calego chunky_buf (320x256)
    lea     chunky_buf,a0
    move.w  #(320*256/16)-1,d0
    moveq   #0,d1
.cl_lp:
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    dbf     d0,.cl_lp

    ; Obsluga osi czasu narratora (cue_table)
    moveq   #0,d0
    move.w  frame_idx(pc),d0
    move.w  fluke_frame_count,d1
    cmp.w   d1,d0
    blo.s   .f_ok
    moveq   #0,d0
    clr.w   frame_idx
    move.w  #-1,active_cue
.f_ok:
    bsr.w   update_narrator_cue

    ; Render sceny wektorowej
    moveq   #0,d0
    move.w  frame_idx(pc),d0
    addq.w  #1,frame_idx
    lea     fluke_frame_table,a1
    lsl.l   #2,d0
    move.l  (a1,d0.l),a2
    moveq   #0,d4
    moveq   #0,d5
    bsr.w   af_play_eon_scene

    ; Render nakladki Narratora (Letterbox + Portret + Typewriter)
    move.w  cine_type_chars(pc),d6
    bsr.w   cine_update_and_draw
    ; Jesli pojawila sie nowa litera i kanal AUD3 jest wolny -> delikatny blip maszyny do pisania
    tst.w   cine_talking
    beq.s   .no_blip
    move.w  cine_type_chars(pc),d0
    and.w   #3,d0
    bne.s   .no_blip
    tst.w   sfx_lock_ticks
    bgt.s   .no_blip
    lea     sfx_blip_start,a0
    move.w  #(sfx_blip_end-sfx_blip_start)/2,d0
    move.w  #210,d1
    moveq   #36,d2
    moveq   #2,d3
    bsr.w   pt_play_sfx
.no_blip:

    bsr.w   c2p_fast_32
    bsr.w   wait_vbl

    ; Wyjscie: LMB, Fire (Port 2 / THEA1200) lub ESC
    btst    #6,$bfe001
    beq.s   shutdown
    btst    #7,$bfe001
    beq.s   shutdown
    cmp.b   #$75,$bfec01
    bne.w   mainloop

shutdown:
    ; Plynne wyjscie z filmowosci: odjazd Letterboxa (24 -> 0) i wyciszenie .MOD (64 -> 0)
    clr.b   cine_active
    clr.w   cine_bar_target
.out_lp:
    lea     chunky_buf,a0
    move.w  #(320*256/16)-1,d0
    moveq   #0,d1
.ocl_lp:
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    move.l  d1,(a0)+
    dbf     d0,.ocl_lp
    bsr.w   cine_update_and_draw
    bsr.w   c2p_fast_32
    bsr.w   wait_vbl
    cmp.w   #3,pt_master_vol
    blo.s   .v_zero
    subq.w  #3,pt_master_vol
    bra.s   .chk_bar
.v_zero:
    clr.w   pt_master_vol
.chk_bar:
    tst.w   cine_bar_h
    bne.s   .out_lp
    bsr.w   sys_restore
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts

; d0.w = biezaca klatka -> sprawdza czy weszlismy w nowy cue dialogowy
update_narrator_cue:
    movem.l d0-d4/a0-a3,-(sp)
    lea     cue_table,a0
    move.w  cue_count,d1
    subq.w  #1,d1
.cu_lp:
    cmp.w   (a0),d0
    blo.w   .cu_nx
    cmp.w   2(a0),d0
    bhs.w   .cu_nx
    move.w  4(a0),d2
    cmp.w   active_cue(pc),d2
    beq.w   .cu_done
    move.w  d2,active_cue
    ; Ustaw 3 linie tekstu narratora
    mulu.w  #12,d2
    lea     cue_texts,a1
    add.l   d2,a1
    move.l  (a1),a0
    move.l  4(a1),a2
    move.l  8(a1),-(sp)
    move.l  a2,a1
    move.l  (sp)+,a2
    bsr.w   cine_set_dialogue
    ; Wyzwol przypisany efekt SFX (1=blip, 2=alert, 3=whoosh)
    lea     cue_table,a0
    move.w  active_cue(pc),d2
    lsl.w   #3,d2
    move.w  6(a0,d2.w),d3
    cmp.w   #2,d3
    bne.s   .chk_wh
    lea     sfx_alert_start,a0
    move.w  #(sfx_alert_end-sfx_alert_start)/2,d0
    move.w  #260,d1
    moveq   #58,d2
    moveq   #22,d3
    bsr.w   pt_play_sfx
    bra.s   .cu_done
.chk_wh:
    cmp.w   #3,d3
    bne.s   .cu_done
    lea     sfx_whoosh_start,a0
    move.w  #(sfx_whoosh_end-sfx_whoosh_start)/2,d0
    move.w  #320,d1
    moveq   #56,d2
    moveq   #28,d3
    bsr.w   pt_play_sfx
    bra.s   .cu_done
.cu_nx:
    addq.l  #8,a0
    dbf     d1,.cu_lp
.cu_done:
    movem.l (sp)+,d0-d4/a0-a3
    rts

    even
active_cue:  dc.w -1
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
    movem.l d0-d7/a0-a6,-(sp)
    lea     $dff000,a5
    move.w  $01e(a5),d0
    btst    #5,d0
    beq.s   .vexit
    addq.l  #1,vbl_tick
    bsr.w   pt_music
    tst.b   swap_ready
    beq.s   .vack
    bsr.w   swap_buffers_aga8
    clr.b   swap_ready
.vack:
    move.w  #$0020,$09c(a5)
.vexit:
    movem.l (sp)+,d0-d7/a0-a6
    rte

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
    include "narrator_fx.i"
    include "pt_mod_sfx.i"

    section fluke_dat,data_p
    include "cutscene_data.i"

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
    dc.w    $5407,$fffe,$0180,$0014
    dc.w    $7c07,$fffe,$0180,$0026
    dc.w    $a407,$fffe,$0180,$0138
    dc.w    $cc07,$fffe,$0180,$0013
    dc.w    $f407,$fffe,$0180,$0001
    dc.w    $ffdf,$fffe
    dc.w    $1407,$fffe,$0180,$0000
    dc.w    $ffff,$fffe

    section bpl_chip,bss_c
bpl_buf_a:  ds.b BPL_SIZE*8
bpl_buf_b:  ds.b BPL_SIZE*8

    section audio_chip,data_c
    cnop    0,4
pt_silence_word: dc.w 0
    cnop    0,4
mod_data:
    incbin  "music.mod"
    cnop    0,4
sfx_blip_start:
    incbin  "sfx_blip.raw"
sfx_blip_end:
    cnop    0,4
sfx_alert_start:
    incbin  "sfx_alert.raw"
sfx_alert_end:
    cnop    0,4
sfx_whoosh_start:
    incbin  "sfx_whoosh.raw"
sfx_whoosh_end:

    section vec_data,data_p
RECIP_TABLE_PLACEHOLDER

    section vec_fast,bss_p
af_dyn_poly:    ds.w 128
chunky_buf:     ds.b 320*256
"""

def build_cutscene(project, out_dir, export_i_only=False):
    out_dir = os.path.abspath(out_dir)
    repo = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.makedirs(out_dir, exist_ok=True)
    sd = "/tmp/_cutscene_build"
    shutil.rmtree(sd, ignore_errors=True)
    shutil.copytree(os.path.join(repo, "src"), sd)

    pal = f2.build_fluke2_palette()
    cues = project.get("cues", DEFAULT_PROJECT["cues"])
    frames, cue_table = generate_scene_frames_for_cues(cues)

    dlines = list(("    even", "fluke_pal256:"))
    for r, g, b in pal:
        dlines.append(f"    dc.l ${(int(r)<<16)|(int(g)<<8)|int(b):06x}")
    dlines.append(f"cue_count: dc.w {len(cue_table)}")
    dlines.append("cue_table:")
    for f0, f1, cid, sfx_id in cue_table:
        dlines.append(f"    dc.w {f0},{f1},{cid},{sfx_id}")
    dlines.append("cue_texts:")
    for i in range(len(cues)):
        dlines.append(f"    dc.l cue_l1_{i},cue_l2_{i},cue_l3_{i}")
    for i, c in enumerate(cues):
        for k_i, key in enumerate(("line1", "line2", "line3"), 1):
            txt = str(c.get(key, "")).upper()[:40].replace('"', "'")
            dlines.append(f'cue_l{k_i}_{i}: dc.b "{txt}",0')
    dlines.append("    even")
    dlines.append(f"fluke_frame_count: dc.w {len(frames)}")
    dlines.append("fluke_frame_table:")
    for i in range(len(frames)):
        dlines.append(f"    dc.l cs_f{i}")
    for i, polys in enumerate(frames):
        dlines.append(f"cs_f{i}:")
        for col, pts in polys:
            dlines.append(f"    dc.w {col},{len(pts)}," + ",".join(f"{x},{y}" for x, y in pts))
        dlines.append("    dc.w -1")

    data_text = "\n".join(dlines) + "\n"
    open(os.path.join(sd, "cutscene_data.i"), "w", encoding="utf-8").write(data_text)
    if export_i_only:
        exp_path = os.path.join(out_dir, "cutscene_export.i")
        open(exp_path, "w", encoding="utf-8").write(data_text)
        shutil.rmtree(sd, ignore_errors=True)
        return exp_path

    audio_src = str(project.get("audio_path") or project.get("mod_path") or "").strip()
    atype, afile, _ = ac.prepare_audio(audio_src, sd, default_mood=project.get("mood", "briefing"))
    if atype == "pcm":
        # Gdy podano .mp3/.wav/.ogg/.flac -> wygeneruj bazowy .mod i dolacz strumien PCM
        ac.generate_mod(os.path.join(sd, "music.mod"), mood=project.get("mood", "briefing"))

    generate_sfx_samples(sd)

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
    open(ep_p, "w").write(raw_ep.replace(old_div, new_mul, 1))

    open(os.path.join(sd, "cutscene_main.s"), "w").write(
        CUTSCENE_ASM.replace("RECIP_TABLE_PLACEHOLDER", f2.init_recip_asm())
    )

    profile = project.get("profile", "thea1200")
    cpu = "-m68060" if profile == "060" else "-m68020"
    defs = ("-DFULL_RES", "-DM68060") if profile == "060" else ("-DFULL_RES",)

    fn_d = "CutsceneBriefing_AGA"
    pr = os.path.join(out_dir, "_tmp_cs")
    shutil.rmtree(pr, ignore_errors=True)
    pd = os.path.join(pr, fn_d)
    os.makedirs(pd, exist_ok=True)
    exe = os.path.join(pd, "CUTSCENE_A1200")
    tmp_exe = "/tmp/_cs_out.exe"
    subprocess.run(("vasmm68k_mot", cpu, "-opt-allbra", *defs, "-Fhunkexe", "-kick1hunks", "-nosym", "-I.", "cutscene_main.s", "-o", tmp_exe), cwd=sd, check=True)
    shutil.move(tmp_exe, exe)
    os.chmod(exe, 0o755)

    sl = open(os.path.join(sd, "whdload_slave.s")).read()
    sl = sl.replace("{DEMO_TITLE}", project.get("title", "Aether Falcon Briefing")[:44])
    sl = sl.replace("{DEMO_CREDITS}", "malek69 & Gemini AI (2026) | Cutscene + Narrator + MOD/SFX")
    sl = sl.replace("{EXE_NAME}", "CUTSCENE_A1200")
    ss = os.path.join(pr, "slave.s")
    open(ss, "w").write(sl)
    subprocess.run(("vasmm68k_mot", cpu, "-opt-allbra", *defs, "-Fhunkexe", "-nosym", ss, "-o", os.path.join(pd, f"{fn_d}.slave")), check=True)
    os.remove(ss)

    open(os.path.join(pr, f"{fn_d}.info"), "wb").write(mk_ico(4, "WHDLoad", (f"SLAVE={fn_d}.slave", "NoMMU")))
    open(os.path.join(pd, f"{fn_d}.info"), "wb").write(mk_ico(4, "WHDLoad", (f"SLAVE={fn_d}.slave", "NoMMU")))
    os.makedirs(os.path.join(pr, "S"), exist_ok=True)
    open(os.path.join(pr, "S/startup-sequence"), "w").write(f"cd {fn_d}\nCUTSCENE_A1200\n")

    lha_p = os.path.join(out_dir, f"{fn_d}.lha")
    zip_p = os.path.join(out_dir, f"{fn_d}_FSUAE.zip")
    mk_lha(lha_p, pr)
    mk_zip(zip_p, pr)
    shutil.rmtree(pr)
    shutil.rmtree(sd, ignore_errors=True)
    return zip_p

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--project", default="", help="Sciezka do pliku .json projektu cutscenki")
    ap.add_argument("--out-dir", default="releases/cutscene_test")
    ap.add_argument("--export-i", action="store_true")
    args = ap.parse_args()
    proj = json.load(open(args.project, "r", encoding="utf-8")) if args.project else DEFAULT_PROJECT
    res = build_cutscene(proj, args.out_dir, export_i_only=args.export_i)
    print(f"[OK] Zbudowano przerywnik: {res}", flush=True)

if __name__ == "__main__":
    main()
