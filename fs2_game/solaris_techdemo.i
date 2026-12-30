        section code,code
; ============================================================================
; solaris_techdemo.i - EPICKIE IGRZYSKA: ZYWA BITWA 3D AI vs AI (TM-083)
;   Uruchamia sie automatycznie po 10 s w hangarze ORAZ pod klawiszem '4'.
;   14 zywych statkow w jednej przestrzeni 3D:
;     - 3 okrety liniowe: FNS Artemis, Fregata Commonwealth, Korweta Qahtadnan
;     - 5x Viper Defender (soj.) vs 4x Raider + 2x Bombowiec Nephilim (wrog)
;   - Pelne AI (solaris_ai_step) + fizyka 3D (solaris_physics_step)
;   - Prawdziwe wiazki laserowe 3D (Bresenham) z luf fs2_ship_guns + mflash
;   - Prawdziwe eksplozje czasteczkowe 3D + glosy Paula 28 kHz (TM-081/082)
;   - Filmowa kamera aura3d_camera_lookat (plaski horyzont Ry=0)
;   Sterowanie:
;     SPACJA / LPM -> przelacz: kamera orbitalna <-> kamera na skrzydle Vipera
;     ESC / PPM    -> powrot do hangaru
; ============================================================================

solaris_run_techdemo:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  fs2_campaign_mission,td_saved_mission
        move.b  fs2_chase_cam,td_saved_chase
        clr.w   fs2_campaign_mission
        clr.b   fs2_chase_cam
        clr.w   td_ship_idx
        clr.w   td_timer
        clr.b   lmb_latched
        clr.b   fire_held
        clr.b   fs2_pbeam_timer
        clr.b   fs2_laser_was_held
        clr.b   fs2_tgt_onscreen
        clr.b   fs2_sky_cache_ok
        clr.w   a3d_flash_boost
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        clr.w   td_fps_cnt
        clr.w   td_fps_val
        move.b  #2,td_hud_dirty         ; odswiez belki HUD w obu buforach na starcie
        move.w  hw_vbl_cnt+2,td_fps_last_vbl

        bsr.w   .td_spawn_battle
        jsr     solaris_events_reset
        jsr     fs2_play_voice_engage

.td_lp:
        jsr     wait_vbl
        jsr     a3d_dlss_update         ; Amiga FSR: adaptacyjne 2x2 + wektory ruchu + EVEN/ODD!
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick

        ; Wyjscie: ESC ($45), PPM (bit 2 $dff016) lub B / L1 na padzie
        cmp.b   #$45,kbd_latched_raw
        beq.w   .td_exit
        cmp.b   #$45,kbd_held_raw
        beq.w   .td_exit
        btst    #2,$dff016
        beq.w   .td_exit
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_BLUE,d0
        bne.w   .td_exit
        btst    #CD32B_REVERSE,d0
        bne.w   .td_exit

        ; Reczne przelaczanie kamery: SPACJA / LPM / A na padzie | +/- rozmiar okna 3D
        addq.w  #1,td_timer
        cmp.b   #$0b,kbd_latched_raw    ; '-' zmniejsz okno 3D
        beq.s   .td_win_m
        cmp.b   #$4a,kbd_latched_raw
        beq.s   .td_win_m
        cmp.b   #$0c,kbd_latched_raw    ; '+'/'=' powieksz okno 3D
        beq.s   .td_win_p
        cmp.b   #$5e,kbd_latched_raw
        beq.s   .td_win_p
        bra.s   .td_cam_chk
.td_win_m:
        move.b  #$ff,kbd_latched_raw
        cmp.w   #3,a3d_win_scale
        bge.s   .td_sim
        addq.w  #1,a3d_win_scale
        move.b  #2,td_hud_dirty
        bra.s   .td_sim
.td_win_p:
        move.b  #$ff,kbd_latched_raw
        tst.w   a3d_win_scale
        ble.s   .td_sim
        subq.w  #1,a3d_win_scale
        move.b  #2,td_hud_dirty
        bra.s   .td_sim
