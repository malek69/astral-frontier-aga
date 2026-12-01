; ============================================================================
; AETHER FALCON: VANGUARD - Silnik scen wektorowych N-gon (16.16 + move.l)
; Styl: Another World / Delphine Software (Amiga 1200 AGA 256 kolorow)
; ============================================================================
        section code,code

; ----------------------------------------------------------------------------
; af_aw_fill_ngon
; Wypelnia dowolny wielokat wypukly N-gon (3..16 wierzcholkow) wachlarzem
; Wejscie: a0 -> [count.w, x0.w, y0.w, x1.w, y1.w, ...], d6.b = indeks koloru
; ----------------------------------------------------------------------------
        cnop    0,4
af_aw_fill_ngon:
        movem.l d0-d7/a0-a1,-(sp)
        move.w  (a0)+,d7                ; liczba wierzcholkow N
        subq.w  #3,d7                   ; liczba trojkatow = N - 2
        blt.s   .ng_done
        move.w  (a0)+,d0                ; x0 (wierzcholek kotwicy wachlarza)
        move.w  (a0)+,d1                ; y0
        move.l  a0,a1
.ng_lp: move.w  (a1),d2                 ; xi
        move.w  2(a1),d3                ; yi
        move.w  4(a1),d4                ; x(i+1)
        move.w  6(a1),d5                ; y(i+1)
        bsr.s   af_aw_fill_tri
        addq.l  #4,a1
        dbf     d7,.ng_lp
.ng_done:
        movem.l (sp)+,d0-d7/a0-a1
        rts

; ----------------------------------------------------------------------------
; af_aw_fill_tri
; Szybki rasteryzer trojkatow 16.16 fixed-point z zapisem 32-bit move.l
; Wejscie: d0.w=x0, d1.w=y0, d2.w=x1, d3.w=y1, d4.w=x2, d5.w=y2, d6.b=kolor
; ----------------------------------------------------------------------------
        cnop    0,4
af_aw_fill_tri:
        movem.l d0-d7/a0-a4,-(sp)
        ; Sortowanie wierzcholkow wzgledem Y: y0 <= y1 <= y2
        cmp.w   d1,d3
        bge.s   .s01
        exg     d0,d2
        exg     d1,d3
.s01:   cmp.w   d3,d5
        bge.s   .s12
        exg     d2,d4
        exg     d3,d5
        cmp.w   d1,d3
        bge.s   .s12
        exg     d0,d2
        exg     d1,d3
.s12:   move.w  d5,d7
        sub.w   d1,d7                   ; total_dy = y2 - y0
        ble.w   .tri_done

        ; Zapisz posortowane (x0, y0, x1, y1, x2, y2) na stosie:
        ; [sp+0]=x0, [sp+2]=y0, [sp+4]=x1, [sp+6]=y1, [sp+8]=x2, [sp+10]=y2
        move.w  d5,-(sp)
        move.w  d4,-(sp)
        move.w  d3,-(sp)
        move.w  d2,-(sp)
        move.w  d1,-(sp)
        move.w  d0,-(sp)

        ; Rozszerz kolor d6.b na 32 bity (4 piksele naraz)
        and.l   #$ff,d6
        move.l  d6,d0
        lsl.w   #8,d0
        or.w    d0,d6
        move.w  d6,d0
        swap    d6
        move.w  d0,d6
        move.l  d6,a4                   ; a4 = 4x kolor

        lea     recip_table_32,a3
        cmp.w   #512,d7
        ble.s   .dy1
        move.w  #512,d7
.dy1:   move.l  (a3,d7.w*4),d0
        move.w  8(sp),d6
        sub.w   (sp),d6
        ext.l   d6
        muls.l  d0,d6

        move.w  (sp),d4
        swap    d4
        move.w  #$8000,d4               ; cur_x_long (d4.l)

        move.w  2(sp),d1                ; aktualny Y = y0
        lea     chunky_buf,a0
        move.w  d1,d7
        mulu.w  #320,d7
        add.l   d7,a0

        ; --- GORNA POLOWKA: y0 .. y1-1 ---
        move.w  6(sp),d7                ; y1
        sub.w   2(sp),d7                ; - y0
        ble.s   .do_bot

        cmp.w   #512,d7
        ble.s   .dy2
        move.w  #512,d7
