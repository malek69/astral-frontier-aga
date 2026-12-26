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
        ; TM-059: prawdziwy wylot z luf (cwfighter: X=+-502, Z=[-447..+388])!
        ; Prawa lufa (+165, -40, +420 -> przed dziobem +388, zero przelotu przez pulpit!)
        move.w  (a0),d0
        muls.w  #165,d0
        move.w  6(a0),d1
        muls.w  #40,d1
        sub.l   d1,d0
        move.w  12(a0),d1
        muls.w  #420,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_r_ox

        move.w  2(a0),d0
        muls.w  #165,d0
        move.w  8(a0),d1
        muls.w  #40,d1
        sub.l   d1,d0
        move.w  14(a0),d1
        muls.w  #420,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_r_oy

        move.w  4(a0),d0
        muls.w  #165,d0
        move.w  10(a0),d1
        muls.w  #40,d1
        sub.l   d1,d0
        move.w  16(a0),d1
        muls.w  #420,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_r_oz

        ; Lewa lufa (-165, -40, +420)
        move.w  (a0),d0
        muls.w  #-165,d0
        move.w  6(a0),d1
        muls.w  #40,d1
        sub.l   d1,d0
        move.w  12(a0),d1
        muls.w  #420,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_l_ox

        move.w  2(a0),d0
        muls.w  #-165,d0
        move.w  8(a0),d1
        muls.w  #40,d1
        sub.l   d1,d0
        move.w  14(a0),d1
        muls.w  #420,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,fso_l_oy

        move.w  4(a0),d0
        muls.w  #-165,d0
        move.w  10(a0),d1
        muls.w  #40,d1
        sub.l   d1,d0
        move.w  16(a0),d1
        muls.w  #420,d1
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
        ; TM-058: w trybie TPP (fs2_chase_cam != 0) dopasuj dokladny wylot laserow
        ; do przesuniecia widocznego modelu statku gracza (solaris_tpp.i):
        ;   d4 = tpp_lag_yaw * 2 (right), d5_diff = tpp_lag_pitch * 2 + 100 (up)
        tst.b   fs2_chase_cam
        beq.w   .tpp_bolt_dn
        lea     cam_m00,a0
        move.w  tpp_lag_yaw,d2
        asl.w   #1,d2                   ; d2 = right shift
        move.w  tpp_lag_pitch,d3
        asl.w   #1,d3
        add.w   #100,d3                 ; d3 = up shift (+310 kamery - 210 modelu)
        move.w  #0,d4
        tst.b   boost_held
        beq.s   .tb_nb
        move.w  #200,d4                 ; dopalacz wypycha model do przodu!
.tb_nb:
        ; dx = d2*r0 + d3*u0 + d4*f0
        move.w  (a0),d0
        muls.w  d2,d0
        move.w  6(a0),d1
        muls.w  d3,d1
        add.l   d1,d0
        move.w  12(a0),d1
        muls.w  d4,d1
        add.l   d1,d0
        asr.l   #8,d0
        add.w   d0,fso_r_ox
        add.w   d0,fso_l_ox
        ; dy = d2*r1 + d3*u1 + d4*f1
        move.w  2(a0),d0
        muls.w  d2,d0
        move.w  8(a0),d1
        muls.w  d3,d1
        add.l   d1,d0
        move.w  14(a0),d1
        muls.w  d4,d1
        add.l   d1,d0
        asr.l   #8,d0
        add.w   d0,fso_r_oy
        add.w   d0,fso_l_oy
        ; dz = d2*r2 + d3*u2 + d4*f2
        move.w  4(a0),d0
        muls.w  d2,d0
        move.w  10(a0),d1
        muls.w  d3,d1
        add.l   d1,d0
        move.w  16(a0),d1
        muls.w  d4,d1
        add.l   d1,d0
        asr.l   #8,d0
        add.w   d0,fso_r_oz
        add.w   d0,fso_l_oz
.tpp_bolt_dn:
        rts


; ----------------------------------------------------------------------------
; fso_vm_vec_dot:
;   Iloczyn skalarny 3D dwoch wektorow: (d0,d1,d2) . (d3,d4,d5) -> d0.l
; ----------------------------------------------------------------------------
fso_vm_vec_dot:
        muls.w  d3,d0
        muls.w  d4,d1
        add.l   d1,d0
        muls.w  d5,d2
        add.l   d2,d0
        rts