.td_cam_chk:
        tst.b   lmb_latched
        bne.s   .td_sw_cam
        btst    #CD32B_RED,d0
        bne.s   .td_sw_cam
        cmp.b   #$40,kbd_latched_raw
        beq.s   .td_sw_cam
        cmp.b   #$44,kbd_latched_raw
        beq.s   .td_sw_cam
        bra.s   .td_sim
.td_sw_cam:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        eor.w   #1,td_ship_idx
        move.b  #2,td_hud_dirty
        jsr     fs2_play_radio_sfx

.td_sim:
        ; Kamera-widz jest niesmiertelna
        move.w  #1000,player_hull
        move.w  #100,player_shield

        ; Co 600 klatek (12 s) sprawdz czy wrogowie jeszcze zyja; jesli nie -> nowa fala!
        move.w  td_timer,d0
        and.w   #63,d0
        bne.s   .td_run_ai
        lea     fs2_ships,a0
        moveq   #13,d1
        moveq   #0,d2
.td_cnt:tst.w   24(a0)
        ble.s   .td_cn
        tst.b   29(a0)
        beq.s   .td_cn
        addq.w  #1,d2
.td_cn: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d1,.td_cnt
        tst.w   d2
        bne.s   .td_run_ai
        bsr.w   .td_spawn_battle
        jsr     solaris_events_reset
        jsr     fs2_play_voice_alert

.td_run_ai:
        ; TM-094: zdarzenia fabularne/radiowe ze solaris_events.i (AUD3 @ 16 kHz!)
        jsr     solaris_events_step
        move.w  td_timer,d0
        and.w   #511,d0
        cmp.w   #180,d0
        beq.s   .tv_bm
        cmp.w   #420,d0
        beq.s   .tv_bm
        bra.s   .no_tv2
.tv_bm: jsr     fs2_play_boom_sfx
.no_tv2:
        ; 1. Prawdziwe AI + fizyka 3D + synchronizacja
        jsr     solaris_ai_step
        jsr     solaris_physics_step
        jsr     solaris_sync_to_legacy

        ; 2. Kinowa kamera LookAt 3D (plaski horyzont Ry=0)
        bsr.w   .td_set_camera

        ; 3. Niebo kosmiczne + z-buffer (A3D_VIEW_HUD: 56..415!) + gwiazdy 3D
        move.b  #1,fs2_hud_split
        moveq   #A3D_VIEW_HUD,d0
        jsr     a3d_scene_set_viewport
        jsr     fs2_render_space_skybox
        tst.w   a3d_win_scale
        beq.s   .td_cz_full
        bsr.w   .td_clear_zbuf_range
        bra.s   .td_cz_dn
.td_cz_full:
        jsr     clear_zbuffer_hud
.td_cz_dn:
        lea     fs2_starfield_3d,a0
        move.w  #64,d7
        jsr     aura3d_draw_starfield

        ; 4. Render wszystkich 14 zywych statkow (z LOD1 przy rz >= 4500)
        bsr.w   .td_draw_ships

        ; 5. Prawdziwe wiazki laserowe 3D, salwy okretow liniowych, ogien mysliwcow i bombowcow!
        clr.b   fire_held               ; w trybie widza nie rysuj starego lasera gracza!
        clr.b   fs2_pbeam_timer
        jsr     fs2_update_and_draw_bolts
        jsr     fs2_draw_hitscan_beams
        ; Naprzemienne serie laserowe mysliwcow (smukle wiazki) + torpeda bombowca!
        move.w  td_timer,d0
        and.w   #15,d0
        cmp.w   #5,d0
        bgt.s   .td_f2
        ; Sojuszniczy Viper (slot 0) -> wrogi mysliwiec (slot 7)
        lea     a3d_ents+0*A3D_ENT_SIZE,a0
        lea     a3d_ents+7*A3D_ENT_SIZE,a1
        move.b  #154,d7
        move.b  #1,a3d_beam_thin
        bsr.w   .td_fire_pair
        bra.s   .td_bmb
.td_f2:
        cmp.w   #11,d0
        bgt.s   .td_bmb
        ; Wrogi mysliwiec (slot 7) -> sojuszniczy Viper (slot 0)
        lea     a3d_ents+7*A3D_ENT_SIZE,a0
        lea     a3d_ents+0*A3D_ENT_SIZE,a1
        move.b  #190,d7
        move.b  #1,a3d_beam_thin
        bsr.w   .td_fire_pair
