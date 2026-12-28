        section code,code
; ============================================================================
; aura3d_mesh.i - Potok Renderowania Siatek 3D + Pole Gwiazd 3D w Przestrzeni
; ============================================================================
draw_mesh_v2:
    movem.l d0-d7/a0-a6,-(sp)
    bsr.w   aura3d_calc_cam_sun
    move.w  (a0)+,d7                ; liczba trojkatow
    subq.w  #1,d7
    bmi.w   .dm_done

.dm_tri_lp:
    move.w  (a0)+,d0                ; i0 * 6 (bez mulu.w!)
    add.w   d0,d0
    move.w  d0,d3
    add.w   d0,d0
    add.w   d3,d0
    move.w  (a0)+,d1                ; i1 * 6 (bez mulu.w!)
    add.w   d1,d1
    move.w  d1,d3
    add.w   d1,d1
    add.w   d3,d1
    move.w  (a0)+,d2                ; i2 * 6 (bez mulu.w!)
    add.w   d2,d2
    move.w  d2,d3
    add.w   d2,d2
    add.w   d3,d2
    lea     (a1,d0.w),a3            ; v0 (sx, sy, sz)
    lea     (a1,d1.w),a4            ; v1
    lea     (a1,d2.w),a5            ; v2

    ; Z-near guard: jesli ktorykolwiek wierzcholek jest za kamera ($ffff), pomin trojkat!
    move.w  4(a3),d0
    or.w    4(a4),d0
    or.w    4(a5),d0
    bmi.w   .dm_skip_tri

    ; TM-078: ciasny bezpieczny Guard-band (zero trojkatow ciagnacych do rogu 0,0!)
    move.w  (a3),d0
    cmp.w   #-32,d0
    blt.w   .dm_skip_tri
    cmp.w   #671,d0
    bgt.w   .dm_skip_tri
    move.w  2(a3),d0
    cmp.w   #-32,d0
    blt.w   .dm_skip_tri
    cmp.w   #415,d0                 ; powyzej pasa HUD-a (383+32)
    bgt.w   .dm_skip_tri

    move.w  (a4),d0
    cmp.w   #-32,d0
    blt.w   .dm_skip_tri
    cmp.w   #671,d0
    bgt.w   .dm_skip_tri
    move.w  2(a4),d0
    cmp.w   #-32,d0
    blt.w   .dm_skip_tri
    cmp.w   #415,d0
    bgt.w   .dm_skip_tri

    move.w  (a5),d0
    cmp.w   #-32,d0
    blt.w   .dm_skip_tri
    cmp.w   #671,d0
    bgt.w   .dm_skip_tri
    move.w  2(a5),d0
    cmp.w   #-32,d0
    blt.w   .dm_skip_tri
    cmp.w   #415,d0
    bgt.w   .dm_skip_tri

    ; Odrzucenie nienaturalnie rozciagnietych igiel (> 180 x 180 px)
    move.w  (a3),d0
    sub.w   (a4),d0
    bpl.s   .dx01
    neg.w   d0
.dx01:
    cmp.w   #180,d0
    bgt.w   .dm_skip_tri
    move.w  (a4),d0
    sub.w   (a5),d0
    bpl.s   .dx12
    neg.w   d0
.dx12:
    cmp.w   #180,d0
    bgt.w   .dm_skip_tri

    move.w  2(a3),d0
    sub.w   2(a4),d0
    bpl.s   .dy01
    neg.w   d0
.dy01:
    cmp.w   #180,d0
    bgt.w   .dm_skip_tri
    move.w  (a5),d0
    sub.w   (a3),d0
    bpl.s   .dx20
    neg.w   d0
.dx20:
    cmp.w   #180,d0
    bgt.w   .dm_skip_tri
    move.w  2(a5),d0
    sub.w   2(a3),d0
    bpl.s   .dy20
    neg.w   d0
.dy20:
    cmp.w   #180,d0
    bgt.w   .dm_skip_tri
    move.w  2(a4),d0
    sub.w   2(a5),d0
    bpl.s   .dy12
    neg.w   d0
