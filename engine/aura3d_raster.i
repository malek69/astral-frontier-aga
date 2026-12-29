        section code,code
; ============================================================================
; aura3d_raster.i - Superskalarny Rasteryzer Skanlinii UV + 16-bit Z-Buffer
; ============================================================================
        section aura_3d_data,data_p
        even
a3d_clip_ymin:  dc.w 0              ; domyslnie 0; w locie 48 (gorny pasek taktyczny HUD!)
a3d_clip_ymax:  dc.w 479            ; domyslnie pelne 480; w grze 383 (nad HUD-em!)
a3d_flat_dist:  dc.w 32767          ; tymczasowo wylaczone (test stabilnosci: 100% sprawdzona sciezka .span_y)
a3d_2x2_dist:   dc.w 12000          ; sz0 >= 12000 (rz >= 3000): rysowanie dalekich obiektow blokami 2x2!
a3d_tri_flat:   dc.b 0
a3d_flat_col:   dc.b 0
        section code,code
draw_uv_z_tri:
    movem.l d0-d7/a0-a6,-(sp)
    move.l  a5,v2_tex_ptr
    and.w   #$0f,d7
    lsl.w   #8,d7
    lea     shade_lut_v2,a0
    add.w   d7,a0
    move.l  a0,v2_shade_ptr

    lea     v2_verts,a0
    move.l  (a4)+,(a0)+             ; 3 wierzcholki = 30 B (7x long + 1x word, zero petli!)
    move.l  (a4)+,(a0)+
    move.l  (a4)+,(a0)+
    move.l  (a4)+,(a0)+
    move.l  (a4)+,(a0)+
    move.l  (a4)+,(a0)+
    move.l  (a4)+,(a0)+
    move.w  (a4)+,(a0)+

    ; Dalekie LOD/trojkaty (sz0 >= 10000): wez bazowy kolor z (u0,v0) + shade LUT, zero UV/tex w pikselu!
    clr.b   a3d_tri_flat
    lea     v2_verts,a0
    move.w  4(a0),d0                ; sz0
    cmp.w   a3d_flat_dist,d0
    blt.s   .uvz_tex_mode
    move.w  8(a0),d0                ; v0
    and.w   #127,d0
    lsl.w   #7,d0
    move.w  6(a0),d1                ; u0
    and.w   #127,d1
    or.w    d1,d0
    moveq   #0,d1
    move.b  (a5,d0.w),d1            ; texel bazowy
    move.l  v2_shade_ptr,a4
    move.b  (a4,d1.w),a3d_flat_col  ; gotowy kolor po cieniowaniu
    move.b  #1,a3d_tri_flat
.uvz_tex_mode:

    lea     v2_verts,a0
    move.w  2(a0),d6
    move.w  d6,d7
    move.w  12(a0),d0
    cmp.w   d0,d6
    ble.s   .y1a
    move.w  d0,d6
.y1a:
    cmp.w   d0,d7
    bge.s   .y1b
    move.w  d0,d7
.y1b:
    move.w  22(a0),d0
    cmp.w   d0,d6
    ble.s   .y2a
    move.w  d0,d6
.y2a:
    cmp.w   d0,d7
    bge.s   .y2b
    move.w  d0,d7
.y2b:
    cmp.w   a3d_clip_ymin,d6
    bge.s   .yc1
    move.w  a3d_clip_ymin,d6
.yc1:
    cmp.w   a3d_clip_ymax,d7
    ble.s   .yc2
    move.w  a3d_clip_ymax,d7
.yc2:
    cmp.w   d6,d7
    ble.w   .uvz_done
    move.w  d6,v2_ymin
    move.w  d6,v2_cur_y
    move.w  d7,v2_ymax

    lea     v2_edge_buf,a1
    move.w  d6,d0
    lsl.w   #5,d0
    add.w   d0,a1
    move.w  d7,d1
    sub.w   d6,d1
    move.l  #$7fff0000,d2
    move.l  #$80010000,d3