.td_bmb:
        ; Bombowiec sojuszniczy (slot 4) -> wrogi okret (slot 13) gruba torpeda!
        move.w  td_timer,d0
        and.w   #31,d0
        cmp.w   #8,d0
        bgt.s   .td_cap_salvo
        lea     a3d_ents+4*A3D_ENT_SIZE,a0
        lea     a3d_ents+13*A3D_ENT_SIZE,a1
        move.b  #190,d7
        clr.b   a3d_beam_thin
        bsr.w   .td_fire_pair
.td_cap_salvo:
        ; Naprzemienne grube salwy w OBIE strony: GTVA Artemis <-> Qahtadnan + iskry!
        clr.b   a3d_beam_thin
        move.w  td_timer,d0
        and.w   #63,d0
        cmp.w   #18,d0
        ble.s   .td_bm_ally
        cmp.w   #32,d0
        blt.w   .no_beam
        cmp.w   #48,d0
        bgt.w   .no_beam
        ; Wrogi Qahtadnan (slot 13) -> Artemis (slot 5)
        lea     a3d_ents+13*A3D_ENT_SIZE,a0
        lea     a3d_ents+5*A3D_ENT_SIZE,a1
        move.b  #190,d7
        bra.s   .td_bm_go
.td_bm_ally:
        ; Sojuszniczy Artemis (slot 5) -> Qahtadnan (slot 13)
        lea     a3d_ents+5*A3D_ENT_SIZE,a0
        lea     a3d_ents+13*A3D_ENT_SIZE,a1
        move.b  #154,d7
.td_bm_go:
        bsr.w   .td_fire_pair
        bra.w   .no_beam
.td_fire_pair:
        tst.w   A3D_E_HULL(a0)
        ble.w   .tfp_r
        tst.w   A3D_E_HULL(a1)
        ble.w   .tfp_r
        ; Dla mysliwcow (a3d_beam_thin != 0) strzelaj TYLKO gdy cel przed dziobem (dot > 0)!
        tst.b   a3d_beam_thin
        beq.s   .tfp_go
        move.l  A3D_E_POS_X(a1),d0
        sub.l   A3D_E_POS_X(a0),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  A3D_E_POS_Y(a1),d1
        sub.l   A3D_E_POS_Y(a0),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  A3D_E_POS_Z(a1),d2
        sub.l   A3D_E_POS_Z(a0),d2
        asr.l   #8,d2
        asr.l   #6,d2
        muls.w  A3D_E_FWD_X(a0),d0
        muls.w  A3D_E_FWD_Y(a0),d1
        add.l   d1,d0
        muls.w  A3D_E_FWD_Z(a0),d2
        add.l   d2,d0
        ble.s   .tfp_clr                ; cel z tylu -> nie strzelaj przez wlasna rufe!
.tfp_go:
        lea     td_beam_pkt,a2
        move.l  A3D_E_POS_X(a0),(a2)
        move.l  A3D_E_POS_Y(a0),4(a2)
        move.l  A3D_E_POS_Z(a0),8(a2)
        move.l  A3D_E_POS_X(a1),12(a2)
        move.l  A3D_E_POS_Y(a1),16(a2)
        move.l  A3D_E_POS_Z(a1),20(a2)
        move.l  a2,a0
        move.b  #255,d6
        jsr     a3d_draw_beam_3d
.tfp_clr:
        clr.b   a3d_beam_thin
.tfp_r: rts
.no_beam:
        jsr     aura3d_update_draw_particles
        jsr     fs2_draw_win_bars       ; pelna 2D ramka Doom/Wolfenstein (+/-)

        ; 6. Eleganckie kinowe pasy letterbox + podpis + realny licznik FPS (50 Hz VBL)
        bsr.w   .draw_letterbox
        addq.w  #1,td_fps_cnt
        move.w  hw_vbl_cnt+2,d0
        sub.w   td_fps_last_vbl,d0
        cmp.w   #50,d0
        blt.s   .td_fps_draw
        beq.s   .td_fps_eq
        ; Dokladne przeliczenie: fps = (td_fps_cnt * 50) / elapsed_hw_vbl
        moveq   #0,d1
        move.w  td_fps_cnt,d1
        mulu.w  #50,d1
        divu.w  d0,d1
        move.w  d1,td_fps_val
        bra.s   .td_fps_rst
