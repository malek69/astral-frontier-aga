        section code,code
; ============================================================================
; aura3d_lz4.i - Błyskawiczny dekompresor blokowy LZ4 (port z UNI_PLAY)
;   Zrodlo: amiga1200-vector-engine/tools/demo_640p_src/uni_player.s
;   Zgodny z formatami: V64L / V64Q / V64G / R32L oraz pakowanymi zasobami
;   100% JIT-clean (zero zmiennych zapisywalnych w section code!)
;
; Wejscie:
;   a0 = zrodlo (skompresowany blok LZ4)
;   a1 = cel (bufor wyjsciowy)
;   d1.l = dlugosc skompresowanego bloku (w bajtach)
; ============================================================================
a3d_lz4_decompress:
        movem.l d0-d3/a0-a3,-(sp)
        lea     (a0,d1.l),a2
.tok:   cmp.l   a2,a0
        bhs.s   .dn
        moveq   #0,d0
        move.b  (a0)+,d0
        move.l  d0,d2
        lsr.w   #4,d2
        beq.s   .mat
        cmp.w   #15,d2
        bne.s   .lcp
.ll:    moveq   #0,d3
        move.b  (a0)+,d3
        add.l   d3,d2
        cmp.b   #255,d3
        beq.s   .ll
.lcp:   subq.l  #1,d2
.l1:    move.b  (a0)+,(a1)+
        subq.l  #1,d2
        bpl.s   .l1
.mat:   cmp.l   a2,a0
        bhs.s   .dn
        moveq   #0,d3
        move.b  (a0)+,d3
        moveq   #0,d2
        move.b  (a0)+,d2
        lsl.w   #8,d2
        or.w    d2,d3
        move.l  a1,a3
        sub.l   d3,a3
        moveq   #15,d2
        and.l   d0,d2
        cmp.w   #15,d2
        bne.s   .m4
.ml:    moveq   #0,d3
        move.b  (a0)+,d3
        add.l   d3,d2
        cmp.b   #255,d3
        beq.s   .ml
.m4:    addq.l  #3,d2
.m1:    move.b  (a3)+,(a1)+
        subq.l  #1,d2
        bpl.s   .m1
        bra.s   .tok
.dn:    movem.l (sp)+,d0-d3/a0-a3
        rts
