        section code,code
; ============================================================================
; paula_mixer.i - Dual-Bus Mikser Paula (TM-051)
;   AUD0/1: Muzyka stereo (28150 Hz)
;   AUD2:   SFX (lasery, plazma, rakiety, wybuchy) - nigdy nie przerywa glosu!
;   AUD3:   GLOS (skrzydlowi, Betty, radio) - pelne zdania do 2.33 s bez ucinania!
; ============================================================================
p14_fill_mus_blk:
        movem.l d0-d2/d6-d7/a1,-(sp)
        move.l  p14_mus_ptr,a1
        move.l  p14_mus_pos,d6
        move.w  #P14_MUS_BLK-1,d7
.mlp:   moveq   #0,d2
        tst.b   p14_mute_flag
        bne.s   .mwr
        move.l  p14_mus_len,d0
        beq.s   .mwr
        move.b  (a1)+,d2
        addq.l  #1,d6
        cmp.l   d6,d0
        bgt.s   .mwr
        moveq   #0,d6
        move.l  p14_mus_base,a1
.mwr:   move.b  d2,(a2)+
        dbf     d7,.mlp
        move.l  a1,p14_mus_ptr
        move.l  d6,p14_mus_pos
        movem.l (sp)+,d0-d2/d6-d7/a1
        rts

; ----------------------------------------------------------------------------
; p14_trigger_sfx:
;   a0 = zrodlo 16-bit signed PCM BE
;   d0.l = liczba probek
;   d1.w = priorytet / szyna (0..2 = AUD2 SFX, 3..5 = AUD3 GLOS/RADIO)
; ----------------------------------------------------------------------------
p14_trigger_sfx:
        movem.l d0-d4/a0-a2/a6,-(sp)
        cmp.w   #3,d1
        bge.w   .trg_vox

        ; --- SZYNA AUD2: SFX z 2-glosowym mikserem addytywnym (TM-093!) ---
        cmp.l   #P14_SFX_SMP,d0
        ble.s   .slen_ok
        move.l  #P14_SFX_SMP,d0
.slen_ok:
        lea     p14_sfx_b0,a1
        move.l  d0,d2
        lsr.l   #1,d2                   ; slowa dla AUD2LEN
        move.l  d0,d3
        subq.l  #1,d3
        bmi.w   .trg_done

        ; Jesli na AUD2 juz gra inny SFX, ZMIKSUJ addytywnie z saturacja [-127..+127]!
        tst.w   p14_dma_active
        beq.s   .scv_fresh
.scv_mix:
        move.w  (a0)+,d4
        asr.w   #8,d4                   ; nowa probka -128..+127
        move.b  (a1),d1
        ext.w   d1                      ; istniejaca probka -128..+127
        add.w   d1,d4
        cmp.w   #127,d4
        ble.s   .sm_lo
        moveq   #127,d4
.sm_lo: cmp.w   #-127,d4
        bge.s   .sm_wr
        move.w  #-127,d4
.sm_wr: move.b  d4,(a1)+
        dbf     d3,.scv_mix
        bra.s   .scv_len

.scv_fresh:
.scv:   move.w  (a0)+,d4
        asr.w   #8,d4
        move.b  d4,(a1)+
        dbf     d3,.scv

.scv_len:
        ; Dokladny czas trwania w klatkach 50 Hz: (samples * 50) / 28150 + 3 (32-bit!)
        move.l  d0,d3
        mulu.l  #50,d3
        divu.l  #28150,d3
        addq.w  #3,d3
        cmp.w   p14_dma_active,d3
        ble.s   .scv_tm
        move.w  d3,p14_dma_active
.scv_tm:
        ; ZAWSZE restartuj DMA AUD2 na p14_sfx_b0 (bo VBL qzero przelacza AUD2LC na p14_zero_b0!)
        move.b  #1,p14_sfx_running

        lea     $dff000,a6
        move.w  #$0004,$96(a6)          ; wylacz tylko AUD2 (nie ruszaj AUD3!)
        ; TM-086: odczekaj 2 linie rastra (wymaganie sprzetowe Paula DMA!)
        moveq   #2,d4
.w_s1:  move.b  $6(a6),d3
.w_s2:  cmp.b   $6(a6),d3
        beq.s   .w_s2
        dbf     d4,.w_s1
        move.l  #p14_sfx_b0,$c0(a6)
        move.w  d2,$c4(a6)
        move.w  #126,$c6(a6)
        move.w  #64,$c8(a6)
        move.w  #$8204,$96(a6)          ; wlacz AUD2
        ; TM-081: NIE nadpisuj AUD2LC natychmiast! Kolejkuj zero na nastepna klatke VBL!
        move.b  #1,p14_sfx_qzero
        bra.w   .trg_done

.trg_vox:
        ; --- SZYNA AUD3: GLOS / SKRZYDLOWI / BETTY / RADIO (do 2.33 s!) ---
        ; Nie przerywaj wlasnego glosu w pol slowa jesli jeszcze trwa (chyba ze alert d1==5!)
        cmp.w   #5,d1
        bge.s   .v_go
        tst.w   p14_vox_active
        bne.w   .trg_done
.v_go:
        cmp.l   #P14_VOX_SMP,d0
        ble.s   .vlen_ok
        move.l  #P14_VOX_SMP,d0
.vlen_ok:
        lea     p14_vox_b0,a1
        move.l  d0,d2
        lsr.l   #1,d2                   ; slowa dla AUD3LEN (max 32768)
        move.l  d0,d3
        subq.l  #1,d3
        bmi.w   .trg_done
