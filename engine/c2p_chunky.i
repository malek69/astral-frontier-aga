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
        move.l  draw_bpl1,a1
        move.l  draw_bpl2,a2
        move.l  draw_bpl3,a3
        move.l  draw_bpl4,a4
        move.l  a1,d0
        add.l   #BM_PLANE_SZ,d0
        move.l  d0,c2p_end              ; koniec BPL1 (9600 * 4 = 38400 bajtow)
c2p_common_body:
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

        ; Zapis 8 bitplanow do Chip RAM (zero odczytu/zapisu c2p_p5..p8 i c2p_cnt!)
        move.l  #BM_PLANE_SZ*4,a6       ; BPL5..8 = BPL1..4 + 153600 B
        move.l  d4,(a1,a6.l)            ; BPL5
        move.l  d5,(a2,a6.l)            ; BPL6
        move.l  d6,(a3,a6.l)            ; BPL7
        move.l  a5,(a4,a6.l)            ; BPL8
        move.l  d0,(a1)+                ; BPL1
        move.l  d1,(a2)+                ; BPL2
        move.l  d2,(a3)+                ; BPL3
        move.l  d3,(a4)+                ; BPL4

        cmpa.l  c2p_end,a1
        bne.w   .c2p_lp

        movem.l (sp)+,d0-d7/a0-a6
        rts

c2p_160x128_to_aga:
        bsr.w   c2p_640x480_to_aga
        move.b  #1,swap_ready
        rts

; Podzielony C2P dla trybu gry z odcietym HUD-em (y=0..415 co klatke, y=416..479 co 2 pary klatek)
; Gdy a3d_win_scale > 0 i c2p_hud_now == 0 -> przekieruj do dynamicznego c2p_win_range_to_aga!
c2p_hud_split_to_aga:
        tst.b   c2p_hud_now             ; wyliczone na poczatku fs2_draw_cockpit_hud!
        bne.s   .c2p_sp_full
        tst.w   a3d_win_scale
        bne.s   c2p_win_range_to_aga
.c2p_sp_full:
        movem.l d0-d7/a0-a6,-(sp)
        lea     chunky_buf,a0
        move.l  draw_bpl1,a1
        move.l  draw_bpl2,a2
        move.l  draw_bpl3,a3
        move.l  draw_bpl4,a4
        move.l  a1,d0
        add.l   #33280,d0               ; domyslnie: tylko y=0..415 (80 * 416 = 33280 B)
        tst.b   c2p_hud_now
        beq.s   .c2p_sp_go
        add.l   #5120,d0                ; + y=416..479 (80 * 64 = 5120 B -> razem 38400 B)
.c2p_sp_go:
        move.l  d0,c2p_end
        move.b  #1,swap_ready
        bra.w   c2p_common_body

; Dynamiczny C2P ograniczony do aktywnego okna 3D (a3d_clip_ymin-1 .. a3d_clip_ymax+1)
; Dzieki temu zmniejszenie okna (+/-) realnie przyspiesza i podnosi FPS!
c2p_win_range_to_aga:
        movem.l d0-d7/a0-a6,-(sp)
        move.w  a3d_clip_ymin,d1
        subq.w  #1,d1
        bpl.s   .c2w_y0
        moveq   #0,d1
.c2w_y0:move.w  a3d_clip_ymax,d2
        addq.w  #1,d2
        cmp.w   #479,d2
        ble.s   .c2w_y1
        move.w  #479,d2
.c2w_y1:bra.s   c2p_band_body

; Dirty-band C2P: przerabia tylko poziomy pas linii d1.w .. d2.w (wlacznie)
; Inspiracja amiga-50fps: zero mielenia statycznych belek HUD w Chip RAM!
c2p_band_to_aga:
        movem.l d0-d7/a0-a6,-(sp)
c2p_band_body:
        sub.w   d1,d2
        addq.w  #1,d2                   ; liczba linii do konwersji
        ble.s   .c2b_ret
        move.w  d1,d0
        mulu.w  #640,d0
        lea     chunky_buf,a0
        add.l   d0,a0
        move.w  d1,d0
        mulu.w  #80,d0
        move.l  draw_bpl1,a1
        move.l  draw_bpl2,a2
        move.l  draw_bpl3,a3
        move.l  draw_bpl4,a4
        add.l   d0,a1
        add.l   d0,a2
        add.l   d0,a3
        add.l   d0,a4
        mulu.w  #80,d2
        move.l  a1,d0
        add.l   d2,d0
        move.l  d0,c2p_end
        move.b  #1,swap_ready
        bra.w   c2p_common_body
.c2b_ret:
        movem.l (sp)+,d0-d7/a0-a6
        rts

        section aura_bss,bss_p
        even
c2p_end:ds.l    1
c2p_hud_cnt: ds.b 1
c2p_hud_now: ds.b 1
        even
        section code,code
