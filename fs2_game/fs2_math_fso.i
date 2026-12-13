; ============================================================================
; MODUL MATEMATYCZNY 3D (ARCHITEKTURA VECMAT / 3DMATH Z FREESPACE 2 OPEN)
; ============================================================================
        section code,code

; ----------------------------------------------------------------------------
; fso_g3_rotate_and_project:
;   Wejscie: d0.w = dx, d1.w = dy, d2.w = dz (wzgledem cam_x/y/z)
;   Wyjscie: d3.w = X_scr (0..639), d4.w = Y_scr (0..479), d5.w = Z_cam
; ----------------------------------------------------------------------------
fso_g3_rotate_and_project:
        lea     cam_m00,a3
        move.w  d0,d3
        muls.w  (a3),d3
        move.w  d1,d4
        muls.w  2(a3),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a3),d4
        add.l   d4,d3
        asr.l   #8,d3

        move.w  d0,d4
        muls.w  6(a3),d4
        move.w  d1,d5
        muls.w  8(a3),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a3),d5
        add.l   d5,d4
        asr.l   #8,d4

        muls.w  12(a3),d0
        muls.w  14(a3),d1
        add.l   d1,d0
        muls.w  16(a3),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  d0,d5
        cmp.w   #48,d5
        ble.s   .fso_clip

        ext.l   d5
        ext.l   d3
        asl.l   #8,d3
        asl.l   #1,d3
        divs.l  d5,d3
        add.w   #320,d3

        ext.l   d4
        asl.l   #8,d4
        asl.l   #1,d4
        divs.l  d5,d4
        neg.w   d4
        add.w   #240,d4
.fso_clip:
        rts

; ----------------------------------------------------------------------------
; fso_draw_3d_starfield:
;   Prawdziwe pole 96 gwiazd 3D w szescianie 1024x1024x1024 wokol gracza.
;   Gwiazdy zawijaja sie wokol kamery (cam_x, cam_y, cam_z) i sa rzutowane
;   przez pelna macierz cam_m00 (reaguja na yaw, pitch, roll i predkosc!).
; ----------------------------------------------------------------------------
fso_draw_3d_starfield:
        movem.l d0-d7/a0-a3,-(sp)
        move.l  #$13579bdf,d6
        lea     chunky_buf,a1
        moveq   #95,d7

        move.l  cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,fso_cx_i

        move.l  cam_y,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,fso_cy_i

        move.l  cam_z,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,fso_cz_i

.st3_lp:
        rol.l   #5,d6
        add.l   #$361962e9,d6
        move.w  d6,d0
        sub.w   fso_cx_i,d0
        and.w   #$3ff,d0
        sub.w   #512,d0         ; dx in [-512..511]

        rol.l   #7,d6
        move.w  d6,d1
        sub.w   fso_cy_i,d1
        and.w   #$3ff,d1
        sub.w   #512,d1         ; dy in [-512..511]

        swap    d6
        move.w  d6,d2
        sub.w   fso_cz_i,d2
        and.w   #$3ff,d2
        sub.w   #512,d2         ; dz in [-512..511]

        bsr.w   fso_g3_rotate_and_project
        cmp.w   #64,d5
        ble.s   .st3_nx
        cmp.w   #2,d3
        blt.s   .st3_nx
        cmp.w   #636,d3
        bgt.s   .st3_nx
        cmp.w   #2,d4
        blt.s   .st3_nx
        cmp.w   #476,d4
        bgt.s   .st3_nx

        mulu.w  #640,d4
        add.w   d3,d4
        move.b  #255,d0
        cmp.w   #260,d5
        blt.s   .st3_br
        move.b  #60,d0
.st3_br:move.b  d0,(a1,d4.l)
        cmp.w   #180,d5
        bgt.s   .st3_nx
        move.b  #60,1(a1,d4.l)
        move.b  #60,640(a1,d4.l)
.st3_nx:dbf     d7,.st3_lp
        movem.l (sp)+,d0-d7/a0-a3
        rts

