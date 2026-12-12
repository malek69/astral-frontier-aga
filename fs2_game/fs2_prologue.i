        section code,code

fs2_run_full_prologue:
        movem.l d0-d7/a0-a4,-(sp)
.pr_intro:
        bsr.w   fs2_stage_intro_video
.pr_hall:
        bsr.w   fs2_stage_main_hall
        cmp.w   #2,d0
        beq.w   .pr_intro
        bsr.w   fs2_stage_cmd_briefing
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        movem.l (sp)+,d0-d7/a0-a4
        rts

fs2_run_mission_briefings:
        movem.l d0-d7/a0-a4,-(sp)
.mb_hall:
        bsr.w   fs2_stage_main_hall
        cmp.w   #2,d0
        bne.s   .mb_nxt
        bsr.w   fs2_stage_intro_video
        bra.s   .mb_hall
.mb_nxt:bsr.w   fs2_stage_cmd_briefing
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        movem.l (sp)+,d0-d7/a0-a4
        rts

ui_reset_cam:
        clr.b   cam_3d_active
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   user_zoom
        move.w  #256,cam_cos
        clr.w   cam_sin
        rts

fs2_stage_intro_video:
        bsr.w   ui_reset_cam
        clr.w   vec_cam_z
        clr.b   vec_cockpit_mode
        move.b  #1,vec_hires_mode
        move.w  #5,vec_light_boost
        move.w  #170,vec_light_y
        move.w  #-150,vec_light_z
        move.w  #450,fs2_pr_timer

.iv_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_render_space_skybox
        bsr.w   ui_clear_zbuf

        ; t = 0..449 (postep spokojnego przelotu kamery)
        move.w  #450,d3
        sub.w   fs2_pr_timer,d3

        ; === UJECIE 1 (t < 150): Majestatyczny przelot obok Stacji Orbitalnej Morik ===
        cmp.w   #150,d3
        bge.w   .iv_s2

        move.w  #120,d0
        move.w  d3,d1
        asr.w   #2,d1
        add.w   d1,d0                   ; powolny, dostojny obrot stacji
        jsr     vec_set_rot_y

        lea     fs2_hp_station_buf,a3
        cmp.l   #"HP3D",(a3)
        bne.w   .iv_txt
        move.w  4(a3),d7
        lea     8(a3),a0
        move.w  #180,d4
        move.w  d3,d0
        muls.w  #2,d0
        sub.w   d0,d4                   ; stacja spokojnie przesuwa sie w kadrze z prawej na lewo
        move.w  #-45,d5
        move.w  #1350,d6
        sub.w   d3,d6                   ; delikatny najazd kamery
        jsr     vec_transform_hp_mesh
        move.w  4(a3),d0
        mulu.w  #12,d0
        lea     8(a3,d0.l),a0
        move.b  #128,vec_base_col
        move.b  #128,d5
        jsr     vec_draw_gouraud_mesh
        bra.w   .iv_txt

.iv_s2: ; === UJECIE 2 (150 <= t < 300): Przelot wzdluz burty krazownika FNS Artemis ===
        cmp.w   #300,d3
        bge.w   .iv_s3

        move.w  d3,d2
        sub.w   #150,d2                 ; d2 = lokalny czas ujecia 0..149
        move.w  #150,d0
        move.w  d2,d1
        asr.w   #3,d1
        add.w   d1,d0                   ; stabilny kat burty krazownika
        jsr     vec_set_rot_y

        lea     fs2_hp_artemis_buf,a3
        cmp.l   #"HP3D",(a3)
        bne.w   .iv_txt
        move.w  4(a3),d7
        lea     8(a3),a0
        move.w  #-260,d4
        move.w  d2,d0
        muls.w  #3,d0
        add.w   d0,d4                   ; FNS Artemis sunie majestatycznie przez kadr
        move.w  #-40,d5
        move.w  #1120,d6
        sub.w   d2,d6
        jsr     vec_transform_hp_mesh
        move.w  4(a3),d0
        mulu.w  #12,d0
        lea     8(a3,d0.l),a0
        move.b  #128,vec_base_col
        move.b  #128,d5
        jsr     vec_draw_gouraud_mesh
        bra.w   .iv_txt

