        section code,code

fs2_run_full_prologue:
        movem.l d0-d7/a0-a4,-(sp)
.pr_intro:
        bsr.w   fs2_stage_intro_video
.pr_hall:
        bsr.w   fs2_stage_main_hall
        cmp.w   #2,d0
        beq.w   .pr_intro
        cmp.w   #3,d0
        beq.w   .pr_skip_br
        bsr.w   fs2_stage_cmd_briefing
.pr_skip_br:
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
        bne.s   .mb_chk3
        bsr.w   fs2_stage_intro_video
        bra.w   .mb_hall
.mb_chk3:cmp.w  #3,d0
        beq.w   .mb_skip_br
        bsr.w   fs2_stage_cmd_briefing
.mb_skip_br:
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
        moveq   #A3D_VIEW_HUD,d0        ; czysty widescreen 16:9 Y=56..415 jak w grze!
        jsr     a3d_scene_set_viewport
        clr.w   vec_cam_z
        clr.b   vec_cockpit_mode
        move.b  #1,vec_hires_mode
        clr.w   vec_light_boost
        move.w  #245,vec_light_y
        move.w  #-245,vec_light_z
        move.w  #600,fs2_pr_timer
        move.b  #$ff,kbd_latched_raw
        clr.b   lmb_latched

.iv_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_render_space_skybox

        ; ====================================================================
        ; KINEMATOGRAFICZNE INTRO 3D (600 klatek = 12s, 4 akty, lot dziobem do przodu)
        ; ====================================================================
        jsr     clear_zbuffer_hud
        lea     fs2_starfield_3d,a0
        move.w  #64,d7
        jsr     aura3d_draw_starfield

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        cmp.w   #150,d3
        bge.w   .iv_sc2

        ; --- AKT I (t=0..149): Krazownik FNS Artemis (yaw=52 -> lot w prawo-przod) + eskorta Viper ---
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  #180,d0
        moveq   #4,d1
        moveq   #0,d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        move.w  #-320,d4
        add.w   d3,d4                   ; X: -320 -> -171 (zgodnie z yaw=52!)
        move.w  #85,d5
        move.w  #2750,d6
        add.w   d3,d6                   ; Z: 2750 -> 2899 (zgodnie z yaw=52!)
        lea     fs2_capital_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_capital_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_capital_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Obracajacy sie pierscien radarowy 3D na nadbudowce FNS Artemis
        move.w  vbl_tick+2,d0
        lsl.w   #2,d0
        moveq   #0,d1
        moveq   #0,d2
        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        move.w  #-320,d4
        add.w   d3,d4
        move.w  #165,d5
        move.w  #2750,d6
        add.w   d3,d6
        lea     fs2_radar_ring_tris,a0
        lea     fs2_radar_ring_verts,a1
        lea     uv_tex_bank,a2
        lea     fs2_proj_verts,a3
        moveq   #16,d7
        jsr     draw_subobject_v2

        ; Viper Defender #1: leci dziobem w prawo-przod (yaw=64 -> +X, roll=-14)
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  #192,d0
        moveq   #-6,d1
        moveq   #-14,d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        move.w  #-420,d4
        move.w  d3,d0
        muls.w  #5,d0
        add.w   d0,d4                   ; X: -420 -> +325 (dziobem w prawo!)
        move.w  #-25,d5
        move.w  d3,d0
        asr.w   #2,d0
        add.w   d0,d5
        move.w  #1950,d6
        lea     fs2_hercules_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_hercules_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        bra.w   .iv_ui

.iv_sc2:
        cmp.w   #300,d3
        bge.w   .iv_sc3

        ; --- AKT II (t=150..299): Czysta mapa gwiezdna Solarisa z m1_vn.txt (bez statkow zaslaniajacych!) ---
        bsr.w   fs2_draw_solaris_starmap
        bra.w   .iv_ui

.iv_sc3:
        cmp.w   #450,d3
        bge.w   .iv_sc4

        ; --- AKT III (t=300..449): Starcie w sektorze Albion (Fregata Fenris + Viper w zwrocie bojowym + iskry 3D!) ---
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  #196,d0
        moveq   #6,d1
        moveq   #0,d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        sub.w   #300,d3
        move.w  #-280,d4
        move.w  d3,d0
        lsl.w   #1,d0
        add.w   d0,d4                   ; Fenris leci w prawo (yaw=68)
        move.w  #65,d5
        move.w  #2150,d6
        lea     fs2_fenris_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_fenris_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Viper Defender: szybki przelot w lewo-przod (yaw=168 -> -X, -Z, przechyl roll=-26)
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  #40,d0
        moveq   #-8,d1
        moveq   #-26,d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        sub.w   #300,d3
        move.w  #360,d4
        move.w  d3,d0
        muls.w  #4,d0
        sub.w   d0,d4                   ; X: +360 -> -236 (w lewo!)
        move.w  #-20,d5
        move.w  #1680,d6
        move.w  d3,d0
        muls.w  #4,d0
        sub.w   d0,d6                   ; Z: 1680 -> 1084 (w przod!)
        lea     fs2_hercules_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_hercules_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Iskry czasteczkowe 3D na tarczach fregaty podczas ostrzalu!
        move.w  vbl_tick+2,d0
        and.w   #3,d0
        bne.s   .iv_no_sp
        movem.l d3-d7/a0-a3,-(sp)
        moveq   #0,d0
        moveq   #65,d1
        move.w  #2000,d2
        move.b  #188,d3
        moveq   #12,d7
        jsr     aura3d_spawn_particles
        movem.l (sp)+,d3-d7/a0-a3
.iv_no_sp:
        jsr     aura3d_update_draw_particles
        ; Wielowarstwowa bitwa Solarisa w Akcie III:
        ;   3 wiazki laserowe z wiezyczek + robaczki UMF_WORM + Copper BPLCON1 shake!
        move.w  vbl_tick+2,d0
        and.w   #15,d0
        cmp.w   #6,d0
        bgt.s   .iv_no_bm
        movem.l d3-d7/a0-a3,-(sp)
        move.w  #80,d0
        move.w  #195,d1
        move.w  #430,d2
        move.w  #240,d3
        jsr     fs2_draw_pbeam_seg      ; wiazka glowna (dziob -> srodek)
        move.w  #140,d0
        move.w  #140,d1
        move.w  #510,d2
        move.w  #205,d3
        jsr     fs2_draw_pbeam_seg      ; wiezyczka gorna
        move.w  #210,d0
        move.w  #285,d1
        move.w  #470,d2
        move.w  #215,d3
        jsr     fs2_draw_pbeam_seg      ; wiezyczka dolna
        lea     fs2_act3_worms(pc),a0
        jsr     a3d_worm_list_run       ; proceduralne wyladowania UMF_WORM na tarczach!
        move.b  #3,spr_shake_timer      ; lekki Copper BPLCON1 shake (0% CPU!)
        movem.l (sp)+,d3-d7/a0-a3
.iv_no_bm:
        bra.w   .iv_ui

.iv_sc4:
        ; --- AKT IV (t=450..599): Heroiczny przelot Vipera Porucznika Rossa na wprost kamery (yaw=132) ---
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  #4,d0
        moveq   #-6,d1
        moveq   #-10,d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        sub.w   #450,d3
        move.w  #90,d4
        sub.w   d3,d4                   ; X: +90 -> -59 (leci dziobem w strone widza!)
        move.w  #-10,d5
        move.w  #1720,d6
        move.w  d3,d0
        muls.w  #5,d0
        sub.w   d0,d6                   ; Z: 1720 -> 975 (zblizenie na pierwszego planu!)
        lea     fs2_hercules_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_hercules_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

