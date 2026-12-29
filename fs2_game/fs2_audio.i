        section code,code
fs2_audio_init:
        move.l  #fs2_disk_mus_buf,p14_ext_mus_ptr
        move.l  #fs2_music_adpcm,p14_ext_fb_ptr
        jsr     paula14_init
        rts

fs2_audio_tick:
        jsr     paula14_mix_frame
        rts

        section fs2_bss,bss_p
        even
fs2_laser_last_tick: ds.l 1
        section code,code

fs2_play_laser_sfx:
        movem.l d0-d1/a0,-(sp)
        ; Bramka cooldownu 20 tickow 50 Hz (hw_vbl_cnt -> prawdziwe ~0.4 s niezalezne od FPS!)
        move.l  hw_vbl_cnt,d0
        move.l  d0,d1
        sub.l   fs2_laser_last_tick,d1
        cmp.l   #20,d1
        blt.s   .pl_skip
        move.l  d0,fs2_laser_last_tick
        tst.w   fs2_wpn_primary
        bne.s   .pl_prm
        lea     sfx16_laser,a0
        move.l  #22000,d0
        bra.s   .pl_go
.pl_prm:lea     sfx16_prom,a0
        move.l  #9796,d0
.pl_go: moveq   #0,d1
        jsr     p14_trigger_sfx
.pl_skip:
        movem.l (sp)+,d0-d1/a0
        rts

; Samo ciagle buczenie cewek (bez ataku piuuu!) — dla trzymanego przycisku strzalu
fs2_play_laser_hum:
        movem.l d0-d1/a0,-(sp)
        move.l  hw_vbl_cnt,fs2_laser_last_tick
        tst.w   fs2_wpn_primary
        bne.s   .ph_prm
        lea     sfx16_laser+16000,a0
        move.l  #14000,d0
        bra.s   .ph_go
.ph_prm:lea     sfx16_prom,a0           ; ciezki basowy puls PROM / VULCAN!
        move.l  #9796,d0
.ph_go: moveq   #0,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_msl_sfx:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_msl,a0
        move.l  #22000,d0
        moveq   #1,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_boom_sfx:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_boom,a0
        move.l  #22000,d0
        moveq   #1,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_radio_sfx:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_radio,a0
        move.l  #2717,d0
        moveq   #3,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_voice_engage:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_v_eng,a0
        move.l  #18198,d0
        moveq   #4,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_voice_kill:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_v_kil,a0
        move.l  #13402,d0
        moveq   #4,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_voice_alert:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_v_alr,a0
        move.l  #3702,d0
        moveq   #5,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_voice_victory:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_v_vic,a0
        move.l  #31155,d0
        moveq   #5,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

        section fastram_bss,data_p
        even
fs2_sfx_timer:  ds.w 1
fs2_vox_timer:  ds.w 1

        section rom_p,data_p
        even
fs2_music_adpcm: dc.l 0
        section code,code
        even

fs2_play_betty_hull:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_b_hull,a0
        move.l  #25635,d0
        moveq   #4,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_betty_subspace:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_b_sub,a0
        move.l  #53499,d0
        moveq   #5,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

fs2_play_betty_comms:
        movem.l d0-d1/a0,-(sp)
        lea     sfx16_b_com,a0
        move.l  #4779,d0
        moveq   #5,d1
        jsr     p14_trigger_sfx
        movem.l (sp)+,d0-d1/a0
        rts

        section rom_p,data_p
        even
sfx16_laser:     incbin "sfx16_laser.bin"
        even
sfx16_prom:      incbin "sfx16_prom.bin"
        even
sfx16_msl:       incbin "sfx16_msl.bin"
        even
sfx16_boom:      incbin "sfx16_boom.bin"
        even
sfx16_radio:     incbin "sfx16_radio.bin"

        even
sfx16_v_eng:    incbin "sfx16_v_eng.bin"
        even
sfx16_v_kil:    incbin "sfx16_v_kil.bin"
        even
sfx16_v_alr:    incbin "sfx16_v_alr.bin"
        even
sfx16_v_vic:    incbin "sfx16_v_vic.bin"

        even
sfx16_b_hull:   incbin "sfx16_b_hull.bin"
        even
sfx16_b_sub:    incbin "sfx16_b_sub.bin"
        even
sfx16_b_com:    incbin "sfx16_b_com.bin"
        section code,code
