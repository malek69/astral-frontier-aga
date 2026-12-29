        lea     fs2_vic_4(pc),a2
        lea     chunky_buf+202*640+136,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_kills,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+202*640+360,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_hull(pc),a2
        lea     chunky_buf+222*640+136,a3
        jsr     fs2_draw_mini_text
        move.w  player_hull,d0
        bpl.s   .vh_pos
        moveq   #0,d0
.vh_pos:lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+222*640+360,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_shd(pc),a2
        lea     chunky_buf+242*640+136,a3
        jsr     fs2_draw_mini_text
        move.w  player_shield,d0
        bpl.s   .vs_pos
        moveq   #0,d0
.vs_pos:lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+242*640+360,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_wave(pc),a2
        lea     chunky_buf+262*640+136,a3
        jsr     fs2_draw_mini_text
        move.b  se_wave,d0
        add.b   #'1',d0
        lea     hud_wave_lbl,a2
        move.b  d0,5(a2)
        lea     chunky_buf+262*640+360,a3
        jsr     fs2_draw_mini_text

        jsr     fs2_get_pilot_rank_ptr
        lea     chunky_buf+286*640+136,a3
        jsr     fs2_draw_mini_text

        ; Zapowiedz nastepnej operacji kampanii
        lea     fs2_vic_next(pc),a2
        lea     chunky_buf+308*640+136,a3
        jsr     fs2_draw_mini_text
        move.w  fs2_campaign_mission,d0
        addq.w  #1,d0
        cmp.w   #9,d0
        bgt.s   .vn_fin
        lsl.w   #2,d0
        lea     vp_camp_titles,a0
        move.l  (a0,d0.w),a2
        bra.s   .vn_dr
.vn_fin:lea     fs2_vic_fin(pc),a2
.vn_dr: lea     chunky_buf+308*640+300,a3
        jsr     fs2_draw_mini_text

        lea     chunky_buf+336*640+210,a3
        moveq   #'A',d0
        lea     fs2_vic_5(pc),a2
        jsr     fs2_draw_pad_hint

        jsr     c2p_160x128_to_aga

        tst.b   lmb_latched
        bne.s   .vc_rst
        btst    #6,CIAAPRA
        beq.s   .vc_rst
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_RED,d0
        bne.s   .vc_rst
        btst    #CD32B_BLUE,d0
        bne.s   .vc_rst
        cmp.b   #$40,kbd_latched_raw
        beq.s   .vc_rst
        cmp.b   #$44,kbd_latched_raw
        beq.s   .vc_rst
        cmp.b   #$40,kbd_held_raw
        beq.s   .vc_rst
        cmp.b   #$45,kbd_held_raw
        beq.s   .vc_rst
        bra.w   .vc_lp

.vc_rst:clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        jsr     fs2_play_radio_sfx
.rel_v: btst    #6,CIAAPRA
        beq.s   .rel_v
        move.w  fs2_kills,d0
        add.w   d0,fs2_total_kills
        move.w  fs2_campaign_mission,d0
        addq.w  #1,d0
        cmp.w   #3,d0
        bne.s   .vc_c6
        jsr     fs2_stage_chapter1_outro
        moveq   #3,d0
        bra.s   .vc_nxm
.vc_c6: cmp.w   #6,d0
        bne.s   .vc_c10
        jsr     fs2_stage_chapter1_outro
        moveq   #6,d0
        bra.s   .vc_nxm
.vc_c10:cmp.w   #29,d0
        blt.s   .vc_nxm
        ; Koniec kampanii (29 misji m00..m28): NIE laduj nieistniejacego m29.pak!
        jsr     fs2_stage_campaign_finale
        move.w  d0,d1
        moveq   #0,d0
        move.w  d0,fs2_campaign_mission
        bsr.w   fs2_load_disk_mission
        tst.w   d1
        beq.s   .vc_nxm2
        jsr     fs2_stage_main_hall
        bra.s   .vc_nxm2