.iv_ui:
        ; Czysty kinowy widescreen 16:9 (gorny pas Y=0..55, dolny pas Y=416..479, okno 3D Y=56..415!)
        movem.l d0-d1/a0,-(sp)
        lea     chunky_buf,a0
        move.w  #(56*640/4)-1,d0
        moveq   #0,d1
.iv_lt: move.l  d1,(a0)+
        dbf     d0,.iv_lt
        lea     chunky_buf+54*640,a0
        move.w  #319,d0
        move.l  #$92929292,d1
.iv_tl: move.l  d1,(a0)+
        dbf     d0,.iv_tl
        lea     chunky_buf+416*640,a0
        move.w  #(64*640/4)-1,d0
        moveq   #0,d1
.iv_lb: move.l  d1,(a0)+
        dbf     d0,.iv_lb
        lea     chunky_buf+416*640,a0
        move.w  #319,d0
        move.l  #$92929292,d1
.iv_bl: move.l  d1,(a0)+
        dbf     d0,.iv_bl
        movem.l (sp)+,d0-d1/a0

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        cmp.w   #150,d3
        bge.s   .hd_2
        lea     fs2_iv_hdr_l(pc),a2
        bra.s   .hd_dr
.hd_2:  cmp.w   #300,d3
        bge.s   .hd_3
        lea     fs2_iv_hdr_l2(pc),a2
        bra.s   .hd_dr
.hd_3:  cmp.w   #450,d3
        bge.s   .hd_4
        lea     fs2_iv_hdr_l3(pc),a2
        bra.s   .hd_dr
.hd_4:  lea     fs2_iv_hdr_l4(pc),a2
.hd_dr: lea     chunky_buf+22*640+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_iv_hdr_r(pc),a2
        lea     chunky_buf+22*640+440,a3
        jsr     fs2_draw_mini_text

        move.w  #600,d3
        sub.w   fs2_pr_timer,d3
        cmp.w   #150,d3
        bge.s   .tx_2
        lea     fs2_iv_s1a(pc),a2
        lea     chunky_buf+426*640+36,a3
        jsr     fs2_draw_mini_text
        lea     fs2_iv_s1b(pc),a2
        lea     chunky_buf+442*640+36,a3
        jsr     fs2_draw_mini_text
        bra.w   .tx_sk
.tx_2:  cmp.w   #300,d3
        bge.s   .tx_3
        lea     fs2_iv_s2a(pc),a2
        lea     chunky_buf+426*640+36,a3
        jsr     fs2_draw_mini_text
        lea     fs2_iv_s2b(pc),a2
        lea     chunky_buf+442*640+36,a3
        jsr     fs2_draw_mini_text
        bra.w   .tx_sk
.tx_3:  cmp.w   #450,d3
        bge.s   .tx_4
        lea     fs2_iv_s3a,a2
        lea     chunky_buf+426*640+36,a3
        jsr     fs2_draw_mini_text
        lea     fs2_iv_s3b,a2
        lea     chunky_buf+442*640+36,a3
        jsr     fs2_draw_mini_text
        bra.s   .tx_sk
.tx_4:  lea     fs2_iv_s4a,a2
        lea     chunky_buf+426*640+36,a3
        jsr     fs2_draw_mini_text
        lea     fs2_iv_s4b,a2
        lea     chunky_buf+442*640+36,a3
        jsr     fs2_draw_mini_text

.tx_sk: lea     chunky_buf+444*640+420,a3
        moveq   #'A',d0
        lea     fs2_pr_skip(pc),a2
        jsr     fs2_draw_pad_hint

        move.w  #600,d0
        sub.w   fs2_pr_timer,d0
        cmp.w   #2,d0
        blt.s   .iv_c2p_full
        cmp.w   #150,d0
        beq.s   .iv_c2p_full
        cmp.w   #151,d0
        beq.s   .iv_c2p_full
        cmp.w   #300,d0
        beq.s   .iv_c2p_full
        cmp.w   #301,d0
        beq.s   .iv_c2p_full
        cmp.w   #450,d0
        beq.s   .iv_c2p_full
        cmp.w   #451,d0
        beq.s   .iv_c2p_full
        jsr     c2p_win_range_to_aga    ; w intro tylko okno 3D Y=55..416 (-25% Chip RAM!)
        bra.s   .iv_c2p_dn
.iv_c2p_full:
        jsr     c2p_160x128_to_aga      ; odswiez napisy/belki na starcie kazdego aktu
.iv_c2p_dn:
        tst.b   lmb_latched
        bne.s   .iv_end
        btst    #6,CIAAPRA
        beq.s   .iv_end
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_RED,d0
        bne.s   .iv_end
        btst    #CD32B_BLUE,d0
        bne.s   .iv_end
        move.b  kbd_latched_raw,d0
        cmp.b   #$40,d0
        beq.s   .iv_end
        cmp.b   #$44,d0
        beq.s   .iv_end
        move.b  kbd_held_raw,d0
        cmp.b   #$40,d0
        beq.s   .iv_end
        cmp.b   #$44,d0
        beq.s   .iv_end
        subq.w  #1,fs2_pr_timer
        bgt.w   .iv_lp
.iv_end:clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        clr.w   vec_cam_z
        clr.b   vec_hires_mode
        bsr.w   fs2_wait_release
        rts

fs2_iv_hdr_l:  dc.b "SOLARIS   AKT I   TASK FORCE 55",0
fs2_iv_hdr_l2: dc.b "SOLARIS   AKT II  MAPA SEKTORA",0
fs2_iv_hdr_l3: dc.b "SOLARIS   AKT III SEKTOR ALBION",0
fs2_iv_hdr_l4: dc.b "SOLARIS   AKT IV  ESKADRA ALPHA",0
fs2_iv_hdr_r:  dc.b "FNS ARTEMIS   MORIK - DURIUS",0
fs2_iv_s1a: dc.b "KPT GILES AHAB CAVILL  WITAJ NA POKLADZIE FNS ARTEMIS",0
fs2_iv_s1b: dc.b "HYBRYDA KRAZOWNIKA I LOTNISKOWCA PIATEJ FLOTY",0
fs2_iv_s2a: dc.b "KPT MARIS RAMLY  NADESZLY ROZKAZY OD ADM. MATELJANA",0
fs2_iv_s2b: dc.b "ARTEMIS DOLACZA DO TASK FORCE 55  KIERUNEK: DURIUS",0
        even

