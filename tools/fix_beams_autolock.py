p = "fs2_game/fs2_world.i"
s = open(p).read()

# 1. Aktywna zbieznosc dzialek na namierzony cel (jesli zablokowany wrog jest przed dziobem)
i_sp1 = s.index("fs2_spawn_player_bolts:")
i_sp2 = s.index("; Wektor prawego skrzydla:", i_sp1)

new_aim = """fs2_spawn_player_bolts:
        movem.l d0-d5/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1               ; domyslny wektor przodu X
        move.w  14(a0),d4               ; domyslny wektor przodu Y
        move.w  16(a0),d2               ; domyslny wektor przodu Z
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2

        ; Jesli namierzony wrog zyje i jest przed dziobem (rz > 80), skieruj wiazki prosto w niego!
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a1
        adda.w  d0,a1
        tst.w   24(a1)
        ble.s   .aim_ok
        cmp.b   #1,29(a1)
        bne.s   .aim_ok

        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx
        move.l  4(a1),d3
        sub.l   cam_y,d3
        asr.l   #8,d3
        asr.l   #6,d3                   ; dy
        move.l  8(a1),d5
        sub.l   cam_z,d5
        asr.l   #8,d5
        asr.l   #6,d5                   ; dz

        ; Sprawdz czy cel jest przed kamera (dot z forward > 80)
        move.w  d0,-(sp)
        move.w  d3,-(sp)
        move.w  d5,-(sp)
        muls.w  12(a0),d0
        muls.w  14(a0),d3
        add.l   d3,d0
        muls.w  16(a0),d5
        add.l   d5,d0
        asr.l   #8,d0                   ; rz
        move.w  (sp)+,d5
        move.w  (sp)+,d3
        cmp.w   #80,d0
        bge.s   .aim_tgt
        addq.l  #2,sp
        bra.s   .aim_ok

.aim_tgt:
        ; Normalizuj wektor (dx, dy, dz) do predkosci ~110/klatke wzgledem rz
        move.w  d0,-(sp)                ; rz na stosie
        move.w  d3,d4
        ext.l   d4
        asl.l   #7,d4
        divs.w  (sp),d4                 ; vy
        move.w  d5,d2
        ext.l   d2
        asl.l   #7,d2
        divs.w  (sp),d2                 ; vz
        move.w  2(sp),d1
        ext.l   d1
        asl.l   #7,d1
        divs.w  (sp)+,d1                ; vx
        addq.l  #2,sp

.aim_ok:
        """
s = s[:i_sp1] + new_aim + s[i_sp2:]

# 2. Prawidlowe przycinanie 3D promieni na plaszczyznie bliskiej kamery (brak zawijania na lewa krawedz!)
i_pb1 = s.index(".proj_bolt:")
i_pb2 = s.index(".bl_nx:")