; ----------------------------------------------------------------------------
; fso_fvi_ray_sphere:
;   Prawdziwy test przeciecia odcinka lotu pocisku P0->P1 ze sfera statku (C, R)
;   Wejscie:
;     (d0.w, d1.w, d2.w) = wektor C - P0 (srodek statku minus pozycja pocisku)
;     (d3.w, d4.w, d5.w) = wektor ruchu pocisku V = P1 - P0 w tej klatce
;     d6.w = promien sfery kolizji R (140 mysliwiec, 320 korweta, 540 krazownik)
;   Wyjscie:
;     d0.l = 1 jesli odcinek przecina sfere (TRAFIENIE!), 0 jesli pudlo
; ----------------------------------------------------------------------------
fso_fvi_ray_sphere:
        movem.l d1-d7,-(sp)
        ; Najpierw szybki odrzut po promieniu R + |V| (guard-band)
        move.w  d6,d7
        add.w   #180,d7
        move.w  d0,a3
        bpl.s   .rs_ax
        neg.w   d0
.rs_ax: cmp.w   d7,d0
        bgt.w   .rs_miss
        move.w  a3,d0

        move.w  d1,a3
        bpl.s   .rs_ay
        neg.w   d1
.rs_ay: cmp.w   d7,d1
        bgt.w   .rs_miss
        move.w  a3,d1

        move.w  d2,a3
        bpl.s   .rs_az
        neg.w   d2
.rs_az: cmp.w   d7,d2
        bgt.w   .rs_miss
        move.w  a3,d2

        ; Oblicz |V|^2 = d3^2 + d4^2 + d5^2 -> d7.l
        move.w  d3,d7
        muls.w  d7,d7
        move.w  d4,a3
        muls.w  d4,d4
        add.l   d4,d7
        move.w  a3,d4
        move.w  d5,a3
        muls.w  d5,d5
        add.l   d5,d7
        move.w  a3,d5
        tst.l   d7
        ble.s   .rs_pt_only

        ; t_num = (C - P0) . V -> a3 (32-bit)
        move.w  d0,-(sp)
        move.w  d1,-(sp)
        move.w  d2,-(sp)
        bsr.w   fso_vm_vec_dot          ; d0.l = (C - P0) . V
        move.l  d0,a3                   ; a3 = t_num
        move.w  (sp)+,d2
        move.w  (sp)+,d1
        move.w  (sp)+,d0

        ; Przytnij rzut t do odcinka [0, |V|^2]
        move.l  a3,d6
        ble.s   .rs_pt_only             ; najblizszy punkt to P0 (t=0)
        cmp.l   d7,d6
        bge.s   .rs_end_p1              ; najblizszy punkt to P1 (t=1)

        ; Punkt najblizszy Q = P0 + (t_num / |V|^2) * V (skala przesuniecia 8-bit)
        asl.l   #8,d6
        divs.l  d7,d6                   ; d6.w = t_256 (0..256)
        muls.w  d6,d3
        asr.l   #8,d3
        sub.w   d3,d0                   ; dx_min = (Cx - P0x) - t*Vx
        muls.w  d6,d4
        asr.l   #8,d4
        sub.w   d4,d1                   ; dy_min
        muls.w  d6,d5
        asr.l   #8,d5
        sub.w   d5,d2                   ; dz_min
        bra.s   .rs_pt_only

.rs_end_p1:
        sub.w   d3,d0
        sub.w   d4,d1
        sub.w   d5,d2

.rs_pt_only:
        ; Sprawdz czy dx_min^2 + dy_min^2 + dz_min^2 <= R^2
        muls.w  d0,d0
        muls.w  d1,d1
        add.l   d1,d0
        muls.w  d2,d2
        add.l   d2,d0                   ; d0.l = dist_sq
        movem.l (sp)+,d1-d7
        move.w  d6,d7
        muls.w  d7,d7                   ; d7.l = R^2
        cmp.l   d7,d0
        bgt.s   .rs_zero
        moveq   #1,d0
        rts
.rs_miss:
        movem.l (sp)+,d1-d7
.rs_zero:
        moveq   #0,d0
        rts

; ----------------------------------------------------------------------------
; fso_ai_check_firing_cone:
;   Sprawdza czy cel (dx=d1.w, dy=d2.w, dz=d3.w) znajduje sie w przednim stozku
;   ognia statku o wektorze predkosci (vx=12(a4), vy=14(a4), vz=16(a4)).
;   Wyjscie: d0.l = 1 jesli cel jest przed dziobem (dot > 0), 0 jesli z boku/tylu
; ----------------------------------------------------------------------------
fso_ai_check_firing_cone:
        movem.l d1-d5,-(sp)
        move.w  d1,d0
        move.w  d2,d1
        move.w  d3,d2
        move.w  12(a4),d3
        move.w  14(a4),d4
        move.w  16(a4),d5
        bsr.w   fso_vm_vec_dot          ; d0.l = to_target . nose_vel
        tst.l   d0
        ble.s   .fc_no
        movem.l (sp)+,d1-d5
        moveq   #1,d0
        rts
.fc_no: movem.l (sp)+,d1-d5
        moveq   #0,d0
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