; ============================================================================
; fs2_draw_solaris_starmap: oryginalna mapa 9 ukladow z m1_vn.txt Solarisa!
;   Zielony (#55) = Federacja, Zolty (#190) = Durius/Akkad, Czerwony (#184) = Elam
; ============================================================================
fs2_draw_solaris_starmap:
        movem.l d0-d4/a0-a4,-(sp)
        lea     .sm_nodes(pc),a4
        moveq   #8,d4
.sm_lp: move.w  (a4)+,d0                ; x
        move.w  (a4)+,d1                ; y
        move.b  (a4)+,d2                ; kolor
        addq.l  #1,a4                   ; pad
        move.l  (a4)+,a2                ; nazwa
        lea     chunky_buf,a0
        move.w  d1,d3
        mulu.w  #640,d3
        add.l   d3,a0
        add.w   d0,a0
        ; 5x5 swiecacy wezel ukladu
        move.b  d2,-641(a0)
        move.b  d2,-640(a0)
        move.b  d2,-639(a0)
        move.b  d2,-1(a0)
        move.b  #255,(a0)
        move.b  d2,1(a0)
        move.b  d2,639(a0)
        move.b  d2,640(a0)
        move.b  d2,641(a0)
        lea     8(a0),a3
        sub.w   #4*640,a3
        jsr     fs2_draw_mini_text
        dbf     d4,.sm_lp
        movem.l (sp)+,d0-d4/a0-a4
        rts
.sm_nodes:
        dc.w 160,210
        dc.b 55,0
        dc.l .sm_bast
        dc.w 204,225
        dc.b 55,0
        dc.l .sm_shen
        dc.w 275,225
        dc.b 55,0
        dc.l .sm_morik
        dc.w 352,250
        dc.b 190,0
        dc.l .sm_durius
        dc.w 416,240
        dc.b 190,0
        dc.l .sm_akkad
        dc.w 192,125
        dc.b 184,0
        dc.l .sm_alph
        dc.w 243,145
        dc.b 184,0
        dc.l .sm_acti
        dc.w 358,150
        dc.b 184,0
        dc.l .sm_makk
        dc.w 403,140
        dc.b 184,0
        dc.l .sm_qass
.sm_bast:   dc.b "BAST",0
.sm_shen:   dc.b "SHEN KUO",0
.sm_morik:  dc.b "MORIK",0
.sm_durius: dc.b "DURIUS",0
.sm_akkad:  dc.b "AKKAD",0
.sm_alph:   dc.b "ALPHARD",0
.sm_acti:   dc.b "ACTIUM",0
.sm_makk:   dc.b "MAKKAH",0
.sm_qass:   dc.b "QASSAN",0
        even

fs2_stage_main_hall:
        bsr.w   ui_reset_cam
        clr.w   fs2_mh_ang
        clr.w   mh_idle_cnt
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
.mh_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        ; TM-071: automatyczny kinowy samograj po 10 s (500 kl.) bezczynnosci!
        addq.w  #1,mh_idle_cnt
        cmp.w   #500,mh_idle_cnt
        blt.s   .mh_no_auto
        clr.w   mh_idle_cnt
        jsr     solaris_run_techdemo
        bra.w   .mh_lp
.mh_no_auto:
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_hud

        move.b  #1,cam_3d_active
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   user_zoom
        lea     cam_m00,a0
        move.w  #256,(a0)
        clr.w   2(a0)
        clr.w   4(a0)
        clr.w   6(a0)
        move.w  #256,8(a0)
        clr.w   10(a0)
        clr.w   12(a0)
        clr.w   14(a0)
        move.w  #256,16(a0)
        moveq   #A3D_VIEW_HUD,d0        ; czysty widescreen 16:9 Y=56..415 w hangarze FNS Artemis!
        jsr     a3d_scene_set_viewport
        addq.w  #3,fs2_mh_ang
        move.w  fs2_mh_ang,d2
        bsr.w   ui_set_rot_y
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        moveq   #0,d4
        move.w  #-35,d5
        move.w  #1450,d6
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Czysta gorna belka hangaru FNS Artemis (Y=0..55, taka sama jak w grze!)
        movem.l d0-d1/a0,-(sp)
        lea     chunky_buf,a0
        move.w  #(56*640/4)-1,d0
        move.l  #$80808080,d1
.mh_tb: move.l  d1,(a0)+
        dbf     d0,.mh_tb
        lea     chunky_buf+54*640,a0
        move.w  #159,d0
        move.l  #$90909090,d1
.mh_tl1:move.l  d1,(a0)+
        dbf     d0,.mh_tl1
        lea     chunky_buf+55*640,a0
        move.w  #159,d0
        move.l  #$92929292,d1
.mh_tl2:move.l  d1,(a0)+
        dbf     d0,.mh_tl2
        movem.l (sp)+,d0-d1/a0

        lea     fs2_mh_ship_lbl(pc),a2
        lea     chunky_buf+20*640+18,a3
        jsr     fs2_draw_mini_text

        ; Wyswietl tytul aktywnie wczytanej misji z dysku (fs2_disk_mis_buf+4) lub fallback z tablicy
        lea     fs2_disk_mis_buf,a2
        cmp.l   #"SLRM",(a2)+
        beq.s   .mh_t_ok
        move.w  fs2_campaign_mission,d0
        cmp.w   #9,d0
        ble.s   .mh_t_fb
        moveq   #9,d0
.mh_t_fb:lsl.w   #2,d0
        lea     vp_camp_titles,a0
        move.l  (a0,d0.w),a2
.mh_t_ok:lea     chunky_buf+20*640+210,a3
        jsr     fs2_draw_mini_text

        bsr.w   fs2_get_pilot_rank_ptr
        lea     chunky_buf+20*640+468,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_deck_lbl(pc),a2
        lea     chunky_buf+38*640+18,a3
        jsr     fs2_draw_mini_text
        lea     fs2_mh_kill_lbl(pc),a2
        lea     chunky_buf+38*640+468,a3
        jsr     fs2_draw_mini_text
        move.w  fs2_total_kills,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+38*640+560,a3
        jsr     fs2_draw_mini_text

        move.w  #16,d0
        move.w  #366,d1
        move.w  #608,d2
        move.w  #106,d3
        bsr.w   ui_draw_panel

        ; Podswietl aktywny wiersz pod kursorem myszy (Mainhall FS2 Open)
        move.w  mouse_y,d0
        cmp.w   #372,d0
        blt.s   .mh_txt
        cmp.w   #464,d0
        bgt.s   .mh_txt
        sub.w   #374,d0
        lsr.w   #4,d0
        cmp.w   #5,d0
        ble.s   .mh_hl_ok
        moveq   #5,d0
.mh_hl_ok:
        mulu.w  #15,d0
        add.w   #374,d0
        mulu.w  #640,d0
        lea     chunky_buf+24,a0
        adda.l  d0,a0
        moveq   #12,d1
.mh_hl_y:move.w  #591,d2
.mh_hl_x:move.b  #150,(a0,d2.w)
        dbf     d2,.mh_hl_x
        adda.w  #640,a0
        dbf     d1,.mh_hl_y

.mh_txt:lea     fs2_hz_deck(pc),a2
        lea     chunky_buf+374*640+52,a3
        jsr     fs2_draw_mini_text
        lea     chunky_buf+389*640+28,a3
        moveq   #'X',d0
        jsr     fs2_draw_pad_badge
        lea     fs2_hz_camp(pc),a2
        lea     chunky_buf+389*640+52,a3
        jsr     fs2_draw_mini_text
        lea     chunky_buf+404*640+28,a3
        moveq   #'Y',d0
        jsr     fs2_draw_pad_badge
        lea     fs2_hz_test(pc),a2
        lea     chunky_buf+404*640+52,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hz_arch(pc),a2
        lea     chunky_buf+419*640+52,a3
        jsr     fs2_draw_mini_text
        lea     chunky_buf+434*640+28,a3
        moveq   #'B',d0
        jsr     fs2_draw_pad_badge
        lea     fs2_hz_tdemo(pc),a2
        lea     chunky_buf+434*640+52,a3
        jsr     fs2_draw_mini_text
        lea     chunky_buf+449*640+28,a3
        moveq   #'A',d0
        lea     fs2_mh_pad_go(pc),a2
        jsr     fs2_draw_pad_hint
        lea     fs2_mh_help_hint(pc),a2
        lea     chunky_buf+449*640+340,a3
        jsr     fs2_draw_mini_text

        bsr.w   fs2_draw_mouse_cursor
        ; Dirty-band C2P w hangarze (inspiracja amiga-50fps):
        ; - pelne 480 linii na starcie i co 4 klatki (kursor/podswietlenie menu)
        ; - w pozostalych klatkach tylko pas 3D Y=56..365 (-35% zapisow do Chip RAM!)
        move.w  mh_idle_cnt,d0
        cmp.w   #2,d0
        ble.s   .mh_c2p_full
        and.w   #3,d0
        beq.s   .mh_c2p_full
        moveq   #56,d1
        move.w  #365,d2
        jsr     c2p_band_to_aga
        bra.s   .mh_c2p_dn
.mh_c2p_full:
        jsr     c2p_160x128_to_aga
.mh_c2p_dn:

        ; Obsluga pada THEA1200 w Mainhall (wybor misji i start bez myszy!)
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_GREEN,d0         ; X -> zmien misje
        bne.w   .mh_act1
        btst    #CD32B_YELLOW,d0        ; Y -> poligon testowy
        bne.w   .mh_act2
        btst    #CD32B_BLUE,d0          ; B -> Techdemo 3D
        bne.w   .mh_act4
        btst    #CD32B_RED,d0           ; A -> start wybranej misji
        bne.w   .mh_ok

        ; Sprawdz klikniecie LPM w menu Mainhall (mouse_y dzieli panel na 4 opcje)
        tst.b   lmb_latched
        bne.s   .mh_lmb
        btst    #6,CIAAPRA
        bne.s   .mh_kbd
.mh_lmb:clr.b   lmb_latched
        move.w  mouse_y,d1
        cmp.w   #394,d1
        blt.w   .mh_ok
        cmp.w   #410,d1
        blt.w   .mh_act1
        cmp.w   #426,d1
        blt.w   .mh_act2
        cmp.w   #442,d1
        blt.w   .mh_act3
        cmp.w   #462,d1
        blt.w   .mh_act4
        bra.w   .mh_ok

.mh_kbd:move.b  kbd_latched_raw,d0
        cmp.b   #$ff,d0
        bne.s   .mh_kgo
        move.b  kbd_held_raw,d0
.mh_kgo:move.b  #$ff,kbd_latched_raw
        cmp.b   #$01,d0
        beq.s   .mh_act1
        cmp.b   #$02,d0
        beq.s   .mh_act2
        cmp.b   #$3e,d0
        beq.s   .mh_act2
        cmp.b   #$03,d0
        beq.w   .mh_act3
        cmp.b   #$04,d0
        beq.w   .mh_act4
        cmp.b   #$25,d0                 ; klawisz H -> pomoc / klawiszologia
        beq.w   .mh_help
        cmp.b   #$37,d0                 ; klawisz M -> mapa gwiezdna Solarisa
        beq.w   .mh_map
        cmp.b   #$40,d0
        beq.s   .mh_ok
        cmp.b   #$44,d0
        beq.s   .mh_ok
        bra.w   .mh_lp

.mh_act1:
        clr.b   fs2_is_polygon
        bsr.w   fs2_cycle_mission
        bsr.w   fs2_wait_release
        bra.w   .mh_lp
.mh_act2:
        move.b  #1,fs2_is_polygon
        bsr.w   fs2_wait_release
        moveq   #3,d0                   ; pomin odprawę -> od razu poligon 3D Gauntlet!
        rts
.mh_act4:
        ; TM-069: samodzielny, czysty Showcase 3D wszystkich 6 modeli Solaris!
        bsr.w   fs2_wait_release
        jsr     solaris_run_techdemo
        bra.w   .mh_lp
.mh_help:
        bsr.w   fs2_wait_release
        bsr.w   fs2_stage_help_screen
        bra.w   .mh_lp
.mh_map:
        bsr.w   fs2_wait_release
        bsr.w   fs2_stage_map_screen
        bra.w   .mh_lp
.mh_act3:
        bsr.w   fs2_wait_release
        moveq   #2,d0
        rts
.mh_ok: clr.b   fs2_is_polygon
        bsr.w   fs2_wait_release
        moveq   #1,d0
        rts

; ============================================================================
; fs2_stage_help_screen: ekran pomocy i klawiszologii (klawisz H z hangaru)
; ============================================================================
fs2_stage_help_screen:
        movem.l d0-d3/a0-a3,-(sp)
        move.b  #$ff,kbd_latched_raw
        clr.b   lmb_latched
.hlp_lp:
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     clear_chunky

        move.w  #24,d0
        move.w  #44,d1
        move.w  #592,d2
        move.w  #392,d3
        bsr.w   ui_draw_panel

        lea     fs2_hlp_t0(pc),a2
        lea     chunky_buf+68*640+156,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t1(pc),a2
        lea     chunky_buf+108*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t2(pc),a2
        lea     chunky_buf+136*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t3(pc),a2
        lea     chunky_buf+164*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t4(pc),a2
        lea     chunky_buf+192*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t5(pc),a2
        lea     chunky_buf+220*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t6(pc),a2
        lea     chunky_buf+248*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t7(pc),a2
        lea     chunky_buf+276*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t8(pc),a2
        lea     chunky_buf+304*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_t9(pc),a2
        lea     chunky_buf+332*640+60,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_end(pc),a2
        lea     chunky_buf+392*640+148,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        tst.b   lmb_latched
        bne.s   .hlp_dn
        btst    #6,CIAAPRA
        beq.s   .hlp_dn
        move.l  cd32_pad_pressed,d0
        bne.s   .hlp_dn
        cmp.b   #$ff,kbd_latched_raw
        beq.w   .hlp_lp
.hlp_dn:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        bsr.w   fs2_wait_release
        movem.l (sp)+,d0-d3/a0-a3
        rts

fs2_mh_help_hint: dc.b "H  POMOC   M  MAPA SEKTORA",0
fs2_hlp_t0: dc.b "POMOC I KLAWISZOLOGIA   SOLARIS AGA",0
fs2_hlp_t1: dc.b "STRZALKI / MYSZ / PAD    STEROWANIE STATKIEM",0
fs2_hlp_t2: dc.b "SPACJA / LPM / A         OGIEN  LASERY GLOWNE",0
fs2_hlp_t3: dc.b "M / PPM / B              RAKIETA MX-50",0
fs2_hlp_t4: dc.b "T / TAB / Y              NAST. CEL  AUTO-RETARGET",0
fs2_hlp_t5: dc.b "W / S  LUB  Q / A        CIAG SILNIKA",0
fs2_hlp_t6: dc.b "F2                       KAMERA FPP / TPP",0
fs2_hlp_t7: dc.b "PLUS / MINUS             ROZMIAR OKNA 3D (2D 16:9)",0
fs2_hlp_t8: dc.b "1 2 3 4 (HANGAR)         MISJA  POLIGON  INTRO  DEMO",0
fs2_hlp_t9: dc.b "ESC / B (TECHDEMO)       POWROT DO HANGARU ARTEMIS",0
fs2_hlp_end: dc.b "DOWOLNY KLAWISZ  LPM  PAD   POWROT",0
fs2_map_hdr: dc.b "MAPA GWIEZDNA SOLARIS   9 UKLADOW",0
        even

; ============================================================================
; fs2_stage_map_screen: interaktywny podglad mapy Solarisa (klawisz M z hangaru)
; ============================================================================
fs2_stage_map_screen:
        movem.l d0-d3/a0-a3,-(sp)
        move.b  #$ff,kbd_latched_raw
        clr.b   lmb_latched
.mp_lp:
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_render_space_skybox
        bsr.w   fs2_draw_solaris_starmap
        lea     fs2_map_hdr(pc),a2
        lea     chunky_buf+22*640+156,a3
        jsr     fs2_draw_mini_text
        lea     fs2_hlp_end(pc),a2
        lea     chunky_buf+444*640+148,a3
        jsr     fs2_draw_mini_text
        jsr     c2p_160x128_to_aga
        tst.b   lmb_latched
        bne.s   .mp_dn
        btst    #6,CIAAPRA
        beq.s   .mp_dn
        move.l  cd32_pad_pressed,d0
        bne.s   .mp_dn
        cmp.b   #$ff,kbd_latched_raw
        beq.w   .mp_lp
.mp_dn:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        bsr.w   fs2_wait_release
        movem.l (sp)+,d0-d3/a0-a3
        rts

        section fs2_bss,bss_p
        even
mh_idle_cnt:    ds.w 1
        section code,code
fs2_stage_cmd_briefing:
        bsr.w   ui_reset_cam
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   user_zoom
        move.b  #1,cam_3d_active
        lea     cam_m00,a0
        move.w  #256,(a0)
        clr.w   2(a0)
        clr.w   4(a0)
        clr.w   6(a0)
        move.w  #256,8(a0)
        clr.w   10(a0)
        clr.w   12(a0)
        clr.w   14(a0)
        move.w  #256,16(a0)
        clr.w   fs2_vn_page
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        jsr     fs2_play_radio_sfx
.cb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_render_space_skybox
        ; Szybkie czyszczenie Z-bufora tylko dla okienka podgladu 3D (X=434..624, Y=70..266 -> 8x szybciej!)
        lea     zbuf_3d+70*1280+434*2,a0
        move.w  #195,d1
        move.l  #$7fff7fff,d2
.zb_box:moveq   #47,d0
.zb_col:move.l  d2,(a0)+
        move.l  d2,(a0)+
        dbf     d0,.zb_col
        lea     1280-384(a0),a0
        dbf     d1,.zb_box

        ; 1. Gorny pasek operacji (X=16, Y=14, W=608, H=48)
        move.w  #16,d0
        move.w  #14,d1
        move.w  #608,d2
        move.w  #48,d3
        bsr.w   ui_draw_panel

        lea     fs2_vn_hdr(pc),a2
        lea     chunky_buf+24*640+30,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+36,a2
        lea     chunky_buf+24*640+434,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+4,a2
        lea     chunky_buf+44*640+30,a3
        jsr     fs2_draw_mini_text

        ; 2. Szeroka sciana tekstu odprawy (X=16, Y=70, W=408, H=224 -> 10 pelnych linii na strone!)
        move.w  #16,d0
        move.w  #70,d1
        move.w  #408,d2
        move.w  #224,d3
        bsr.w   ui_draw_panel

        move.w  fs2_vn_page,d0
        mulu.w  #640,d0                 ; 10 linii x 64 bajty na strone
        lea     fs2_disk_mis_buf+324,a4
        add.l   d0,a4

        moveq   #9,d5
        lea     chunky_buf+84*640+28,a5
.txt_lp:move.l  a4,a2
        move.l  a5,a3
        jsr     fs2_draw_mini_text
        lea     64(a4),a4
        lea     20*640(a5),a5
        dbf     d5,.txt_lp

        ; 3. Lewy dolny panel celow operacji #Goals (X=16, Y=302, W=408, H=78)
        move.w  #16,d0
        move.w  #302,d1
        move.w  #408,d2
        move.w  #78,d3
        bsr.w   ui_draw_panel

        lea     fs2_vn_goal_hdr(pc),a2
        lea     chunky_buf+312*640+28,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+64,a2
        tst.b   (a2)
        bne.s   .cb_g1
        move.w  fs2_campaign_mission,d0
        cmp.w   #9,d0
        ble.s   .cb_gf
        moveq   #9,d0
.cb_gf: lsl.w   #2,d0
        lea     vp_camp_briefs,a0
        move.l  (a0,d0.w),a2
.cb_g1: lea     chunky_buf+330*640+28,a3
        jsr     fs2_draw_mini_text
        lea     fs2_disk_mis_buf+128,a2
        tst.b   (a2)
        beq.s   .cb_g2s
        lea     chunky_buf+346*640+28,a3
        jsr     fs2_draw_mini_text
.cb_g2s:lea     fs2_vn_waves(pc),a2
        lea     chunky_buf+362*640+28,a3
        jsr     fs2_draw_mini_text

        ; 4. Prawy gorny panel podgladu 3D jednostki (X=434, Y=70, W=190, H=196)
        move.w  #434,d0
        move.w  #70,d1
        move.w  #190,d2
        move.w  #196,d3
        bsr.w   ui_draw_panel

        ; Kontekstowy holo-podglad 3D w odprawie Solaris (przyciety dokladnie do okienka Y=70..265!)
        moveq   #A3D_VIEW_BRIEF,d0
        jsr     a3d_scene_set_viewport
        addq.w  #4,fs2_mh_ang
        move.w  fs2_mh_ang,d2
        bsr.w   ui_set_rot_y
        move.w  #1720,d4
        move.w  #660,d5
        move.w  #4150,d6
        move.w  fs2_campaign_mission,d0
        and.w   #3,d0
        cmp.w   #1,d0
        beq.s   .cb_m_art
        cmp.w   #2,d0
        beq.s   .cb_m_dei
        cmp.w   #3,d0
        beq.s   .cb_m_nep
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_hercules_mesh,a3
        bra.s   .cb_m_go
.cb_m_art:
        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_capital_mesh,a3
        move.w  #4900,d6
        bra.s   .cb_m_go
.cb_m_dei:
        lea     fs2_deimos_verts,a0
        move.w  #fs2_deimos_vert_count,d7
        lea     fs2_deimos_mesh,a3
        move.w  #4900,d6
        bra.s   .cb_m_go
.cb_m_nep:
        lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d7
        lea     fs2_nephilim_mesh,a3
.cb_m_go:
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        move.l  a3,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; 5. Prawy srodkowy panel wyboru uzbrojenia (X=434, Y=274, W=190, H=106)
        move.w  #434,d0
        move.w  #274,d1
        move.w  #190,d2
        move.w  #106,d3
        bsr.w   ui_draw_panel

        move.b  fs2_loadout_pri,d0
        and.w   #3,d0
        cmp.w   #1,d0
        beq.s   .cb_p1
        cmp.w   #2,d0
        beq.s   .cb_p2
        cmp.w   #3,d0
        beq.s   .cb_p3
        lea     fs2_mb_eqp_p0(pc),a2
        lea     fs2_mb_eqp_pd0(pc),a4
        bra.s   .cb_p_dr
.cb_p1: lea     fs2_mb_eqp_p1(pc),a2
        lea     fs2_mb_eqp_pd1(pc),a4
        bra.s   .cb_p_dr
.cb_p2: lea     fs2_mb_eqp_p2(pc),a2
        lea     fs2_mb_eqp_pd2(pc),a4
        bra.s   .cb_p_dr
.cb_p3: lea     fs2_mb_eqp_p3(pc),a2
        lea     fs2_mb_eqp_pd3(pc),a4
.cb_p_dr:
        lea     chunky_buf+290*640+444,a3
        jsr     fs2_draw_mini_text
        move.l  a4,a2
        lea     chunky_buf+308*640+444,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_eqp_s0(pc),a2
        tst.b   fs2_loadout_sec
        beq.s   .cb_s
        lea     fs2_mb_eqp_s1(pc),a2
.cb_s:  lea     chunky_buf+332*640+444,a3
        jsr     fs2_draw_mini_text
        lea     fs2_mb_eqp_sd0(pc),a2
        tst.b   fs2_loadout_sec
        beq.s   .cb_sd
        lea     fs2_mb_eqp_sd1(pc),a2
.cb_sd: lea     chunky_buf+350*640+444,a3
        jsr     fs2_draw_mini_text

        ; 6. Dolny pasek startu misji bojowej (X=16, Y=388, W=608, H=62)
        move.w  #16,d0
        move.w  #388,d1
        move.w  #608,d2
        move.w  #62,d3
        bsr.w   ui_draw_panel

        lea     fs2_vn_next(pc),a2
        lea     chunky_buf+402*640+30,a3
        jsr     fs2_draw_mini_text
        lea     chunky_buf+424*640+30,a3
        moveq   #'A',d0
        lea     fs2_vn_next(pc),a2
        jsr     fs2_draw_pad_hint
        lea     chunky_buf+424*640+220,a3
        moveq   #'X',d0
        lea     fs2_vn_pad_x(pc),a2
        jsr     fs2_draw_pad_hint
        lea     chunky_buf+424*640+360,a3
        moveq   #'Y',d0
        lea     fs2_vn_pad_y(pc),a2
        jsr     fs2_draw_pad_hint

        bsr.w   fs2_draw_mouse_cursor
        jsr     c2p_160x128_to_aga

        ; Obsluga pada THEA1200 na odprawie VN (uzbrojenie + start misji)
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_GREEN,d0         ; X -> zmien bron glowna (0..3)
        beq.s   .cb_p_y
        addq.b  #1,fs2_loadout_pri
        and.b   #3,fs2_loadout_pri
        bra.w   .cb_lp
.cb_p_y:btst    #CD32B_YELLOW,d0        ; Y -> zmien bron dodatkowa
        beq.s   .cb_p_a
        eor.b   #1,fs2_loadout_sec
        bra.w   .cb_lp
.cb_p_a:btst    #CD32B_RED,d0           ; A -> nastepna strona / start misji
        bne.w   .cb_pg
        btst    #CD32B_BLUE,d0          ; B -> natychmiastowy start misji
        bne.w   .cb_ok

        move.b  kbd_latched_raw,d0
        cmp.b   #$ff,d0
        bne.s   .cb_kgo
        move.b  kbd_held_raw,d0
.cb_kgo:move.b  #$ff,kbd_latched_raw
        cmp.b   #$01,d0
        bne.s   .cb_k2
        addq.b  #1,fs2_loadout_pri
        and.b   #3,fs2_loadout_pri
        bsr.w   fs2_wait_release
        bra.w   .cb_lp
.cb_k2: cmp.b   #$02,d0
        bne.s   .cb_ent
        eor.b   #1,fs2_loadout_sec
        bsr.w   fs2_wait_release
        bra.w   .cb_lp
.cb_ent:cmp.b   #$44,d0                 ; ENTER = natychmiastowy start misji
        beq.s   .cb_ok
        tst.b   lmb_latched
        bne.s   .cb_pg
        btst    #6,CIAAPRA              ; LPM lub SPACJA = kolejna strona VN -> po ostatniej start!
        beq.s   .cb_pg
        cmp.b   #$40,d0
        bne.w   .cb_lp
.cb_pg: clr.b   lmb_latched
        bsr.w   fs2_wait_release
        addq.w  #1,fs2_vn_page
        moveq   #1,d1                   ; 1 strona odprawy -> natychmiastowy start po SPACJA/LPM
.pg_ck: cmp.w   fs2_vn_page,d1
        bgt.w   .cb_lp

.cb_ok: bsr.w   fs2_wait_release
        moveq   #0,d0
        move.b  fs2_loadout_pri,d0
        move.w  d0,fs2_wpn_primary      ; przekaz wybor broni glownej do misji!
        moveq   #0,d0
        move.b  fs2_loadout_sec,d0
        move.w  d0,fs2_wpn_secondary    ; przekaz wybor rakiet do misji!
        jsr     fs2_select_battle_music
        bsr.w   fs2_play_subspace_cutscene ; kodowana wstawka skoku nadprzestrzennego!
        rts

; ============================================================================
; fs2_play_subspace_cutscene: kodowana wstawka skoku nadprzestrzennego (640x480)
;   Pędzące promienie tunelu nadprzestrzennego + zblizenie FNS Artemis + letterbox
;   Czas: ~1.8 s (90 klatek @ 50 Hz), pomijalna A / B / SPACJA / LPM
; ============================================================================
fs2_play_subspace_cutscene:
        movem.l d0-d7/a0-a5,-(sp)
        moveq   #A3D_VIEW_LETTERBOX,d0
        jsr     a3d_scene_set_viewport
        bsr.w   ui_reset_cam
        jsr     fs2_play_betty_subspace
        move.w  #45,fs2_pr_timer            ; szybki dynamiczny skok (~0.9 s @ 50 Hz)
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
.ssc_lp:
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick

        ; Szybkie czyszczenie tla tunelu nadprzestrzennego (12-rejestrowe movem.l!)
        jsr     clear_chunky

        ; Kodowany efekt tunelu: 12 pedzacych linii swiatla z centrum (320, 240)
        move.w  #45,d5
        sub.w   fs2_pr_timer,d5         ; t = 0..44
        lea     sin_tab_1024,a2
        moveq   #11,d7
.ssc_ray:
        move.w  d7,d0
        lsl.w   #6,d0                   ; kat = i * 64 (0..960)
        move.w  d5,d1
        lsl.w   #2,d1
        add.w   d1,d0
        and.w   #$3ff,d0
        move.w  (a2,d0.w*2),d2          ; sin
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a2,d0.w*2),d3          ; cos
        ; Start: promien 40 + (t & 15)*10, Koniec: +140
        move.w  d5,d4
        add.w   d7,d4
        and.w   #15,d4
        mulu.w  #12,d4
        add.w   #32,d4                  ; r0
        move.w  d4,d0
        muls.w  d3,d0
        asr.l   #8,d0
        add.w   #320,d0                 ; x0
        move.w  d4,d1
        muls.w  d2,d1
        asr.l   #8,d1
        add.w   #240,d1                 ; y0
        add.w   #96,d4                  ; r1
        move.w  d4,d6
        muls.w  d3,d6
        asr.l   #8,d6
        add.w   #320,d6                 ; x1
        move.w  d4,a4
        move.w  d4,d3
        muls.w  d2,d3
        asr.l   #8,d3
        add.w   #240,d3                 ; y1
        move.w  d6,d2
        movem.l d5/d7/a2,-(sp)
        jsr     fs2_draw_pbeam_seg
        movem.l (sp)+,d5/d7/a2
        dbf     d7,.ssc_ray

        ; Proceduralne robaczki UMF_WORM (Vector Engine!) — wyladowania plazmy w tunelu skoku
        lea     fs2_ssc_worms(pc),a0
        jsr     a3d_worm_list_run

        ; Czysty tunel nadprzestrzenny (bez wielkiego statku na srodku!)
        lea     chunky_buf+412*640+196,a3
        lea     fs2_ssc_txt(pc),a2
        jsr     fs2_draw_mini_text
        jsr     c2p_160x128_to_aga

        ; Wyjscie / pominiecie
        tst.b   lmb_latched
        bne.s   .ssc_end
        btst    #6,CIAAPRA
        beq.s   .ssc_end
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_RED,d0
        bne.s   .ssc_end
        btst    #CD32B_BLUE,d0
        bne.s   .ssc_end
        cmp.b   #$40,kbd_latched_raw
        beq.s   .ssc_end
        cmp.b   #$44,kbd_latched_raw
        beq.s   .ssc_end
        subq.w  #1,fs2_pr_timer
        bgt.w   .ssc_lp
