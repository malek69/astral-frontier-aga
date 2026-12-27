        section code,code
; ============================================================================
; aura3d_beams.i - Generyczny renderer wiazek energetycznych 3D (Aura3D Engine)
;
; ZASADA ARCHITEKTURY:
;   - 0% zaleznosci od gry (zadnych fs2_*, zadnych solaris_*)
;   - Rysuje ciagla wiazke 3D miedzy dwoma punktami (x1,y1,z1) -> (x2,y2,z2)
;     w skali swiata (<< 14) przy uzyciu biezacej kamery cam_m00.
; ============================================================================

; ----------------------------------------------------------------------------
; a3d_draw_beam_3d:
;   Input:
;     a0 -> [x1.l, y1.l, z1.l, x2.l, y2.l, z2.l] (24 B, skala swiata << 14)
;     d6.b = kolor rdzenia (np. 255 = bialy)
;     d7.b = kolor otoczki (np. 154 = cyjan, 190 = czerwony)
; ----------------------------------------------------------------------------
a3d_draw_beam_3d:
        movem.l d0-d7/a0-a3,-(sp)
        ; Rzutuj punkt 1 (x1, y1, z1) do kamery
        move.l  (a0),d0
        move.l  4(a0),d1
        move.l  8(a0),d2
        bsr.w   .ab_proj
        tst.w   d2
        ble.w   .ab_done
        move.w  d0,a3d_bx1
        move.w  d1,a3d_by1

        ; Rzutuj punkt 2 (x2, y2, z2) do kamery
        move.l  12(a0),d0
        move.l  16(a0),d1
        move.l  20(a0),d2
        bsr.w   .ab_proj
        tst.w   d2
        ble.w   .ab_done
        move.w  d0,a3d_bx2
        move.w  d1,a3d_by2

        ; TM-095: szybkie odrzucenie wiazki jesli oba konce sa po tej samej stronie poza ekranem
        move.w  a3d_bx1,d0
        move.w  a3d_bx2,d2
        cmp.w   #16,d0
        bge.s   .bc_x2
        cmp.w   #16,d2
        blt.w   .ab_done
.bc_x2: cmp.w   #623,d0
        ble.s   .bc_y1
        cmp.w   #623,d2
        bgt.w   .ab_done
.bc_y1: move.w  a3d_by1,d1
        move.w  a3d_by2,d3
        cmp.w   #12,d1
        bge.s   .bc_y2
        cmp.w   #12,d3
        blt.w   .ab_done
.bc_y2: cmp.w   #468,d1
        ble.s   .bc_ok
        cmp.w   #468,d3
        bgt.w   .ab_done
.bc_ok:

        ; Przytnij oba konce do ekranu [2..636] x [2..476], aby odcinki wykraczajace
        ; daleko poza ekran nie robily przerywanych linii z kropeczek!
        move.w  a3d_bx1,d0
        move.w  a3d_by1,d1
        move.w  a3d_bx2,d2
        move.w  a3d_by2,d3
        move.w  d2,d4
        sub.w   d0,d4                   ; dx
        move.w  d3,d5
        sub.w   d1,d5                   ; dy
        ; Przytnij p1.x i p2.x do [2..636]
        tst.w   d4
        beq.s   .cl_y
        ; p1.x < 2
        cmp.w   #2,d0
        bge.s   .c1xr
        moveq   #2,d6
        sub.w   d0,d6
        muls.w  d5,d6
        divs.w  d4,d6
        add.w   d6,d1
        moveq   #2,d0
.c1xr:  ; p1.x > 636
        cmp.w   #636,d0
        ble.s   .c2xl
        move.w  #636,d6
        sub.w   d0,d6
        muls.w  d5,d6
        divs.w  d4,d6
        add.w   d6,d1
        move.w  #636,d0
.c2xl:  ; p2.x < 2
        cmp.w   #2,d2
        bge.s   .c2xr
        moveq   #2,d6
        sub.w   d2,d6
        muls.w  d5,d6
        divs.w  d4,d6
        add.w   d6,d3
        moveq   #2,d2
.c2xr:  ; p2.x > 636
        cmp.w   #636,d2
        ble.s   .cl_y
        move.w  #636,d6
        sub.w   d2,d6
        muls.w  d5,d6
        divs.w  d4,d6
        add.w   d6,d3
        move.w  #636,d2
.cl_y:
        ; Przelicz dx, dy i przytnij p1.y, p2.y do [2..476]
        move.w  d2,d4
        sub.w   d0,d4
        move.w  d3,d5
        sub.w   d1,d5
        tst.w   d5
        beq.s   .cl_dn
        ; p1.y < 2
        cmp.w   #2,d1
        bge.s   .c1yb
        moveq   #2,d6
        sub.w   d1,d6
        muls.w  d4,d6
        divs.w  d5,d6
        add.w   d6,d0
        moveq   #2,d1
.c1yb:  ; p1.y > 476
        cmp.w   #476,d1
        ble.s   .c2yt
        move.w  #476,d6
        sub.w   d1,d6
        muls.w  d4,d6
        divs.w  d5,d6
        add.w   d6,d0
        move.w  #476,d1
.c2yt:  ; p2.y < 2
        cmp.w   #2,d3
        bge.s   .c2yb
        moveq   #2,d6
        sub.w   d3,d6
        muls.w  d4,d6
        divs.w  d5,d6
        add.w   d6,d2
        moveq   #2,d3
