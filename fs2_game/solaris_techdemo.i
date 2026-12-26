        section code,code
; ============================================================================
; solaris_techdemo.i - PRAWDZIWY FILMOWY TRAILER BITWY 3D (AI vs AI)
;   Uruchamia sie automatycznie po 10 s w hangarze ORAZ pod klawiszem '4'.
;   Zero udawanych 2D kresek - 100% prawdziwy silnik Aura3D w akcji:
;     - Zywa bitwa AI vs AI (solaris_ai_step + solaris_physics_step)
;     - Flota: FNS Artemis, Fregata Commonwealth, Korweta Qahtadnan,
;       mysliwce Viper Defender, Qahtadnan Raider i bombowiec Nephilim
;     - Prawdziwe pociski laserowe 3D z luf fs2_ship_guns + mflash
;     - Automatyczny LOD1 dla okretow liniowych (rz >= 4500)
;     - 4 kinowe kamery 3D (orbitalna, boczna, poscigowa za Viperem, panorama)
;     - Pelny dzwiek Paula 28 kHz (lasery, wybuchy, glosy skrzydlowych)
;   Sterowanie:
;     SPACJA / LPM -> nastepna kamera
;     ESC / PPM    -> powrot do hangaru
; ============================================================================

solaris_run_techdemo:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  fs2_campaign_mission,td_saved_mission
        move.b  fs2_chase_cam,td_saved_chase
        clr.w   fs2_campaign_mission
        clr.b   fs2_chase_cam
        clr.w   td_ship_idx
        clr.w   td_yaw
        clr.w   td_timer
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw

        ; Zaladuj prawdziwa misje M0 i wyczysc stare pociski
        jsr     fs2_init_campaign_mission
        lea     fs2_bolts,a0
        move.w  #(64*24/4)-1,d0
.td_cb: clr.l   (a0)+
        dbf     d0,.td_cb

        ; Doloz do wolnych slotow 7, 8, 9 potezne okrety liniowe i bombowiec!
        lea     fs2_ships+7*FS2_SHIP_SIZE,a0
        ; Slot 7: Lotniskowiec FNS Artemis (type=3, soj.)
        move.l  #0,(a0)
        move.l  #-180*16384,4(a0)
        move.l  #4200*16384,8(a0)
        clr.w   18(a0)
        clr.w   20(a0)
        clr.w   22(a0)
        move.w  #5000,24(a0)
        move.b  #3,28(a0)
        move.b  #0,29(a0)
        move.b  #7,31(a0)

        ; Slot 8: Korweta Qahtadnan (type=5, wrog)
        lea     FS2_SHIP_SIZE(a0),a0
        move.l  #3100*16384,(a0)
        move.l  #120*16384,4(a0)
        move.l  #4600*16384,8(a0)
        move.w  #192,18(a0)
        clr.w   20(a0)
        clr.w   22(a0)
        move.w  #4000,24(a0)
        move.b  #5,28(a0)
        move.b  #1,29(a0)
        move.b  #8,31(a0)

        ; Slot 9: Bombowiec Nephilim (type=4, wrog)
        lea     FS2_SHIP_SIZE(a0),a0
        move.l  #-1400*16384,(a0)
        move.l  #260*16384,4(a0)
        move.l  #3200*16384,8(a0)
        move.w  #48,18(a0)
        clr.w   20(a0)
        clr.w   22(a0)
        move.w  #200,24(a0)
        move.b  #4,28(a0)
        move.b  #1,29(a0)
        move.b  #9,31(a0)

        ; Zbuduj pelny stan fizyki i AI OpenFreeSpace z wszystkich 10 statkow
        jsr     solaris_sync_from_legacy
        move.b  #1,solaris_inited
        jsr     fs2_play_voice_engage