.ssc_end:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        moveq   #A3D_VIEW_HUD,d0
        jsr     a3d_scene_set_viewport  ; przywroc pas HUD przed wejsciem do misji!
        move.w  #4,a3d_flash_boost      ; blysk wyjscia z nadprzestrzeni!
        move.b  #14,spr_shake_timer     ; Copper BPLCON1 shake przy wyjsciu z tunelu!
        movem.l (sp)+,d0-d7/a0-a5
        rts

fs2_ssc_txt:    dc.b "SKOK NADPRZESTRZENNY   SEKTOR DURIUS",0
        even
; Robaczki UMF_WORM wzdluz 4 promieni tunelu skoku
fs2_ssc_worms:
        dc.w 158,320,240,-10,-5,18,2
        dc.w 158,320,240, 10,-5,18,2
        dc.w 154,320,240,-10, 5,18,2
        dc.w 154,320,240, 10, 5,18,2
        dc.w -1
; Robaczki UMF_WORM dla Aktu III intra (wyladowania plazmy na tarczach fregaty!)
fs2_act3_worms:
        dc.w 190,430,240, -6,-3,10,2
        dc.w 158,430,240,  5,-4, 9,2
        dc.w 154,470,215, -5, 3, 9,2
        dc.w -1

    section fs2_pr_data,data_p
    even
