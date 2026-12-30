        section code,code
; ============================================================================
; aura3d_adpcm.i - Lekki dekoder IMA ADPCM 4:1 dla M68020+ (JIT-clean)
;   Zgodny bit-do-bitu z tools/pack_audio_adpcm.py (format ADP1).
;   Dekoduje 4-bitowe probki (8 KB/s) -> 16-bit signed PCM BE (32 KB/s)
;   prosto dla 14-bitowego miksera Pauli (engine/paula_mixer.i).
;
; Wejscie:
;   a0   = wskaznik na spakowane bajty ADPCM (2 probki / bajt, najpierw wyzszy nibble)
;   a1   = bufor wyjsciowy 16-bit signed PCM BE (rozmiar >= d0 * 2)
;   d0.l = liczba probek do zdekodowania
; ============================================================================
a3d_adpcm_decode:
        movem.l d0-d7/a0-a3,-(sp)
        tst.l   d0
        ble.w   .ad_dn
        move.l  d0,d7                   ; pozostala liczba probek
        moveq   #0,d4                   ; predictor (signed 16-bit w d4.l)
        moveq   #0,d5                   ; index (0..88)
        lea     a3d_ima_step_tbl(pc),a2
        lea     a3d_ima_idx_tbl(pc),a3
.ad_byte:
        move.b  (a0)+,d6
        ; Wyzszy nibble
        move.w  d6,d0
        lsr.w   #4,d0
        and.w   #$000f,d0
        bsr.s   .ad_one
        subq.l  #1,d7
        beq.s   .ad_dn
        ; Nizszy nibble
        move.w  d6,d0
        and.w   #$000f,d0
        bsr.s   .ad_one
        subq.l  #1,d7
        bne.s   .ad_byte
.ad_dn:
        movem.l (sp)+,d0-d7/a0-a3
        rts

; Wewnetrzna: d0.w = nibble (0..15), a2 = step_tbl, a3 = idx_tbl, d4 = pred, d5 = idx
.ad_one:
        move.w  (a2,d5.w*2),d1          ; step
        move.w  d1,d2
        lsr.w   #3,d2                   ; vpdiff = step >> 3
        btst    #2,d0
        beq.s   .ao_b1
        add.w   d1,d2
.ao_b1: move.w  d1,d3
        lsr.w   #1,d3
        btst    #1,d0
        beq.s   .ao_b0
        add.w   d3,d2
.ao_b0: lsr.w   #1,d3
        btst    #0,d0
        beq.s   .ao_sn
        add.w   d3,d2
.ao_sn: ext.l   d2
        btst    #3,d0
        beq.s   .ao_pos
        sub.l   d2,d4
        bra.s   .ao_sat
.ao_pos:add.l   d2,d4
.ao_sat:cmp.l   #32767,d4
        ble.s   .ao_lo
        move.l  #32767,d4
        bra.s   .ao_wr
.ao_lo: cmp.l   #-32768,d4
        bge.s   .ao_wr
        move.l  #-32768,d4
.ao_wr: move.w  d4,(a1)+                ; zapisz probke 16-bit signed BE
        move.b  (a3,d0.w),d1
        ext.w   d1
        add.w   d1,d5
        bge.s   .ao_ih
        moveq   #0,d5
        rts
.ao_ih: cmp.w   #88,d5
        ble.s   .ao_ok
        moveq   #88,d5
.ao_ok: rts

        even
a3d_ima_idx_tbl:
        dc.b    -1,-1,-1,-1,2,4,6,8,-1,-1,-1,-1,2,4,6,8
        even
a3d_ima_step_tbl:
        dc.w    7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31
        dc.w    34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143
        dc.w    157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658
        dc.w    724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024
        dc.w    3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899
        dc.w    15289,16818,18500,20350,22385,24623,27086,29794,32767
