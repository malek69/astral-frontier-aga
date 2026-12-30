        section code,code
; ============================================================================
; paula_hal.i - TRUE 14-bit Paula HAL (styl UNZ / R4aCPC @ 28 150 Hz)
;   AUD0 (vol=64, hi) + AUD3 (vol=1, lo) = kanal LEWY  14-bit @ 28150 Hz
;   AUD1 (vol=64, hi) + AUD2 (vol=1, lo) = kanal PRAWY 14-bit @ 28150 Hz
;   Wszystkie zrodla (muzyka + 2x SFX 16-bit + glos Betty 16kHz->28.15kHz)
;   miksowane programowo w CPU -> ZERO utraty SFX/glosu, -86 KB Chip RAM!
; ============================================================================
P14_SFX_SMP     equ 22050           ; zachowane dla zgodnosci
P14_VOX_SMP     equ 65536           ; zachowane dla zgodnosci
P14_BUF_SMP     equ P14_SFX_SMP     ; zgodnosc wsteczna
P14_MUS_BLK     equ 8192            ; 8192 probek @ 28150 Hz = 290 ms (zero rwania muzyki!)
P14_VOX_STEP    equ 37249           ; (16000 << 16) / 28150 (resampling 16.16)

paula14_init:
        movem.l d0-d7/a0-a6,-(sp)
        bset    #1,$bfe201          ; ustaw pin LED/Filter jako wyjscie
        bclr    #1,$bfe001          ; wylacz analogowy filtr 3.3 kHz (czyste wysokie tony)

        lea     p14_ch_state,a0
        moveq   #5,d0
.clr_c: clr.l   (a0)+
        clr.l   (a0)+
        clr.l   (a0)+
        clr.l   (a0)+
        dbf     d0,.clr_c

        clr.w   p14_buf_idx
        clr.w   p14_dma_active
        clr.w   p14_vox_active
        clr.w   p14_voice_hold
        clr.l   p14_sfx0_ptr
        clr.l   p14_sfx0_rem
        clr.l   p14_sfx1_ptr
        clr.l   p14_sfx1_rem
        clr.b   p14_sfx0_shift
        clr.b   p14_sfx1_shift
        clr.b   p14_next_shift
        clr.l   p14_vox_base
        clr.l   p14_vox_len
        clr.l   p14_vox_phase
        clr.l   p14_last_vbl

        ; Wypelnij oba polbufory 14-bit (hi + lo) na start
        lea     p14_mus_b0,a2
        lea     p14_lo_b0,a3
        bsr.w   p14_fill_mus_blk
        lea     p14_mus_b1,a2
        lea     p14_lo_b1,a3
        bsr.w   p14_fill_mus_blk

        lea     $dff000,a6
        move.w  #$0780,$9a(a6)      ; wylacz IRQ audio (brak konfliktow z VBL/DOS)
        move.w  #$0780,$9c(a6)
        move.w  #$000f,$96(a6)      ; zatrzymaj DMA na czas konfiguracji

        ; L: AUD0 (hi, vol=64) + AUD3 (lo, vol=1) @ 28150 Hz
        move.l  #p14_mus_b0,$a0(a6)
        move.w  #P14_MUS_BLK/2,$a4(a6)
        move.w  #126,$a6(a6)
        move.w  #64,$a8(a6)

        move.l  #p14_lo_b0,$d0(a6)
        move.w  #P14_MUS_BLK/2,$d4(a6)
        move.w  #126,$d6(a6)
        move.w  #1,$d8(a6)

        ; P: AUD1 (hi, vol=64) + AUD2 (lo, vol=1) @ 28150 Hz
        move.l  #p14_mus_b0,$b0(a6)
        move.w  #P14_MUS_BLK/2,$b4(a6)
        move.w  #126,$b6(a6)
        move.w  #64,$b8(a6)

        move.l  #p14_lo_b0,$c0(a6)
        move.w  #P14_MUS_BLK/2,$c4(a6)
        move.w  #126,$c6(a6)
        move.w  #1,$c8(a6)

        move.w  #$820f,$96(a6)      ; uruchom wszystkie 4 kanaly w lockstepie!
        moveq   #3,d1
.w_ln:  move.b  $6(a6),d0
.w_dma: cmp.b   $6(a6),d0
        beq.s   .w_dma
        dbf     d1,.w_ln
        move.w  #$0180,$9c(a6)      ; wyczysc poczatkowe flagi INTREQR
        ; Zakolejkuj Buf 1 jako nastepny po Buf 0 (prawidlowy double-buffer!)
        move.l  #p14_mus_b1,$a0(a6)
        move.l  #p14_mus_b1,$b0(a6)
        move.l  #p14_lo_b1,$c0(a6)
        move.l  #p14_lo_b1,$d0(a6)
        movem.l (sp)+,d0-d7/a0-a6
        rts

        section chip_mod,data_c
        even
p14_mus_b0:     dcb.b P14_MUS_BLK,0     ; hi (AUD0/AUD1, vol=64)
p14_mus_b1:     dcb.b P14_MUS_BLK,0
p14_lo_b0:      dcb.b P14_MUS_BLK,0     ; lo (AUD2/AUD3, vol=1)
p14_lo_b1:      dcb.b P14_MUS_BLK,0
p14_zero_b0:    dcb.b 128,0
        section code,code