; ----------------------------------------------------------------------------
; fso_calc_bolt_vectors:
;   Wylot z dolnych gondoli (+/- 48 * rvec, -24 * uvec, + 52 * fvec)
;   Zbieznosc dokladnie w punkcie celownika na dystansie 1024 jedn. (vel / 8)
; ----------------------------------------------------------------------------
fso_calc_bolt_vectors:
        lea     cam_m00,a0
        ; Prawa gondola: +48*rvec - 24*uvec + 52*fvec
        move.w  (a0),d0
        muls.w  #48,d0
        move.w  6(a0),d1
        muls.w  #24,d1
        sub.l   d1,d0
        move.w  12(a0),d1
        muls.w  #52,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_r_ox

        move.w  2(a0),d0
        muls.w  #48,d0
        move.w  8(a0),d1
        muls.w  #24,d1
        sub.l   d1,d0
        move.w  14(a0),d1
        muls.w  #52,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_r_oy

        move.w  4(a0),d0
        muls.w  #48,d0
        move.w  10(a0),d1
        muls.w  #24,d1
        sub.l   d1,d0
        move.w  16(a0),d1
        muls.w  #52,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_r_oz

        ; Lewa gondola: -48*rvec - 24*uvec + 52*fvec
        move.w  (a0),d0
        muls.w  #-48,d0
        move.w  6(a0),d1
        muls.w  #24,d1
        sub.l   d1,d0
        move.w  12(a0),d1
        muls.w  #52,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_l_ox

        move.w  2(a0),d0
        muls.w  #-48,d0
        move.w  8(a0),d1
        muls.w  #24,d1
        sub.l   d1,d0
        move.w  14(a0),d1
        muls.w  #52,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_l_oy

        move.w  4(a0),d0
        muls.w  #-48,d0
        move.w  10(a0),d1
        muls.w  #24,d1
        sub.l   d1,d0
        move.w  16(a0),d1
        muls.w  #52,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_l_oz

        ; Daleka, symetryczna zbieznosc obu dzialek (1/16 offsetu -> rownolegle impulsy)
        move.w  fso_r_ox,d0
        asr.w   #4,d0
        move.w  12(a0),d1
        sub.w   d0,d1
        move.w  d1,fso_r_vx

        move.w  fso_r_oy,d0
        asr.w   #4,d0
        move.w  14(a0),d1
        sub.w   d0,d1
        move.w  d1,fso_r_vy

        move.w  fso_r_oz,d0
        asr.w   #4,d0
        move.w  16(a0),d1
        sub.w   d0,d1
        move.w  d1,fso_r_vz

        move.w  fso_l_ox,d0
        asr.w   #4,d0
        move.w  12(a0),d1
        sub.w   d0,d1
        move.w  d1,fso_l_vx

        move.w  fso_l_oy,d0
        asr.w   #4,d0
        move.w  14(a0),d1
        sub.w   d0,d1
        move.w  d1,fso_l_vy

        move.w  fso_l_oz,d0
        asr.w   #4,d0
        move.w  16(a0),d1
        sub.w   d0,d1
        move.w  d1,fso_l_vz

        ; Jesli widok 3. osoby (F2 / fs2_chase_cam != 0), wylot broni z gondoli mysliwca przed kamera!
        tst.b   fs2_chase_cam
        beq.s   .cc_w_dn
        lea     cam_m00,a0
        move.w  12(a0),d0
        muls.w  #1150,d0
        asr.l   #8,d0
        move.w  6(a0),d1
        muls.w  #220,d1
        asr.l   #8,d1
        sub.w   d1,d0
        add.w   d0,fso_r_ox
        add.w   d0,fso_l_ox

        move.w  14(a0),d0
        muls.w  #1150,d0
        asr.l   #8,d0
        move.w  8(a0),d1
        muls.w  #220,d1
        asr.l   #8,d1
        sub.w   d1,d0
        add.w   d0,fso_r_oy
        add.w   d0,fso_l_oy

        move.w  16(a0),d0
        muls.w  #1150,d0
        asr.l   #8,d0
        move.w  10(a0),d1
        muls.w  #220,d1
        asr.l   #8,d1
        sub.w   d1,d0
        add.w   d0,fso_r_oz
        add.w   d0,fso_l_oz
.cc_w_dn:
        rts

        section rom_p,data_p
        even
fso_cx_i:   dc.w 0
fso_cy_i:   dc.w 0
fso_cz_i:   dc.w 0
fso_l_ox:   dc.w 0
fso_l_oy:   dc.w 0
fso_l_oz:   dc.w 0
fso_r_ox:   dc.w 0
fso_r_oy:   dc.w 0
fso_r_oz:   dc.w 0
fso_l_vx:   dc.w 0
fso_l_vy:   dc.w 0
fso_l_vz:   dc.w 0
fso_r_vx:   dc.w 0
fso_r_vy:   dc.w 0
fso_r_vz:   dc.w 0
        section code,code
