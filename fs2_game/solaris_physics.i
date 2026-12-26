        section code,code
; ============================================================================
; solaris_physics.i - Nowy silnik fizyki 3D cial sztywnych (OpenFreeSpace)
;
; Funkcje:
;   1. Aktualizacja wektora dziobu SLRS_FWD_* z a3d_rot_forward (100% zgodne
;      z build_rot_matrix_3d -> ZERO odwrotnych znakow!).
;   2. Jednolita integracja pozycji 32-bit: pos += vel.
;   3. Prawdziwe kolizje sfera <-> sfera miedzy WSZYSTKIMI zywymi statkami
;      (rozdzielenie poza r_i + r_j + tlumienie zderzenia).
;   4. Prawdziwa kolizja sfera <-> sfera gracz <-> statek (normalna os odbicia).
; ============================================================================

solaris_physics_step:
        movem.l d0-d7/a0-a4,-(sp)

        ; 1. Aktualizuj fwd oraz pozycje wszystkich zywych obiektow
        lea     solaris_objs,a1
        moveq   #SLRS_MAX_OBJS-1,d7
.ph_mv:
        tst.w   SLRS_HULL(a1)
        ble.s   .ph_mvnx

        move.w  SLRS_YAW(a1),d0
        move.w  SLRS_PITCH(a1),d1
        jsr     a3d_rot_forward
        move.w  d1,SLRS_FWD_X(a1)
        move.w  d2,SLRS_FWD_Y(a1)
        move.w  d3,SLRS_FWD_Z(a1)

        move.l  SLRS_VEL_X(a1),d0
        add.l   d0,SLRS_POS_X(a1)
        move.l  SLRS_VEL_Y(a1),d0
        add.l   d0,SLRS_POS_Y(a1)
        move.l  SLRS_VEL_Z(a1),d0
        add.l   d0,SLRS_POS_Z(a1)
.ph_mvnx:
        lea     SLRS_OBJ_SIZE(a1),a1
        dbf     d7,.ph_mv

        ; 2. Kolizje sfera <-> sfera miedzy wszystkimi parami (i < j)
        lea     solaris_objs,a2
        moveq   #SLRS_MAX_OBJS-2,d7
.c1_lp:
        tst.w   SLRS_HULL(a2)
        ble.w   .c1_nx
        lea     SLRS_OBJ_SIZE(a2),a3
        move.w  d7,d6
.c2_lp:
        tst.w   SLRS_HULL(a3)
        ble.w   .c2_nx

        ; dx, dy, dz w jednostkach swiata (>>14)
        move.l  SLRS_POS_X(a2),d0
        sub.l   SLRS_POS_X(a3),d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx
        move.l  SLRS_POS_Y(a2),d1
        sub.l   SLRS_POS_Y(a3),d1
        asr.l   #8,d1
        asr.l   #6,d1                   ; dy
        move.l  SLRS_POS_Z(a2),d2
        sub.l   SLRS_POS_Z(a3),d2
        asr.l   #8,d2
        asr.l   #6,d2                   ; dz

        ; Szybkie odrzucenie AABB dla r_sum
        move.w  SLRS_RADIUS(a2),d4
        add.w   SLRS_RADIUS(a3),d4      ; r_sum
        move.w  d0,d5
        bpl.s   .ax1
        neg.w   d5
.ax1:   cmp.w   d4,d5
        bge.w   .c2_nx
        move.w  d1,d5
        bpl.s   .ay1
        neg.w   d5
.ay1:   cmp.w   d4,d5
        bge.w   .c2_nx
        move.w  d2,d5
        bpl.s   .az1
        neg.w   d5
.az1:   cmp.w   d4,d5
        bge.w   .c2_nx

        ; Dokladny dystans przyblizony 3D
        movem.w d0-d2,-(sp)
        jsr     a3d_approx_dist3        ; d0 = dist
        move.w  d0,d5
        movem.w (sp)+,d0-d2
        cmp.w   d4,d5
        bge.w   .c2_nx

        ; Wylicz glebokosc penetracji i lagodnie rozdziel oba statki!
        ; d4 = overlap = (r_sum - dist) / 2 + 16
        sub.w   d5,d4
        asr.w   #1,d4
        add.w   #16,d4

        ; Wyznacz dominujaca os normalnej zderzenia (zero skokow/teleportow!)
        move.w  d0,d5
        bpl.s   .nxp
        neg.w   d5
.nxp:   move.w  d2,d3
        bpl.s   .nzp
        neg.w   d3
.nzp:   cmp.w   d3,d5
        bgt.s   .push_x
        ; Rozdziel wzdluz Z
        move.w  d4,d3
        tst.w   d2
        bpl.s   .pzp
        neg.w   d3
.pzp:   ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        ; Okręt liniowy (ai_mode==2) jest ciezszy -> odsuwaj glownie mysliwiec
        cmp.b   #2,SLRS_AI_MODE(a2)
        beq.s   .pz_a3
        cmp.b   #2,SLRS_AI_MODE(a3)
        beq.s   .pz_a2
        add.l   d3,SLRS_POS_Z(a2)
        sub.l   d3,SLRS_POS_Z(a3)
        bra.s   .c2_damp
.pz_a2: add.l   d3,SLRS_POS_Z(a2)
        add.l   d3,SLRS_POS_Z(a2)
        bra.s   .c2_damp
.pz_a3: sub.l   d3,SLRS_POS_Z(a3)
        sub.l   d3,SLRS_POS_Z(a3)
        bra.s   .c2_damp