.iv_s3: ; === UJECIE 3 (t >= 300): FNS Artemis w oddali + klucz dwoch mysliwcow Viper Defender ===
        move.w  d3,d2
        sub.w   #300,d2                 ; d2 = lokalny czas ujecia 0..149

        ; FNS Artemis na dalszym planie
        move.w  #175,d0
        jsr     vec_set_rot_y
        lea     fs2_hp_artemis_buf,a3
        cmp.l   #"HP3D",(a3)
        bne.s   .iv_vp1
        move.w  4(a3),d7
        lea     8(a3),a0
        move.w  #-220,d4
        add.w   d2,d4
        move.w  #-75,d5
        move.w  #1680,d6
        jsr     vec_transform_hp_mesh
        move.w  4(a3),d0
        mulu.w  #12,d0
        lea     8(a3,d0.l),a0
        move.b  #128,vec_base_col
        move.b  #128,d5
        jsr     vec_draw_gouraud_mesh

.iv_vp1:; Mysliwiec Viper #1 (prowadzacy)
        move.w  #145,d0
        jsr     vec_set_rot_y
        lea     fs2_hp_viper_buf,a3
        cmp.l   #"HP3D",(a3)
        bne.w   .iv_txt
        move.w  4(a3),d7
        lea     8(a3),a0
        move.w  #-140,d4
        move.w  d2,d0
        muls.w  #3,d0
        add.w   d0,d4
        move.w  #-15,d5
        move.w  #780,d6
        jsr     vec_transform_hp_mesh
        move.w  4(a3),d0
        mulu.w  #12,d0
        lea     8(a3,d0.l),a0
        move.b  #128,vec_base_col
        move.b  #128,d5
        jsr     vec_draw_gouraud_mesh

        ; Mysliwiec Viper #2 (skrzydlowy w szyku)
        move.w  4(a3),d7
        lea     8(a3),a0
        move.w  #-240,d4
        move.w  d2,d0
        muls.w  #3,d0
        add.w   d0,d4
        move.w  #35,d5
        move.w  #880,d6
        jsr     vec_transform_hp_mesh
        move.w  4(a3),d0
        mulu.w  #12,d0
        lea     8(a3,d0.l),a0
        move.b  #128,vec_base_col
        move.b  #128,d5
        jsr     vec_draw_gouraud_mesh

.iv_txt:move.w  #36,d0
        move.w  #324,d1
        move.w  #568,d2
        move.w  #112,d3
        bsr.w   ui_draw_panel

        move.w  #450,d3
        sub.w   fs2_pr_timer,d3
        cmp.w   #150,d3
        bge.s   .tx_2
        lea     fs2_iv_s1a(pc),a2
        lea     chunky_buf+340*640+56,a3
        jsr     fs2_draw_mini_text
        lea     fs2_iv_s1b(pc),a2
        lea     chunky_buf+362*640+56,a3
        jsr     fs2_draw_mini_text
        bra.s   .tx_sk
.tx_2:  cmp.w   #300,d3
        bge.s   .tx_3
        lea     fs2_iv_s2a(pc),a2
        lea     chunky_buf+340*640+56,a3
        jsr     fs2_draw_mini_text
        lea     fs2_iv_s2b(pc),a2
        lea     chunky_buf+362*640+56,a3
        jsr     fs2_draw_mini_text
        bra.s   .tx_sk
.tx_3:  lea     fs2_in_a1_0(pc),a2
        lea     chunky_buf+340*640+56,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a1_1(pc),a2
        lea     chunky_buf+358*640+56,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a1_2(pc),a2
        lea     chunky_buf+376*640+56,a3
        jsr     fs2_draw_mini_text

.tx_sk: lea     fs2_pr_skip(pc),a2
        lea     chunky_buf+410*640+150,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        btst    #6,CIAAPRA
        beq.s   .iv_end
        move.b  kbd_held_raw(pc),d0
        cmp.b   #$40,d0
        beq.s   .iv_end
        cmp.b   #$44,d0
        beq.s   .iv_end
        subq.w  #1,fs2_pr_timer
        bgt.w   .iv_lp
.iv_end:clr.b   vec_hires_mode
        bsr.w   fs2_wait_release
        rts

