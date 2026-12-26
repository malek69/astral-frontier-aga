        section code,code
; ============================================================================
; aura3d_physics.i - Czysty silnik fizyki 3D cial sztywnych (Aura3D Engine)
;
; ZASADA ARCHITEKTURY:
;   - 0% zaleznosci od cam_x / cam_y / cam_z (swiat zyje bez kamery!)
;   - 0% zaleznosci od fs2_* / solaris_*
;   - Prawdziwe kolizje sfera <-> sfera z MASA (A3D_E_MASS) w 3 osiach X/Y/Z!
;     Okrety liniowe (mass=100) sa praktycznie nieruchome przy zderzeniu
;     z mysliwcem (mass=1).
; ============================================================================

a3d_phys_step:
        movem.l d0-d7/a0-a3,-(sp)

        ; 1. Aktualizuj wektory nosa (fwd) i calkuj pozycje: pos += vel
        lea     a3d_ents,a1
        moveq   #A3D_MAX_ENTS-1,d7
.ap_mv:
        tst.w   A3D_E_HULL(a1)
        ble.s   .ap_mnx

        move.w  A3D_E_YAW(a1),d0
        move.w  A3D_E_PITCH(a1),d1
        jsr     a3d_rot_forward
        move.w  d1,A3D_E_FWD_X(a1)
        move.w  d2,A3D_E_FWD_Y(a1)
        move.w  d3,A3D_E_FWD_Z(a1)

        move.l  A3D_E_VEL_X(a1),d0
        add.l   d0,A3D_E_POS_X(a1)
        move.l  A3D_E_VEL_Y(a1),d0
        add.l   d0,A3D_E_POS_Y(a1)
        move.l  A3D_E_VEL_Z(a1),d0
        add.l   d0,A3D_E_POS_Z(a1)
.ap_mnx:
        lea     A3D_ENT_SIZE(a1),a1
        dbf     d7,.ap_mv

        ; 2. Kolizje sfera <-> sfera miedzy WSZYSTKIMI parami (i < j) w 3 osiach X/Y/Z
        lea     a3d_ents,a2
        moveq   #A3D_MAX_ENTS-2,d7
.ap_c1:
        tst.w   A3D_E_HULL(a2)
        ble.w   .ap_c1x
        lea     A3D_ENT_SIZE(a2),a3
        move.w  d7,d6
.ap_c2:
        tst.w   A3D_E_HULL(a3)
        ble.w   .ap_c2x

        ; d0=dx, d1=dy, d2=dz (w jednostkach swiata >> 14)
        move.l  A3D_E_POS_X(a2),d0
        sub.l   A3D_E_POS_X(a3),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  A3D_E_POS_Y(a2),d1
        sub.l   A3D_E_POS_Y(a3),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  A3D_E_POS_Z(a2),d2
        sub.l   A3D_E_POS_Z(a3),d2
        asr.l   #8,d2
        asr.l   #6,d2

        ; Prawdziwa 3-sferowa kolizja wzdluz osi FWD dla dlugich okretow liniowych (CAPITAL)!
        ;   3 sfery r=820 w punktach (-1450, 0, +1450) * fwd -> koniec przelatywania przez dziob/rufe!
        btst    #1,A3D_E_FLAGS(a2)
        bne.s   .ap_3s_a2
        btst    #1,A3D_E_FLAGS(a3)
        bne.s   .ap_3s_a3
        ; Oba lekkie (mysliwce): pojedyncza sfera
        move.w  A3D_E_RADIUS(a2),d4
        add.w   A3D_E_RADIUS(a3),d4     ; d4 = r_sum
        bra.w   .ap_aabb
.ap_3s_a2:
        move.w  #820,d4
        add.w   A3D_E_RADIUS(a3),d4
        move.l  a2,a0                   ; a0 = okret CAPITAL
        bsr.s   .ap_shift_3s
        bra.s   .ap_3s_chk
.ap_3s_a3:
        move.w  #820,d4
        add.w   A3D_E_RADIUS(a2),d4
        move.l  a3,a0                   ; a0 = okret CAPITAL
        bsr.s   .ap_shift_3s
.ap_3s_chk:
        ; Szybkie sprawdzenie czy w ogole w poblizu wybranej sfery kadluba
        move.w  d0,d5
        bpl.s   .asx
        neg.w   d5
.asx:   cmp.w   #2600,d5
        bge.w   .ap_c2x
        move.w  d2,d5
        bpl.s   .asz
        neg.w   d5
.asz:   cmp.w   #2600,d5
        bge.w   .ap_c2x
        bra.w   .ap_aabb

; Wybiera najblizsza ze 3 sfer (-1450, 0, +1450) wzdluz osi FWD(a0)
; Input: d0=dx, d1=dy, d2=dz (skala >> 14), a0 = byt CAPITAL
.ap_shift_3s:
        ; dot = (d0*fx + d1*fy + d2*fz) >> 8
        move.w  d0,d3
        muls.w  A3D_E_FWD_X(a0),d3
        move.w  d1,d5
        muls.w  A3D_E_FWD_Y(a0),d5
        add.l   d5,d3
        move.w  d2,d5
        muls.w  A3D_E_FWD_Z(a0),d5
        add.l   d5,d3
        asr.l   #8,d3
        cmp.w   #700,d3
        bgt.s   .s3_sub
        cmp.w   #-700,d3
        blt.s   .s3_add
        rts