.push_x:
        move.w  d4,d3
        tst.w   d0
        bpl.s   .pxp
        neg.w   d3
.pxp:   ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        cmp.b   #2,SLRS_AI_MODE(a2)
        beq.s   .px_a3
        cmp.b   #2,SLRS_AI_MODE(a3)
        beq.s   .px_a2
        add.l   d3,SLRS_POS_X(a2)
        sub.l   d3,SLRS_POS_X(a3)
        bra.s   .c2_damp
.px_a2: add.l   d3,SLRS_POS_X(a2)
        add.l   d3,SLRS_POS_X(a2)
        bra.s   .c2_damp
.px_a3: sub.l   d3,SLRS_POS_X(a3)
        sub.l   d3,SLRS_POS_X(a3)
.c2_damp:
        ; Tlumienie predkosci po zderzeniu (brak skakania!)
        move.l  SLRS_VEL_X(a2),d0
        asr.l   #1,d0
        move.l  d0,SLRS_VEL_X(a2)
        move.l  SLRS_VEL_Z(a2),d0
        asr.l   #1,d0
        move.l  d0,SLRS_VEL_Z(a2)
        move.l  SLRS_VEL_X(a3),d0
        asr.l   #1,d0
        move.l  d0,SLRS_VEL_X(a3)
        move.l  SLRS_VEL_Z(a3),d0
        asr.l   #1,d0
        move.l  d0,SLRS_VEL_Z(a3)
.c2_nx:
        lea     SLRS_OBJ_SIZE(a3),a3
        dbf     d6,.c2_lp
.c1_nx:
        lea     SLRS_OBJ_SIZE(a2),a2
        dbf     d7,.c1_lp

        ; 3. Kolizja sfera <-> sfera gracz <-> statek (promien gracza = 220)
        lea     solaris_objs,a2
        moveq   #SLRS_MAX_OBJS-1,d7
.cp_lp:
        tst.w   SLRS_HULL(a2)
        ble.w   .cp_nx

        move.l  SLRS_POS_X(a2),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  SLRS_POS_Y(a2),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  SLRS_POS_Z(a2),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2

        move.w  SLRS_RADIUS(a2),d4
        add.w   #220,d4                 ; promien sfery gracza
        move.w  d0,d5
        bpl.s   .px1
        neg.w   d5
.px1:   cmp.w   d4,d5
        bge.w   .cp_nx
        move.w  d1,d5
        bpl.s   .py1
        neg.w   d5
.py1:   cmp.w   d4,d5
        bge.w   .cp_nx
        move.w  d2,d5
        bpl.s   .pz1
        neg.w   d5
.pz1:   cmp.w   d4,d5
        bge.w   .cp_nx

        movem.w d0-d2,-(sp)
        jsr     a3d_approx_dist3
        move.w  d0,d5
        movem.w (sp)+,d0-d2
        cmp.w   d4,d5
        bge.w   .cp_nx

        ; Wypchnij statek (lub gracza, gdy to okret liniowy!) poza sfere w dominujacej osi
        sub.w   d5,d4
        add.w   #48,d4
        move.w  d0,d5
        bpl.s   .pnx
        neg.w   d5
.pnx:   move.w  d2,d3
        bpl.s   .pnz
        neg.w   d3
.pnz:   move.w  d1,d6
        bpl.s   .pny
        neg.w   d6
.pny:   cmp.w   d5,d6
        ble.s   .p_xz
        cmp.w   d3,d6
        ble.s   .p_xz
        ; Dominuje os Y
        move.w  d4,d3
        tst.w   d1
        bpl.s   .ppyp
        neg.w   d3
.ppyp:  ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        cmp.b   #2,SLRS_AI_MODE(a2)
        beq.s   .ppy_pl
        add.l   d3,SLRS_POS_Y(a2)
        bra.s   .pp_imp
.ppy_pl:sub.l   d3,cam_y
        bra.s   .pp_imp
.p_xz:  cmp.w   d3,d5
        bgt.s   .pp_x
        move.w  d4,d3
        tst.w   d2
        bpl.s   .ppzp
        neg.w   d3
.ppzp:  ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        cmp.b   #2,SLRS_AI_MODE(a2)
        beq.s   .ppz_pl
        add.l   d3,SLRS_POS_Z(a2)
        bra.s   .pp_imp
.ppz_pl:sub.l   d3,cam_z
        bra.s   .pp_imp
.pp_x:  move.w  d4,d3
        tst.w   d0
        bpl.s   .ppxp
        neg.w   d3
.ppxp:  ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        cmp.b   #2,SLRS_AI_MODE(a2)
        beq.s   .ppx_pl
        add.l   d3,SLRS_POS_X(a2)
        bra.s   .pp_imp
.ppx_pl:sub.l   d3,cam_x
.pp_imp:
        ; Odbicie pędu gracza (fizyczne zderzenie bez teleportu!)
        move.l  ship_vx,d0
        neg.l   d0
        asr.l   #1,d0
        move.l  d0,ship_vx
        move.l  ship_vz,d0
        neg.l   d0
        asr.l   #1,d0
        move.l  d0,ship_vz
        move.b  #1,SLRS_HIT_FLASH(a2)
        subq.w  #4,player_shield
        bpl.s   .pp_snd
        clr.w   player_shield
        subq.w  #3,player_hull
        bpl.s   .pp_snd
        clr.w   player_hull
.pp_snd:
        jsr     fs2_play_boom_sfx
.cp_nx:
        lea     SLRS_OBJ_SIZE(a2),a2
        dbf     d7,.cp_lp

        movem.l (sp)+,d0-d7/a0-a4
        rts
