        section code,code
; ============================================================================
; paula_mixer.i - Strumieniowanie Muzyki (AUD0/1) + SFX/Betty (AUD2/3)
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

p14_trigger_sfx:
        movem.l d0-d3/a0-a2/a6,-(sp)
        cmp.l   #P14_BUF_SMP,d0
        ble.s   .len_ok
        move.l  #P14_BUF_SMP,d0
.len_ok:
        tst.w   d1
        bne.s   .do_trg
        tst.w   p14_voice_hold
        bne.w   .trg_done
.do_trg:
        cmp.w   #4,d1
        blt.s   .no_vh
        move.w  #35,p14_voice_hold
.no_vh:
        lea     p14_sfx_b0,a1
        move.w  d0,d2
        lsr.w   #1,d2
        move.w  d0,d3
        subq.w  #1,d3
        bmi.w   .trg_done
.cv_lp: move.w  (a0)+,d1
        asr.w   #8,d1
        move.b  d1,(a1)+
        dbf     d3,.cv_lp

        lea     $dff000,a6
        move.w  #$000c,$96(a6)
        move.l  #p14_sfx_b0,$c0(a6)
        move.w  d2,$c4(a6)
        move.w  #126,$c6(a6)
        move.w  #64,$c8(a6)
        move.l  #p14_sfx_b0,$d0(a6)
        move.w  d2,$d4(a6)
        move.w  #126,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$820c,$96(a6)
        move.l  #p14_zero_b0,$c0(a6)
        move.w  #64,$c4(a6)
        move.l  #p14_zero_b0,$d0(a6)
        move.w  #64,$d4(a6)
        move.w  #25,p14_dma_active
.trg_done:
        movem.l (sp)+,d0-d3/a0-a2/a6
        rts

pt_music:
paula14_mix_frame:
        movem.l a2/a6,-(sp)
        lea     $dff000,a6
        ; Utrzymuj glosnosc muzyki (56 gdy gra, 0 gdy brak muzyki lub wyciszona)
        tst.b   p14_mute_flag
        bne.s   .m_off
        tst.l   p14_mus_len
        beq.s   .m_off
        move.w  #26,$a8(a6)
        move.w  #26,$b8(a6)
        ; Sprawdz czy Paula zakonczyla poprzedni polbufor 8192 B (bit 7 w INTREQR $dff01e)
        btst    #7,$1f(a6)
        beq.s   .chk_sfx
        move.w  #$0080,$9c(a6)      ; wyczysc znacznik bloku AUD0
        eor.w   #1,p14_buf_idx
        tst.w   p14_buf_idx
        beq.s   .q_b0
        lea     p14_mus_b0,a2
        bsr.w   p14_fill_mus_blk
        move.l  #p14_mus_b0,$a0(a6)
        move.l  #p14_mus_b0,$b0(a6)
        bra.s   .chk_sfx
.q_b0:  lea     p14_mus_b1,a2
        bsr.w   p14_fill_mus_blk
        move.l  #p14_mus_b1,$a0(a6)
        move.l  #p14_mus_b1,$b0(a6)
        bra.s   .chk_sfx
.m_off: clr.w   $a8(a6)
        clr.w   $b8(a6)

.chk_sfx:
        tst.w   p14_voice_hold
        beq.s   .chk_dma
        subq.w  #1,p14_voice_hold
.chk_dma:
        tst.w   p14_dma_active
        beq.s   .mx_dn
        subq.w  #1,p14_dma_active
        bne.s   .mx_dn
        clr.w   $c8(a6)
        clr.w   $d8(a6)
.mx_dn: movem.l (sp)+,a2/a6
        rts

        section aura_bss,data_p
        even
p14_ext_mus_ptr: ds.l 1
p14_ext_fb_ptr:  ds.l 1
p14_mute_flag:   ds.b 1
        even
p14_buf_idx:     ds.w 1
p14_mus_len:     ds.l 1
p14_mus_base:    ds.l 1
p14_mus_ptr:     ds.l 1
p14_mus_pos:     ds.l 1
p14_dma_active:  ds.w 1
p14_voice_hold:  ds.w 1
p14_ch_state:    ds.b 6*16
        section code,code
