        section code,code
; ============================================================================
; paula_hal.i - Dual-Bus Sprzetowy HAL Amiga Paula (TM-051)
;   AUD0 + AUD1: muzyka stereo (32 KB x 2, 1.16 s podwojny bufor)
;   AUD2:        niezalezna szyna SFX (lasery, plazma, rakiety, wybuchy)
;   AUD3:        niezalezna szyna GLOSOWA (skrzydlowi 2.27 s, Betty, radio)
; Zero wspoldzielonego bufora -> lasery NIGDY nie ucinaja skrzydlowych!
; ============================================================================
P14_SFX_SMP     equ 22050           ; 22050 probek @ 28150 Hz = 0.78 s (AUD2)
P14_VOX_SMP     equ 65536           ; 65536 probek @ 28150 Hz = 2.33 s (AUD3, pelne komunikaty!)
P14_BUF_SMP     equ P14_SFX_SMP     ; zgodnosc wsteczna
P14_MUS_BLK     equ 32768           ; 32768 bajtow = 1.16 s na polbufor

paula14_init:
        movem.l d0-d7/a0-a6,-(sp)
        bset    #1,$bfe201          ; ustaw pin LED/Filter jako wyjscie
        bclr    #1,$bfe001          ; wylacz analogowy filtr dolnoprzepustowy 3.3 kHz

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

        ; Wypelnij oba polbufory muzyczne na start
        lea     p14_mus_b0,a2
        bsr.w   p14_fill_mus_blk
        lea     p14_mus_b1,a2
        bsr.w   p14_fill_mus_blk

        lea     $dff000,a6
        move.w  #$0780,$9a(a6)      ; wylacz IRQ audio (zero konfliktow z VBL/AmigaDOS)
        move.w  #$0780,$9c(a6)
        move.w  #$000f,$96(a6)      ; zatrzymaj DMA na czas konfiguracji

        ; AUD0 i AUD1: muzyka stereo (28150 Hz, podwojne buforowanie AUDxLC)
        move.l  #p14_mus_b0,$a0(a6)
        move.w  #P14_MUS_BLK/2,$a4(a6)
        move.w  #126,$a6(a6)
        move.w  #26,$a8(a6)

        move.l  #p14_mus_b0,$b0(a6)
        move.w  #P14_MUS_BLK/2,$b4(a6)
        move.w  #126,$b6(a6)
        move.w  #26,$b8(a6)

        ; AUD2: dedykowany kanal SFX (lasery / rakiety / eksplozje)
        move.l  #p14_sfx_b0,$c0(a6)
        move.w  #P14_SFX_SMP/2,$c4(a6)
        move.w  #126,$c6(a6)
        clr.w   $c8(a6)

        ; AUD3: dedykowany kanal GLOSOWY 16 kHz (period=222 -> do 4.01 s pelnych zdan!)
        move.l  #p14_vox_b0,$d0(a6)
        move.w  #P14_VOX_SMP/2,$d4(a6)
        move.w  #222,$d6(a6)
        clr.w   $d8(a6)

        move.w  #$8203,$96(a6)      ; wlacz DMA AUD0 i AUD1 (muzyka)
        moveq   #3,d1
.w_ln:  move.b  $6(a6),d0
.w_dma: cmp.b   $6(a6),d0
        beq.s   .w_dma
        dbf     d1,.w_ln
        move.w  #$0180,$9c(a6)      ; wyczysc poczatkowe znaczniki AUD0/AUD1
        move.l  #p14_mus_b1,$a0(a6) ; zakolejkuj Buf 1 jako nastepny po Buf 0
        move.l  #p14_mus_b1,$b0(a6)
        movem.l (sp)+,d0-d7/a0-a6
        rts

        section chip_mod,data_c
        even
p14_mus_b0:     dcb.b P14_MUS_BLK,0
p14_mus_b1:     dcb.b P14_MUS_BLK,0
p14_sfx_b0:     dcb.b P14_SFX_SMP,0
p14_vox_b0:     dcb.b P14_VOX_SMP,0
p14_zero_b0:    dcb.b 128,0
        section code,code