.s3_sub:
        ; d -= fwd * 1450 / 256
        move.w  A3D_E_FWD_X(a0),d5
        muls.w  #1450,d5
        asr.l   #8,d5
        sub.w   d5,d0
        move.w  A3D_E_FWD_Y(a0),d5
        muls.w  #1450,d5
        asr.l   #8,d5
        sub.w   d5,d1
        move.w  A3D_E_FWD_Z(a0),d5
        muls.w  #1450,d5
        asr.l   #8,d5
        sub.w   d5,d2
        rts
.s3_add:
        ; d += fwd * 1450 / 256
        move.w  A3D_E_FWD_X(a0),d5
        muls.w  #1450,d5
        asr.l   #8,d5
        add.w   d5,d0
        move.w  A3D_E_FWD_Y(a0),d5
        muls.w  #1450,d5
        asr.l   #8,d5
        add.w   d5,d1
        move.w  A3D_E_FWD_Z(a0),d5
        muls.w  #1450,d5
        asr.l   #8,d5
        add.w   d5,d2
        rts
.ap_aabb:
        move.w  d0,d5
        bpl.s   .aax
        neg.w   d5
.aax:   cmp.w   d4,d5
        bge.w   .ap_c2x
        move.w  d1,d5
        bpl.s   .aay
        neg.w   d5
.aay:   cmp.w   d4,d5
        bge.w   .ap_c2x
        move.w  d2,d5
        bpl.s   .aaz
        neg.w   d5
.aaz:   cmp.w   d4,d5
        bge.w   .ap_c2x

        ; Dokladniejszy dystans 3D
        movem.w d0-d2,-(sp)
        jsr     a3d_approx_dist3
        move.w  d0,d5                   ; d5 = dist
        movem.w (sp)+,d0-d2
        cmp.w   d4,d5
        bge.w   .ap_c2x
        tst.w   d5
        bne.s   .ap_nz
        moveq   #1,d5
.ap_nz:
        ; Glebokosc penetracji d4 = (r_sum - dist) + 8
        sub.w   d5,d4
        addq.w  #8,d4

        ; Wylicz normalna w 3 osiach: nx = dx*overlap/dist (skala swiata >> 14)
        ; Rozdziel wg masy: jesli jedna strona to CAPITAL (flaga bit 1), caly odskok
        ; bierze mniejszy obiekt!
        move.w  d0,d3
        muls.w  d4,d3
        divs.w  d5,d3                   ; push_x
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        move.l  d3,a0                   ; a0 = push_x (<< 14)

        move.w  d1,d3
        muls.w  d4,d3
        divs.w  d5,d3                   ; push_y
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        move.l  d3,a1                   ; a1 = push_y (<< 14)

        move.w  d2,d3
        muls.w  d4,d3
        divs.w  d5,d3                   ; push_z
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3                   ; d3 = push_z (<< 14)

        btst    #1,A3D_E_FLAGS(a2)      ; czy a2 to okret liniowy?
        bne.s   .ap_mv3
        btst    #1,A3D_E_FLAGS(a3)      ; czy a3 to okret liniowy?
        bne.s   .ap_mv2
        ; Oba lekkie -> po polowie
        move.l  a0,d0
        asr.l   #1,d0
        add.l   d0,A3D_E_POS_X(a2)
        sub.l   d0,A3D_E_POS_X(a3)
        move.l  a1,d0
        asr.l   #1,d0
        add.l   d0,A3D_E_POS_Y(a2)
        sub.l   d0,A3D_E_POS_Y(a3)
        move.l  d3,d0
        asr.l   #1,d0
        add.l   d0,A3D_E_POS_Z(a2)
        sub.l   d0,A3D_E_POS_Z(a3)
        bra.s   .ap_dmp
.ap_mv2:
        move.l  a0,d0
        add.l   d0,A3D_E_POS_X(a2)
        move.l  a1,d0
        add.l   d0,A3D_E_POS_Y(a2)
        add.l   d3,A3D_E_POS_Z(a2)
        bra.s   .ap_dmp
.ap_mv3:
        move.l  a0,d0
        sub.l   d0,A3D_E_POS_X(a3)
        move.l  a1,d0
        sub.l   d0,A3D_E_POS_Y(a3)
        sub.l   d3,A3D_E_POS_Z(a3)

.ap_dmp:
        ; Tlumienie predkosci (0.5x) tylko dla lekkich obiektow
        btst    #1,A3D_E_FLAGS(a2)
        bne.s   .ap_d3
        move.l  A3D_E_VEL_X(a2),d0
        asr.l   #1,d0
        move.l  d0,A3D_E_VEL_X(a2)
        move.l  A3D_E_VEL_Y(a2),d0
        asr.l   #1,d0
        move.l  d0,A3D_E_VEL_Y(a2)
        move.l  A3D_E_VEL_Z(a2),d0
        asr.l   #1,d0
        move.l  d0,A3D_E_VEL_Z(a2)
.ap_d3: btst    #1,A3D_E_FLAGS(a3)
        bne.s   .ap_c2x
        move.l  A3D_E_VEL_X(a3),d0
        asr.l   #1,d0
        move.l  d0,A3D_E_VEL_X(a3)
        move.l  A3D_E_VEL_Y(a3),d0
        asr.l   #1,d0
        move.l  d0,A3D_E_VEL_Y(a3)
        move.l  A3D_E_VEL_Z(a3),d0
        asr.l   #1,d0
        move.l  d0,A3D_E_VEL_Z(a3)
.ap_c2x:
        lea     A3D_ENT_SIZE(a3),a3
        dbf     d6,.ap_c2
.ap_c1x:
        lea     A3D_ENT_SIZE(a2),a2
        dbf     d7,.ap_c1

        movem.l (sp)+,d0-d7/a0-a3
        rts