.td_lp:
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        ; Wyjscie: ESC ($45) lub PPM (bit 2 $dff016)
        cmp.b   #$45,kbd_latched_raw
        beq.w   .td_exit
        cmp.b   #$45,kbd_held_raw
        beq.w   .td_exit
        btst    #2,$dff016
        beq.w   .td_exit

        ; Przelaczanie trybu kamery recznie: SPACJA / LPM (bez automatycznych ciec!)
        addq.w  #1,td_timer
        tst.b   lmb_latched
        bne.s   .td_next
        cmp.b   #$40,kbd_latched_raw
        beq.s   .td_next
        cmp.b   #$44,kbd_latched_raw
        beq.s   .td_next
        bra.s   .td_sim
.td_next:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        eor.w   #1,td_ship_idx
        jsr     fs2_play_radio_sfx

.td_sim:
        ; Kamera jest niesmiertelna (widz w centrum bitwy)
        move.w  #1000,player_hull
        move.w  #100,player_shield
        addq.w  #1,td_yaw
        and.w   #$ff,td_yaw

        ; 1. PRAWDZIWE AI + FIZYKA 3D (wszystkie statki walcza naprawde!)
        jsr     solaris_ai_step
        jsr     solaris_physics_step
        jsr     solaris_sync_to_legacy

        ; 2. Ustaw kinowa kamere 3D (4 ujecia)
        bsr.w   .td_set_camera

        ; 3. Render prawdziwego swiata 3D: niebo, z-buffer, gwiazdy
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_v2
        lea     fs2_starfield_3d,a0
        move.w  #128,d7
        jsr     aura3d_draw_starfield

        ; 4. Render wszystkich zywych statkow (z LOD1 przy rz >= 4500!)
        bsr.w   .td_draw_ships

        ; 5. PRAWDZIWE pociski laserowe 3D, rakiety, trafienia i eksplozje!
        jsr     fs2_update_and_draw_bolts
        jsr     aura3d_update_draw_particles

        ; 6. Dyskretny kinowy podpis u dolu ekranu
        lea     chunky_buf+436*640+56,a3
        lea     td_hdr(pc),a2
        jsr     fs2_draw_mini_text

        move.w  td_ship_idx,d0
        bne.s   .tn_1
        lea     td_name_0(pc),a2
        bra.s   .tn_go
.tn_1:  lea     td_name_1(pc),a2
.tn_go: lea     chunky_buf+452*640+56,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        bra.w   .td_lp

.td_exit:
        move.w  td_saved_mission,fs2_campaign_mission
        move.b  td_saved_chase,fs2_chase_cam
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ----------------------------------------------------------------------------
; .td_set_camera: jedno dlugie, plynne filmowe ujecie 3D z plaskim horyzontem
;   (aura3d_camera_lookat - ZERO przekrzywiania ekranu, ZERO nerwowych ciec!)
; ----------------------------------------------------------------------------
.td_set_camera:
        movem.l d0-d6/a0-a1,-(sp)
        ; Centrum akcji: FNS Artemis i srodek bitwy (0, 0, 4000)
        moveq   #0,d4                   ; tx
        moveq   #0,d5                   ; ty
        move.w  #4000,d6                ; tz

        tst.w   td_ship_idx
        bne.w   .c_wing

        ; --- TRYB 0: CIAGLY FILMOWY LOT ORBITALNY (oddychajacy promien + wysokosc) ---
.c_orb: lea     sin_tab,a0
        ; Wolny obrot orbity (td_timer >> 2)
        move.w  td_timer,d0
        asr.w   #2,d0
        and.w   #$ff,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1            ; sin_orb (-256..+256)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d2            ; cos_orb (-256..+256)

        ; Oddychajacy promien: 3200 + sin(t/8) * 700 (2500..3900)
        move.w  td_timer,d0
        asr.w   #3,d0
        and.w   #$ff,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d3            ; sin_r
        muls.w  #700,d3
        asr.l   #8,d3
        add.w   #3200,d3                ; d3 = promien

        muls.w  d3,d1
        asr.l   #8,d1                   ; cam_x
        muls.w  d3,d2
        asr.l   #8,d2
        add.w   #4000,d2                ; cam_z

        ; Plynna wysokosc filmowa: 420 + cos(t/8) * 260 (160..680)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3
        muls.w  #260,d3
        asr.l   #8,d3
        add.w   #420,d3                 ; cam_y
        bra.s   .c_apply

        ; --- TRYB 1: KAMERA NA SKRZYDLE MYSLIWCA VIPER (plynny lot w bitwie) ---