.td_fps_eq:
        move.w  td_fps_cnt,td_fps_val
.td_fps_rst:
        move.w  hw_vbl_cnt+2,td_fps_last_vbl
        clr.w   td_fps_cnt
        move.b  #2,td_hud_dirty         ; odswiez licznik FPS na belce w obu buforach
.td_fps_draw:
        tst.w   se_msg_timer
        beq.s   .td_no_fc
        move.l  se_msg_ptr,d0
        beq.s   .td_no_fc
        jsr     hud_draw_talking_face
        move.l  se_msg_ptr,a2
        lea     chunky_buf+22*640+68,a3
        jsr     fs2_draw_mini_text
        bra.s   .td_fps_go
.td_no_fc:
        lea     chunky_buf+22*640+16,a3
        lea     td_hdr(pc),a2
        jsr     fs2_draw_mini_text
.td_fps_go:
        lea     chunky_buf+22*640+524,a3
        lea     td_fps_lbl(pc),a2
        jsr     fs2_draw_mini_text
        move.w  td_fps_val,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+22*640+554,a3
        jsr     fs2_draw_mini_text
        lea     chunky_buf+410*640+44,a3
        moveq   #'A',d0
        lea     td_hdr_a(pc),a2
        jsr     fs2_draw_pad_hint
        lea     chunky_buf+410*640+180,a3
        moveq   #'B',d0
        lea     td_hdr_b(pc),a2
        jsr     fs2_draw_pad_hint
        move.w  td_ship_idx,d0
        bne.s   .tn_1
        lea     td_name_0(pc),a2
        bra.s   .tn_go
.tn_1:  lea     td_name_1(pc),a2
.tn_go: lea     chunky_buf+432*640+44,a3
        jsr     fs2_draw_mini_text
        lea     td_keys_lbl(pc),a2
        lea     chunky_buf+450*640+44,a3
        jsr     fs2_draw_mini_text

        tst.w   se_msg_timer
        beq.s   .td_c2p_chk
        move.w  td_timer,d0
        and.w   #7,d0                   ; twarz pilota odswiezaj co 8 klatek (nie pelne 480 co klatke!)
        beq.s   .td_c2p_full
.td_c2p_chk:
        tst.b   td_hud_dirty
        beq.s   .td_c2p_win
        subq.b  #1,td_hud_dirty
.td_c2p_full:
        jsr     c2p_160x128_to_aga
        bra.w   .td_lp
.td_c2p_win:
        jsr     c2p_win_range_to_aga    ; tylko aktywne okno 3D (+/- realnie przyspiesza!)
        bra.w   .td_lp

.td_exit:
        move.w  td_saved_mission,fs2_campaign_mission
        move.b  td_saved_chase,fs2_chase_cam
        clr.b   lmb_latched
        clr.b   fire_held
        clr.b   fs2_pbeam_timer
        clr.b   fs2_laser_was_held
        clr.b   fs2_sky_cache_ok
        clr.b   fs2_hud_split
        moveq   #A3D_VIEW_FULL,d0
        jsr     a3d_scene_set_viewport
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        clr.w   td_fps_cnt
        clr.w   td_fps_val
        move.b  #2,td_hud_dirty         ; odswiez belki HUD w obu buforach na starcie
        move.w  hw_vbl_cnt+2,td_fps_last_vbl
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ----------------------------------------------------------------------------
; .td_spawn_battle: ustawia 14 zywych statkow do wielkiej bitwy 3D
;   [x.w, y.w, z.w, yaw.w, hull.w, type.b, team.b] = 12 B na wpis
; ----------------------------------------------------------------------------
; Dynamiczne czyszczenie Z-buffera tylko dla a3d_clip_ymin..a3d_clip_ymax (+/- FPS!)
.td_clear_zbuf_range:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  a3d_clip_ymax,d2
        move.w  a3d_clip_ymin,d1
        sub.w   d1,d2
        addq.w  #1,d2
        ble.w   .tcz_ret
        move.w  d1,d3
        add.w   d2,d3
        mulu.w  #1280,d3
        lea     zbuf_3d,a0
        add.l   d3,a0
        move.w  d2,-(sp)
        move.l  #$7fff7fff,d0
        move.l  d0,d1
        move.l  d0,d2
        move.l  d0,d3
        move.l  d0,d4
        move.l  d0,d5
        move.l  d0,d6
        move.l  d0,d7
        move.l  d0,a2
        move.l  d0,a3
        move.l  d0,a4
        move.l  d0,a5