fs2_vn_page:     dc.w 0
    section code,code
    even
fs2_vn_hdr:      dc.b "KOMUNIKATOR FLOTY SOLARIS   TRANSKRYPT VN",0
fs2_vn_goal_hdr: dc.b "CELE OPERACJI TASK FORCE 55",0
fs2_vn_waves:    dc.b "FALE: 1 ZWIAD  2 NEPHILIM  3 CRUISER",0
fs2_vn_next:     dc.b "START MISJI",0
fs2_vn_pad_x:    dc.b "BRON GL.",0
fs2_vn_pad_y:    dc.b "RAKIETY",0
fs2_mh_pad_go:   dc.b "START MISJI",0
        even
fs2_vn_launch:   dc.b "ENTER         NATYCHMIASTOWY START MISJI BOJOWEJ",0
        even

fs2_cycle_mission:
        addq.w  #1,fs2_campaign_mission
        cmp.w   #29,fs2_campaign_mission
        blt.s   .cm_ok
        clr.w   fs2_campaign_mission
.cm_ok: clr.b   fs2_sky_cache_ok
        move.w  fs2_campaign_mission,d0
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
        move.w  (a0,d2.w*2),d3          ; sin(theta) w skali +-256
        add.w   #256,d2
        and.w   #$3ff,d2
        move.w  (a0,d2.w*2),d1          ; cos(theta) w skali +-256
        lea     rot_m00,a2
        ; Prawidlowa macierz obrotu 3D z zachowaniem skali 256 na wszystkich 3 osiach
        move.w  d1,(a2)                 ; m00 = cos
        clr.w   2(a2)                   ; m01 = 0
        move.w  d3,4(a2)                ; m02 = sin
        clr.w   6(a2)                   ; m10 = 0
        move.w  #256,8(a2)              ; m11 = 256
        clr.w   10(a2)                  ; m12 = 0
        move.w  d3,d0
        neg.w   d0
        move.w  d0,12(a2)               ; m20 = -sin
        clr.w   14(a2)                  ; m21 = 0
        move.w  d1,16(a2)               ; m22 = cos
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

    section fs2_pr_data,data_p
    even
