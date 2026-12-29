        section code,code
; ============================================================================
; aura3d_worm.i - Proceduralny "robaczek" UMF_WORM na chunky_buf (640x480 AGA)
;   Zgodny z opcode 6 (UMF_WORM) z amiga1200-vector-engine (docs/CODECS.md)
;   * Przycina do zunifikowanego viewportu a3d_clip_ymin..a3d_clip_ymax!
;   * 100% JIT-clean (zero zmiennych zapisywalnych w section code!)
;
; Struktura pakietu (14 bajtow, jak w UMF2):
;   +0.w  color  (0..255 indeks koloru w aga_pal256)
;   +2.w  x      (poczatkowe X)
;   +4.w  y      (poczatkowe Y)
;   +6.w  dx     (krok X)
;   +8.w  dy     (krok Y)
;   +10.w steps  (liczba krokow)
;   +12.w size   (bok kwadratu w pikselach, min 1)
;
; Wejscie: a0 = wskaznik na pakiet 14 B (lub a3d_worm_list_run dla listy!)
; ============================================================================
a3d_worm_run:
        movem.l d0-d7/a0-a2,-(sp)
        move.w  (a0)+,d6                ; kolor
        move.w  (a0)+,d0                ; x
        move.w  (a0)+,d1                ; y
        move.w  (a0)+,d2                ; dx
        move.w  (a0)+,d3                ; dy
        move.w  (a0)+,d7                ; steps
        ble.s   .aw_dn
        move.w  (a0)+,d4                ; size
        bgt.s   .aw_sz_ok
        moveq   #1,d4
.aw_sz_ok:
        subq.w  #1,d7                   ; dbf counter
        lea     chunky_buf,a1
.aw_step:
        ; Sprawdz czy punkt w aktywnym oknie sceny (a3d_clip_ymin..a3d_clip_ymax)
        move.w  d1,d5
        cmp.w   a3d_clip_ymin,d5
        blt.s   .aw_nx
        cmp.w   a3d_clip_ymax,d5
        bgt.s   .aw_nx
        cmp.w   #0,d0
        blt.s   .aw_nx
        cmp.w   #639,d0
        bgt.s   .aw_nx

        ; Rysuj kwadrat size x size (bezpiecznie przyciety na prawej/dolnej krawedzi)
        movem.l d0-d1/d4-d5/a1,-(sp)
        mulu.w  #640,d5
        add.l   d5,a1
        add.w   d0,a1
        move.w  d4,d5
        subq.w  #1,d5                   ; rows - 1
.aw_row:
        cmp.w   a3d_clip_ymax,d1
        bgt.s   .aw_end_sq
        move.l  a1,a2
        move.w  d0,-(sp)
        move.w  d4,-(sp)
.aw_col:
        cmp.w   #639,d0
        bgt.s   .aw_end_c
        move.b  d6,(a2)+
        addq.w  #1,d0
        subq.w  #1,(sp)
        bgt.s   .aw_col
.aw_end_c:
        addq.l  #2,sp
        move.w  (sp)+,d0
        lea     640(a1),a1
        addq.w  #1,d1
        dbf     d5,.aw_row
.aw_end_sq:
        movem.l (sp)+,d0-d1/d4-d5/a1
.aw_nx:
        add.w   d2,d0
        add.w   d3,d1
        dbf     d7,.aw_step
.aw_dn:
        movem.l (sp)+,d0-d7/a0-a2
        rts

; ----------------------------------------------------------------------------
; a3d_worm_list_run: wykonuje caly strumien pakietow UMF_WORM (koniec: color < 0)
; Wejscie: a0 = wskaznik na liste pakietow (14 B kazdy, terminator: dc.w -1)
; ----------------------------------------------------------------------------
a3d_worm_list_run:
        movem.l a0,-(sp)
.awl_lp:
        tst.w   (a0)
        bmi.s   .awl_dn
        bsr.w   a3d_worm_run
        lea     14(a0),a0
        bra.s   .awl_lp
.awl_dn:
        movem.l (sp)+,a0
        rts