.tcz_lp:
        REPT 26
        movem.l d0-d7/a2-a5,-(a0)       ; 26 * 48 = 1248 B
        ENDR
        movem.l d0-d7,-(a0)             ; + 32 B = 1280 B / linia
        subq.w  #1,(sp)
        bne.s   .tcz_lp
        addq.l  #2,sp
.tcz_ret:
        movem.l (sp)+,d0-d7/a0-a5
        rts

.td_spawn_battle:
        movem.l d0-d7/a0-a2,-(sp)
        ; Wyczysc wszystkie stare pociski i wiazki hitscan z misji!
        lea     fs2_bolts,a0
        move.w  #(64*24/4)-1,d0
.sb_cb: clr.l   (a0)+
        dbf     d0,.sb_cb
        lea     fs2_hbeams,a0
        move.w  #(FS2_MAX_HBEAMS*FS2_HBEAM_SIZE/4)-1,d0
.sb_ch: clr.l   (a0)+
        dbf     d0,.sb_ch

        lea     td_fleet_tbl(pc),a1
        lea     fs2_ships,a0
        moveq   #13,d7
.sb_lp:
        move.w  (a1)+,d0                ; x
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,(a0)
        move.w  (a1)+,d0                ; y
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,4(a0)
        move.w  (a1)+,d0                ; z
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,8(a0)
        clr.w   12(a0)
        clr.w   14(a0)
        clr.w   16(a0)
        move.w  (a1)+,18(a0)            ; yaw
        clr.w   20(a0)                  ; pitch
        clr.w   22(a0)                  ; roll
        move.w  (a1)+,24(a0)            ; hull
        move.b  (a1)+,28(a0)            ; type
        move.b  (a1)+,29(a0)            ; team
        clr.b   30(a0)
        move.b  d7,31(a0)               ; unikalna faza
        lea     FS2_SHIP_SIZE(a0),a0
        dbf     d7,.sb_lp

        jsr     solaris_sync_from_legacy
        move.b  #1,solaris_inited
        movem.l (sp)+,d0-d7/a0-a2
        rts

; ----------------------------------------------------------------------------
; .td_set_camera: filmowa orbita (tryb 0) lub kamera na skrzydle Vipera (tryb 1)
; ----------------------------------------------------------------------------
.td_set_camera:
        movem.l d0-d6/a0,-(sp)
        moveq   #0,d4                   ; cel: centrum bitwy (0, 0, 4000)
        moveq   #0,d5
        move.w  #4000,d6

        tst.w   td_ship_idx
        bne.w   .c_wing

        ; 4 plynne ujecia rezyserskie (po 5 s):
        ;   0: najazd wzdluz burty FNS Artemis
        ;   1: sledzenie zywego Vipera #0
        ;   2: przeciwna kamera na wrogim Raiderze #7
        ;   3: szeroka panorama znad linii ognia
        move.w  td_timer,d0
.td_m3: cmp.w   #1000,d0
        blt.s   .td_m3ok
        sub.w   #1000,d0
        bra.s   .td_m3
.td_m3ok:
        cmp.w   #250,d0
        blt.s   .c_shot0
        cmp.w   #500,d0
        blt.w   .c_wing
        cmp.w   #750,d0
        blt.w   .c_enemy
        bra.s   .c_shot2

.c_shot0:
        move.w  d0,d1
        muls.w  #7,d1
        add.w   #-3200,d1
        move.w  #580,d3
        sub.w   d0,d3
        cmp.w   #320,d3
        bge.s   .s0y
        move.w  #320,d3