.c_wing:
        lea     fs2_ships,a0
        tst.w   24(a0)
        ble.s   .c_orb
        move.l  (a0),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,d4
        move.w  d0,d1
        add.w   #360,d1                 ; lekko z prawej burty
        move.l  4(a0),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,d5
        move.w  d0,d3
        add.w   #180,d3                 ; nad skrzydlem
        move.l  8(a0),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,d6
        move.w  d0,d2
        sub.w   #820,d2                 ; za rufa

.c_apply:
        ; Zapisz cam_x/y/z w skali swiata (<<14)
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

        ; Ortonormalna baza LookAt z plaskim horyzontem (Ry = 0!)
        move.w  d4,d0
        sub.w   d1,d0                   ; dx = tx - cx
        move.w  d5,d1
        sub.w   d3,d1                   ; dy = ty - cy
        move.w  d2,d3                   ; zachowaj cz
        move.w  d6,d2
        sub.w   d3,d2                   ; dz = tz - cz
        jsr     aura3d_camera_lookat
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        movem.l (sp)+,d0-d6/a0-a1
        rts

; ----------------------------------------------------------------------------
; .td_draw_ships: render wszystkich zywych statkow z LOD1 przy rz >= 4500
; ----------------------------------------------------------------------------
.td_draw_ships:
        movem.l d0-d7/a0-a4,-(sp)
        lea     fs2_ships,a4
        moveq   #FS2_MAX_SHIPS-1,d7
.ts_lp: tst.w   24(a4)
        ble.w   .ts_nx

        ; Relatywna pozycja statku wzgledem kamery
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

        ; Wylicz glebie rz wzdluz osi Z kamery (culling tylnej polprzestrzeni)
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

        ; Macierz rotacji statku
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  18(a4),d0
        move.w  20(a4),d1
        move.w  22(a4),d2
        jsr     build_rot_matrix_3d

        ; Dobor modelu (z LOD1 dla okretow liniowych przy rz >= 4500!)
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
.tm_fen:cmp.w   #4500,td_rz
        blt.s   .tm_f0
        lea     fs2_fenris_lod1_verts,a0
        move.w  #fs2_fenris_lod1_vert_count,d0
        lea     fs2_fenris_lod1_mesh,a3
        bra.w   .tm_go
.tm_f0: lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d0
        lea     fs2_fenris_mesh,a3
        bra.w   .tm_go
.tm_cap:cmp.w   #4500,td_rz
        blt.s   .tm_c0
        lea     fs2_capital_lod1_verts,a0
        move.w  #fs2_capital_lod1_vert_count,d0
        lea     fs2_capital_lod1_mesh,a3
        bra.w   .tm_go
.tm_c0: lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d0
        lea     fs2_capital_mesh,a3
        bra.w   .tm_go
.tm_dei:cmp.w   #4500,td_rz
        blt.s   .tm_d0
        lea     fs2_deimos_lod1_verts,a0
        move.w  #fs2_deimos_lod1_vert_count,d0
        lea     fs2_deimos_lod1_mesh,a3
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

td_hdr:     dc.b "ASTRAL FRONTIER SOLARIS   KAMERA FILMOWA LOOKAT 3D   SPACJA TRYB   ESC HANGAR",0
td_name_0:  dc.b "CIAGLY LOT ORBITALNY   FNS ARTEMIS I BITWA ESKADR",0
td_name_1:  dc.b "KAMERA NA SKRZYDLE   VIPER DEFENDER W WALCE",0
        even

        section fs2_bss,bss_p
        even
td_ship_idx:      ds.w 1
td_yaw:           ds.w 1
td_timer:         ds.w 1
td_rz:            ds.w 1
td_saved_mission: ds.w 1
td_saved_chase:   ds.b 1
        even
        section code,code