.ie_lp:
    move.l  d2,(a1)
    move.l  d3,16(a1)
    lea     32(a1),a1
    dbf     d1,.ie_lp

    lea     v2_verts,a0
    lea     10(a0),a1
    bsr.w   scan_uvz_edge
    lea     v2_verts+10,a0
    lea     10(a0),a1
    bsr.w   scan_uvz_edge
    lea     v2_verts+20,a0
    lea     v2_verts,a1
    bsr.w   scan_uvz_edge

    move.w  v2_ymin,d6
    move.w  v2_ymax,d7
    lea     v2_edge_buf,a0
    move.w  d6,d0
    lsl.w   #5,d0
    add.w   d0,a0

    lea     chunky_buf,a1
    lea     zbuf_3d,a2
    moveq   #0,d0
    move.w  d6,d0
    lsl.l   #7,d0                   ; y * 128
    move.l  d0,d1
    lsl.l   #2,d1                   ; y * 512
    add.l   d1,d0                   ; y * 640 (zero mulu.w!)
    add.l   d0,a1
    add.l   d0,d0
    add.l   d0,a2

    move.l  v2_tex_ptr,a4
    move.l  v2_shade_ptr,a5
    lea     recip_table_32,a6       ; raz przed petla .span_y!
    move.w  v2_verts+4,d0           ; sz0
    cmp.w   a3d_2x2_dist,d0
    bge.w   .span_2x2_entry
    tst.b   a3d_tri_flat
    bne.w   .flat_span_y

.span_y:
    move.w  (a0),d0                 ; xl
    move.w  16(a0),d1               ; xr
    cmp.w   d0,d1
    ble.w   .next_y

    move.w  d1,d2
    sub.w   d0,d2                   ; dx > 0
    ble.w   .next_y
    cmp.w   #2048,d2
    ble.s   .dx_ok
    move.w  #2048,d2
.dx_ok:
    move.l  (a6,d2.w*4),d2          ; d2 = 1/dx w formacie 16.16 (zero divs.l!)

    move.l  4(a0),d3                ; zl
    move.l  20(a0),d4               ; zr
    sub.l   d3,d4
    muls.l  d2,d6:d4
    move.w  d6,d4
    swap    d4
    move.l  d4,v2_dz

    move.l  8(a0),d4                ; ul
    move.l  24(a0),d5               ; ur
    sub.l   d4,d5
    muls.l  d2,d6:d5
    move.w  d6,d5
    swap    d5
    move.l  d5,v2_du

    move.l  12(a0),d5               ; vl
    move.l  28(a0),a6               ; vr
    sub.l   d5,a6
    move.l  a6,d4
    muls.l  d2,d6:d4
    move.w  d6,d4
    swap    d4
    move.l  d4,d2                   ; dv_dx -> d2

    tst.w   d0
    bpl.s   .xl_clip_ok
    neg.w   d0
    ext.l   d0
    move.l  v2_dz,d4
    muls.l  d0,d4
    add.l   d4,d3
    move.l  v2_du,d4
    muls.l  d0,d4
    add.l   8(a0),d4
    move.l  d2,d6
    muls.l  d0,d6
    add.l   d6,d5
    tst.w   v2_uv_anim_u
    bne.s   .do_uva_c
    tst.w   v2_uv_anim_v
    beq.s   .no_uva_c
.do_uva_c:
    move.w  v2_uv_anim_u,d6
    swap    d6
    clr.w   d6
    add.l   d6,d4
    move.w  v2_uv_anim_v,d6
    swap    d6
    clr.w   d6
    add.l   d6,d5
.no_uva_c:
    moveq   #0,d0
    bra.s   .xr_clip
.xl_clip_ok:
    move.l  8(a0),d4
    tst.w   v2_uv_anim_u
    bne.s   .do_uva_ok
    tst.w   v2_uv_anim_v
    beq.s   .xr_clip
.do_uva_ok:
    move.w  v2_uv_anim_u,d6
    swap    d6
    clr.w   d6
    add.l   d6,d4
    move.w  v2_uv_anim_v,d6
    swap    d6
    clr.w   d6
    add.l   d6,d5
.xr_clip:
    cmp.w   #639,d1
    ble.s   .xr_clip_ok
    move.w  #639,d1