.dy12:
    cmp.w   #180,d0
    bgt.w   .dm_skip_tri
    ; Guard przeciwko zdegenerowanym wierzcholkom w lewym gornym rogu (0,0)
    move.w  (a3),d0
    or.w    2(a3),d0
    beq.w   .dm_skip_tri
    move.w  (a4),d0
    or.w    2(a4),d0
    beq.w   .dm_skip_tri
    move.w  (a5),d0
    or.w    2(a5),d0
    beq.w   .dm_skip_tri

    ; Backface culling + pole 2D: cross = (x1-x0)*(y2-y0) - (y1-y0)*(x2-x0)
    move.w  (a4),d0
    sub.w   (a3),d0                 ; x1 - x0
    move.w  2(a5),d1
    sub.w   2(a3),d1                ; y2 - y0
    muls.w  d1,d0

    move.w  2(a4),d2
    sub.w   2(a3),d2                ; y1 - y0
    move.w  (a5),d3
    sub.w   (a3),d3                 ; x2 - x0
    muls.w  d3,d2
    sub.l   d2,d0                   ; dwustronny Z-Buffer (pelne napompowane bryly, zero dziur!)
    beq.w   .dm_skip_tri
    bpl.s   .dm_pos_area
    neg.l   d0
.dm_pos_area:

    ; Zbuduj pakiet 3 wierzcholkow dla draw_uv_z_tri w v2_tri_pkt
    lea     v2_tri_pkt,a6
    move.w  (a3),(a6)+              ; sx0
    move.w  2(a3),(a6)+             ; sy0
    move.w  4(a3),(a6)+             ; sz0
    moveq   #0,d1
    move.b  (a0)+,d1                ; u0
    move.w  d1,(a6)+
    move.b  (a0)+,d1                ; v0
    move.w  d1,(a6)+

    move.w  (a4),(a6)+              ; sx1
    move.w  2(a4),(a6)+             ; sy1
    move.w  4(a4),(a6)+             ; sz1
    move.b  (a0)+,d1                ; u1
    move.w  d1,(a6)+
    move.b  (a0)+,d1                ; v1
    move.w  d1,(a6)+

    move.w  (a5),(a6)+              ; sx2
    move.w  2(a5),(a6)+             ; sy2
    move.w  4(a5),(a6)+             ; sz2
    move.b  (a0)+,d1                ; u2
    move.w  d1,(a6)+
    move.b  (a0)+,d1                ; v2
    move.w  d1,(a6)+

    move.w  (a0)+,d1                ; tex_id (0=kobalt, 1=chrom, 2=zloto, 3=turkus)
    and.l   #$ffff,d1
    lsl.l   #8,d1
    lsl.l   #6,d1
    lea     (a2,d1.l),a5

    move.w  (a0)+,d0                ; gladki shade bazowy (6..15)
    ; Prawdziwe oswietlenie kierunkowe 3D: dot(N_3d, L_cam) wzgledem stalego slonca w przestrzeni!
    ; v2_tri_pkt: [sx0(0), sy0(2), sz0(4), u0(6), v0(8), sx1(10), sy1(12), sz1(14), ..., sx2(20), sy2(22), sz2(24)]
    lea     v2_tri_pkt,a4
    move.w  12(a4),d1
    sub.w   2(a4),d1                ; dy10 = sy1 - sy0
    move.w  24(a4),d2
    sub.w   4(a4),d2                ; dz20 = sz2 - sz0
    muls.w  d2,d1                   ; dy10 * dz20
    move.w  14(a4),d2
    sub.w   4(a4),d2                ; dz10 = sz1 - sz0
    move.w  22(a4),d3
    sub.w   2(a4),d3                ; dy20 = sy2 - sy0
    muls.w  d3,d2                   ; dz10 * dy20
    sub.l   d2,d1                   ; Nx
    asr.l   #6,d1
    muls.w  a3d_sun_lx,d1           ; Nx * lx

    move.w  14(a4),d2
    sub.w   4(a4),d2                ; dz10
    move.w  20(a4),d3
    sub.w   (a4),d3                 ; dx20 = sx2 - sx0
    muls.w  d3,d2
    move.w  10(a4),d3
    sub.w   (a4),d3                 ; dx10 = sx1 - sx0
    move.w  24(a4),d4
    sub.w   4(a4),d4                ; dz20
    muls.w  d4,d3
    sub.l   d3,d2                   ; Ny
    asr.l   #6,d2
    muls.w  a3d_sun_ly,d2           ; Ny * ly
    add.l   d2,d1

    asr.l   #8,d1
    asr.l   #5,d1                   ; plynny wklad kierunkowy 3D (-3..+3) bez przepalania
    cmp.w   #3,d1
    ble.s   .sh_s1
    moveq   #3,d1
