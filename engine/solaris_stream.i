        section code,code
; ============================================================================
; solaris_stream.i - Lekki streamer paczek ADP1 (audio 4:1) i HDC1 (glowy LZ4)
;   Wykorzystuje dekodery M68k:
;     * a3d_adpcm_decode   (engine/aura3d_adpcm.i)
;     * a3d_lz4_decode     (engine/aura3d_lz4.i)
;     * a3d_lz4_xor_apply  (engine/aura3d_lz4.i)
;   100% JIT-clean (zero zmiennych zapisywalnych w section code!)
; ============================================================================

; ----------------------------------------------------------------------------
; solaris_adp1_find_clip - Znajduje klip po indeksie d0.w w paczce ADP1 w RAM
;   Wejscie: a0 = wskaznik na paczke "ADP1", d0.w = indeks klipu (0..N-1)
;   Wyjscie: d0.l = liczba probek (0 gdy blad/brak), a0 = dane ADPCM
; ----------------------------------------------------------------------------
solaris_adp1_find_clip:
        movem.l d1-d3,-(sp)
        cmp.l   #"ADP1",(a0)+
        bne.s   .af_err
        move.w  (a0)+,d1                ; liczba klipow w paczce
        cmp.w   d1,d0
        bhs.s   .af_err
        move.w  d0,d2                   ; licznik pominiec
.af_lp: moveq   #0,d3
        move.b  (a0)+,d3                ; name_len
        adda.l  d3,a0                   ; pomin nazwe ASCII
        move.l  (a0)+,d0                ; num_samples
        move.l  (a0)+,d3                ; adpcm_len
        tst.w   d2
        beq.s   .af_ok
        adda.l  d3,a0                   ; przejdz do nastepnego klipu
        subq.w  #1,d2
        bra.s   .af_lp
.af_err:moveq   #0,d0
.af_ok: movem.l (sp)+,d1-d3
        rts

; ----------------------------------------------------------------------------
; solaris_adp1_play_clip - Dekoduje klip ADP1 z a0 (indeks d0.w) do bufora PCM
;   i uruchamia go w 14-bitowym mikserze Pauli (p14_trigger_sfx)!
;   Wejscie: a0 = paczka ADP1 w RAM, d0.w = indeks, d1.w = priorytet (0..5)
;            a1 = bufor docelowy 16-bit PCM BE (np. sfx_stream_pcm_buf)
;            d2.l = max liczba probek mieszczaca sie w buforze a1
; ----------------------------------------------------------------------------
solaris_adp1_play_clip:
        movem.l d0-d2/a0-a1,-(sp)
        move.w  d1,-(sp)                ; zachowaj priorytet
        bsr.s   solaris_adp1_find_clip
        tst.l   d0
        beq.s   .ap_dn
        cmp.l   d2,d0
        ble.s   .ap_sz
        move.l  d2,d0                   ; przytnij bezpiecznie do rozmiaru bufora
.ap_sz: move.l  d0,-(sp)                ; zachowaj liczbe probek
        jsr     a3d_adpcm_decode        ; a0=adpcm -> a1=16-bit PCM BE
        move.l  (sp)+,d0
        move.w  (sp)+,d1
        move.l  a1,a0
        jsr     p14_trigger_sfx         ; odtworz w 14-bit Pauli!
        movem.l (sp)+,d0-d2/a0-a1
        rts
.ap_dn: addq.l  #2,sp
        movem.l (sp)+,d0-d2/a0-a1
        rts

; ----------------------------------------------------------------------------
; solaris_hdc1_decode_frame - Dekoduje klatke d1.w z glowy d0.w w paczce HDC1
;   Wejscie: a0 = paczka "HDC1", d0.w = indeks glowy, d1.w = indeks klatki
;            a1 = bufor docelowy (48*48 = 2304 B)
;            a2 = bufor tymczasowy delta (2304 B)
;   Wyjscie: d0.w = 1 OK, 0 blad
; ----------------------------------------------------------------------------
solaris_hdc1_decode_frame:
        movem.l d1-d5/a0-a3,-(sp)
        cmp.l   #"HDC1",(a0)+
        bne.s   .hd_err
        move.w  (a0)+,d2                ; num_heads
        cmp.w   d2,d0
        bhs.s   .hd_err
        ; Przeskocz glowy 0..d0-1
        move.w  d0,d3
        beq.s   .hd_cur
.hd_skh:addq.l  #2,a0                   ; pomin w, h
        move.w  (a0)+,d4                ; nframes
        subq.w  #1,d4
        bmi.s   .hd_nh
.hd_skf:move.l  (a0)+,d5                ; comp_len
        adda.l  d5,a0
        dbf     d4,.hd_skf
.hd_nh: subq.w  #1,d3
        bne.s   .hd_skh
.hd_cur:
        addq.l  #2,a0                   ; w, h (=48,48)
        move.w  (a0)+,d4                ; nframes
        cmp.w   d4,d1
        bhs.s   .hd_err
        ; Dekoduj klatke 0 do a1
        move.l  (a0)+,d0                ; comp_len klatki 0
        move.l  a0,a3
        adda.l  d0,a3                   ; a3 -> klatka 1
        jsr     a3d_lz4_decode          ; pelna klatka 0 -> a1
        tst.w   d1
        beq.s   .hd_ok
        ; Zastosuj delty XOR 1..d1
        move.w  d1,d3
        subq.w  #1,d3
.hd_dl: move.l  (a3)+,d0                ; comp_len
        move.l  a3,a0
        adda.l  d0,a3
        movem.l a1/a3,-(sp)
        move.l  a2,a1                   ; dekoduj delte do bufora tymczasowego a2
        jsr     a3d_lz4_decode
        movem.l (sp)+,a1/a3
        move.l  a2,a0
        move.l  #48*48,d0
        jsr     a3d_lz4_xor_apply       ; a1 ^= a2
        dbf     d3,.hd_dl
.hd_ok: moveq   #1,d0
        movem.l (sp)+,d1-d5/a0-a3
        rts
.hd_err:moveq   #0,d0
        movem.l (sp)+,d1-d5/a0-a3
        rts