.xr_clip_ok:
    sub.w   d0,d1
    bmi.w   .next_y

    movem.l a0-a1,-(sp)
    lea     (a1,d0.w),a3
    lea     (a2,d0.w*2),a6
    move.l  v2_du,d7
    move.l  v2_dz,a0
    move.l  d2,a1

    moveq   #127,d2
    moveq   #0,d6
    cnop    0,4
.px_lp:
    move.l  d3,d0
    swap    d0
    cmp.w   (a6)+,d0
    bge.s   .px_skip
    move.w  d0,-2(a6)

    move.l  d5,d0
    swap    d0
    and.w   d2,d0
    lsl.w   #7,d0
    move.l  d4,d6
    swap    d6
    and.w   d2,d6
    or.w    d6,d0

    move.b  (a4,d0.w),d6
    move.b  (a5,d6.w),(a3)+
    add.l   a0,d3
    add.l   d7,d4
    add.l   a1,d5
    dbf     d1,.px_lp
    bra.s   .px_done
.px_skip:
    addq.l  #1,a3
    add.l   a0,d3
    add.l   d7,d4
    add.l   a1,d5
    dbf     d1,.px_lp
.px_done:
    movem.l (sp)+,a0-a1

.next_y:
    move.w  v2_ymax,d7
    move.w  v2_cur_y,d6
    addq.w  #1,d6
    move.w  d6,v2_cur_y
    lea     32(a0),a0
    lea     640(a1),a1
    lea     1280(a2),a2
    lea     recip_table_32,a6       ; przywroc po petli .px_lp
    cmp.w   d7,d6
    ble.w   .span_y
    bra.w   .uvz_done

; ----------------------------------------------------------------------------
; Dalekie obiekty (sz0 >= 12000, rz >= 3000): rysowanie blokami 2x2 z tekstura UV!
;   - 2x mniej linii (.span_2x2_y skacze co 2 wiersze)
;   - 2x mniej Z-testow i odczytow tekstury na wiersz -> ~4x szybszy fillrate!
; ----------------------------------------------------------------------------
.span_2x2_entry:
    move.w  v2_ymax,d0
    move.w  a3d_clip_ymax,d1
    subq.w  #1,d1                   ; gwarancja ze wiersz y+1 jest zawsze w buforze!
    cmp.w   d1,d0
    ble.s   .s2_ym_ok
    move.w  d1,v2_ymax
.s2_ym_ok:
    cmp.w   v2_ymin,d1
    blt.w   .uvz_done
.span_2x2_y:
    move.w  (a0),d0                 ; xl
    move.w  16(a0),d1               ; xr
    cmp.w   d0,d1
    ble.w   .s2_next_y
    move.w  d1,d2
    sub.w   d0,d2
    ble.w   .s2_next_y
    cmp.w   #2048,d2
    ble.s   .s2_dx_ok
    move.w  #2048,d2
.s2_dx_ok:
    move.l  (a6,d2.w*4),d2          ; 1/dx (16.16)
    move.l  4(a0),d3                ; zl
    move.l  20(a0),d4               ; zr
    sub.l   d3,d4
    muls.l  d2,d6:d4
    move.w  d6,d4
    swap    d4
    move.l  d4,v2_dz

    move.l  8(a0),d4                ; ul
    move.l  24(a0),d5               ; ur
    sub.l   d4,d5
    muls.l  d2,d6:d5
    move.w  d6,d5
    swap    d5
    move.l  d5,v2_du

    move.l  12(a0),d5               ; vl
    move.l  28(a0),a6               ; vr
    sub.l   d5,a6
    move.l  a6,d4
    muls.l  d2,d6:d4
    move.w  d6,d4
    swap    d4
    move.l  d4,d2                   ; dv/dx

    tst.w   d0
    bpl.s   .s2_xl_ok
    neg.w   d0
    ext.l   d0
    move.l  v2_dz,d4
    muls.l  d0,d4
    add.l   d4,d3
    move.l  v2_du,d4
    muls.l  d0,d4
    add.l   8(a0),d4
    move.l  d2,d6
    muls.l  d0,d6
    add.l   d6,d5
    moveq   #0,d0
    bra.s   .s2_xr_clip
.s2_xl_ok:
    move.l  8(a0),d4