.s0y:   move.w  #650,d2
        add.w   d0,d2
        bra.w   .c_apply

.c_shot2:
        sub.w   #750,d0
        move.w  d0,d1
        muls.w  #6,d1
        neg.w   d1
        add.w   #3900,d1
        move.w  #1050,d3
        sub.w   d0,d3
        move.w  #1250,d2
        sub.w   d0,d2
        bra.w   .c_apply

.c_enemy:
        lea     a3d_ents+(7*A3D_ENT_SIZE),a0
        tst.w   A3D_E_HULL(a0)
        ble.s   .c_shot2
        move.w  #840,d0
        move.w  #190,d1
        jsr     a3d_cam_follow_entity
        movem.l (sp)+,d0-d6/a0
        rts

.c_wing:
        lea     a3d_ents,a0
        tst.w   A3D_E_HULL(a0)
        ble.s   .c_shot0
        move.w  #840,d0
        move.w  #190,d1
        jsr     a3d_cam_follow_entity
        movem.l (sp)+,d0-d6/a0
        rts

.c_apply:
        ; Klamra kamery techdemo do granic sektora (X/Z: +-12000, Y: +-6000)
        cmp.w   #12000,d1
        ble.s   .tc_x1
        move.w  #12000,d1
.tc_x1: cmp.w   #-12000,d1
        bge.s   .tc_x2
        move.w  #-12000,d1
.tc_x2: cmp.w   #6000,d3
        ble.s   .tc_y1
        move.w  #6000,d3
.tc_y1: cmp.w   #-6000,d3
        bge.s   .tc_y2
        move.w  #-6000,d3
.tc_y2: cmp.w   #12000,d2
        ble.s   .tc_z1
        move.w  #12000,d2
.tc_z1: cmp.w   #-12000,d2
        bge.s   .tc_z2
        move.w  #-12000,d2
.tc_z2:
        move.w  d1,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,cam_x
        move.w  d3,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,cam_y
        move.w  d2,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,cam_z

        move.w  d4,d0
        sub.w   d1,d0                   ; dx
        move.w  d5,d1
        sub.w   d3,d1                   ; dy
        move.w  d2,d3
        move.w  d6,d2
        sub.w   d3,d2                   ; dz
        jsr     aura3d_camera_lookat
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        movem.l (sp)+,d0-d6/a0
        rts

; ----------------------------------------------------------------------------
; .td_draw_ships: render wszystkich 14 zywych statkow z LOD1 przy rz >= 4500
; ----------------------------------------------------------------------------
.td_draw_ships:
        movem.l d0-d7/a0-a4,-(sp)
        lea     fs2_ships,a4
        moveq   #FS2_MAX_SHIPS-1,d7
.ts_lp: tst.w   24(a4)
        ble.w   .ts_nx

        move.l  (a4),d4
        sub.l   cam_x,d4
        asr.l   #8,d4
        asr.l   #6,d4
        move.l  4(a4),d5
        sub.l   cam_y,d5
        asr.l   #8,d5
        asr.l   #6,d5
        move.l  8(a4),d6
        sub.l   cam_z,d6
        asr.l   #8,d6
        asr.l   #6,d6

        lea     cam_m00,a2
        move.w  d4,d0
        muls.w  12(a2),d0
        move.w  d5,d1
        muls.w  14(a2),d1
        add.l   d1,d0
        move.w  d6,d2
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        cmp.w   #260,d0
        blt.w   .ts_nx
        cmp.w   #14000,d0
        bgt.w   .ts_nx
        move.w  d0,td_rz

        clr.w   user_yaw
        clr.w   user_pitch
        move.w  18(a4),d0
        move.w  20(a4),d1
        move.w  22(a4),d2
        jsr     build_rot_matrix_3d

        move.b  28(a4),d0
        cmp.b   #5,d0
        beq.w   .tm_dei
        cmp.b   #3,d0
        beq.w   .tm_cap
        cmp.b   #2,d0
        beq.w   .tm_fen
        cmp.b   #4,d0
        beq.w   .tm_nep
        cmp.b   #1,29(a4)
        beq.w   .tm_mar
        ; Mysliwce/bombowce: pelny LOD0 (<=2200), gladki LODM (<=5500), lekki LOD1 (>5500)
        cmp.w   #5500,td_rz
        bgt.s   .tm_h1
        cmp.w   #2200,td_rz
        ble.s   .tm_h0
        lea     fs2_hercules_lodm_verts,a0
        move.w  #fs2_hercules_lodm_vert_count,d0
        lea     fs2_hercules_lodm_mesh,a3
        bra.w   .tm_go