.dy2:   move.l  (a3,d7.w*4),d2
        move.w  4(sp),d0
        sub.w   (sp),d0
        ext.l   d0
        muls.l  d2,d0

        move.w  (sp),d2                 ; x0
        swap    d2
        move.w  #$8000,d2               ; cur_x_short (d2.l)
        subq.w  #1,d7
.top_lp:
        bsr.s   .draw_span
        add.l   d6,d4
        add.l   d0,d2
        lea     320(a0),a0
        addq.w  #1,d1
        dbf     d7,.top_lp

.do_bot:
        ; --- DOLNA POLOWKA: y1 .. y2-1 ---
        move.w  10(sp),d7               ; y2
        sub.w   6(sp),d7                ; - y1
        ble.s   .tri_pop

        move.w  8(sp),d0                ; x2
        move.w  4(sp),d2                ; x1
        sub.w   d2,d0                   ; x2 - x1
        swap    d0
        clr.w   d0
        divs.l  d7,d0                   ; step_short_bot (d0.l)

        swap    d2
        move.w  #$8000,d2               ; cur_x_short (d2.l)
        subq.w  #1,d7
.bot_lp:
        bsr.s   .draw_span
        add.l   d6,d4
        add.l   d0,d2
        lea     320(a0),a0
        addq.w  #1,d1
        dbf     d7,.bot_lp

.tri_pop:
        lea     12(sp),sp
.tri_done:
        movem.l (sp)+,d0-d7/a0-a4
        rts

.draw_span:
        tst.w   d1
        blt.s   .sp_ret
        ifd FULL_RES
        cmp.w   #255,d1
        else
        cmp.w   #127,d1
        endif
        bgt.s   .sp_ret

        move.l  d4,d3
        swap    d3                      ; xl
        move.l  d2,d5
        swap    d5                      ; xr
        cmp.w   d3,d5
        bge.s   .sp_ord
        exg     d3,d5
.sp_ord:
        tst.w   d5
        blt.s   .sp_ret
        cmp.w   #319,d3
        bgt.s   .sp_ret
        tst.w   d3
        bge.s   .sp_cl
        moveq   #0,d3
.sp_cl:
        cmp.w   #319,d5
        ble.s   .sp_cr
        move.w  #319,d5
.sp_cr:
        lea     (a0,d3.w),a1
        sub.w   d3,d5                   ; szerokosc - 1
        move.l  a4,d3                   ; 4 bajty koloru
        move.w  d5,a2
        lsr.w   #2,d5
        beq.s   .sp_rem
        subq.w  #1,d5
.sp_l4:
        move.l  d3,(a1)+                ; szybki zapis 4 pikseli naraz
        dbf     d5,.sp_l4
.sp_rem:
        move.w  a2,d5
        and.w   #3,d5
.sp_l1:
        move.b  d3,(a1)+
        dbf     d5,.sp_l1
.sp_ret:
        rts

; ----------------------------------------------------------------------------
; ============================================================================
; af_play_eon_scene - Rotoskopowy odtwarzacz wielotonowych wielokatow Eon (TBL)
; Wejscie: a2 -> lista [color.w, count.w, x0.w, y0.w, ...], d4.w = dx, d5.w = dy
; ============================================================================
        cnop    0,4
af_play_eon_scene:
        movem.l d0-d7/a0-a2,-(sp)
.eon_lp:move.w  (a2)+,d6                ; kolor wielokata (-1 = koniec sceny)
        bmi.s   .eon_done
        move.w  (a2)+,d7                ; liczba wierzcholkow N
        lea     af_dyn_poly,a0
        move.w  d7,(a0)+
        subq.w  #1,d7
.eon_v: move.w  (a2)+,d0
        add.w   d4,d0
        move.w  d0,(a0)+
        move.w  (a2)+,d1
        add.w   d5,d1
        ifnd FULL_RES
        asr.w   #1,d1
        endif
        move.w  d1,(a0)+
        dbf     d7,.eon_v
        lea     af_dyn_poly,a0
        bsr.w   af_aw_fill_ngon
        bra.s   .eon_lp
.eon_done:
        movem.l (sp)+,d0-d7/a0-a2
        rts

; ----------------------------------------------------------------------------
; 