.s2_xr_clip:
    cmp.w   #638,d1                 ; gwarancja ze x+1 <= 639!
    ble.s   .s2_xr_ok
    move.w  #638,d1
.s2_xr_ok:
    sub.w   d0,d1
    bmi.w   .s2_next_y
    lsr.w   #1,d1                   ; liczba blokow 2x2 - 1

    movem.l a0-a1,-(sp)
    lea     (a1,d0.w),a3
    lea     (a2,d0.w*2),a6
    move.l  v2_du,d7
    add.l   d7,d7                   ; krok 2 px w U
    move.l  v2_dz,a0
    add.l   a0,a0                   ; krok 2 px w Z
    move.l  d2,a1
    add.l   a1,a1                   ; krok 2 px w V
    moveq   #127,d2
    moveq   #0,d6
.s2_px_lp:
    move.l  d3,d0
    swap    d0
    cmp.w   (a6),d0
    bge.s   .s2_skip
    move.w  d0,(a6)
    move.w  d0,2(a6)
    move.l  d5,d0
    swap    d0
    and.w   d2,d0
    lsl.w   #7,d0
    move.l  d4,d6
    swap    d6
    and.w   d2,d6
    or.w    d6,d0
    move.b  (a4,d0.w),d6
    move.b  (a5,d6.w),d6
    move.b  d6,(a3)
    move.b  d6,1(a3)
    move.b  d6,640(a3)
    move.b  d6,641(a3)
.s2_skip:
    addq.l  #2,a3
    addq.l  #4,a6
    add.l   a0,d3
    add.l   d7,d4
    add.l   a1,d5
    dbf     d1,.s2_px_lp
    movem.l (sp)+,a0-a1

.s2_next_y:
    move.w  v2_ymax,d7
    move.w  v2_cur_y,d6
    addq.w  #2,d6                   ; krok 2 wiersze!
    move.w  d6,v2_cur_y
    lea     64(a0),a0
    lea     1280(a1),a1
    lea     2560(a2),a2
    lea     recip_table_32,a6
    cmp.w   d7,d6
    ble.w   .span_2x2_y
    bra.w   .uvz_done

; ----------------------------------------------------------------------------
; Ultraszybka sciezka FLAT-SHADED dla dalekich trojkatow (sz0 >= 10000):
; ZERO muls.l dla UV, ZERO odczytu tekstury, ZERO lookupu cienia w pikselu!
; ----------------------------------------------------------------------------
.flat_span_y:
    move.w  (a0),d0                 ; xl
    move.w  16(a0),d1               ; xr
    cmp.w   d0,d1
    ble.w   .flat_next_y

    move.w  d1,d2
    sub.w   d0,d2                   ; dx > 0
    ble.w   .flat_next_y
    cmp.w   #2048,d2
    ble.s   .fdx_ok
    move.w  #2048,d2
.fdx_ok:
    move.l  (a6,d2.w*4),d2          ; 1/dx (16.16)
    move.l  4(a0),d3                ; zl
    move.l  20(a0),d4               ; zr
    sub.l   d3,d4
    muls.l  d2,d6:d4
    move.w  d6,d4
    swap    d4                      ; d4 = dz/dx (16.16)

    tst.w   d0
    bpl.s   .fxr_clip
    neg.w   d0
    ext.l   d0
    move.l  d4,d5
    muls.l  d0,d5
    add.l   d5,d3
    moveq   #0,d0
.fxr_clip:
    cmp.w   #639,d1
    ble.s   .fxr_ok
    move.w  #639,d1
.fxr_ok:
    sub.w   d0,d1
    bmi.w   .flat_next_y

    movem.l a0-a1/a6,-(sp)
    lea     (a1,d0.w),a3
    lea     (a2,d0.w*2),a6
    move.l  d4,a0                   ; dz/dx
    move.b  a3d_flat_col,d7
    cnop    0,4
.pf_lp:
    move.l  d3,d0
    swap    d0
    cmp.w   (a6)+,d0
    bge.s   .pf_skip
    move.w  d0,-2(a6)
    move.b  d7,(a3)+
    add.l   a0,d3
    dbf     d1,.pf_lp
    bra.s   .pf_done