fs2_iv_s1a: dc.b "XXV WIEK  LUDZKOSC WYRUSZYLA W KOSMOS NIE JAKO ZJEDNOCZONA RASA",0
fs2_iv_s1b: dc.b "PO WIELKIEJ WOJNIE KOLONIE PRZYSIEGLY  NIGDY WIECEJ",0
fs2_iv_s2a: dc.b "MINELO 40 LAT  FEDERACJA WYSYLA TASK FORCE 55 DO UKLADU DURIUS",0
fs2_iv_s2b: dc.b "FNS ARTEMIS  KRAZOWNIK LOTNISKOWIEC PIATEJ FLOTY",0
        even

fs2_stage_main_hall:
        bsr.w   ui_reset_cam
        clr.w   fs2_mh_ang
.mh_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_render_space_skybox
        bsr.w   ui_clear_zbuf

        addq.w  #3,fs2_mh_ang
        move.w  fs2_mh_ang,d2
        jsr     vec_set_rot_y
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        moveq   #0,d4
        move.w  #-35,d5
        move.w  #1650,d6
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        move.w  #16,d0
        move.w  #12,d1
        move.w  #608,d2
        move.w  #36,d3
        bsr.w   ui_draw_panel

        lea     fs2_mh_ship_lbl(pc),a2
        lea     chunky_buf+26*640+28,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_campaign_mission,d0
        lsl.w   #2,d0
        lea     vp_camp_titles,a0
        move.l  (a0,d0.w),a2
        lea     chunky_buf+26*640+240,a3
        jsr     fs2_draw_mini_text

        bsr.w   fs2_get_pilot_rank_ptr
        lea     chunky_buf+26*640+460,a3
        jsr     fs2_draw_mini_text

        move.w  #16,d0
        move.w  #386,d1
        move.w  #608,d2
        move.w  #76,d3
        bsr.w   ui_draw_panel

        lea     fs2_hz_deck(pc),a2
        lea     chunky_buf+404*640+36,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hz_camp(pc),a2
        lea     chunky_buf+422*640+36,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hz_arch(pc),a2
        lea     chunky_buf+440*640+36,a3
        jsr     fs2_draw_mini_text

        bsr.w   fs2_draw_mouse_cursor
        jsr     c2p_160x128_to_aga

        move.b  kbd_held_raw(pc),d0
        cmp.b   #$01,d0
        bne.s   .mh_k2
        bsr.w   fs2_cycle_mission
        bsr.w   fs2_wait_release
        bra.w   .mh_lp
.mh_k2: cmp.b   #$03,d0
        bne.s   .mh_go
        bsr.w   fs2_wait_release
        moveq   #2,d0
        rts
.mh_go: btst    #6,CIAAPRA
        beq.s   .mh_ok
        cmp.b   #$40,d0
        beq.s   .mh_ok
        cmp.b   #$44,d0
        bne.w   .mh_lp
.mh_ok: bsr.w   fs2_wait_release
        moveq   #1,d0
        rts

fs2_stage_cmd_briefing:
        bsr.w   ui_reset_cam
.cb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_render_space_skybox

        move.w  #24,d0
        move.w  #28,d1
        move.w  #592,d2
        move.w  #420,d3
        bsr.w   ui_draw_panel

        lea     fs2_disk_mis_buf+36,a2
        lea     chunky_buf+48*640+48,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+4,a2
        lea     chunky_buf+68*640+48,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+68,a2
        lea     chunky_buf+108*640+48,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+132,a2
        lea     chunky_buf+132*640+48,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+196,a2
        lea     chunky_buf+156*640+48,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_eqp_p0(pc),a2
        tst.b   fs2_loadout_pri
        beq.s   .cb_p
        lea     fs2_mb_eqp_p1(pc),a2
.cb_p:  lea     chunky_buf+264*640+48,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_eqp_s0(pc),a2
        tst.b   fs2_loadout_sec
        beq.s   .cb_s
        lea     fs2_mb_eqp_s1(pc),a2
.cb_s:  lea     chunky_buf+288*640+48,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_go(pc),a2
        lea     chunky_buf+392*640+48,a3
        jsr     fs2_draw_mini_text

        bsr.w   fs2_draw_mouse_cursor
        jsr     c2p_160x128_to_aga

        move.b  kbd_held_raw(pc),d0
        cmp.b   #$01,d0
        bne.s   .cb_k2
        eor.b   #1,fs2_loadout_pri
        bsr.w   fs2_wait_release
        bra.w   .cb_lp
.cb_k2: cmp.b   #$02,d0
        bne.s   .cb_go
        eor.b   #1,fs2_loadout_sec
        bsr.w   fs2_wait_release
        bra.w   .cb_lp