.sh_s1:
    cmp.w   #-3,d1
    bge.s   .sh_s2
    moveq   #-3,d1
.sh_s2:
    add.w   d1,d0
    ; v2.0.7: dynamiczny blysk eksplozji rozjasniajacy pobliskie bryly 3D!
    add.w   a3d_flash_boost,d0
    ; Przyciemnianie odleglosciowe w mglawicy dopiero od 4200 (nie sciemniaj okretow w intro!)
    move.w  4(a4),d1                ; sz0
    cmp.w   #4200,d1
    blt.s   .sh_z1
    subq.w  #1,d0
    cmp.w   #6500,d1
    blt.s   .sh_z1
    subq.w  #1,d0
.sh_z1:
    cmp.w   #3,d0
    bge.s   .sh_c1
    moveq   #3,d0
.sh_c1:
    cmp.w   #15,d0
    ble.s   .sh_c2
    moveq   #15,d0
.sh_c2:
    move.w  d7,-(sp)
    move.w  d0,d7                   ; dynamiczny poziom jasnosci 3..15
    jsr     draw_uv_z_tri
    move.w  (sp)+,d7

    dbf     d7,.dm_tri_lp
    bra.s   .dm_done

.dm_skip_tri:
    lea     10(a0),a0               ; pomin 6B UV + 2B tex_id + 2B base_shade
    dbf     d7,.dm_tri_lp

.dm_done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

; ----------------------------------------------------------------------------
; draw_uv_z_tri (natywny bufor 160x128)
; Input: a4 -> 3 wierzcholki po 5 slow: [sx.w, sy.w, sz.w, u.w (0..63), v.w (0..63)]
;        a5 -> tekstura 64x64 chunky (4096 bajtow)
;        d7.w -> poziom oswietlenia (0..15)
; ----------------------------------------------------------------------------

; ----------------------------------------------------------------------------
; aura3d_draw_starfield - 128 gwiazd/pylu 3D wokol kamery (poczucie glebi 6DoF)
; Input: a0 = wskaznik na tablice 128 x [x.w, y.w, z.w] w zakresie -2048..+2047
;        d7.w = liczba gwiazd (np. 128)
; ----------------------------------------------------------------------------
aura3d_draw_starfield:
        movem.l d0-d7/a0-a4,-(sp)
        subq.w  #1,d7
        bmi.w   .sf_done
        lea     cam_m00,a1
        lea     chunky_buf,a2
        lea     zbuf_3d,a3
        move.l  cam_x,d4
        asr.l   #8,d4
        asr.l   #6,d4
        move.l  cam_y,d5
        asr.l   #8,d5
        asr.l   #6,d5
        move.l  cam_z,d6
        asr.l   #8,d6
        asr.l   #6,d6
.sf_lp:
        move.w  (a0)+,d0
        sub.w   d4,d0
        and.w   #$0fff,d0
        sub.w   #$0800,d0
        move.w  (a0)+,d1
        sub.w   d5,d1
        and.w   #$0fff,d1
        sub.w   #$0800,d1
        move.w  (a0)+,d2
        sub.w   d6,d2
        and.w   #$0fff,d2
        sub.w   #$0800,d2

        move.w  d0,d3
        muls.w  12(a1),d3
        move.w  d1,-(sp)
        muls.w  14(a1),d1
        add.l   d1,d3
        move.w  (sp)+,d1
        move.w  d2,-(sp)
        muls.w  16(a1),d2
        add.l   d2,d3
        move.w  (sp)+,d2
        asr.l   #8,d3
        cmp.w   #140,d3
        blt.w   .sf_nx
        cmp.w   #2040,d3
        bgt.w   .sf_nx

        move.w  d3,-(sp)
        move.w  d0,d3
        muls.w  (a1),d3
        move.w  d1,-(sp)
        muls.w  2(a1),d1
        add.l   d1,d3
        move.w  (sp)+,d1
        move.w  d2,-(sp)
        muls.w  4(a1),d2
        add.l   d2,d3
        move.w  (sp)+,d2
        asr.l   #8,d3

        muls.w  6(a1),d0
        muls.w  8(a1),d1
        add.l   d1,d0
        muls.w  10(a1),d2
        add.l   d2,d0
        asr.l   #8,d0

        move.w  (sp)+,d2
        ; Projekcja gwiazdy przez recip_table_32 (zero divs.l d2!)
        ext.l   d3
        ext.l   d0
        move.l  a2,-(sp)
        lea     recip_table_32,a2
        move.l  (a2,d2.w*4),d1          ; 65536 / d2 (d2 = 140..2040)
        move.l  (sp)+,a2
        muls.l  d1,d3
        asr.l   #8,d3
        asl.l   #1,d3
        add.w   #320,d3
        bmi.s   .sf_nx
        cmp.w   #639,d3
        bgt.s   .sf_nx

        muls.l  d1,d0
        asr.l   #8,d0
        asl.l   #1,d0
        neg.w   d0
        add.w   #240,d0
        bmi.s   .sf_nx
        cmp.w   #479,d0
        bgt.s   .sf_nx

        ; d0 * 640 bez mulu.w: (d0 << 7) + (d0 << 9)
        lsl.w   #7,d0
        move.w  d0,d1
        lsl.w   #2,d0
        add.w   d1,d0
        ext.l   d0
        add.l   d3,d0
        move.l  d0,d1
        add.l   d1,d1
        lsl.w   #2,d2
        cmp.w   (a3,d1.l),d2
        bge.s   .sf_nx
        move.b  #127,(a2,d0.l)
        move.b  #127,1(a2,d0.l)