.tm_h1: lea     fs2_hercules_lod1_verts,a0
        move.w  #fs2_hercules_lod1_vert_count,d0
        lea     fs2_hercules_lod1_mesh,a3
        bra.w   .tm_go
.tm_h0: lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d0
        lea     fs2_hercules_mesh,a3
        bra.w   .tm_go
.tm_mar:cmp.w   #2200,td_rz
        ble.s   .tm_m0
        lea     fs2_mara_lodm_verts,a0
        move.w  #fs2_mara_lodm_vert_count,d0
        lea     fs2_mara_lodm_mesh,a3
        bra.w   .tm_go
.tm_m0: lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d0
        lea     fs2_mara_mesh,a3
        bra.w   .tm_go
.tm_nep:cmp.w   #5500,td_rz
        bgt.s   .tm_n1
        cmp.w   #2200,td_rz
        ble.s   .tm_n0
        lea     fs2_nephilim_lodm_verts,a0
        move.w  #fs2_nephilim_lodm_vert_count,d0
        lea     fs2_nephilim_lodm_mesh,a3
        bra.w   .tm_go
.tm_n1: lea     fs2_nephilim_lod1_verts,a0
        move.w  #fs2_nephilim_lod1_vert_count,d0
        lea     fs2_nephilim_lod1_mesh,a3
        bra.w   .tm_go
.tm_n0: lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d0
        lea     fs2_nephilim_mesh,a3
        bra.w   .tm_go
.tm_fen:cmp.w   #5000,td_rz
        ble.s   .tm_f1
        lea     fs2_fenris_lod1_verts,a0
        move.w  #fs2_fenris_lod1_vert_count,d0
        lea     fs2_fenris_lod1_mesh,a3
        bra.w   .tm_go
.tm_f1: lea     fs2_fenris_lodm_verts,a0
        move.w  #fs2_fenris_lodm_vert_count,d0
        lea     fs2_fenris_lodm_mesh,a3
        bra.w   .tm_go
.tm_cap:cmp.w   #5000,td_rz
        ble.s   .tm_c1
        lea     fs2_capital_lod1_verts,a0
        move.w  #fs2_capital_lod1_vert_count,d0
        lea     fs2_capital_lod1_mesh,a3
        bra.w   .tm_go
.tm_c1: lea     fs2_capital_lodm_verts,a0
        move.w  #fs2_capital_lodm_vert_count,d0
        lea     fs2_capital_lodm_mesh,a3
        bra.w   .tm_go
.tm_dei:cmp.w   #5000,td_rz
        ble.s   .tm_d1
        lea     fs2_deimos_lod1_verts,a0
        move.w  #fs2_deimos_lod1_vert_count,d0
        lea     fs2_deimos_lod1_mesh,a3
        bra.w   .tm_go
.tm_d1: lea     fs2_deimos_lodm_verts,a0
        move.w  #fs2_deimos_lodm_vert_count,d0
        lea     fs2_deimos_lodm_mesh,a3

.tm_go: move.l  d7,-(sp)
        move.w  d0,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        move.l  (sp)+,d7

        movem.l d7/a4,-(sp)
        move.l  a3,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        movem.l (sp)+,d7/a4

.ts_nx: lea     FS2_SHIP_SIZE(a4),a4
        dbf     d7,.ts_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts

.draw_letterbox:
        movem.l d0-d1/a0,-(sp)
        ; Czysta gorna belka widescreen Y=0..55 (taka sama jak w grze!) + ramka Y=54/55
        lea     chunky_buf,a0
        move.w  #(56*640/4)-1,d0
        move.l  #$80808080,d1