.cb_go: btst    #6,CIAAPRA
        beq.s   .cb_ok
        cmp.b   #$40,d0
        beq.s   .cb_ok
        cmp.b   #$44,d0
        bne.w   .cb_lp
.cb_ok: bsr.w   fs2_wait_release
        rts

fs2_cycle_mission:
        addq.w  #1,fs2_campaign_mission
        cmp.w   #29,fs2_campaign_mission
        blt.s   .cm_ok
        clr.w   fs2_campaign_mission
.cm_ok: move.w  fs2_campaign_mission,d0
        jsr     fs2_load_disk_mission
        rts

ui_clear_zbuf:
        lea     zbuf_3d,a0
        move.l  #153599,d0
        move.l  #$7fff7fff,d1
.zb_lp: move.l  d1,(a0)+
        subq.l  #1,d0
        bcc.s   .zb_lp
        rts

ui_set_rot_y:
        lea     sin_tab_1024,a0
        and.w   #$3ff,d2
        move.w  (a0,d2.w*2),d3
        add.w   #256,d2
        and.w   #$3ff,d2
        move.w  (a0,d2.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        clr.w   2(a2)
        move.w  d3,4(a2)
        clr.w   6(a2)
        move.w  #256,8(a2)
        clr.w   10(a2)
        neg.w   d3
        move.w  d3,12(a2)
        clr.w   14(a2)
        move.w  d1,16(a2)
        rts

ui_draw_panel:
        movem.l d0-d6/a0-a1,-(sp)
        lea     chunky_buf,a0
        mulu.w  #640,d1
        adda.l  d1,a0
        adda.w  d0,a0
        move.w  d3,d4
        subq.w  #1,d4
.up_y:  move.l  a0,a1
        move.w  d2,d5
        subq.w  #1,d5
        move.w  #132,d6
        cmp.w   d3,d4
        beq.s   .up_bd
        tst.w   d4
        beq.s   .up_bd
        move.w  d3,d0
        subq.w  #1,d0
        cmp.w   d0,d4
        beq.s   .up_bd
        bra.s   .up_x
.up_bd: move.w  #158,d6
.up_x:  move.b  d6,(a1)+
        dbf     d5,.up_x
        move.b  #158,(a0)
        move.b  #158,-1(a1)
        adda.w  #640,a0
        dbf     d4,.up_y
        movem.l (sp)+,d0-d6/a0-a1
        rts

fs2_draw_mouse_cursor:
        movem.l d0-d3/a0,-(sp)
        move.w  mouse_x,d0
        move.w  mouse_y,d1
        cmp.w   #632,d0
        blt.s   .mc_xok
        move.w  #632,d0
.mc_xok:tst.w   d0
        bge.s   .mc_xnn
        moveq   #0,d0
.mc_xnn:cmp.w   #471,d1
        blt.s   .mc_yok
        move.w  #471,d1
.mc_yok:tst.w   d1
        bge.s   .mc_ynn
        moveq   #0,d1
.mc_ynn:lea     chunky_buf,a0
        mulu.w  #640,d1
        adda.l  d1,a0
        adda.w  d0,a0
        moveq   #0,d2
.mc_row:moveq   #0,d3
.mc_px: move.b  #255,(a0,d3.w)
        addq.w  #1,d3
        cmp.w   d2,d3
        ble.s   .mc_px
        move.b  #159,(a0,d3.w)
        adda.w  #640,a0
        addq.w  #1,d2
        cmp.w   #11,d2
        blt.s   .mc_row
        movem.l (sp)+,d0-d3/a0
        rts

fs2_wait_release:
        moveq   #8,d0
.wr_l:  jsr     wait_vbl
        dbf     d0,.wr_l
        move.b  #$ff,kbd_held_raw
        rts

fs2_pr_timer:    dc.w 0
fs2_mh_ang:      dc.w 0
fs2_mh_ship_lbl: dc.b "FNS ARTEMIS   VIPER DEFENDER",0
fs2_in_a1_0:     dc.b "FNS ARTEMIS   PIATA FLOTA FEDERACJI SOLARIS",0
fs2_in_a1_1:     dc.b "KPT GILES AHAB CAVILL   DOWODCA SKRZYDLA",0
fs2_in_a1_2:     dc.b "WITAJ NA POKLADZIE PORUCZNIKU ROSS",0
fs2_in_a2_0:     dc.b "ARTEMIS TO HYBRYDA KRAZOWNIKA I LOTNISKOWCA",0
fs2_in_a2_1:     dc.b "NASZA ESKADRA LATA NA VIPERACH I HORNETACH",0
fs2_in_a2_2:     dc.b "PRZYGOTUJ SIE DO OPERACJI EYES IN THE DARK",0
fs2_pr_skip:     dc.b "SPACJA  LPM   PRZEJDZ DO HANGARU FNS ARTEMIS",0
fs2_hz_deck:     dc.b "SPACJA  LPM   ODPRAWA KOMUNIKATORA FLOTY",0
fs2_hz_camp:     dc.b "KLAWISZ 1     ZMIEN OPERACJE KAMPANII SOLARIS",0
fs2_hz_arch:     dc.b "KLAWISZ 3     POWTORZ PRZELOT NAD FNS ARTEMIS",0
fs2_cb_hdr:      dc.b "FLEET COMMUNIQUE   FNS ARTEMIS   KPT CAVILL",0
fs2_mb_eqp_p0:   dc.b "KLAWISZ 1   DZIALKA   MAXIM CANNON",0
fs2_mb_eqp_p1:   dc.b "KLAWISZ 1   DZIALKA   VULCAN GATTLER",0
fs2_mb_eqp_s0:   dc.b "KLAWISZ 2   RAKIETY   RAPIER MSL",0
fs2_mb_eqp_s1:   dc.b "KLAWISZ 2   RAKIETY   PHALANX TORP",0
fs2_mb_go:       dc.b "SPACJA  LPM   START MISJI BOJOWEJ",0
        even

fs2_get_pilot_rank_ptr:
        move.w  fs2_total_kills,d0
        cmp.w   #40,d0
        bge.s   .rk4
        cmp.w   #25,d0
        bge.s   .rk3
        cmp.w   #12,d0
        bge.s   .rk2
        cmp.w   #4,d0
        bge.s   .rk1
        lea     fs2_rk0(pc),a2
        rts
.rk1:   lea     fs2_rk1(pc),a2
        rts
.rk2:   lea     fs2_rk2(pc),a2
        rts
.rk3:   lea     fs2_rk3(pc),a2
        rts
.rk4:   lea     fs2_rk4(pc),a2
        rts


fs2_rk0: dc.b "RANGA: KADET SOLARIS",0
fs2_rk1: dc.b "RANGA: CHORAZY SOLARIS",0
fs2_rk2: dc.b "RANGA: PORUCZNIK FLOTY",0
fs2_rk3: dc.b "RANGA: KOMANDOR SOLARIS",0
fs2_rk4: dc.b "RANGA: KAPITAN FLOTY",0
        even


fs2_campaign_mission: dc.w 0
fs2_total_kills:      dc.w 0
fs2_loadout_pri:      dc.b 0
fs2_loadout_sec:      dc.b 0
        even

fs2_stage_chapter1_outro:
        bsr.w   ui_reset_cam
        move.w  #240,fs2_pr_timer
.co_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     fs2_render_space_skybox
        move.w  #40,d0
        move.w  #170,d1
        move.w  #560,d2
        move.w  #120,d3
        bsr.w   ui_draw_panel
        lea     fs2_out_0(pc),a2
        lea     chunky_buf+196*640+70,a3
        jsr     fs2_draw_mini_text
        lea     fs2_out_1(pc),a2
        lea     chunky_buf+224*640+70,a3
        jsr     fs2_draw_mini_text
        jsr     c2p_160x128_to_aga
        btst    #6,CIAAPRA
        beq.s   .co_dn
        subq.w  #1,fs2_pr_timer
        bgt.s   .co_lp
.co_dn: bsr.w   fs2_wait_release
        rts

fs2_out_0: dc.b "SOLARIS AKT 1 UKONCZONY   SEKTOR ZABEZPIECZONY",0
fs2_out_1: dc.b "FNS ARTEMIS POWRACA DO BAZY FLOTY",0
        even

fs2_wpn_primary:      dc.w 0
fs2_wpn_secondary:    dc.w 0
        even

        section rom_p,data_p
        even
fs2_sky_nebula: incbin "data/sky_nebula.raw"
        section code,code
