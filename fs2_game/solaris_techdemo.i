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
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        clr.w   td_fps_cnt
        clr.w   td_fps_val
        move.w  hw_vbl_cnt+2,td_fps_last_vbl

        bsr.w   .td_spawn_battle
        jsr     solaris_events_reset
        jsr     fs2_play_voice_engage

.td_lp:
        jsr     wait_vbl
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

        ; Reczne przelaczanie kamery: SPACJA / LPM / A na padzie
        addq.w  #1,td_timer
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

        ; 3. Niebo kosmiczne + z-buffer + gwiazdy 3D
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_v2
        lea     fs2_starfield_3d,a0
        move.w  #64,d7
        jsr     aura3d_draw_starfield

        ; 4. Render wszystkich 14 zywych statkow (z LOD1 przy rz >= 4500)
        bsr.w   .td_draw_ships

        ; 5. Prawdziwe wiazki laserowe 3D (Bresenham), rakiety, trafienia i eksplozje!
        jsr     fs2_update_and_draw_bolts
        ; TM-094: pulsujaca glowna wiazka energetyczna (engine/aura3d_beams.i)
        ;         miedzy FNS Artemis (slot 5) a Korweta Qahtadnan (slot 13)!
        move.w  td_timer,d0
        and.w   #255,d0
        cmp.w   #140,d0
        blt.s   .no_beam
        cmp.w   #190,d0
        bgt.s   .no_beam
        lea     a3d_ents+5*A3D_ENT_SIZE,a0
        tst.w   A3D_E_HULL(a0)
        ble.s   .no_beam
        lea     a3d_ents+13*A3D_ENT_SIZE,a1
        tst.w   A3D_E_HULL(a1)
        ble.s   .no_beam
        lea     td_beam_pkt,a2
        move.l  A3D_E_POS_X(a0),(a2)
        move.l  A3D_E_POS_Y(a0),4(a2)
        move.l  A3D_E_POS_Z(a0),8(a2)
        move.l  A3D_E_POS_X(a1),12(a2)
        move.l  A3D_E_POS_Y(a1),16(a2)
        move.l  A3D_E_POS_Z(a1),20(a2)
        move.l  a2,a0
        move.b  #255,d6
        move.b  #154,d7
        jsr     a3d_draw_beam_3d
.no_beam:
        jsr     aura3d_update_draw_particles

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
.td_fps_draw:
        lea     chunky_buf+14*640+524,a3
        lea     td_fps_lbl(pc),a2
        jsr     fs2_draw_mini_text
        move.w  td_fps_val,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+14*640+554,a3
        jsr     fs2_draw_mini_text
        lea     chunky_buf+436*640+44,a3
        moveq   #'A',d0
        lea     td_hdr_a(pc),a2
        jsr     fs2_draw_pad_hint
        lea     chunky_buf+436*640+160,a3
        moveq   #'B',d0
        lea     td_hdr_b(pc),a2
        jsr     fs2_draw_pad_hint
        lea     chunky_buf+436*640+286,a3
        lea     td_hdr(pc),a2
        jsr     fs2_draw_mini_text
        move.w  td_ship_idx,d0
        bne.s   .tn_1
        lea     td_name_0(pc),a2
        bra.s   .tn_go
.tn_1:  lea     td_name_1(pc),a2
.tn_go: lea     chunky_buf+452*640+44,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        bra.w   .td_lp

.td_exit:
        move.w  td_saved_mission,fs2_campaign_mission
        move.b  td_saved_chase,fs2_chase_cam
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        clr.w   td_fps_cnt
        clr.w   td_fps_val
        move.w  hw_vbl_cnt+2,td_fps_last_vbl
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ----------------------------------------------------------------------------
; .td_spawn_battle: ustawia 14 zywych statkow do wielkiej bitwy 3D
;   [x.w, y.w, z.w, yaw.w, hull.w, type.b, team.b] = 12 B na wpis
; ----------------------------------------------------------------------------
.td_spawn_battle:
        movem.l d0-d7/a0-a2,-(sp)
        ; Wyczysc wszystkie stare pociski
        lea     fs2_bolts,a0
        move.w  #(64*24/4)-1,d0