.pf_skip:
    addq.l  #1,a3
    add.l   a0,d3
    dbf     d1,.pf_lp
.pf_done:
    movem.l (sp)+,a0-a1/a6

.flat_next_y:
    move.w  v2_ymax,d7
    move.w  v2_cur_y,d6
    addq.w  #1,d6
    move.w  d6,v2_cur_y
    lea     32(a0),a0
    lea     640(a1),a1
    lea     1280(a2),a2
    cmp.w   d7,d6
    ble.w   .flat_span_y

.uvz_done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

; ----------------------------------------------------------------------------
; scan_uvz_edge
; ----------------------------------------------------------------------------
    cnop    0,4
scan_uvz_edge:
    movem.l d0-d7/a0-a3,-(sp)
    move.w  2(a0),d1
    move.w  2(a1),d3
    cmp.w   d1,d3
    beq.w   .se_done
    bgt.s   .se_ord
    exg     a0,a1
    exg     d1,d3
.se_ord:
    move.w  d3,d6
    sub.w   d1,d6
    ble.w   .se_done
    cmp.w   #2048,d6
    ble.s   .edy_ok
    move.w  #2048,d6
.edy_ok:
    lea     recip_table_32,a2
    move.l  (a2,d6.w*4),d6          ; d6 = 1/dy w 16.16 (zero divs.l!)

    move.w  (a1),d7
    sub.w   (a0),d7
    ext.l   d7
    muls.l  d6,d7                   ; dx * (1/dy) -> wynik juz w 16.16!

    move.w  4(a1),d5
    sub.w   4(a0),d5
    ext.l   d5
    muls.l  d6,d5                   ; dz * (1/dy) -> wynik juz w 16.16!

    move.w  6(a1),d4
    sub.w   6(a0),d4
    ext.l   d4
    muls.l  d6,d4                   ; du * (1/dy) -> wynik juz w 16.16!

    move.w  8(a1),d2
    sub.w   8(a0),d2
    ext.l   d2
    muls.l  d6,d2                   ; dv * (1/dy) -> wynik juz w 16.16!

    move.w  (a0),d0
    swap    d0
    move.w  #$8000,d0
    move.w  4(a0),d6
    swap    d6
    clr.w   d6
    move.w  6(a0),a2
    move.l  a2,d1
    swap    d1
    clr.w   d1
    move.l  d1,a3
    move.w  8(a0),a2
    move.w  2(a0),-(sp)             ; zachowaj y0 na stosie
    move.l  a2,d1
    swap    d1
    clr.w   d1
    move.l  d1,a0                   ; a0 = cur_v (16.16)
    move.w  (sp)+,d1                ; d1 = y0
    lea     v2_edge_buf,a2
    cmp.w   a3d_clip_ymax,d3        ; obciecie y_end raz przed petla (383 w locie!)
    ble.s   .se_ylim_ok
    move.w  a3d_clip_ymax,d3
.se_ylim_ok:
    cmp.w   d3,d1
    bgt.w   .se_done

    cnop    0,4
.se_step:
    cmp.w   a3d_clip_ymin,d1        ; nie skanuj v2_edge_buf za gorna belka Y=0..55!
    blt.s   .se_adv
    move.w  d1,-(sp)
    lsl.w   #5,d1
    lea     (a2,d1.w),a1

    move.l  d0,d1
    swap    d1
    cmp.w   (a1),d1
    bge.s   .chk_r
    move.l  d0,(a1)
    move.l  d6,4(a1)
    move.l  a3,8(a1)
    move.l  a0,12(a1)
.chk_r:
    cmp.w   16(a1),d1
    ble.s   .se_pop1
    move.l  d0,16(a1)
    move.l  d6,20(a1)
    move.l  a3,24(a1)
    move.l  a0,28(a1)
.se_pop1:
    move.w  (sp)+,d1

.se_adv:
    add.l   d7,d0
    add.l   d5,d6
    add.l   d4,a3
    add.l   d2,a0
    addq.w  #1,d1
    cmp.w   d3,d1
    ble.s   .se_step

.se_done:
    movem.l (sp)+,d0-d7/a0-a3
    rts