fs2_pr_timer:    dc.w 0
fs2_mh_ang:      dc.w 0
    section code,code
    even
fs2_mh_ship_lbl: dc.b "SOLARIS   TASK FORCE 55",0
fs2_mh_deck_lbl: dc.b "POKLAD FNS ARTEMIS   HANGAR",0
fs2_mh_kill_lbl: dc.b "ZESTRZELENIA",0
fs2_in_a1_0:     dc.b "FNS ARTEMIS   PIATA FLOTA FEDERACJI SOLARIS",0
fs2_in_a1_1:     dc.b "KPT GILES AHAB CAVILL   DOWODCA SKRZYDLA",0
fs2_in_a1_2:     dc.b "WITAJ NA POKLADZIE PORUCZNIKU ROSS",0
fs2_in_a2_0:     dc.b "ARTEMIS TO HYBRYDA KRAZOWNIKA I LOTNISKOWCA",0
fs2_in_a2_1:     dc.b "NASZA ESKADRA LATA NA VIPERACH I HORNETACH",0
fs2_in_a2_2:     dc.b "PRZYGOTUJ SIE DO OPERACJI EYES IN THE DARK",0
fs2_pr_skip:     dc.b "POMIN INTRO   LPM   SPACJA",0
fs2_hz_deck:     dc.b "SPACJA  LPM   ODPRAWA KOMUNIKATORA FLOTY",0
fs2_hz_camp:     dc.b "KLAWISZ 1     ZMIEN OPERACJE KAMPANII SOLARIS",0
fs2_hz_test:     dc.b "KLAWISZ 2     URUCHOM POLIGON TESTOWY (3D GAUNTLET)",0
fs2_hz_tdemo: dc.b "KLAWISZ 4         TECH DEMO SILNIKA  OPENSPACE AGA",0
fs2_hz_arch:     dc.b "KLAWISZ 3     POWTORZ PRZELOT NAD FNS ARTEMIS",0
fs2_cb_hdr:      dc.b "FLEET COMMUNIQUE   FNS ARTEMIS   KPT CAVILL",0
fs2_mb_eqp_p0:   dc.b "1: DZIALKA  MAXIM",0
fs2_mb_eqp_p1:   dc.b "1: DZIALKA  PROM / VULCAN",0
fs2_mb_eqp_p2:   dc.b "1: DZIALKA  PLASMA LANCE",0
fs2_mb_eqp_p3:   dc.b "1: DZIALKA  DISRUPTOR",0
fs2_mb_eqp_pd0:  dc.b "   DMG 12  SZYBKIE  CYJAN",0
fs2_mb_eqp_pd1:  dc.b "   DMG 24  CIEZKIE  ZLOTO",0
fs2_mb_eqp_pd2:  dc.b "   DMG 30  BIALO-NIEBIESKI",0
fs2_mb_eqp_pd3:  dc.b "   DMG 20  ZIELONY  SHAKE",0
fs2_mb_eqp_s0:   dc.b "2: RAKIETY  RAPIER",0
fs2_mb_eqp_s1:   dc.b "2: RAKIETY  PHALANX TORP",0
fs2_mb_eqp_sd0:  dc.b "   SZYBKA  MYSLIWCE",0
fs2_mb_eqp_sd1:  dc.b "   CIEZKA  KRAZOWNIKI",0
fs2_mb_go:       dc.b "SPACJA  LPM   START MISJI BOJOWEJ",0
        even