.c2yb:  ; p2.y > 476
        cmp.w   #476,d3
        ble.s   .cl_dn
        move.w  #476,d6
        sub.w   d3,d6
        muls.w  d4,d6
        divs.w  d5,d6
        add.w   d6,d2
        move.w  #476,d3
.cl_dn:
        ; Odzyskaj d6 = kolor rdzenia, d7 = kolor otoczki ze stosu przed rasteryzacja!
        move.l  24(sp),d6               ; d6 na stosie jest w offset 24 (d0..d7 = 8*4=32 B)
        move.l  28(sp),d7
        ; Prosty rasteryzer linii z krokiem <= 2 px (zero kropeczek!)
        move.w  d2,d4
        sub.w   d0,d4                   ; dx
        move.w  d3,d5
        sub.w   d1,d5                   ; dy
        lea     chunky_buf,a1
        move.w  d4,d2
        bpl.s   .adx
        neg.w   d2
.adx:   move.w  d5,d3
        bpl.s   .ady
        neg.w   d3
.ady:   cmp.w   d3,d2
        bge.s   .amax
        move.w  d3,d2                   ; d2 = max(|dx|, |dy|) <= 636
.amax:  lsr.w   #1,d2                   ; 1 krok co 2 px (rdzen 2x2 jest w 100% ciagly!)
        cmp.w   #16,d2
        bge.s   .amin
        moveq   #16,d2
.amin:  cmp.w   #320,d2
        ble.s   .amok
        move.w  #320,d2
.amok:  move.w  d2,d3
        addq.w  #1,d3                   ; d3 = liczba krokow (17..321)
        ext.l   d4
        asl.l   #8,d4
        divs.l  d3,d4
        ext.l   d5
        asl.l   #8,d5
        divs.l  d3,d5
        ext.l   d0
        asl.l   #8,d0
        ext.l   d1
        asl.l   #8,d1
.ab_lp:
        move.l  d0,d3
        asr.l   #8,d3                   ; sx
        cmp.w   #2,d3
        blt.w   .ab_nx
        cmp.w   #636,d3
        bgt.w   .ab_nx
        move.l  d1,-(sp)
        asr.l   #8,d1                   ; sy
        cmp.w   #2,d1
        blt.s   .ab_ny
        cmp.w   #476,d1
        bgt.s   .ab_ny
        ext.l   d3
        and.l   #$ffff,d1
        lsl.l   #7,d1                   ; sy * 128
        add.l   d1,d3                   ; sx + sy*128
        lsl.l   #2,d1                   ; sy * 512
        add.l   d3,d1                   ; sx + sy*640 (zero mulu.w #640!)
        ; Smukla wiazka mysliwca (a3d_beam_thin != 0) lub gruba salwa CAPITAL (4x4)
        tst.b   a3d_beam_thin
        beq.s   .ab_thick
        move.b  d7,-640(a1,d1.l)
        move.b  d7,-1(a1,d1.l)
        move.b  d6,(a1,d1.l)
        move.b  d7,1(a1,d1.l)
        move.b  d7,640(a1,d1.l)
        bra.s   .ab_ny
.ab_thick:
        move.b  d7,-640(a1,d1.l)
        move.b  d7,-639(a1,d1.l)
        move.b  d7,-1(a1,d1.l)
        move.b  d6,(a1,d1.l)
        move.b  d6,1(a1,d1.l)
        move.b  d7,2(a1,d1.l)
        move.b  d7,639(a1,d1.l)
        move.b  d6,640(a1,d1.l)
        move.b  d6,641(a1,d1.l)
        move.b  d7,642(a1,d1.l)
        move.b  d7,1280(a1,d1.l)
        move.b  d7,1281(a1,d1.l)
.ab_ny: move.l  (sp)+,d1
.ab_nx: add.l   d4,d0
        add.l   d5,d1
        dbf     d2,.ab_lp
.ab_done:
        movem.l (sp)+,d0-d7/a0-a3
        rts

; Rzut punktu swiata (d0.l, d1.l, d2.l << 14) -> (d0.w=sx, d1.w=sy, d2.w=rz)
.ab_proj:
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  12(a2),d3
        move.w  d1,d4
        muls.w  14(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  16(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; d3 = rz
        cmp.w   #A3D_Z_NEAR,d3
        bge.s   .ap_ok
        moveq   #0,d2
        rts
.ap_ok:
        move.w  d0,d4
        muls.w  (a2),d4
        move.w  d1,d5
        muls.w  2(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  4(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; rx

        muls.w  6(a2),d0
        muls.w  8(a2),d1
        add.l   d1,d0
        muls.w  10(a2),d2
        add.l   d2,d0
        asr.l   #8,d0                   ; ry

        move.w  d3,d2                   ; d2 = rz
        ext.l   d3
        ext.l   d4
        asl.l   #8,d4
        divs.l  d3,d4
        asl.l   #1,d4
        add.w   #320,d4                 ; sx

        ext.l   d0
        asl.l   #8,d0
        divs.l  d3,d0
        asl.l   #1,d0
        neg.w   d0
        add.w   #240,d0                 ; sy
        move.w  d0,d1
        move.w  d4,d0
        rts

        section aura_bss,data_p
        even
a3d_bx1:        ds.w 1
a3d_by1:        ds.w 1
a3d_bx2:        ds.w 1
a3d_by2:        ds.w 1
a3d_beam_thin:  ds.b 1
        even
        section code,code
