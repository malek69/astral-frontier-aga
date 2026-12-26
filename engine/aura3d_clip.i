        section code,code
; ============================================================================
; aura3d_clip.i - Nowy modul matematyki wektorowej 3D i rzutowania Aura3D
; Zaprojektowany dla OpenFreeSpace / Solaris na THEA1200 (M68020+, 640x480)
;
; Jeden spojny uklad wspolrzednych (identyczny z build_rot_matrix_3d):
;   fwd_x = -sin(yaw) * cos(pitch)
;   fwd_y = +sin(pitch)
;   fwd_z = +cos(yaw) * cos(pitch)
; ============================================================================

; ----------------------------------------------------------------------------
; a3d_atan2_256:
;   Dokladny 8-oktantowy atan2 zgodny z build_rot_matrix_3d (max blad 4.69 deg).
;   Wejscie:  d1.w = dx, d3.w = dz (wektor do celu)
;   Wyjscie:  d0.w = yaw (0..255 = 0..360 deg)
;   Niszczy:  d4, d5
; ----------------------------------------------------------------------------
a3d_atan2_256:
        move.w  d1,d0
        neg.w   d0                      ; x = -dx (bo m02 = -sin(yaw))
        move.w  d3,d4                   ; z = +dz (bo m22 = +cos(yaw))
        move.w  d0,-(sp)
        move.w  d4,-(sp)
        tst.w   d0
        bpl.s   .a_axp
        neg.w   d0
.a_axp: tst.w   d4
        bpl.s   .a_azp
        neg.w   d4
.a_azp: move.w  d0,d5
        or.w    d4,d5
        bne.s   .a_nz
        addq.l  #4,sp
        moveq   #0,d0
        rts
.a_nz:  cmp.w   d4,d0
        bgt.s   .a_gt
        ext.l   d0
        asl.l   #5,d0
        ext.l   d4
        divs.l  d4,d0                   ; 0..32
        bra.s   .a_quad
.a_gt:  ext.l   d4
        asl.l   #5,d4
        ext.l   d0
        divs.l  d0,d4                   ; 0..32
        moveq   #64,d0
        sub.w   d4,d0                   ; 32..64
.a_quad:
        move.w  (sp)+,d4                ; podpisane z
        move.w  (sp)+,d5                ; podpisane x
        tst.w   d4
        blt.s   .a_negz
        tst.w   d5
        bge.s   .a_out
        neg.w   d0
        bra.s   .a_out
.a_negz:
        tst.w   d5
        blt.s   .a_q3
        move.w  d0,d4
        move.w  #128,d0
        sub.w   d4,d0
        bra.s   .a_out
.a_q3:  add.w   #128,d0
.a_out: and.w   #255,d0
        rts

; ----------------------------------------------------------------------------
; a3d_rot_forward:
;   Wyznacza jednostkowy wektor dziobu (skala -256..+256) dla (yaw, pitch)
;   identycznie z build_rot_matrix_3d (m02, m12, m22).
;   Wejscie:  d0.w = yaw (0..255), d1.w = pitch (0..255)
;   Wyjscie:  d1.w = fwd_x, d2.w = fwd_y, d3.w = fwd_z
;   Niszczy:  d0, d4, a0
; ----------------------------------------------------------------------------
a3d_rot_forward:
        lea     sin_tab,a0
        and.w   #255,d1
        add.w   d1,d1
        move.w  (a0,d1.w),d2            ; fwd_y = +sin(pitch)
        add.w   #128,d1
        and.w   #510,d1
        move.w  (a0,d1.w),d4            ; cos(pitch)

        and.w   #255,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        neg.w   d1                      ; -sin(yaw)
        muls.w  d4,d1
        asr.l   #8,d1                   ; fwd_x = -sin(yaw)*cos(pitch)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3            ; +cos(yaw)
        muls.w  d4,d3
        asr.l   #8,d3                   ; fwd_z = +cos(yaw)*cos(pitch)
        rts

; ----------------------------------------------------------------------------
; a3d_approx_dist3:
;   Szybki przyblizony dystans 3D Euklidesowy (max + 0.5*mid + 0.25*min).
;   Wejscie:  d0.w = dx, d1.w = dy, d2.w = dz
;   Wyjscie:  d0.w = dist (>= 0)
;   Niszczy:  d1, d2, d3
; ----------------------------------------------------------------------------
a3d_approx_dist3:
        tst.w   d0
        bpl.s   .d0p
        neg.w   d0
.d0p:   tst.w   d1
        bpl.s   .d1p
        neg.w   d1
.d1p:   tst.w   d2
        bpl.s   .d2p
        neg.w   d2
.d2p:   ; posortuj malejaco: d0 >= d1 >= d2
        cmp.w   d1,d0
        bge.s   .s1
        exg     d0,d1
.s1:    cmp.w   d2,d1
        bge.s   .s2
        exg     d1,d2
.s2:    cmp.w   d1,d0
        bge.s   .s3
        exg     d0,d1
.s3:    lsr.w   #1,d1
        lsr.w   #2,d2
        add.w   d1,d0
        add.w   d2,d0
        rts

; ----------------------------------------------------------------------------
; a3d_vec3_dot:
;   Iloczyn skalarny 3D (bezpieczny 32-bit).
;   Wejscie:  d0.w,d1.w,d2.w = v1, d3.w,d4.w,d5.w = v2
;   Wyjscie:  d0.l = v1 . v2
; ----------------------------------------------------------------------------
a3d_vec3_dot:
        muls.w  d3,d0
        muls.w  d4,d1
        add.l   d1,d0
        muls.w  d5,d2
        add.l   d2,d0
        rts
