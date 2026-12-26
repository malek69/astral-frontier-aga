        section code,code
; ============================================================================
; solaris_events.i - Lekki interpreter zdarzen i komunikatow #Events (TM-093)
;   Wyzwalane czasowo lub po zestrzeleniu statkow w kampanii M0..M9:
;     - timer 180 kl.: komunikat radiowy otwierajacy misje
;     - timer 600 kl.: ostrzezenie taktyczne / alarm Betty
;     - timer 1200 kl.: potwierdzenie dyrektywy
; ============================================================================

solaris_events_reset:
        clr.w   se_timer
        clr.b   se_stage
        rts

solaris_events_step:
        movem.l d0,-(sp)
        addq.w  #1,se_timer
        move.w  se_timer,d0
        cmp.b   #0,se_stage
        bne.s   .se_s1
        cmp.w   #180,d0
        blt.s   .se_dn
        move.b  #1,se_stage
        jsr     fs2_play_voice_engage
        bra.s   .se_dn
.se_s1: cmp.b   #1,se_stage
        bne.s   .se_s2
        cmp.w   #600,d0
        blt.s   .se_dn
        move.b  #2,se_stage
        jsr     fs2_play_betty_comms
        bra.s   .se_dn
.se_s2: cmp.b   #2,se_stage
        bne.s   .se_dn
        cmp.w   #1200,d0
        blt.s   .se_dn
        move.b  #3,se_stage
        jsr     fs2_play_voice_victory
.se_dn: movem.l (sp)+,d0
        rts

        section fs2_bss,bss_p
        even
se_timer:       ds.w 1
se_stage:       ds.b 1
        even
        section code,code
