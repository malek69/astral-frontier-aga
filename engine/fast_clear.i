; ============================================================================
; fast_clear.i - Błyskawiczne czyszczenie 640x480 (307200B chunky + 614400B Z)
; ============================================================================
clear_chunky:
    movem.l d0-d7/a0-a1,-(sp)
    lea     chunky_buf+307200,a0
    moveq   #0,d0
    moveq   #0,d1
    moveq   #0,d2
    moveq   #0,d3
    moveq   #0,d4
    moveq   #0,d5
    moveq   #0,d6
    moveq   #0,d7
    move.w  #480-1,a1               ; 480 * 640 bajtow = 307200 bajtow! (unroll 20x)
.cc_lp:
    REPT 20
    movem.l d0-d7,-(a0)             ; d0..d7 pozostaja zawsze rowne 0!
    ENDR
    subq.w  #1,a1
    cmpa.w  #-1,a1
    bne.s   .cc_lp
    movem.l (sp)+,d0-d7/a0-a1
    rts

clear_zbuffer_v2:
    movem.l d0-d7/a0-a1,-(sp)
    lea     zbuf_3d+614400,a0
    move.l  #$7fff7fff,d0
    move.l  d0,d1
    move.l  d0,d2
    move.l  d0,d3
    move.l  d0,d4
    move.l  d0,d5
    move.l  d0,d6
    move.l  d0,d7
    move.w  #960-1,a1               ; 960 * 640 bajtow = 614400 bajtow! (unroll 20x)
.cz_lp:
    REPT 20
    movem.l d0-d7,-(a0)             ; d0..d7 pozostaja zawsze rowne $7fff7fff!
    ENDR
    subq.w  #1,a1
    cmpa.w  #-1,a1
    bne.s   .cz_lp
    movem.l (sp)+,d0-d7/a0-a1
    rts
