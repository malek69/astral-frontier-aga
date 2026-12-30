        section code,code
; ============================================================================
; paula_mixer.i - Programowy Mikser 14-bit Paula (styl UNZ / R4aCPC @ 28150 Hz)
;   Miksuje w CPU do pary buforow (a2=hi 8-bit, a3=lo 6-bit):
;     - muzyka (8-bit signed @ 28150 Hz, petla + auto-ducking podczas glosu)
;     - 2 niezalezne glosy SFX (16-bit signed BE @ 28150 Hz)
;     - glos / radio Betty (16-bit signed BE @ 16 kHz -> resampling 16.16)
;   Twarda saturacja [-32768..+32767] + bezszwowy podzial na hi (vol=64) i lo (vol=1)!
; ============================================================================
p14_fill_mus_blk:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  p14_mus_ptr,a1          ; a1 = kursor muzyki
        move.l  p14_mus_pos,d6          ; d6 = pozycja w muzyce
        move.l  p14_mus_len,d5          ; d5 = dlugosc muzyki
        move.l  p14_sfx0_ptr,a4         ; a4 = SFX slot 0
        move.l  p14_sfx1_ptr,a5         ; a5 = SFX slot 1
        move.l  p14_vox_base,a6         ; a6 = glos Betty (16 kHz)
        move.w  #P14_MUS_BLK-1,d7

.mlp:
        moveq   #0,d0                   ; akumulator 32-bit signed

        ; --- 1. Muzyka (8-bit signed @ 28150 Hz -> skala 14-bit) ---
        tst.b   p14_mute_flag
        bne.s   .no_mus
        tst.l   d5
        beq.s   .no_mus
        move.b  (a1)+,d1
        ext.w   d1
        ; Auto-ducking podczas glosu: << 5 (~50%) zamiast << 6 (pelna)
        tst.l   p14_vox_len
        beq.s   .m_full
        asl.w   #5,d1
        bra.s   .m_add
.m_full:
        asl.w   #6,d1
.m_add: ext.l   d1
        add.l   d1,d0
        addq.l  #1,d6
        cmp.l   d5,d6
        blt.s   .no_mus
        moveq   #0,d6
        move.l  p14_mus_base,a1
.no_mus:

        ; --- 2. SFX slot 0 (16-bit signed BE @ 28150 Hz + tlumienie dystansu 3D) ---
        tst.l   p14_sfx0_rem
        beq.s   .no_s0
        move.w  (a4)+,d1
        moveq   #0,d2
        move.b  p14_sfx0_shift,d2
        bne.s   .s0_sh
        moveq   #1,d2                   ; domyslnie -6 dB headroom
.s0_sh: asr.w   d2,d1
        ext.l   d1
        add.l   d1,d0
        subq.l  #1,p14_sfx0_rem
.no_s0:

        ; --- 3. SFX slot 1 (16-bit signed BE @ 28150 Hz + tlumienie dystansu 3D) ---
        tst.l   p14_sfx1_rem
        beq.s   .no_s1
        move.w  (a5)+,d1
        moveq   #0,d2
        move.b  p14_sfx1_shift,d2
        bne.s   .s1_sh
        moveq   #1,d2
.s1_sh: asr.w   d2,d1
        ext.l   d1
        add.l   d1,d0
        subq.l  #1,p14_sfx1_rem
.no_s1:

        ; --- 4. Glos / radio Betty (16-bit signed BE @ 16 kHz -> resampling 16.16) ---
        tst.l   p14_vox_len
        beq.s   .no_vx
        move.l  p14_vox_phase,d2
        move.l  d2,d3
        lsr.l   #8,d3
        lsr.l   #8,d3                   ; indeks probki (integer)
        cmp.l   p14_vox_len,d3
        bhs.s   .vx_end
        add.l   d3,d3                   ; * 2 bajty (16-bit)
        move.w  (a6,d3.l),d1
        asr.w   #1,d1                   ; czytelny poziom glosu
        ext.l   d1
        add.l   d1,d0
        add.l   #P14_VOX_STEP,d2
        move.l  d2,p14_vox_phase
        bra.s   .no_vx
.vx_end:
        clr.l   p14_vox_len
        clr.l   p14_vox_phase
.no_vx:

        ; --- 5. Saturacja [-32768..+32767] -> podzial 14-bit: hi (vol=64) + lo (vol=1) ---
        cmp.l   #32767,d0
        ble.s   .sat_lo
        move.l  #32767,d0
.sat_lo:
        cmp.l   #-32768,d0
        bge.s   .sat_ok
        move.l  #-32768,d0
.sat_ok:
        move.w  d0,d1
        asr.w   #8,d1                   ; hi = gorne 8 bitow signed
        move.b  d1,(a2)+
        asl.w   #8,d1
        sub.w   d1,d0                   ; reszta
        asr.w   #2,d0                   ; lo = dolne 6 bitow signed (vol=1)
        move.b  d0,(a3)+

        dbf     d7,.mlp

        move.l  a1,p14_mus_ptr
        move.l  d6,p14_mus_pos
        move.l  a4,p14_sfx0_ptr
        move.l  a5,p14_sfx1_ptr
        movem.l (sp)+,d0-d7/a0-a6
        rts

; ----------------------------------------------------------------------------
; p14_trigger_sfx_dist: wywoluje SFX z tlumieniem glosnosci wg dystansu 3D
;   a0 = zrodlo PCM, d0.l = liczba probek, d1.w = priorytet, d2.w = dystans
; ----------------------------------------------------------------------------
p14_trigger_sfx_dist:
        move.b  #1,p14_next_shift       ; blisko (< 2500) = -6 dB
        cmp.w   #2500,d2
        blt.s   .tsd_go
        move.b  #2,p14_next_shift       ; srednio (2500..5999) = -12 dB
        cmp.w   #6000,d2
        blt.s   .tsd_go
        move.b  #3,p14_next_shift       ; daleko (>= 6000) = -18 dB
