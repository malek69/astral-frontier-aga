; ============================================================================
; paula14_dsp.i - Sprzetowy Double-Buffer Audio Paula (Level 4 Audio IRQ)
; ============================================================================
P14_BUF_SMP     equ 1120            ; 1120 probek = 40 ms na polowke bufora (28000 Hz)

paula14_init:
        movem.l d0-d7/a0-a6,-(sp)
        bset    #1,$bfe201          ; ustaw pin LED/Filter jako wyjscie
        bclr    #1,$bfe001          ; wylacz analogowy filtr dolnoprzepustowy 3.3 kHz

        lea     p14_ch_state(pc),a0
        moveq   #5,d0
.clr_c: clr.l   (a0)+
        clr.l   (a0)+
        clr.l   (a0)+
        clr.l   (a0)+
        dbf     d0,.clr_c

        lea     fs2_disk_mus_buf,a0
        move.l  (a0)+,d0
        cmp.l   #1024,d0
        bgt.s   .mus_ok
        lea     fs2_music_adpcm,a0
        move.l  (a0)+,d0
.mus_ok:
        move.l  d0,p14_mus_len
        move.l  a0,p14_mus_base
        move.l  a0,p14_mus_ptr
        clr.l   p14_mus_pos
        clr.w   p14_buf_idx

        ; Wypelnij oba bufory startowe (Buf 0 i Buf 1)
        lea     p14_mus_b0,a2
        lea     p14_sfx_b0,a3
        bsr.w   p14_render_block
        lea     p14_mus_b1,a2
        lea     p14_sfx_b1,a3
        bsr.w   p14_render_block

        ; Zainstaluj wektor przerwania Audio Level 4 ($70 w VBR)
        move.l  vbr_base,a0
        move.l  $70(a0),p14_old_irq
        move.l  #p14_audio_irq,$70(a0)

        lea     $dff000,a6
        move.w  #$0780,$9a(a6)      ; wylacz stare IRQ audio
        move.w  #$0780,$9c(a6)      ; wyczysc flagi IRQ audio
        move.w  #$000f,$96(a6)      ; wylacz DMA audio

        ; Start DMA z Buf 0 (1120 probek = 560 slow)
        move.l  #p14_mus_b0,$a0(a6)
        move.w  #P14_BUF_SMP/2,$a4(a6)
        move.w  #126,$a6(a6)
        move.w  #64,$a8(a6)

        move.l  #p14_mus_b0,$b0(a6)
        move.w  #P14_BUF_SMP/2,$b4(a6)
        move.w  #126,$b6(a6)
        move.w  #64,$b8(a6)

        move.l  #p14_sfx_b0,$c0(a6)
        move.w  #P14_BUF_SMP/2,$c4(a6)
        move.w  #126,$c6(a6)
        move.w  #64,$c8(a6)

        move.l  #p14_sfx_b0,$d0(a6)
        move.w  #P14_BUF_SMP/2,$d4(a6)
        move.w  #126,$d6(a6)
        move.w  #64,$d8(a6)

        move.w  #$820f,$96(a6)      ; wlacz DMA AUD0..3
        move.w  #$c080,$9a(a6)      ; wlacz sprzetowe przerwanie AUD0 ($0080)
        movem.l (sp)+,d0-d7/a0-a6
        rts

p14_audio_irq:
        movem.l d0-d7/a0-a6,-(sp)
        lea     $dff000,a6
        move.w  #$0080,$9c(a6)      ; potwierdz przerwanie AUD0

        eor.w   #1,p14_buf_idx
        tst.w   p14_buf_idx
        beq.s   .use_b0

        ; Przelacz DMA na Buf 1, a CPU przelicza Buf 0
        move.l  #p14_mus_b1,$a0(a6)
        move.l  #p14_mus_b1,$b0(a6)
        move.l  #p14_sfx_b1,$c0(a6)
        move.l  #p14_sfx_b1,$d0(a6)
        lea     p14_mus_b0,a2
        lea     p14_sfx_b0,a3
        bsr.s   p14_render_block
        bra.s   .irq_dn

.use_b0:
        ; Przelacz DMA na Buf 0, a CPU przelicza Buf 1
        move.l  #p14_mus_b0,$a0(a6)
        move.l  #p14_mus_b0,$b0(a6)
        move.l  #p14_sfx_b0,$c0(a6)
        move.l  #p14_sfx_b0,$d0(a6)
        lea     p14_mus_b1,a2
        lea     p14_sfx_b1,a3
        bsr.s   p14_render_block

.irq_dn:
        movem.l (sp)+,d0-d7/a0-a6
        rte

; Wypelnia dokladnie P14_BUF_SMP (1120) probek muzyki i 6-kanalowego SFX
p14_render_block:
        move.l  p14_mus_ptr(pc),a1
        move.l  p14_mus_pos(pc),d6
        move.w  #P14_BUF_SMP-1,d7

.lp:    moveq   #0,d2
        tst.b   fs2_music_mute
        bne.s   .m_wr
        move.l  p14_mus_len(pc),d0
        beq.s   .m_wr
        move.b  (a1)+,d2
        addq.l  #1,d6
        cmp.l   d6,d0
        bgt.s   .m_wr
        moveq   #0,d6
        move.l  p14_mus_base(pc),a1
.m_wr:  move.b  d2,(a2)+

        moveq   #0,d4
        lea     p14_ch_state(pc),a0
        moveq   #5,d2
.ch_lp: move.l  4(a0),d0
        beq.s   .ch_nx
        subq.l  #1,4(a0)
        move.l  (a0),a5
        move.w  (a5)+,d1
        move.l  a5,(a0)
        ext.l   d1
        asr.l   #1,d1
        add.l   d1,d4
.ch_nx: lea     16(a0),a0
        dbf     d2,.ch_lp

        cmp.l   #32767,d4
        ble.s   .s_hi
        move.l  #32767,d4
.s_hi:  cmp.l   #-32768,d4
        bge.s   .s_lo
        move.l  #-32768,d4
.s_lo:  asr.l   #8,d4
        move.b  d4,(a3)+

        dbf     d7,.lp

        move.l  a1,p14_mus_ptr
        move.l  d6,p14_mus_pos
        rts

p14_trigger_sfx:
        movem.l d2/a1,-(sp)
        lea     p14_ch_state(pc),a1
        moveq   #5,d2
.find:  tst.l   4(a1)
        beq.s   .slot
        lea     16(a1),a1
        dbf     d2,.find
        lea     p14_ch_state(pc),a1
.slot:  move.l  a0,(a1)
        move.l  d0,4(a1)
        move.w  d1,8(a1)
        movem.l (sp)+,d2/a1
        rts

pt_music:
paula14_mix_frame:
        rts

p14_old_irq:    dc.l 0
p14_buf_idx:    dc.w 0
p14_mus_len:    dc.l 0
p14_mus_base:   dc.l 0
p14_mus_ptr:    dc.l 0
p14_mus_pos:    dc.l 0
p14_ch_state:   ds.b 6*16

        section chip_mod,data_c
        even
p14_mus_b0:     dcb.b P14_BUF_SMP,0
p14_mus_b1:     dcb.b P14_BUF_SMP,0
p14_sfx_b0:     dcb.b P14_BUF_SMP,0
p14_sfx_b1:     dcb.b P14_BUF_SMP,0
        section code,code