fs2_get_pilot_rank_ptr:
        ; 10 rang na podstawie packs/slrs-core/data/tables/rank.tbl (Solaris v3.0.2)
        move.w  fs2_total_kills,d0
        cmp.w   #120,d0
        bge.s   .rk9
        cmp.w   #95,d0
        bge.s   .rk8
        cmp.w   #75,d0
        bge.s   .rk7
        cmp.w   #58,d0
        bge.s   .rk6
        cmp.w   #42,d0
        bge.s   .rk5
        cmp.w   #30,d0
        bge.s   .rk4
        cmp.w   #20,d0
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
.rk5:   lea     fs2_rk5(pc),a2
        rts
.rk6:   lea     fs2_rk6(pc),a2
        rts
.rk7:   lea     fs2_rk7(pc),a2
        rts
.rk8:   lea     fs2_rk8(pc),a2
        rts
.rk9:   lea     fs2_rk9(pc),a2
        rts


fs2_rk0: dc.b "RANGA: CHORAZY",0
fs2_rk1: dc.b "RANGA: PODPORUCZNIK",0
fs2_rk2: dc.b "RANGA: PORUCZNIK",0
fs2_rk3: dc.b "RANGA: KPT. PORUCZNIK",0
fs2_rk4: dc.b "RANGA: KOMANDOR",0
fs2_rk5: dc.b "RANGA: KAPITAN FLOTY",0
fs2_rk6: dc.b "RANGA: KOMODOR",0
fs2_rk7: dc.b "RANGA: KONTRADMIRAL",0
fs2_rk8: dc.b "RANGA: WICEADMIRAL",0
fs2_rk9: dc.b "RANGA: ADMIRAL FLOTY",0
        even


        section fs2_pr_data,data_p
        even