.sb_cb: clr.l   (a0)+
        dbf     d0,.sb_cb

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
        bne.s   .c_wing

        ; TM-097: 3 spokojne, plynne ujecia rezyserskie opowiadajace historie (po 6 s!)
        ;   0: najazd wzdluz burty FNS Artemis
        ;   1: sledzenie zywego Vipera (a3d_cam_follow_entity)
        ;   2: panorama z prawej strony korwety Qahtadnan
        move.w  td_timer,d0
        moveq   #0,d2
.td_m3: cmp.w   #900,d0
        blt.s   .td_m3ok
        sub.w   #900,d0
        bra.s   .td_m3
.td_m3ok:
        cmp.w   #300,d0
        blt.s   .c_shot0
        cmp.w   #600,d0
        blt.w   .c_wing
        bra.s   .c_shot2

.c_shot0:
        ; Ujecie 0: powolny najazd od lewej burty FNS Artemis (zero pralki!)
        move.w  d0,d1
        muls.w  #6,d1
        add.w   #-2600,d1               ; ex: -2600 -> -800
        move.w  #620,d3
        sub.w   d0,d3
        cmp.w   #360,d3
        bge.s   .s0y
        move.w  #360,d3                 ; ey: 620 -> 360
.s0y:   move.w  #900,d2
        add.w   d0,d2                   ; ez: 900 -> 1200
        bra.w   .c_apply

.c_shot2:
        ; Ujecie 2: panorama znad linii ognia z prawej strony Qahtadnan
        sub.w   #600,d0                 ; 0..299
        move.w  d0,d1
        muls.w  #5,d1
        neg.w   d1
        add.w   #3200,d1                ; ex: 3200 -> 1700
        move.w  #950,d3
        sub.w   d0,d3                   ; ey: 950 -> 650
        move.w  #1600,d2
        sub.w   d0,d2                   ; ez: 1600 -> 1300
        bra.w   .c_apply

.c_wing:
        ; TM-094: uzyj generycznej kamery engine/aura3d_camera.i!
        lea     a3d_ents,a0
        tst.w   A3D_E_HULL(a0)
        ble.s   .c_shot0
        move.w  #920,d0
        move.w  #210,d1
        jsr     a3d_cam_follow_entity
        movem.l (sp)+,d0-d6/a0
        rts

.c_apply:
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
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d0
        lea     fs2_hercules_mesh,a3
        bra.w   .tm_go
.tm_mar:lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d0
        lea     fs2_mara_mesh,a3
        bra.w   .tm_go
.tm_nep:lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d0
        lea     fs2_nephilim_mesh,a3
        bra.w   .tm_go
.tm_fen:cmp.w   #7500,td_rz
        blt.s   .tm_f1
        lea     fs2_fenris_lod1_verts,a0
        move.w  #fs2_fenris_lod1_vert_count,d0
        lea     fs2_fenris_lod1_mesh,a3
        bra.w   .tm_go
.tm_f1: cmp.w   #2200,td_rz
        blt.s   .tm_f0
        lea     fs2_fenris_lodm_verts,a0
        move.w  #fs2_fenris_lodm_vert_count,d0
        lea     fs2_fenris_lodm_mesh,a3
        bra.w   .tm_go
.tm_f0: lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d0
        lea     fs2_fenris_mesh,a3
        bra.w   .tm_go
.tm_cap:cmp.w   #7500,td_rz
        blt.s   .tm_c1
        lea     fs2_capital_lod1_verts,a0
        move.w  #fs2_capital_lod1_vert_count,d0
        lea     fs2_capital_lod1_mesh,a3
        bra.w   .tm_go
.tm_c1: cmp.w   #2200,td_rz
        blt.s   .tm_c0
        lea     fs2_capital_lodm_verts,a0
        move.w  #fs2_capital_lodm_vert_count,d0
        lea     fs2_capital_lodm_mesh,a3
        bra.w   .tm_go
.tm_c0: lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d0
        lea     fs2_capital_mesh,a3
        bra.w   .tm_go