.tsd_go:bsr.s   p14_trigger_sfx
        move.b  #1,p14_next_shift
        rts

; ----------------------------------------------------------------------------
; p14_trigger_sfx:
;   a0   = zrodlo 16-bit signed PCM BE (w Fast/ROM RAM, bez kopiowania!)
;   d0.l = liczba probek
;   d1.w = priorytet / szyna (0..2 = SFX 28150 Hz, 3..5 = GLOS/RADIO 16 kHz)
; ----------------------------------------------------------------------------
p14_trigger_sfx:
        movem.l d0-d3/a0,-(sp)
        tst.l   d0
        ble.w   .trg_done
        cmp.w   #3,d1
        bge.s   .trg_vox

        ; --- SFX (2 glosy w Fast RAM, zero kopiowania do Chip RAM!) ---
        tst.l   p14_sfx0_rem
        beq.s   .use_s0
        tst.l   p14_sfx1_rem
        beq.s   .use_s1
        ; Oba zajete -> nadpisz ten, ktoremu mniej zostalo
        move.l  p14_sfx0_rem,d2
        cmp.l   p14_sfx1_rem,d2
        bgt.s   .use_s1
.use_s0:
        move.l  a0,p14_sfx0_ptr
        move.l  d0,p14_sfx0_rem
        move.b  p14_next_shift,p14_sfx0_shift
        bra.s   .s_tmr
.use_s1:
        move.l  a0,p14_sfx1_ptr
        move.l  d0,p14_sfx1_rem
        move.b  p14_next_shift,p14_sfx1_shift
.s_tmr:
        ; Czas trwania w klatkach 50 Hz: (samples * 50) / 28150 + 3
        move.l  d0,d3
        mulu.l  #50,d3
        divu.l  #28150,d3
        addq.w  #3,d3
        cmp.w   p14_dma_active,d3
        ble.s   .trg_done
        move.w  d3,p14_dma_active
        bra.s   .trg_done

.trg_vox:
        ; --- GLOS / BETTY / RADIO (16 kHz -> resampling w mikserze CPU!) ---
        cmp.w   #5,d1
        bge.s   .v_go
        tst.w   p14_vox_active
        bne.s   .trg_done
.v_go:
        move.l  a0,p14_vox_base
        move.l  d0,p14_vox_len
        clr.l   p14_vox_phase
        move.l  d0,d3
        mulu.l  #50,d3
        divu.l  #16000,d3
        addq.w  #4,d3
        move.w  d3,p14_vox_active
        move.w  d3,p14_voice_hold

.trg_done:
        movem.l (sp)+,d0-d3/a0
        rts

pt_music:
paula14_mix_frame:
        movem.l d0/a2-a3/a6,-(sp)
        ; Deduplikacja po hw_vbl_cnt (1 tick na ramke VBL!)
        move.l  hw_vbl_cnt,d0
        cmp.l   p14_last_vbl,d0
        beq.w   .mx_dn
        move.l  d0,p14_last_vbl

        lea     $dff000,a6
        move.w  $1e(a6),d0
        btst    #7,d0
        beq.s   .chk_tmr
        move.w  #$0180,$9c(a6)          ; skasuj AUD0 IRQ flag
        tst.w   p14_buf_idx
        bne.s   .q_b1
        ; Buf 0 skonczyl -> zakolejkuj gotowy Buf 0 (na nastepny po Buf 1), wypelnij Buf 0!
        move.w  #1,p14_buf_idx
        lea     p14_mus_b0,a2
        lea     p14_lo_b0,a3
        bsr.w   p14_fill_mus_blk
        move.l  #p14_mus_b0,$a0(a6)
        move.l  #p14_mus_b0,$b0(a6)
        move.l  #p14_lo_b0,$c0(a6)
        move.l  #p14_lo_b0,$d0(a6)
        bra.s   .chk_tmr
.q_b1:
        clr.w   p14_buf_idx
        lea     p14_mus_b1,a2
        lea     p14_lo_b1,a3
        bsr.w   p14_fill_mus_blk
        move.l  #p14_mus_b1,$a0(a6)
        move.l  #p14_mus_b1,$b0(a6)
        move.l  #p14_lo_b1,$c0(a6)
        move.l  #p14_lo_b1,$d0(a6)

.chk_tmr:
        tst.w   p14_voice_hold
        beq.s   .chk_dma
        subq.w  #1,p14_voice_hold
.chk_dma:
        tst.w   p14_dma_active
        beq.s   .chk_vox
        subq.w  #1,p14_dma_active
.chk_vox:
        tst.w   p14_vox_active
        beq.s   .mx_dn
        subq.w  #1,p14_vox_active
.mx_dn: movem.l (sp)+,d0/a2-a3/a6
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
p14_sfx0_ptr:    ds.l 1
p14_sfx0_rem:    ds.l 1
p14_sfx1_ptr:    ds.l 1
p14_sfx1_rem:    ds.l 1
p14_sfx0_shift:  ds.b 1
p14_sfx1_shift:  ds.b 1
p14_next_shift:  ds.b 1
        even
p14_vox_base:    ds.l 1
p14_vox_len:     ds.l 1
p14_vox_phase:   ds.l 1
p14_dma_active:  ds.w 1
p14_sfx_prio:    ds.w 1
p14_vox_active:  ds.w 1
p14_voice_hold:  ds.w 1
p14_ch_state:    ds.b 6*16
        section code,code