.sf_nx: dbf     d7,.sf_lp
.sf_done:
        movem.l (sp)+,d0-d7/a0-a4
        rts

; ----------------------------------------------------------------------------
; aura3d_calc_cam_sun - Transformuje staly wektor slonca L=(148,175,-110) do kamery
; ----------------------------------------------------------------------------
aura3d_calc_cam_sun:
        movem.l d0-d3/a1,-(sp)
        lea     cam_m00,a1
        move.w  #148,d0
        move.w  #175,d1
        move.w  #-110,d2

        move.w  d0,d3
        muls.w  (a1),d3
        move.w  d1,-(sp)
        muls.w  2(a1),d1
        add.l   d1,d3
        move.w  (sp)+,d1
        move.w  d2,-(sp)
        muls.w  4(a1),d2
        add.l   d2,d3
        move.w  (sp)+,d2
        asr.l   #8,d3
        move.w  d3,a3d_sun_lx

        move.w  d0,d3
        muls.w  6(a1),d3
        move.w  d1,-(sp)
        muls.w  8(a1),d1
        add.l   d1,d3
        move.w  (sp)+,d1
        move.w  d2,-(sp)
        muls.w  10(a1),d2
        add.l   d2,d3
        move.w  (sp)+,d2
        asr.l   #8,d3
        move.w  d3,a3d_sun_ly

        muls.w  12(a1),d0
        muls.w  14(a1),d1
        add.l   d1,d0
        muls.w  16(a1),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  d0,a3d_sun_lz
        movem.l (sp)+,d0-d3/a1
        rts

; ----------------------------------------------------------------------------
; draw_subobject_v2 - Hierarchiczny pod-obiekt 3D (wiezyczka, radar, pierscien)
; Input: a0 = siatka trojkatow pod-obiektu
;        a1 = wierzcholki lokalne pod-obiektu
;        a2 = bank tekstur
;        a3 = bufor rzutowania (np. fs2_proj_verts)
;        d0.b = lokalny yaw, d1.b = lokalny pitch, d2.b = lokalny roll
;        d4.w = pozycja swiata X, d5.w = pozycja swiata Y, d6.w = pozycja swiata Z
;        d7.w = liczba wierzcholkow pod-obiektu
; ----------------------------------------------------------------------------
draw_subobject_v2:
        movem.l d0-d7/a0-a3,-(sp)
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        move.l  a0,-(sp)                ; zachowaj siatke trojkatow
        move.l  a1,a0                   ; a0 = wierzcholki
        move.l  a3,a1                   ; a1 = bufor rzutowania
        jsr     transform_and_project_verts
        move.l  (sp)+,a0                ; a0 = siatka trojkatow
        jsr     draw_mesh_v2
        movem.l (sp)+,d0-d7/a0-a3
        rts

        section aura_bss,data_p
        even
a3d_sun_lx:     ds.w 1
a3d_sun_ly:     ds.w 1
a3d_sun_lz:     ds.w 1
        section code,code

        section aura_3d_data,data_p
        even
a3d_flash_boost: dc.w 0
        section code,code