.tm_dei:cmp.w   #7500,td_rz
        blt.s   .tm_d1
        lea     fs2_deimos_lod1_verts,a0
        move.w  #fs2_deimos_lod1_vert_count,d0
        lea     fs2_deimos_lod1_mesh,a3
        bra.w   .tm_go
.tm_d1: cmp.w   #2200,td_rz
        blt.s   .tm_d0
        lea     fs2_deimos_lodm_verts,a0
        move.w  #fs2_deimos_lodm_vert_count,d0
        lea     fs2_deimos_lodm_mesh,a3
        bra.w   .tm_go
.tm_d0: lea     fs2_deimos_verts,a0
        move.w  #fs2_deimos_vert_count,d0
        lea     fs2_deimos_mesh,a3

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
        lea     chunky_buf,a0
        move.w  #(32*640/4)-1,d0
        moveq   #0,d1
.lb_t:  move.l  d1,(a0)+
        dbf     d0,.lb_t
        lea     chunky_buf+428*640,a0
        move.w  #(52*640/4)-1,d0
.lb_b:  move.l  d1,(a0)+
        dbf     d0,.lb_b
        movem.l (sp)+,d0-d1/a0
        rts

; 14 statkow do wielkiej bitwy 3D: [x.w, y.w, z.w, yaw.w, hull.w, type.b, team.b]
td_fleet_tbl:
        ; Dwie dalekie formacje V (pelny rozbieg ~7500 jedn., zeby mysliwce sie rozpedzily i AI zalapalo!)
        ; Sojusznicy (team=0): klucz 5x Viper + FNS Artemis + Fregata Commonwealth
        dc.w -3800,  460, 1800,  52, 220
        dc.b 0,0
        dc.w -4150,  420, 1600,  52, 220
        dc.b 0,0
        dc.w -4150,  500, 2000,  52, 220
        dc.b 0,0
        dc.w -4550,  540, 1500,  54, 220
        dc.b 0,0
        dc.w -4550,  580, 2100,  54, 220
        dc.b 0,0
        dc.w -1600, -260, 4200,  56,5000     ; FNS Artemis (type=3)
        dc.b 3,0
        dc.w -3200, -140, 3600,  60,3500     ; Fregata Commonwealth (type=2)
        dc.b 2,0
        ; Wrogowie (team=1): klucz 4x Raider + 2x Bombowiec Nephilim + Korweta Qahtadnan
        dc.w  3800,  480, 5600, 180, 180
        dc.b 1,1
        dc.w  4150,  440, 5400, 180, 180
        dc.b 1,1
        dc.w  4150,  520, 5800, 180, 180
        dc.b 1,1
        dc.w  4550,  560, 5300, 180, 180
        dc.b 1,1
        dc.w  3500,  620, 6000, 176, 260     ; Bombowiec Nephilim (type=4)
        dc.b 4,1
        dc.w  4350,  660, 6100, 176, 260     ; Bombowiec Nephilim (type=4)
        dc.b 4,1
        dc.w  2800, -180, 4400, 192,3500     ; Korweta Qahtadnan (type=5)
        dc.b 5,1

td_fps_lbl:     dc.b "FPS ",0
        even
td_hdr_a:   dc.b "KAMERA",0
td_hdr_b:   dc.b "WYJSCIE",0
td_hdr:     dc.b "AURA3D SHOWCASE   14 BYTOW   BEAMS 3D   MIKSER 2-GLOSOWY",0
td_name_0:  dc.b "KAMERA OBSERWACYJNA   ARTEMIS   COMMONWEALTH   QAHTADNAN",0
td_name_1:  dc.b "KAMERA FOLLOW ENTITY   VIPER DEFENDER W CENTRUM OGNIA",0
        even

        section fs2_bss,bss_p
        even
td_fps_cnt:       ds.w 1
td_fps_val:       ds.w 1
td_fps_last_vbl:  ds.w 1
td_beam_pkt:      ds.l 6
td_ship_idx:      ds.w 1
td_timer:         ds.w 1
td_rz:            ds.w 1
td_saved_mission: ds.w 1
td_saved_chase:   ds.b 1
        even
        section code,code