.vcv:   move.w  (a0)+,d4
        asr.w   #8,d4
        move.b  d4,(a1)+
        dbf     d3,.vcv

        ; Dokladny czas trwania w klatkach 50 Hz: (samples * 50) / 16000 + 4 (AUD3 @ 16 kHz!)
        move.l  d0,d3
        mulu.l  #50,d3
        divu.l  #16000,d3
        addq.w  #4,d3
        move.w  d3,p14_vox_active
        move.w  d3,p14_voice_hold

        lea     $dff000,a6
        move.w  #$0008,$96(a6)          ; wylacz tylko AUD3 (nie ruszaj AUD2!)
        ; TM-086: odczekaj 2 linie rastra (wymaganie sprzetowe Paula DMA!)
        moveq   #2,d4
.w_v1:  move.b  $6(a6),d3
.w_v2:  cmp.b   $6(a6),d3
        beq.s   .w_v2
        dbf     d4,.w_v1
        move.l  #p14_vox_b0,$d0(a6)
        move.w  d2,$d4(a6)
        move.w  #222,$d6(a6)            ; 16 kHz (period=222 -> do 4.01 s!)
        move.w  #32,$d8(a6)             ; glos/radio 2x ciszej niz SFX (nie zaglusza laserow!)
        move.w  #$8208,$96(a6)          ; wlacz AUD3
        ; TM-081: NIE nadpisuj AUD3LC natychmiast! Kolejkuj zero na nastepna klatke VBL!
        move.b  #1,p14_vox_qzero

.trg_done:
        movem.l (sp)+,d0-d4/a0-a2/a6
        rts

pt_music:
paula14_mix_frame:
        movem.l d0/a2/a6,-(sp)
        ; TM-089: KRYTYCZNY FIX! Zabezpieczenie przed podwojnym tickiem w jednej ramce VBL!
        ; (Wczesniej pt_music + fs2_audio_tick odliczaly timery glosow i SFX 2x za szybko!)
        move.l  hw_vbl_cnt,d0
        cmp.l   p14_last_vbl,d0
        beq.w   .mx_dn
        move.l  d0,p14_last_vbl

        lea     $dff000,a6
        tst.b   p14_mute_flag
        bne.s   .m_off
        tst.l   p14_mus_len
        beq.s   .m_off
        ; TM-096: auto-ducking muzyki (12 podczas glosu pilota, 18 normalnie!)
        moveq   #18,d0
        tst.w   p14_vox_active
        beq.s   .m_vol
        moveq   #10,d0
.m_vol: move.w  d0,$a8(a6)
        move.w  d0,$b8(a6)
        move.w  $1e(a6),d0
        btst    #7,d0
        beq.s   .chk_sfx
        move.w  #$0180,$9c(a6)
        tst.w   p14_buf_idx
        bne.s   .q_b1
        move.w  #1,p14_buf_idx
        lea     p14_mus_b0,a2
        bsr.w   p14_fill_mus_blk
        move.l  #p14_mus_b0,$a0(a6)
        move.l  #p14_mus_b0,$b0(a6)
        bra.s   .chk_sfx
.q_b1:  clr.w   p14_buf_idx
        lea     p14_mus_b1,a2
        bsr.w   p14_fill_mus_blk
        move.l  #p14_mus_b1,$a0(a6)
        move.l  #p14_mus_b1,$b0(a6)
        bra.s   .chk_sfx
.m_off: clr.w   $a8(a6)
        clr.w   $b8(a6)

.chk_sfx:
        ; TM-081: zakolejkuj p14_zero_b0 dopiero PO 1 pelnej ramce VBL (20 ms >> 2 linie rastra!)
        tst.b   p14_sfx_qzero
        beq.s   .no_sqz
        clr.b   p14_sfx_qzero
        move.l  #p14_zero_b0,$c0(a6)
        move.w  #64,$c4(a6)
.no_sqz:
        tst.b   p14_vox_qzero
        beq.s   .no_vqz
        clr.b   p14_vox_qzero
        move.l  #p14_zero_b0,$d0(a6)
        move.w  #64,$d4(a6)
.no_vqz:
        tst.w   p14_voice_hold
        beq.s   .chk_dma
        subq.w  #1,p14_voice_hold
.chk_dma:
        tst.w   p14_dma_active
        beq.s   .chk_vox
        subq.w  #1,p14_dma_active
        bne.s   .chk_vox
        clr.b   p14_sfx_running
        clr.w   $c8(a6)
.chk_vox:
        tst.w   p14_vox_active
        beq.s   .mx_dn
        subq.w  #1,p14_vox_active
        bne.s   .mx_dn
        clr.w   $d8(a6)
.mx_dn: movem.l (sp)+,d0/a2/a6
        rts

        section aura_bss,data_p
        even
p14_ext_mus_ptr: ds.l 1
p14_ext_fb_ptr:  ds.l 1
p14_last_vbl:    ds.l 1
p14_mute_flag:   ds.b 1
p14_sfx_qzero:   ds.b 1
p14_vox_qzero:   ds.b 1
p14_sfx_running: ds.b 1
        even
p14_buf_idx:     ds.w 1
p14_mus_len:     ds.l 1
p14_mus_base:    ds.l 1
p14_mus_ptr:     ds.l 1
p14_mus_pos:     ds.l 1
p14_dma_active:  ds.w 1
p14_sfx_prio:    ds.w 1
p14_vox_active:  ds.w 1
p14_voice_hold:  ds.w 1
p14_ch_state:    ds.b 6*16
        section code,code