fs2_campaign_mission: dc.w 0
fs2_total_kills:      dc.w 0
fs2_is_polygon:       dc.b 0
fs2_loadout_pri:      dc.b 0
fs2_loadout_sec:      dc.b 0
        even
        section code,code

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
        lea     chunky_buf+260*640+70,a3
        moveq   #'A',d0
        lea     fs2_out_hint(pc),a2
        jsr     fs2_draw_pad_hint
        jsr     c2p_160x128_to_aga
        btst    #6,CIAAPRA
        beq.s   .co_dn
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_RED,d0
        bne.s   .co_dn
        btst    #CD32B_BLUE,d0
        bne.s   .co_dn
        subq.w  #1,fs2_pr_timer
        bgt.w   .co_lp
.co_dn: bsr.w   fs2_wait_release
        rts

fs2_out_0:    dc.b "SOLARIS AKT UKONCZONY   SEKTOR ZABEZPIECZONY",0
fs2_out_1:    dc.b "FNS ARTEMIS PRZYGOTOWUJE SIE DO KOLEJNEGO SKOKU",0
fs2_out_hint: dc.b "DALEJ   SPACJA   LPM",0
        even

; ============================================================================
; fs2_stage_campaign_finale: pelny final kampanii Solaris (po misji 29)
; Wyjscie: d0 = 0 (nowa kampania od misji 0) lub 1 (powrot do hangaru)
; ============================================================================
fs2_stage_campaign_finale:
        movem.l d1-d7/a0-a3,-(sp)
        bsr.w   ui_reset_cam
        jsr     fs2_play_voice_victory
        jsr     fs2_play_radio_sfx
.fn_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick
        addq.w  #1,cam_yaw

        jsr     fs2_render_space_skybox

        ; Glowny panel finalowy (X=40, Y=104, W=560, H=272)
        move.w  #40,d0
        move.w  #104,d1
        move.w  #560,d2
        move.w  #272,d3
        bsr.w   ui_draw_panel

        ; Tytul i fabula
        lea     fs2_fin_t0(pc),a2
        lea     chunky_buf+124*640+82,a3
        jsr     fs2_draw_mini_text
        lea     fs2_fin_t1(pc),a2
        lea     chunky_buf+154*640+70,a3
        jsr     fs2_draw_mini_text
        lea     fs2_fin_t2(pc),a2
        lea     chunky_buf+172*640+70,a3
        jsr     fs2_draw_mini_text

        ; Statystyki calej kampanii
        lea     fs2_fin_s0(pc),a2
        lea     chunky_buf+204*640+70,a3
        jsr     fs2_draw_mini_text
        move.w  fs2_total_kills,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+204*640+280,a3
        jsr     fs2_draw_mini_text

        lea     fs2_fin_s1(pc),a2
        lea     chunky_buf+222*640+70,a3
        jsr     fs2_draw_mini_text

        jsr     fs2_get_pilot_rank_ptr
        lea     chunky_buf+240*640+70,a3
        jsr     fs2_draw_mini_text

        ; Podpis tworcow (Credits)
        lea     fs2_fin_c0(pc),a2
        lea     chunky_buf+276*640+70,a3
        jsr     fs2_draw_mini_text
        lea     fs2_fin_c1(pc),a2
        lea     chunky_buf+294*640+70,a3
        jsr     fs2_draw_mini_text
        lea     fs2_fin_c2(pc),a2
        lea     chunky_buf+312*640+70,a3
        jsr     fs2_draw_mini_text

        ; Ikonki pada (styl karuzeli THEA1200)
        lea     chunky_buf+346*640+70,a3
        moveq   #'A',d0
        lea     fs2_fin_ha(pc),a2
        jsr     fs2_draw_pad_hint
        lea     chunky_buf+346*640+290,a3
        moveq   #'B',d0
        lea     fs2_fin_hb(pc),a2
        jsr     fs2_draw_pad_hint

        jsr     c2p_160x128_to_aga

        ; Wyjscie padem / klawiatura / mysza
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_RED,d0
        bne.s   .fn_new
        btst    #CD32B_BLUE,d0
        bne.s   .fn_hng
        btst    #6,CIAAPRA
        beq.s   .fn_new
        move.b  kbd_latched_raw,d0
        cmp.b   #$40,d0
        beq.s   .fn_new
        cmp.b   #$44,d0
        beq.s   .fn_new
        cmp.b   #$45,d0
        beq.s   .fn_hng
        bra.w   .fn_lp

.fn_new:moveq   #0,d0
        bra.s   .fn_dn
.fn_hng:moveq   #1,d0
.fn_dn: move.b  #$ff,kbd_latched_raw
        bsr.w   fs2_wait_release
        movem.l (sp)+,d1-d7/a0-a3
        rts

fs2_fin_t0: dc.b "KONIEC KAMPANII   ASTRAL FRONTIER SOLARIS",0
fs2_fin_t1: dc.b "UKLAD DURIUS URATOWANY   FLOTA QAHTADNAN POKONANA",0
fs2_fin_t2: dc.b "FNS ARTEMIS I ESKADRA VIPER WRACAJA DO BAZY FLOTY",0
fs2_fin_s0: dc.b "LACZNE ZESTRZELENIA",0
fs2_fin_s1: dc.b "UKONCZONE MISJE      029 / 029",0
fs2_fin_c0: dc.b "ORYGINALNY SOLARIS   0RPH3U5  HARD LIGHT PRODUCTIONS",0
fs2_fin_c1: dc.b "KONWERSJA AMIGA AGA  ASTRAL FRONTIER   AURA3D V2.1.0",0
fs2_fin_c2: dc.b "DZIEKUJEMY ZA GRE    TASK FORCE 55",0
fs2_fin_ha: dc.b "NOWA KAMPANIA",0
fs2_fin_hb: dc.b "POWROT DO HANGARU",0
        even

        section fs2_pr_data,data_p
        even
fs2_wpn_primary:      dc.w 0
fs2_wpn_secondary:    dc.w 0
        even
        section code,code

        section rom_p,data_p
        even
fs2_sky_nebula: incbin "data/sky_nebula.raw"
        section code,code

        section rom_p,data_p
        even
fs2_iv_s3a: dc.b "FNS ARTEMIS ODPOWIADA OGNIEM ZE WSZYSTKICH WIEZYCZEK",0
fs2_iv_s3b: dc.b "ESKADRA ALPHA STARTUJE, BY ZATRZYMAC FLOTE QAHTADNAN",0
fs2_iv_s4a: dc.b "PORUCZNIK ROSS  TWOJ VIPER DEFENDER GOTOWY DO STARTU",0
fs2_iv_s4b: dc.b "DOLACZ DO ESKADRY ALPHA I BRON SEKTORA DURIUS!",0
        even
        section code,code