.lb_t:  move.l  d1,(a0)+
        dbf     d0,.lb_t
        lea     chunky_buf+54*640,a0
        move.w  #159,d0
        move.l  #$90909090,d1
.lb_tl: move.l  d1,(a0)+
        dbf     d0,.lb_tl
        lea     chunky_buf+55*640,a0
        move.w  #159,d0
        move.l  #$92929292,d1
.lb_tl2:move.l  d1,(a0)+
        dbf     d0,.lb_tl2
        ; Dolny pas rozpiski dopasowany do konsoli HUD-a (Y=416..479 -> 16:9 widescreen!)
        lea     chunky_buf+416*640,a0
        move.w  #(64*640/4)-1,d0
        move.l  #$80808080,d1
.lb_b:  move.l  d1,(a0)+
        dbf     d0,.lb_b
        ; Podwojna pozioma linia ramki na Y=416
        lea     chunky_buf+416*640,a0
        move.w  #159,d0
        move.l  #$92929292,d1
.lb_ln: move.l  d1,(a0)+
        dbf     d0,.lb_ln
        movem.l (sp)+,d0-d1/a0
        rts

; 14 statkow do wielkiej bitwy 3D: [x.w, y.w, z.w, yaw.w, hull.w, type.b, team.b]
td_fleet_tbl:
        ; Zbalansowana bitwa: obie strony maja bombowce, okrety liniowe ustawione burta w burte!
        ; Sojusznicy (team=0): 4x Viper + 1x Bombowiec + FNS Artemis + Fregata Commonwealth
        dc.w -2200,  360, 2400,  56, 220
        dc.b 0,0
        dc.w -2550,  320, 2200,  56, 220
        dc.b 0,0
        dc.w -2550,  420, 2700,  56, 220
        dc.b 0,0
        dc.w -2900,  460, 2500,  56, 220
        dc.b 0,0
        dc.w -2700,  560, 2900,  56, 260     ; Bombowiec sojuszniczy (type=4)
        dc.b 4,0
        dc.w -2400, -220, 4100,   0,5000     ; FNS Artemis (burta w burte!)
        dc.b 3,0
        dc.w -3200,  140, 3500,  12,3500     ; Fregata Commonwealth
        dc.b 2,0
        ; Wrogowie (team=1): 5x Raider + 1x Bombowiec Nephilim + Korweta Qahtadnan
        dc.w  2200,  380, 5200, 184, 180
        dc.b 1,1
        dc.w  2550,  340, 5000, 184, 180
        dc.b 1,1
        dc.w  2550,  440, 5400, 184, 180
        dc.b 1,1
        dc.w  2900,  480, 5100, 184, 180
        dc.b 1,1
        dc.w  2350,  560, 5500, 184, 180
        dc.b 1,1
        dc.w  2700,  600, 5600, 184, 260     ; Bombowiec Nephilim (type=4)
        dc.b 4,1
        dc.w  2400, -180, 4400, 128,3500     ; Korweta Qahtadnan (burta w burte!)
        dc.b 5,1

td_fps_lbl:     dc.b "FPS ",0
        even
td_hdr_a:   dc.b "KAMERA",0
td_hdr_b:   dc.b "WYJSCIE",0
td_hdr:     dc.b "AURA3D SHOWCASE   14 BYTOW   BEAMS 3D",0
td_name_0:  dc.b "KAMERA OBSERWACYJNA   ARTEMIS   COMMONWEALTH   QAHTADNAN",0
td_name_1:  dc.b "KAMERA FOLLOW ENTITY   VIPER DEFENDER W CENTRUM OGNIA",0
td_keys_lbl: dc.b "KLAWISZE:  LPM/A KAMERA   +/- OKNO 3D   B/ESC WYJSCIE",0
        even

        section fs2_bss,bss_p
        even
td_fps_cnt:       ds.w 1
td_fps_val:       ds.w 1
td_fps_last_vbl:  ds.w 1
td_hud_dirty:     ds.b 1
        even
td_beam_pkt:      ds.l 6
td_ship_idx:      ds.w 1
td_timer:         ds.w 1
td_rz:            ds.w 1
td_saved_mission: ds.w 1
td_saved_chase:   ds.b 1
        even
        section code,code