new_proj = """.proj_bolt:
        ; Glowa pocisku w ukladzie kamery (rx1, ry1, rz1)
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bsr.w   .to_cam_3d
        cmp.w   #44,d5
        blt.w   .bl_nx                  ; glowa za kamera -> nie rysuj
        move.w  d3,fs2_cam_x1
        move.w  d4,fs2_cam_y1
        move.w  d5,fs2_cam_z1

        ; Ogon pocisku w przestrzeni swiata (pos - vel) -> uklad kamery (rx2, ry2, rz2)
        move.w  12(a1),d6
        move.w  14(a1),d3
        move.w  16(a1),d4
        cmp.b   #2,20(a1)
        beq.s   .t_len
        asr.w   #1,d6
        asr.w   #1,d3
        asr.w   #1,d4
.t_len: move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        sub.w   d6,d0

        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.w   d3,d1

        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.w   d4,d2
        bsr.w   .to_cam_3d

        ; Przytnij ogon 3D do plaszczyzny bliskiej z_near = 44 (eliminuje linie na lewej krawedzi!)
        cmp.w   #44,d5
        bge.s   .t_ok
        move.w  fs2_cam_z1,d6
        sub.w   d5,d6                   ; denom = z1 - z2 (> 0)
        ble.w   .bl_nx
        move.w  fs2_cam_z1,d0
        sub.w   #44,d0                  ; num = z1 - 44 (>= 0)

        sub.w   fs2_cam_x1,d3
        ext.l   d3
        muls.w  d0,d3
        divs.w  d6,d3
        add.w   fs2_cam_x1,d3

        sub.w   fs2_cam_y1,d4
        ext.l   d4
        muls.w  d0,d4
        divs.w  d6,d4
        add.w   fs2_cam_y1,d4
        move.w  #44,d5

.t_ok:  ; Rzutuj ogon (d3, d4, d5) -> fs2_bx2, fs2_by2 oraz przytnij do okna szyby
        ext.l   d3
        asl.l   #8,d3
        divs.w  d5,d3
        add.w   #160,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d5,d4
        add.w   #116,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx2
        move.w  d4,fs2_by2

        ; Rzutuj glowe (fs2_cam_x1, fs2_cam_y1, fs2_cam_z1) -> fs2_bx1, fs2_by1
        move.w  fs2_cam_x1,d3
        ext.l   d3
        asl.l   #8,d3
        divs.w  fs2_cam_z1,d3
        add.w   #160,d3
        move.w  fs2_cam_y1,d4
        ext.l   d4
        asl.l   #8,d4
        divs.w  fs2_cam_z1,d4
        add.w   #116,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx1
        move.w  d4,fs2_by1

        ; Rysuj ciagla, gesta wiazke 32-krokowa (zero przepełnien muls.w!)
        lea     chunky_buf,a0
        move.b  #159,d2                 ; Cyjanowy laser Subach HL-7
        tst.b   20(a1)
        beq.s   .sc_ok
        move.b  #190,d2                 ; Czerwony laser Shivan
        cmp.b   #2,20(a1)
        bne.s   .sc_ok
        move.b  #188,d2                 ; Ognista rakieta MX-50

.sc_ok: moveq   #31,d6
.st_lp: move.w  fs2_bx2,d3
        sub.w   fs2_bx1,d3
        muls.w  d6,d3
        asr.w   #5,d3
        add.w   fs2_bx1,d3

        move.w  fs2_by2,d4
        sub.w   fs2_by1,d4
        muls.w  d6,d4
        asr.w   #5,d4
        add.w   fs2_by1,d4

        mulu.w  #320,d4
        add.w   d3,d4
        move.b  d2,(a0,d4.l)
        move.b  d2,1(a0,d4.l)
        move.b  d2,320(a0,d4.l)

        cmp.b   #2,20(a1)
        bne.s   .lz_c
        move.b  #190,-1(a0,d4.l)
        move.b  #190,2(a0,d4.l)
        move.b  #190,-320(a0,d4.l)
        move.b  #190,640(a0,d4.l)
        cmp.w   #6,d6
        bgt.s   .st_sk
        move.b  #255,(a0,d4.l)
        move.b  #255,1(a0,d4.l)
        bra.s   .st_sk
.lz_c:  cmp.w   #10,d6
        bgt.s   .st_sk
        move.b  #255,(a0,d4.l)
.st_sk: dbf     d6,.st_lp
        bra.w   .bl_nx

.to_cam_3d:
        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; rx

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; ry

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  d0,d5                   ; rz
        rts

.clamp_scr:
        cmp.w   #16,d3
        bge.s   .cx1
        move.w  #16,d3
.cx1:   cmp.w   #303,d3
        ble.s   .cx2
        move.w  #303,d3
.cx2:   cmp.w   #12,d4
        bge.s   .cy1
        move.w  #12,d4
.cy1:   cmp.w   #188,d4
        ble.s   .cy2
        move.w  #188,d4
.cy2:   rts

"""
s = s[:i_pb1] + new_proj + s[i_pb2:]
if "fs2_cam_x1:" not in s:
    s = s.replace("fs2_bx1:        dc.w 0", "fs2_bx1:        dc.w 0\nfs2_cam_x1:     dc.w 0\nfs2_cam_y1:     dc.w 0\nfs2_cam_z1:     dc.w 0")

open(p, "w").write(s)
print("OK: Naprawiono zbieznosc autolocku i przycinanie 3D promieni.")
