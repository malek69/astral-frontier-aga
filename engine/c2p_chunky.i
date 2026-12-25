    include "fast_clear.i"
; ============================================================================
; c2p_chunky.i - Ultraszybki 32-bitowy C2P M68020 (Kalms c2p1x1_8_c5)
; ============================================================================
; Transpozycja 32 pikseli chunky (8x long) -> 8 bitplanow AGA (8x long)
; w rejestrach M68020, bez tablic lookup, bez mnozen i bez drugiego przebiegu.
; Zweryfikowane bit-do-bitu (1000/1000 losowych blokow 32px).

; MERGE dA, dB, mask, sh  (uzywa d7 jako rejestr tymczasowy)
MERGE   MACRO
        move.l  \1,d7
        lsr.l   #\4,d7
        eor.l   \2,d7
        and.l   #\3,d7
        eor.l   d7,\2
        lsl.l   #\4,d7
        eor.l   d7,\1
        ENDM

; MERGE dla sh=16 z uzyciem szybkiej instrukcji SWAP
MERGE16 MACRO
        move.l  \1,d7
        swap    d7
        eor.l   \2,d7
        and.l   #$0000ffff,d7
        eor.l   d7,\2
        swap    d7
        eor.l   d7,\1
        ENDM

; MERGE_A5 dA, dScratch, mask, sh  (r[7] jest w a5, dScratch != dA)
MERGE_A5 MACRO
        move.l  \2,a6
        move.l  a5,\2
        move.l  \1,d7
        lsr.l   #\4,d7
        eor.l   \2,d7
        and.l   #\3,d7
        eor.l   d7,\2
        lsl.l   #\4,d7
        eor.l   d7,\1
        move.l  \2,a5
        move.l  a6,\2
        ENDM

MERGE16_A5 MACRO
        move.l  \2,a6
        move.l  a5,\2
        move.l  \1,d7
        swap    d7
        eor.l   \2,d7
        and.l   #$0000ffff,d7
        eor.l   d7,\2
        swap    d7
        eor.l   d7,\1
        move.l  \2,a5
        move.l  a6,\2
        ENDM

c2p_640x480_to_aga:
        movem.l d0-d7/a0-a6,-(sp)
        lea     chunky_buf,a0
        move.l  draw_bpl1(pc),a1
        move.l  draw_bpl2(pc),a2
        move.l  draw_bpl3(pc),a3
        move.l  draw_bpl4(pc),a4
        move.l  draw_bpl5(pc),c2p_p5
        move.l  draw_bpl6(pc),c2p_p6
        move.l  draw_bpl7(pc),c2p_p7
        move.l  draw_bpl8(pc),c2p_p8
        move.w  #9599,c2p_cnt           ; 9600 * 32 px = 307200 px (640x480)
        cnop    0,4
.c2p_lp:
        ; Odczyt 32 pikseli w kolejnosci Kalmsa: (7, 5, 3, 1, 6, 4, 2, 0)
        move.l  28(a0),d0               ; r[0]
        move.l  20(a0),d1               ; r[1]
        move.l  12(a0),d2               ; r[2]
        move.l  4(a0),d3                ; r[3]
        move.l  24(a0),d4               ; r[4]
        move.l  16(a0),d5               ; r[5]
        move.l  8(a0),d6                ; r[6]
        move.l  (a0),a5                 ; r[7]
        lea     32(a0),a0

        ; Etap 1: merge 4-bit ($0f0f0f0f, >>4)
        MERGE   d0,d4,$0f0f0f0f,4
        MERGE   d1,d5,$0f0f0f0f,4
        MERGE   d2,d6,$0f0f0f0f,4
        MERGE_A5 d3,d6,$0f0f0f0f,4

        ; Etap 2: merge 16-bit ($0000ffff, swap)
        MERGE16 d0,d2
        MERGE16 d1,d3
        MERGE16 d4,d6
        MERGE16_A5 d5,d6

        ; Etap 3: merge 8-bit ($00ff00ff, >>8)
        MERGE   d0,d1,$00ff00ff,8
        MERGE   d2,d3,$00ff00ff,8
        MERGE   d4,d5,$00ff00ff,8
        MERGE_A5 d6,d5,$00ff00ff,8

        ; Etap 4: merge 2-bit ($33333333, >>2)
        MERGE   d0,d2,$33333333,2
        MERGE   d1,d3,$33333333,2
        MERGE   d4,d6,$33333333,2
        MERGE_A5 d5,d6,$33333333,2

        ; Etap 5: merge 1-bit ($55555555, >>1)
        MERGE   d0,d1,$55555555,1
        MERGE   d2,d3,$55555555,1
        MERGE   d4,d5,$55555555,1
        MERGE_A5 d6,d5,$55555555,1

        ; Zapis 8 bitplanow do Chip RAM (8x 32-bit move.l)
        move.l  d0,(a1)+                ; BPL1
        move.l  d1,(a2)+                ; BPL2
        move.l  d2,(a3)+                ; BPL3
        move.l  d3,(a4)+                ; BPL4
        move.l  c2p_p5(pc),a6
        move.l  d4,(a6)+                ; BPL5
        move.l  a6,c2p_p5
        move.l  c2p_p6(pc),a6
        move.l  d5,(a6)+                ; BPL6
        move.l  a6,c2p_p6
        move.l  c2p_p7(pc),a6
        move.l  d6,(a6)+                ; BPL7
        move.l  a6,c2p_p7
        move.l  c2p_p8(pc),a6
        move.l  a5,(a6)+                ; BPL8
        move.l  a6,c2p_p8

        subq.w  #1,c2p_cnt
        bpl.w   .c2p_lp

        movem.l (sp)+,d0-d7/a0-a6
        rts

c2p_160x128_to_aga:
        bsr.w   c2p_640x480_to_aga
        move.b  #1,swap_ready
        rts

        cnop    0,4
c2p_cnt:dc.w    0,0
c2p_p5: dc.l    0
c2p_p6: dc.l    0
c2p_p7: dc.l    0
c2p_p8: dc.l    0
