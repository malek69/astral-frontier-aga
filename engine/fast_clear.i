; ============================================================================
; fast_clear.i - Błyskawiczne czyszczenie 640x480 (307200B chunky + 614400B Z)
; ============================================================================
clear_chunky:
    movem.l d0-d7/a0-a5,-(sp)
    lea     chunky_buf+307200,a0
    moveq   #0,d0
    moveq   #0,d1
    moveq   #0,d2
    moveq   #0,d3
    moveq   #0,d4
    moveq   #0,d5
    moveq   #0,d6
    moveq   #0,d7
    move.l  d0,a2
    move.l  d0,a3
    move.l  d0,a4
    move.l  d0,a5
    move.w  #320-1,a1               ; 320 * 20 * 48 B = 307200 B! (12 reg movem.l)
.cc_lp:
    REPT 20
    movem.l d0-d7/a2-a5,-(a0)
    ENDR
    subq.w  #1,a1
    cmpa.w  #-1,a1
    bne.s   .cc_lp
    movem.l (sp)+,d0-d7/a0-a5
    rts

clear_zbuffer_v2:
    movem.l d0-d7/a0-a5,-(sp)
    lea     zbuf_3d+614400,a0
    move.l  #$7fff7fff,d0
    move.l  d0,d1
    move.l  d0,d2
    move.l  d0,d3
    move.l  d0,d4
    move.l  d0,d5
    move.l  d0,d6
    move.l  d0,d7
    move.l  d0,a2
    move.l  d0,a3
    move.l  d0,a4
    move.l  d0,a5
    move.w  #640-1,a1               ; 640 * 20 * 48 B = 614400 B! (12 reg movem.l)
.cz_lp:
    REPT 20
    movem.l d0-d7/a2-a5,-(a0)
    ENDR
    subq.w  #1,a1
    cmpa.w  #-1,a1
    bne.s   .cz_lp
    movem.l (sp)+,d0-d7/a0-a5
    rts

; Szybkie czyszczenie Z-bufora TYLKO dla aktywnego okna 3D (a3d_clip_ymin..a3d_clip_ymax!)
; Przy mniejszym oknie (- / + jak Doom/Wolf) czysci nawet 2x mniej pamieci!
clear_zbuffer_hud:
    movem.l d0-d7/a0-a5,-(sp)
    move.w  a3d_clip_ymin,d1
    move.w  a3d_clip_ymax,d2
    sub.w   d1,d2                   ; liczba linii - 1
    bmi.w   .czh_dn
    move.w  a3d_clip_ymax,d0
    addq.w  #1,d0
    mulu.w  #1280,d0
    lea     zbuf_3d,a0
    add.l   d0,a0                   ; koniec aktywnego okna 3D
    move.l  #$7fff7fff,d0
    move.l  d0,d1
    move.l  d0,d3
    move.l  d0,d4
    move.l  d0,d5
    move.l  d0,d6
    move.l  d0,d7
    move.w  d2,a1                   ; liczba linii - 1
    move.l  d0,d2
    move.l  d0,a2
    move.l  d0,a3
    move.l  d0,a4
    move.l  d0,a5
.czh_lp:
    REPT 26                         ; 26 * 48 = 1248 B
    movem.l d0-d7/a2-a5,-(a0)
    ENDR
    movem.l d0-d7,-(a0)             ; + 32 B = 1280 B / linie!
    subq.w  #1,a1
    cmpa.w  #-1,a1
    bne.s   .czh_lp
.czh_dn:
    movem.l (sp)+,d0-d7/a0-a5
    rts