.vc_nxm:move.w  d0,fs2_campaign_mission
        bsr.w   fs2_load_disk_mission
.vc_nxm2:
        jsr     fs2_run_mission_briefings
        jsr     fs2_init_campaign_mission
        movem.l (sp)+,d0-d7/a0-a3
.cv_dn: rts

fs2_vic_1:      dc.b "RAPORT PO MISJI   OPERACJA UKONCZONA",0
fs2_vic_2:      dc.b "SEKTOR CAPELLA ZABEZPIECZONY",0
fs2_vic_3:      dc.b "ESKADRA VIPER UTRZYMALA POZYCJE",0
fs2_vic_4:      dc.b "POTWIERDZONE ZESTRZELENIA",0
fs2_vic_hull:   dc.b "POZOSTALY KADLUB",0
fs2_vic_shd:    dc.b "POZOSTALE TARCZE",0
fs2_vic_wave:   dc.b "OSIAGNIETA FALA",0
fs2_vic_next:   dc.b "NASTEPNA OPERACJA",0
fs2_vic_fin:    dc.b "KONTYNUACJA KAMPANII",0
fs2_vic_5:      dc.b "DALEJ   SPACJA   LPM",0
        even


; ============================================================================
; EKRAN PORAZKI / KATAPULTOWANIA GTVA (GDY TARCZE GRACZA SPADNA DO ZERA)
; ============================================================================
fs2_check_defeat:
        tst.w   player_hull
        bgt.w   .cd_dn
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_boom_sfx
        jsr     fs2_play_voice_alert

.df_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick

        jsr     fs2_render_space_skybox

        ; Czerwono-pomaranczowa ramka alarmowa (X=24..296, Y=48..196)
        lea     chunky_buf+158*640+184,a0
        move.w  #271,d0
.dh_lp: move.b  #190,(a0,d0.w)
        move.b  #190,148*640(a0,d0.w)
        move.b  #186,28*640(a0,d0.w)
        dbf     d0,.dh_lp
        move.w  #148,d1
.dv_lp: move.b  #190,(a0)
        move.b  #190,271(a0)
        adda.w  #640,a0
        dbf     d1,.dv_lp

        lea     fs2_def_1(pc),a2
        lea     chunky_buf+168*640+228,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_2(pc),a2
        lea     chunky_buf+198*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_3(pc),a2
        lea     chunky_buf+216*640+200,a3
        jsr     fs2_draw_mini_text

        lea     chunky_buf+278*640+216,a3
        moveq   #'A',d0
        lea     fs2_def_4(pc),a2
        jsr     fs2_draw_pad_hint

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .df_rst
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_RED,d0
        bne.s   .df_rst
        btst    #CD32B_BLUE,d0
        bne.s   .df_rst
        cmp.b   #$40,kbd_held_raw
        beq.s   .df_rst
        cmp.b   #$45,kbd_held_raw
        beq.s   .df_rst
        bra.w   .df_lp

.df_rst:move.b  #$ff,kbd_held_raw
.rel_d: btst    #6,CIAAPRA
        beq.s   .rel_d
        jsr     fs2_init_campaign_mission
        movem.l (sp)+,d0-d7/a0-a3
.cd_dn: rts

fs2_def_1:      dc.b "KADLUB PRZEBITY  KATAPULTOWANIE",0
fs2_def_2:      dc.b "MYSLIWIEC VIPER DEFENDER ZNISZCZONY",0
fs2_def_3:      dc.b "SEKTOR DURIUS UTRACONY",0
fs2_def_4:      dc.b "PONOW   SPACJA   LPM",0
        even

; ============================================================================
; TRWALY ZAPIS I ODCZYT STANU KAMPANII NA DYSK (fs2_save.dat via dos.library)
; ============================================================================


; ============================================================================
; BEZPIECZNE DOCZYTYWANIE 5 EKRANOW Z DYSKU (data/*.raw) PRZED sys_takeover
; ============================================================================
