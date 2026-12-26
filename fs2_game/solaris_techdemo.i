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

        ; Automatyczna zmiana kamery filmowej co 250 klatek (~5.0 s)
        addq.w  #1,td_timer
        cmp.w   #250,td_timer
        bge.s   .td_next
        tst.b   lmb_latched
        bne.s   .td_next
        cmp.b   #$40,kbd_latched_raw
        beq.s   .td_next
        cmp.b   #$44,kbd_latched_raw
        beq.s   .td_next
        bra.s   .td_sim
.td_next:
        clr.w   td_timer
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        addq.w  #1,td_ship_idx
        cmp.w   #4,td_ship_idx
        blt.s   .td_nx_ok
        clr.w   td_ship_idx
.td_nx_ok:
        move.w  td_ship_idx,d0
        btst    #0,d0
        beq.s   .td_sr
        jsr     fs2_play_voice_kill
        bra.s   .td_sim
.td_sr: jsr     fs2_play_radio_sfx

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
        cmp.w   #1,d0
        beq.s   .tn_1
        cmp.w   #2,d0
        beq.s   .tn_2
        cmp.w   #3,d0
        beq.s   .tn_3
        lea     td_name_0(pc),a2
        bra.s   .tn_go
.tn_1:  lea     td_name_1(pc),a2
        bra.s   .tn_go
.tn_2:  lea     td_name_2(pc),a2
        bra.s   .tn_go
.tn_3:  lea     td_name_3(pc),a2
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
; .td_set_camera: 4 prawdziwe kinowe ujecia 3D patrzace na bitwe
; ----------------------------------------------------------------------------
.td_set_camera:
        movem.l d0-d6/a0-a1,-(sp)
        ; Domyslny cel patrzenia: centrum bitwy (0, 0, 3800)
        moveq   #0,d4                   ; tx
        moveq   #0,d5                   ; ty
        move.w  #3800,d6                ; tz

        move.w  td_ship_idx,d0
        cmp.w   #1,d0
        beq.w   .c_side
        cmp.w   #2,d0
        beq.w   .c_chase
        cmp.w   #3,d0
        beq.w   .c_top

        ; --- KAMERA 0: ORBITA WOKOL CENTRUM BITWY / FNS ARTEMIS ---
.c_orb: lea     sin_tab,a0
        move.w  td_yaw,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1            ; sin (-256..+256)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d2            ; cos (-256..+256)
        muls.w  #4400,d1
        asr.l   #8,d1                   ; cam_x
        muls.w  #4400,d2
        asr.l   #8,d2
        add.w   #3800,d2                ; cam_z
        move.w  #420,d3                 ; cam_y
        bra.s   .c_apply

        ; --- KAMERA 1: BOCZNY PRZELOT NAD FREGATA I LINIA OGNIA ---
.c_side:
        move.w  #-3800,d1
        move.w  #650,d3
        move.w  #2600,d2
        move.w  td_timer,d0
        asl.w   #3,d0
        add.w   d0,d2
        bra.s   .c_apply

        ; --- KAMERA 2: POSCIGOWA ZA ZYWYM MYSLIWCEM VIPER (slot 0) ---
.c_chase:
        lea     fs2_ships,a0
        tst.w   24(a0)
        ble.s   .c_orb                  ; jesli Viper zniszczony -> wroc na orbite
        move.l  (a0),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,d4                   ; patrz na Vipera
        move.w  d0,d1
        move.l  4(a0),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,d5
        move.w  d0,d3
        add.w   #260,d3                 ; nieco nad skrzydlami
        move.l  8(a0),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.w  d0,d6
        move.w  d0,d2
        sub.w   #980,d2                 ; za rufa
        bra.s   .c_apply

        ; --- KAMERA 3: WYSOKA PANORAMA CALYCH TRZECH OKRETOW ---
.c_top: moveq   #0,d1
        move.w  #2400,d3
        move.w  #-1600,d2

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

        ; Oblicz yaw i pitch z pozycji kamery (d1,d3,d2) na cel (d4,d5,d6)
        sub.w   d1,d4                   ; dx = tx - cx
        sub.w   d3,d5                   ; dy = ty - cy
        sub.w   d2,d6                   ; dz = tz - cz
        move.w  d4,d0
        neg.w   d0                      ; -dx dla konwencji build_rot_matrix_3d
        move.w  d6,d1                   ; dz
        jsr     a3d_atan2_256
        move.w  d0,cam_yaw

        ; Prosty pitch w kierunku celu (dy / dist_xz * 32)
        move.w  d4,d0
        bpl.s   .apx
        neg.w   d0
.apx:   move.w  d6,d1
        bpl.s   .apz
        neg.w   d1
.apz:   add.w   d1,d0
        asr.w   #5,d0
        cmp.w   #1,d0
        bge.s   .apok
        moveq   #1,d0
.apok:  move.w  d5,d1
        ext.l   d1
        divs.w  d0,d1
        cmp.w   #32,d1
        ble.s   .ap1
        moveq   #32,d1
.ap1:   cmp.w   #-32,d1
        bge.s   .ap2
        moveq   #-32,d1
.ap2:   move.w  d1,cam_pitch

        ; Zbuduj macierz kamery -> skopiuj rot_m00..rot_m22 do cam_m00..cam_m22
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  cam_yaw,d0
        move.w  cam_pitch,d1
        moveq   #0,d2
        jsr     build_rot_matrix_3d
        lea     rot_m00,a0
        lea     cam_m00,a1
        moveq   #8,d0
.cm_cp: move.w  (a0)+,(a1)+
        dbf     d0,.cm_cp
        move.b  #1,cam_3d_active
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

td_hdr:     dc.b "ASTRAL FRONTIER SOLARIS   BITWA AI VS AI   AURA3D 640X480 AGA   ESC HANGAR",0
td_name_0:  dc.b "KAMERA 1 4   ORBITA WOKOL FNS ARTEMIS I BITWY ESKADR",0
td_name_1:  dc.b "KAMERA 2 4   PRZELOT BOCZNY NAD LINIA OGNIA",0
td_name_2:  dc.b "KAMERA 3 4   POSCIG ZA MYSLIWCEM VIPER DEFENDER",0
td_name_3:  dc.b "KAMERA 4 4   PANORAMA FLOTY   LOD1 AKTYWNY",0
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
