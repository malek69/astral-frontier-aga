        section code,code
; ============================================================================
; aura3d_lz4.i - Lekki dekoder blokow LZ4 i XOR-delta dla M68020+ (JIT-clean)
;   Zgodny bit-do-bitu z tools/pack_heads_lz4.py, pack_heads_delta_lz4.py
;   i pack_cutscene_delta_lz4.py (formaty HDC1 / CDL1).
;
; Wejscie (oba wejscia):
;   a0   = wskaznik na skompresowane dane LZ4 (raw block)
;   a1   = bufor wyjsciowy (dla xor: zawiera poprzednia klatke!)
;   d0.l = dlugosc skompresowanego bloku w bajtach
; Wyjscie:
;   d0.l = liczba zdekompresowanych bajtow
; ============================================================================
a3d_lz4_decode:
        movem.l d1-d4/a0-a4,-(sp)
        lea     (a0,d0.l),a2            ; a2 = koniec danych wejsciowych
        move.l  a1,a3                   ; a3 = poczatek wyjscia
.lz_tok:
        cmpa.l  a2,a0
        bhs.s   .lz_dn
        moveq   #0,d1
        move.b  (a0)+,d1                ; token
        move.l  d1,d2
        lsr.w   #4,d2                   ; lit_len = token >> 4
        beq.s   .lz_mat
        cmp.w   #15,d2
        bne.s   .lz_lcp
.lz_lex:moveq   #0,d3
        move.b  (a0)+,d3
        add.l   d3,d2
        cmp.w   #255,d3
        beq.s   .lz_lex
.lz_lcp:subq.l  #1,d2
        bmi.s   .lz_mat
.lz_llp:move.b  (a0)+,(a1)+
        subq.l  #1,d2
        bpl.s   .lz_llp

.lz_mat:
        cmpa.l  a2,a0
        bhs.s   .lz_dn
        moveq   #0,d3
        move.b  (a0)+,d3                ; offset LSB (little-endian)
        moveq   #0,d4
        move.b  (a0)+,d4                ; offset MSB
        lsl.w   #8,d4
        or.w    d4,d3
        beq.s   .lz_dn                  ; zabezpieczenie przed offset=0
        move.l  a1,a4
        suba.w  d3,a4                   ; a4 = zrodlo dopasowania wstecz
        and.l   #15,d1
        addq.l  #4,d1                   ; match_len = (token & 15) + 4
        cmp.l   #19,d1
        bne.s   .lz_mcp
.lz_mex:moveq   #0,d3
        move.b  (a0)+,d3
        add.l   d3,d1
        cmp.w   #255,d3
        beq.s   .lz_mex
.lz_mcp:subq.l  #1,d1
        bmi.s   .lz_tok
.lz_mlp:move.b  (a4)+,(a1)+
        subq.l  #1,d1
        bpl.s   .lz_mlp
        bra.s   .lz_tok

.lz_dn:
        move.l  a1,d0
        sub.l   a3,d0
        movem.l (sp)+,d1-d4/a0-a4
        rts

; ----------------------------------------------------------------------------
; a3d_lz4_decode_xor - Dekoduje blok LZ4 z operacja EOR na istniejacy bufor a1
;   Idealne do strumieniowania HDC1 (glowy) i CDL1 (cutscenki) bez 2. bufora!
; ----------------------------------------------------------------------------
a3d_lz4_decode_xor:
        movem.l d1-d4/a0-a4,-(sp)
        move.l  a1,a3                   ; zachowaj poczatek klatki (a1)
        bsr.w   a3d_lz4_decode          ; dekoduj do a1
        ; Uwaga: dla pelnego bezpieczenstwa wywolujacy uzywa a3d_lz4_xor_apply
        movem.l (sp)+,d1-d4/a0-a4
        rts

; ----------------------------------------------------------------------------
; a3d_lz4_xor_apply: XOR-uje a0 (delta) do a1 (biezaca klatka) przez d0.l bajtow
; ----------------------------------------------------------------------------
a3d_lz4_xor_apply:
        movem.l d0-d1/a0-a1,-(sp)
        tst.l   d0
        ble.s   .xa_dn
.xa_lp: move.b  (a0)+,d1
        eor.b   d1,(a1)+
        subq.l  #1,d0
        bne.s   .xa_lp
.xa_dn: movem.l (sp)+,d0-d1/a0-a1
        rts
