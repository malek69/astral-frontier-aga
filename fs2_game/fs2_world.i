        section code,code
FS2_MAX_SHIPS   equ 14
FS2_SHIP_SIZE   equ 32
FS2_MAX_BOLTS   equ 16
FS2_BOLT_SIZE   equ 24

fs2_render_space_skybox:
        movem.l d0-d7/a0-a3,-(sp)
        tst.b   fs2_dup4_ready
        bne.s   .d4_ok
        lea     fs2_dup4_lut,a0
        moveq   #0,d0
.d4_lp: move.b  d0,d1
        move.b  d0,d2
        lsl.w   #8,d2
        move.b  d1,d2
        move.w  d2,d3
        swap    d2
        move.w  d3,d2
        move.l  d2,(a0)+
        addq.w  #1,d0
        cmp.w   #256,d0
        blt.s   .d4_lp
        move.b  #1,fs2_dup4_ready
.d4_ok:
        ; Panoramiczna mglawica kosmiczna 360 st. z BUFOREM CACHE (fs2_sky_cache 640x384)!
        ; Regenerowana tylko gdy kamera obróci sie o >= 4 jednostki lub poza trybem gry.
        ; W pozostalych klatkach: blyskawiczna liniowa kopia 12-rejestrowym movem.l!
        tst.b   fs2_hud_split
        beq.w   .nb_live                ; prolog/odprawa/tytul: bez cache (pelne 480)
        tst.b   fs2_sky_cache_ok
        beq.s   .nb_rebuild
        move.w  cam_yaw,d0
        sub.w   fs2_sky_lyaw,d0
        bpl.s   .sc_y1
        neg.w   d0
.sc_y1: cmp.w   #12,d0
        bge.s   .nb_rebuild
        move.w  cam_pitch,d0
        sub.w   fs2_sky_lpitch,d0
        bpl.s   .sc_p1
        neg.w   d0
.sc_p1: cmp.w   #12,d0
        blt.w   .nb_copy_cache
.nb_rebuild:
        move.w  cam_yaw,fs2_sky_lyaw
        move.w  cam_pitch,fs2_sky_lpitch
        move.b  #1,fs2_sky_cache_ok
        lea     fs2_dup4_lut,a0
        lea     fs2_sky_cache,a1        ; renderuj gladka mglawice 8x4 do cache!
        lea     fs2_sky_nebula,a2
        moveq   #0,d1
        move.w  cam_yaw,d4
        asl.w   #1,d4
        move.w  fs2_campaign_mission,d0 ; unikalny kadr mglawicy per misja (0% CPU!)
        mulu.w  #43,d0
        add.w   d0,d4
        move.w  cam_pitch,d5
        asl.w   #1,d5
        move.w  fs2_campaign_mission,d0
        mulu.w  #71,d0
        add.w   d0,d5
        moveq   #0,d6
        move.w  #816,d7
.nc_y:  moveq   #0,d0
        move.w  d6,d0
        lsr.w   #1,d0
        add.w   d5,d0
        and.w   #$ff,d0
        lsl.w   #8,d0
        lea     (a2,d0.l),a3
        moveq   #0,d1
        move.b  d4,d1
        lsl.w   #8,d1
        move.w  #19,d2
        cnop    0,4
.nc_x:  REPT 4
        move.w  d1,d0
        lsr.w   #8,d0
        move.b  (a3,d0.w),d0
        move.l  (a0,d0.w*4),d3
        add.w   d7,d1
        move.l  d3,1920(a1)
        move.l  d3,1924(a1)
        move.l  d3,1280(a1)
        move.l  d3,1284(a1)
        move.l  d3,640(a1)
        move.l  d3,644(a1)
        move.l  d3,4(a1)
        move.l  d3,(a1)
        addq.l  #8,a1
        ENDR
        dbf     d2,.nc_x
        lea     1920(a1),a1
        addq.w  #4,d6
        cmp.w   #416,d6
        blt.w   .nc_y
.nb_copy_cache:
        ; Szybka liniowa kopia fs2_sky_cache -> chunky_buf TYLKO dla aktywnego okna 3D!
        ; Przy mniejszym oknie (- / + jak Doom/Wolf) kopiuje nawet ~2x mniej bajtow!
        movem.l d4-d7/a4-a6,-(sp)
        move.w  a3d_clip_ymin,d0
        move.w  a3d_clip_ymax,d4
        sub.w   d0,d4                   ; liczba linii - 1
        bmi.w   .cp_sc_dn
        mulu.w  #640,d0
        lea     fs2_sky_cache,a0
        add.l   d0,a0
        lea     chunky_buf,a1
        add.l   d0,a1
.cp_sc:
        REPT 13                         ; 13 * 48 = 624 B
        movem.l (a0)+,d0-d3/d5-d7/a2-a6
        movem.l d0-d3/d5-d7/a2-a6,(a1)
        lea     48(a1),a1
        ENDR
        movem.l (a0)+,d0-d3             ; + 16 B = 640 B / linie!
        movem.l d0-d3,(a1)
        lea     16(a1),a1
        dbf     d4,.cp_sc
.cp_sc_dn:
        movem.l (sp)+,d4-d7/a4-a6
        bra.w   .sb_end

.nb_live:
        lea     fs2_dup4_lut,a0
        lea     chunky_buf,a1
        lea     fs2_sky_nebula,a2
        moveq   #0,d1                   ; wyzeruj starsze bity d1.w (indeks 0..255 w teksturze mglawicy!)
        move.w  cam_yaw,d4
        asl.w   #1,d4                   ; u_offset (0..255)
        move.w  fs2_campaign_mission,d0 ; unikalny kadr mglawicy per misja (0% CPU!)
        mulu.w  #43,d0
        add.w   d0,d4
        move.w  cam_pitch,d5
        asl.w   #1,d5                   ; v_offset (0..255)
        move.w  fs2_campaign_mission,d0
        mulu.w  #71,d0
        add.w   d0,d5
        moveq   #0,d6                   ; y = 0..476 (krok 4: 4x szybciej na THEA1200!)
        move.w  #816,d7                 ; krok 8.8 u_step x8 (1 probka / 8 px)
.nb_y:  moveq   #0,d0
        move.w  d6,d0
        lsr.w   #1,d0
        add.w   d5,d0
        and.w   #$ff,d0
        lsl.w   #8,d0
        lea     (a2,d0.l),a3            ; wiersz v w 256x256 mglawicy
        moveq   #0,d1
        move.b  d4,d1
        lsl.w   #8,d1                   ; 8.8 fixed-point u
        move.w  #19,d2                  ; 20 x 32 px = 640 px
        cnop    0,4
.nb_x:  REPT 4
        move.w  d1,d0
        lsr.w   #8,d0
        move.b  (a3,d0.w),d0            ; gora d0.w juz 0 ($00xx)
        move.l  (a0,d0.w*4),d3          ; 0xbbbbbbbb w 1 instrukcji!
        add.w   d7,d1
        move.l  d3,4480(a1)
        move.l  d3,4484(a1)
        move.l  d3,3840(a1)
        move.l  d3,3844(a1)
        move.l  d3,3200(a1)
        move.l  d3,3204(a1)
        move.l  d3,2560(a1)
        move.l  d3,2564(a1)
        move.l  d3,1920(a1)
        move.l  d3,1924(a1)
        move.l  d3,1280(a1)
        move.l  d3,1284(a1)
        move.l  d3,640(a1)
        move.l  d3,644(a1)
        move.l  d3,4(a1)
        move.l  d3,(a1)
        addq.l  #8,a1
        ENDR
        dbf     d2,.nb_x
        lea     4480(a1),a1             ; przeskocz juz wypelnione linie y+1..y+7 (2x mniej odczytow!)
        addq.w  #8,d6
        tst.b   fs2_hud_split           ; w trybie lotu mglawica tylko do y=415 (oszczedza dolna belke!)
        beq.s   .nb_full
        cmp.w   #416,d6
        blt.w   .nb_y
        bra.s   .sb_end
.nb_full:
        cmp.w   #480,d6
        blt.w   .nb_y

        ; Usuniete podwojne gwiazdy fso_draw_3d_starfield (zostaje lekkie aura3d_draw_starfield!)
.sb_end:
        movem.l (sp)+,d0-d7/a0-a3
        rts

        section fs2_bss,bss_p
        even
fs2_dup4_lut:   ds.l 256
fs2_dup4_ready: ds.b 1
fs2_lead_init:  ds.b 1
        even
fs2_lead_sx:    ds.w 1
fs2_lead_sy:    ds.w 1
fs2_hud_split:  ds.b 1
fs2_pbeam_timer: ds.b 1
fs2_laser_was_held: ds.b 1
        even
fs2_pbeam_tx:   ds.w 1
fs2_pbeam_ty:   ds.w 1
fs2_last_hw_vbl: ds.l 1
fs2_dt:         ds.w 1
fs2_sky_lyaw:   ds.w 1
fs2_sky_lpitch: ds.w 1
fs2_sky_cache_ok: ds.b 1
        even
fs2_draw_pos:   ds.w 1
fs2_draw_order: ds.l FS2_MAX_SHIPS
        even
        section fastram_bss,bss_p
        cnop    0,16
fs2_sky_cache:  ds.b 640*416
        section code,code

fs2_update_and_draw_world:
        move.b  kbd_held_raw,d0
        cmp.b   #$14,d0                 ; T = nastepny zywy wrog (cyklowanie celow!)
        bne.s   .chk_msl_key
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_cycle_next_enemy
        bra.s   .chk_fire_key
.chk_msl_key:
        cmp.b   #$37,d0                 ; M = wystrzel rakiete
        bne.s   .chk_win_minus
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_spawn_missile
        bra.s   .chk_fire_key
.chk_win_minus:
        cmp.b   #$0b,d0                 ; '-' glowna klawiatura (jak Doom/Wolfenstein)
        beq.s   .do_win_minus
        cmp.b   #$4a,d0                 ; '-' numpad
        bne.s   .chk_win_plus
.do_win_minus:
        move.b  #$ff,kbd_held_raw
        cmp.w   #3,a3d_win_scale
        bge.s   .chk_fire_key
        addq.w  #1,a3d_win_scale
        moveq   #A3D_VIEW_HUD,d0
        jsr     a3d_scene_set_viewport
        bra.s   .chk_fire_key
.chk_win_plus:
        cmp.b   #$0c,d0                 ; '+'/'=' glowna klawiatura
        beq.s   .do_win_plus
        cmp.b   #$5e,d0                 ; '+' numpad
        bne.s   .chk_fire_key
.do_win_plus:
        move.b  #$ff,kbd_held_raw
        tst.w   a3d_win_scale
        ble.s   .chk_fire_key
        subq.w  #1,a3d_win_scale
        moveq   #A3D_VIEW_HUD,d0
        jsr     a3d_scene_set_viewport
.chk_fire_key:
        movem.l d0-d7/a0-a5,-(sp)
        tst.b   fs2_hud_split
        beq.s   .cz_full
        jsr     clear_zbuffer_hud
        bra.s   .cz_done
.cz_full:
        jsr     clear_zbuffer_v2
.cz_done:
        clr.b   target_locked

        ; Klawisz E ($12) = auto-namierzanie najblizszego wroga (Shivan)
        cmp.b   #$12,kbd_held_raw
        bne.s   .chk_tk
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.w   .no_tgt

        ; Klawisz T ($14) = przelaczanie wylacznie miedzy zywymi WROGAMI (FACTION == 1)
.chk_tk:cmp.b   #$14,kbd_held_raw
        bne.s   .chk_valid_t
        move.b  #$ff,kbd_held_raw
        moveq   #FS2_MAX_SHIPS-1,d1
.nxt_t: subq.w  #1,fs2_locked_idx
        bpl.s   .chk_t
        move.w  #FS2_MAX_SHIPS-1,fs2_locked_idx
.chk_t: move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        ble.s   .try_nx
        cmp.b   #1,29(a0,d0.w)
        beq.s   .no_tgt
.try_nx:dbf     d1,.nxt_t
        bra.s   .no_tgt

        ; Jesli aktualny cel nie zyje LUB nie jest wrogiem (team != 1), namierz najblizszego wroga!
        ; Dodatkowo co 64 kl. (gdy nie strzelasz) automatycznie przelap najblizszego wroga!
.chk_valid_t:
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        ble.s   .cv_re
        cmp.b   #1,29(a0,d0.w)
        bne.s   .cv_re
        tst.b   fire_held
        bne.s   .no_tgt
        move.w  hw_vbl_cnt+2,d0
        and.w   #63,d0
        bne.s   .no_tgt
.cv_re: bsr.w   fs2_target_nearest_enemy
.no_tgt:

        ; Prawdziwy delta-time (hw_vbl_cnt 50 Hz PAL, niezalezny od FPS!)
        move.l  hw_vbl_cnt,d0
        move.l  d0,d1
        sub.l   fs2_last_hw_vbl,d1
        move.l  d0,fs2_last_hw_vbl
        cmp.l   #1,d1
        bge.s   .dt_min
        moveq   #1,d1
.dt_min:cmp.l   #5,d1
        ble.s   .dt_ok
        moveq   #5,d1                   ; bezpieczny cap: max 5 krokow / klatke
.dt_ok: move.w  d1,fs2_dt

        move.w  fs2_dt,d1
        tst.w   fs2_fire_cd
        ble.s   .chk_fr
        sub.w   d1,fs2_fire_cd
        bpl.s   .fc_ok
        clr.w   fs2_fire_cd
.fc_ok: tst.w   fs2_fire_cd
        bne.w   .cam_pos
.chk_fr:tst.w   fs2_msl_cd
        ble.s   .chk_msl
        sub.w   d1,fs2_msl_cd
        bpl.s   .mc_ok
        clr.w   fs2_msl_cd
.mc_ok: tst.w   fs2_msl_cd
        bne.s   .chk_pr
.chk_msl:
        cmp.b   #$37,kbd_held_raw         ; M = rakieta
        beq.s   .do_msl
        cmp.b   #$64,kbd_held_raw         ; Lewy Alt = rakieta
        beq.s   .do_msl
        cmp.b   #$44,kbd_held_raw         ; Enter = rakieta
        beq.s   .do_msl
        move.l  cd32_pad_buttons,d0
        btst    #CD32B_BLUE,d0            ; B (Blue) na padzie = rakieta!
        bne.s   .do_msl
        bra.s   .chk_pr
.do_msl:
        move.b  #$ff,kbd_held_raw
        move.w  #45,fs2_msl_cd
        tst.w   fs2_wpn_secondary
        beq.s   .ms_sp
        move.w  #22,fs2_msl_cd
.ms_sp: bsr.w   fs2_spawn_missile
        move.w  #2,fs2_msg_id
        move.w  #120,fs2_msg_timer
        jsr     fs2_play_msl_sfx
.chk_pr:btst    #6,CIAAPRA
        beq.s   .do_fr
        tst.b   fire_held
        bne.s   .do_fr
        cmp.b   #$63,kbd_held_raw
        beq.s   .do_fr
        cmp.b   #$64,kbd_held_raw
        bne.s   .no_fire_rst
        bra.s   .do_fr
.no_fire_rst:
        clr.b   fs2_laser_was_held      ; spust puszczony -> nastepne wcisniecie odpali nowe piuuu!
        bra.w   .cam_pos
.do_fr: cmp.w   #6,weapon_energy
        blt.s   .cam_pos
        tst.w   fs2_wpn_primary
        bne.s   .fr_pr
        subq.w  #1,weapon_energy
        move.w  #4,fs2_fire_cd
        cmp.b   #2,ets_gun
        bne.s   .fg_n1
        move.w  #2,fs2_fire_cd
.fg_n1:
        bra.s   .fr_go
.fr_pr: subq.w  #2,weapon_energy
        move.w  #6,fs2_fire_cd
        cmp.b   #2,ets_gun
        bne.s   .fg_n2
        move.w  #3,fs2_fire_cd
.fg_n2:
.fr_go: bsr.w   fs2_spawn_player_bolts
        tst.b   fs2_laser_was_held      ; pierwsze wcisniecie -> piuuu + cewki!
        beq.s   .fr_sfx_atk
        move.l  hw_vbl_cnt,d0           ; trzymanie -> SAMO ciagle buczenie cewek co 28 VBL (~0.56 s @ 50 Hz!)
        sub.l   fs2_laser_last_tick,d0
        cmp.l   #28,d0
        blt.s   .cam_pos
        jsr     fs2_play_laser_hum
        bra.s   .cam_pos
.fr_sfx_atk:
        move.b  #1,fs2_laser_was_held
        jsr     fs2_play_laser_sfx

.cam_pos:
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        tst.b   boost_held
        beq.s   .no_shk
        move.w  vbl_tick+2,d0
        and.w   #3,d0
        subq.w  #1,d0
        move.w  d0,cam_ox
        move.w  d0,cam_oy
.no_shk:
        ; v2.0.7: prawdziwy wstrzas kamery od eksplozji i rakiet (screen_shake_cnt!)
        tst.w   screen_shake_cnt
        ble.s   .no_exp_shk
        subq.w  #1,screen_shake_cnt
        move.w  vbl_tick+2,d0
        and.w   #3,d0
        subq.w  #1,d0
        asl.w   #2,d0                   ; skala +-4..+-8
        add.w   d0,cam_ox
        neg.w   d0
        add.w   d0,cam_oy
.no_exp_shk:

        ; ====================================================================
        ; TM-057: Kolejnosc OpenFreeSpace:
        ;   1. AI -> 2. Fizyka (zawsze od pozycji statku!) -> 3. Synchronizacja
        ;   4. Kamera TPP (solaris_tpp_enter) -> 5. Rysowanie gwiazd i statkow
        ; ====================================================================
        tst.b   solaris_inited
        bne.s   .slrs_rdy
        jsr     solaris_sync_from_legacy
.slrs_rdy:
        ; Zero spirali smierci: AI 1x na klatke, fizyka max 2 podkroki!
        ; (Cooldowny broni fs2_fire_cd/fs2_msl_cd nadal korzystaja z pelnego fs2_dt 1..5!)
        jsr     solaris_ai_step
        move.w  fs2_dt,d7
        cmp.w   #2,d7
        ble.s   .dt_ph_ok
        moveq   #2,d7
.dt_ph_ok:
        subq.w  #1,d7
        bpl.s   .dt_ai_lp
        moveq   #0,d7
.dt_ai_lp:
        move.w  d7,-(sp)
        jsr     solaris_physics_step
        move.w  (sp)+,d7
        dbf     d7,.dt_ai_lp
        jsr     solaris_sync_to_legacy

        jsr     solaris_tpp_enter
        lea     fs2_starfield_3d,a0
        move.w  #128,d7
        jsr     aura3d_draw_starfield

        clr.b   fs2_tgt_onscreen        ; reset przed petla (naprawia znikajace strzalki celu!)
        ; Sortowanie statkow FRONT-TO-BACK po dystansie rz (maksymalny early-out Z-bufora!)
        bsr.w   fs2_sort_ships_f2b
        clr.w   fs2_draw_pos

.sh_lp: move.w  fs2_draw_pos,d0
        cmp.w   #FS2_MAX_SHIPS,d0
        bge.w   .sh_done
        lea     fs2_draw_order,a0
        move.w  2(a0,d0.w*4),d7         ; d7 = oryginalny indeks slotu (13..0)
        moveq   #FS2_MAX_SHIPS-1,d0
        sub.w   d7,d0
        lsl.w   #5,d0
        lea     fs2_ships,a4
        adda.w  d0,a4
        tst.w   24(a4)
        ble.w   .sh_nx

.mv_ship:
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  18(a4),d0
        move.w  20(a4),d1
        move.w  22(a4),d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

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

        move.b  28(a4),d0
        ; Kazdy wrogi okret liniowy (team=1, type=2/3/5/6) = CZERWONY fs2_deimos (bank 1)!
        cmp.b   #1,29(a4)
        bne.s   .m_ally
        ; NAJPIERW konkretne typy #4/#6/#7/#8 (przed ogolnym cmp.b #2; bge .m_dei!)
        cmp.b   #4,d0
        beq.w   .m_nep
        cmp.b   #6,d0
        beq.w   .m_dsk6
        cmp.b   #7,d0
        beq.w   .m_dsk7
        cmp.b   #8,d0
        beq.w   .m_dsk8
        cmp.b   #2,d0
        bge.w   .m_dei
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d0
        lea     fs2_mara_mesh,a3
        bra.w   .m_go
.m_ally:
        cmp.b   #2,d0
        beq.w   .m_fen
        cmp.b   #3,d0
        beq.w   .m_cap
        cmp.b   #5,d0
        beq.w   .m_fen
        cmp.b   #6,d0
        beq.w   .m_dsk6
        cmp.b   #7,d0
        beq.w   .m_dsk7
        cmp.b   #8,d0
        beq.w   .m_dsk8
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d0
        lea     fs2_hercules_mesh,a3
        bra.w   .m_go
.m_fed: lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d0
        lea     fs2_hercules_mesh,a3
        bra.w   .m_go
.m_herc:lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d0
        lea     fs2_hercules_mesh,a3
        bra.w   .m_go
.m_fen: lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d0
        lea     fs2_fenris_mesh,a3
        bra.w   .m_go
.m_cap: lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d0
        lea     fs2_capital_mesh,a3
        bra.w   .m_go
.m_nep: lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d0
        lea     fs2_nephilim_mesh,a3
        bra.w   .m_go
.m_dei: lea     fs2_deimos_verts,a0
        move.w  #fs2_deimos_vert_count,d0
        lea     fs2_deimos_mesh,a3
        bra.w   .m_go
.m_dsk6: lea     fs2_disk_msh6_buf,a0
        cmp.l   #"MSH1",(a0)
        bne.w   .m_dei                  ; fallback gdyby brak pliku na dysku
        move.w  4(a0),d0                ; nv
        move.w  d0,d1
        mulu.w  #6,d1
        lea     8(a0),a0                ; wierzcholki
        lea     (a0,d1.l),a3            ; tablica trojkatow (z tri_count.w na poczatku!)
        bra.w   .m_go
.m_dsk7: lea     fs2_disk_msh7_buf,a0
        cmp.l   #"MSH1",(a0)
        bne.w   .m_mar_s
        move.w  4(a0),d0                ; nv
        move.w  d0,d1
        mulu.w  #6,d1
        lea     8(a0),a0
        lea     (a0,d1.l),a3
        bra.w   .m_go
.m_dsk8: lea     fs2_disk_msh8_buf,a0
        cmp.l   #"MSH1",(a0)
        bne.w   .m_cap
        move.w  4(a0),d0                ; nv
        move.w  d0,d1
        mulu.w  #6,d1
        lea     8(a0),a0
        lea     (a0,d1.l),a3
        bra.w   .m_go
.m_mar_s:
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d0
        lea     fs2_mara_mesh,a3
        bra.w   .m_go

.m_go:  movem.l d0-d3/a2,-(sp)
        move.l  (a4),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a4),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a4),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        movem.w d0-d2,-(sp)             ; zachowaj dx, dy, dz (zero ponownego odczytu pamieci!)
        lea     cam_m00,a2
        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0                   ; d0 = rz
        move.w  #460,d1
        cmp.b   #2,28(a4)
        blt.s   .chk_rz
        move.w  #1250,d1                ; duze okrety liniowe (Fenris/Lucifer) przycinane przy 1250
.chk_rz:cmp.w   d1,d0
        blt.s   .rej_m3

        ; Bezpieczny Frustum Culling X (|rx| > 2 * rz) — zero znikajacych statkow!
        movem.w (sp)+,d1-d3
        muls.w  (a2),d1
        muls.w  2(a2),d2
        add.l   d2,d1
        muls.w  4(a2),d3
        add.l   d3,d1
        asr.l   #8,d1                   ; d1 = rx
        bpl.s   .rx_abs
        neg.w   d1
.rx_abs:move.w  d0,d2
        add.w   d2,d2                   ; 2 * rz
        cmp.w   d2,d1
        bgt.s   .rej_m

        movem.l (sp)+,d0-d3/a2
        bra.s   .do_prj
.rej_m3:addq.l  #6,sp
.rej_m: movem.l (sp)+,d0-d3/a2
        bra.w   .sh_nx
.do_prj:
        ; LOD1 dla mysliwcow/bombowcow od rz >= 2600 (lepsza czytelnosc sylwetek w walce!)
        ; LOD_MID dla duzych okretow (0..6499), LOD1 dopiero od rz >= 6500 (koniec monolitu!)
        cmp.w   #2600,d0
        blt.w   .lod0_go
        cmp.w   #6500,d0
        bge.w   .chk_lod1
        bra.w   .chk_fgt_lod1
.do_lodm:
        move.b  28(a4),d1
        cmp.b   #1,29(a4)
        bne.s   .lm_al
        cmp.b   #2,d1
        bge.s   .lodm_dei               ; wrogi okret liniowy -> czerwony fs2_deimos_lodm!
        bra.w   .lod0_go
.lm_al: cmp.b   #2,d1
        beq.s   .lodm_fen
        cmp.b   #3,d1
        beq.s   .lodm_cap
        cmp.b   #6,d1
        beq.s   .lodm_cap
        cmp.b   #5,d1
        beq.s   .lodm_fen
        bra.w   .lod0_go
.lodm_fen:
        lea     fs2_fenris_lodm_verts,a0
        move.w  #fs2_fenris_lodm_vert_count,d0
        lea     fs2_fenris_lodm_mesh,a3
        bra.w   .lod0_go
.lodm_cap:
        lea     fs2_capital_lodm_verts,a0
        move.w  #fs2_capital_lodm_vert_count,d0
        lea     fs2_capital_lodm_mesh,a3
        bra.w   .lod0_go
.lodm_dei:
        lea     fs2_deimos_lodm_verts,a0
        move.w  #fs2_deimos_lodm_vert_count,d0
        lea     fs2_deimos_lodm_mesh,a3
        bra.w   .lod0_go
.chk_fgt_lod1:
        move.b  28(a4),d1
        cmp.b   #2,d1
        bge.s   .do_lodm                ; duzy okret (1400..3199) -> LOD_MID
        cmp.b   #1,d1
        beq.s   .lod1_mara
        cmp.b   #4,d1
        beq.s   .lod1_neph
        tst.b   29(a4)
        bne.s   .lod1_mara
        lea     fs2_hercules_lod1_verts,a0
        move.w  #fs2_hercules_lod1_vert_count,d0
        lea     fs2_hercules_lod1_mesh,a3
        bra.w   .lod0_go
.lod1_mara:
        lea     fs2_mara_lod1_verts,a0
        move.w  #fs2_mara_lod1_vert_count,d0
        lea     fs2_mara_lod1_mesh,a3
        bra.w   .lod0_go
.lod1_neph:
        lea     fs2_nephilim_lod1_verts,a0
        move.w  #fs2_nephilim_lod1_vert_count,d0
        lea     fs2_nephilim_lod1_mesh,a3
        bra.w   .lod0_go
.chk_lod1:
        move.b  28(a4),d1
        cmp.b   #1,29(a4)
        bne.s   .l1_al
        cmp.b   #2,d1
        bge.s   .lod1_dei
        cmp.b   #4,d1
        beq.s   .lod1_neph
        bra.s   .lod1_mara
.l1_al: cmp.b   #2,d1
        beq.s   .lod1_fen
        cmp.b   #3,d1
        beq.s   .lod1_cap
        cmp.b   #6,d1
        beq.s   .lod1_cap
        cmp.b   #5,d1
        beq.s   .lod1_fen
        cmp.b   #4,d1
        beq.s   .lod1_neph
        lea     fs2_hercules_lod1_verts,a0
        move.w  #fs2_hercules_lod1_vert_count,d0
        lea     fs2_hercules_lod1_mesh,a3
        bra.w   .lod0_go
.lod1_fen:
        lea     fs2_fenris_lod1_verts,a0
        move.w  #fs2_fenris_lod1_vert_count,d0
        lea     fs2_fenris_lod1_mesh,a3
        bra.s   .lod0_go
.lod1_cap:
        lea     fs2_capital_lod1_verts,a0
        move.w  #fs2_capital_lod1_vert_count,d0
        lea     fs2_capital_lod1_mesh,a3
        bra.s   .lod0_go
.lod1_dei:
        lea     fs2_deimos_lod1_verts,a0
        move.w  #fs2_deimos_lod1_vert_count,d0
        lea     fs2_deimos_lod1_mesh,a3
.lod0_go:
        move.l  d7,-(sp)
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

        ; Optymalizacja THEA1200: wylaczone 3x draw_subobject_v2 (pierscien/wiezyczki
        ; niewidoczne w tej skali, a zabieraly duzo CPU na kazdym okrecie liniowym!)
        bra.w   .no_thg
        movem.l d0-d7/a0-a3,-(sp)
        move.w  vbl_tick+2,d0
        lsl.w   #2,d0
        moveq   #0,d1
        moveq   #0,d2
        add.w   #110,d5
        lea     fs2_radar_ring_tris,a0
        lea     fs2_radar_ring_verts,a1
        lea     uv_tex_bank,a2
        lea     fs2_proj_verts,a3
        moveq   #16,d7
        jsr     draw_subobject_v2
        movem.l (sp)+,d0-d7/a0-a3

        ; Wiezyczka 3D #1 (dziobowa) - obraca sie przeciwnie do radaru
        movem.l d0-d7/a0-a3,-(sp)
        move.w  vbl_tick+2,d0
        neg.w   d0
        lsl.w   #1,d0
        moveq   #0,d1
        moveq   #0,d2
        add.w   #95,d5
        add.w   #210,d6
        lea     fs2_turret_tris,a0
        lea     fs2_turret_verts,a1
        lea     uv_tex_bank,a2
        lea     fs2_proj_verts,a3
        moveq   #10,d7
        jsr     draw_subobject_v2
        movem.l (sp)+,d0-d7/a0-a3

        ; Wiezyczka 3D #2 (rufowa) - obraca sie wzgledem celu
        movem.l d0-d7/a0-a3,-(sp)
        move.w  vbl_tick+2,d0
        lsl.w   #1,d0
        add.w   #64,d0
        moveq   #0,d1
        moveq   #0,d2
        add.w   #95,d5
        sub.w   #210,d6
        lea     fs2_turret_tris,a0
        lea     fs2_turret_verts,a1
        lea     uv_tex_bank,a2
        lea     fs2_proj_verts,a3
        moveq   #10,d7
        jsr     draw_subobject_v2
        movem.l (sp)+,d0-d7/a0-a3

.no_thg:

        cmp.w   fs2_locked_idx,d7
        bne.s   .sh_nx
        move.w  24(a4),fs2_tgt_hull
        move.b  28(a4),fs2_tgt_type
        move.l  (a4),d0
        sub.l   cam_x,d0
        bpl.s   .dx_p
        neg.l   d0
.dx_p:  move.l  8(a4),d1
        sub.l   cam_z,d1
        bpl.s   .dz_p
        neg.l   d1
.dz_p:  add.l   d1,d0
        asr.l   #8,d0
        asr.l   #6,d0
        lsr.w   #3,d0                   ; skala dystansu 0..999 m (zamiast ciaglego 999!)
        cmp.w   #999,d0
        ble.s   .dz_ok
        move.w  #999,d0
.dz_ok: move.w  d0,fs2_tgt_dist
        bsr.w   fs2_draw_target_and_lead

.sh_nx: addq.w  #1,fs2_draw_pos
        bra.w   .sh_lp
.sh_done:

        bsr.w   fs2_update_and_draw_bolts
        bsr.w   fs2_draw_hitscan_beams
        bsr.w   fs2_draw_explosion_3d
        jsr     aura3d_update_draw_particles
        bsr.w   fs2_draw_win_bars
        ; vortex on wave arrival only
        ; (fs2_mission_director zastapiony przez solaris_events_step w mainloop!)
        tst.w   tpp_cam_dist            ; przywroc pozycje gracza takze podczas odlotu/powrotu F2!
        beq.s   .no_cc_restore
        move.l  fs2_cc_sx,cam_x
        move.l  fs2_cc_sy,cam_y
        move.l  fs2_cc_sz,cam_z
.no_cc_restore:
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ----------------------------------------------------------------------------
; fs2_sort_ships_f2b: szybki insertion sort 14 statkow FRONT-TO-BACK (rosnaco po rz)
;   Najblizsze statki rysuja sie pierwsze -> Z-bufor odrzuca zasloniete piksele!
; ----------------------------------------------------------------------------
fs2_sort_ships_f2b:
        movem.l d0-d7/a0-a2,-(sp)
        lea     fs2_ships,a0
        lea     fs2_draw_order,a1
        lea     cam_m00,a2
        moveq   #FS2_MAX_SHIPS-1,d7
.sf_bld:
        tst.w   24(a0)
        ble.s   .sf_dead
        move.l  (a0),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a0),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a0),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0                   ; d0 = rz
        cmp.l   #32766,d0
        ble.s   .sf_rzh
        move.w  #32766,d0
        bra.s   .sf_put
.sf_rzh:cmp.l   #-32766,d0
        bge.s   .sf_put
        move.w  #-32766,d0
        bra.s   .sf_put
.sf_dead:
        move.w  #32767,d0               ; martwe na sam koniec
.sf_put:
        move.w  d0,(a1)+                ; klucz = rz
        move.w  d7,(a1)+                ; wartosc = oryginalny indeks (13..0)
        lea     FS2_SHIP_SIZE(a0),a0
        dbf     d7,.sf_bld

        ; Insertion sort 14 wpisow (d0 = i = 1..13)
        lea     fs2_draw_order,a1
        moveq   #1,d0
.sf_i:  move.l  (a1,d0.w*4),d3          ; (rz << 16 | idx)
        move.l  d3,d5
        swap    d5                      ; d5.w = cur_rz
        move.w  d0,d1
.sf_j:  tst.w   d1
        ble.s   .sf_ins
        move.l  -4(a1,d1.w*4),d6
        move.l  d6,d7
        swap    d7                      ; d7.w = prev_rz
        cmp.w   d5,d7
        ble.s   .sf_ins
        move.l  d6,(a1,d1.w*4)
        subq.w  #1,d1
        bra.s   .sf_j
.sf_ins:move.l  d3,(a1,d1.w*4)
        addq.w  #1,d0
        cmp.w   #FS2_MAX_SHIPS,d0
        blt.s   .sf_i
        movem.l (sp)+,d0-d7/a0-a2
        rts

; ----------------------------------------------------------------------------
; fs2_draw_win_bars: pelna 2D ramka Doom/Wolfenstein (X+Y, 16:9) dla gry i techdema
; ----------------------------------------------------------------------------
fs2_draw_win_bars:
        tst.w   a3d_win_scale
        beq.w   .wb_ret
        movem.l d0-d4/a0-a1,-(sp)
        moveq   #0,d1
        ; Gorny pas: Y=56 .. a3d_clip_ymin-1
        move.w  a3d_clip_ymin,d0
        sub.w   #56,d0
        ble.s   .wb_bot
        lea     chunky_buf+56*640,a0
        mulu.w  #160,d0
        subq.l  #1,d0
.wb_t:  move.l  d1,(a0)+
        dbf     d0,.wb_t
.wb_bot:
        ; Dolny pas: a3d_clip_ymax+1 .. 415
        move.w  #415,d0
        sub.w   a3d_clip_ymax,d0
        ble.s   .wb_sides
        move.w  a3d_clip_ymax,d2
        addq.w  #1,d2
        mulu.w  #640,d2
        lea     chunky_buf,a0
        add.l   d2,a0
        mulu.w  #160,d0
        subq.l  #1,d0
.wb_b:  move.l  d1,(a0)+
        dbf     d0,.wb_b
.wb_sides:
        move.w  a3d_clip_xmin,d2
        lsr.w   #2,d2
        ble.w   .wb_dn
        subq.w  #1,d2
        move.w  a3d_clip_ymin,d3
        move.w  a3d_clip_ymax,d4
        sub.w   d3,d4
        mulu.w  #640,d3
        lea     chunky_buf,a0
        add.l   d3,a0
        move.w  a3d_clip_xmax,d3
        addq.w  #1,d3
.wb_sy: move.l  a0,a1
        move.w  d2,d0
.wb_sl: move.l  d1,(a1)+
        dbf     d0,.wb_sl
        move.b  #146,-1(a1)
        lea     (a0,d3.w),a1
        move.w  d2,d0
.wb_sr: move.l  d1,(a1)+
        dbf     d0,.wb_sr
        move.b  #146,(a0,d3.w)
        lea     640(a0),a0
        dbf     d4,.wb_sy
        move.w  a3d_clip_xmax,d2
        sub.w   a3d_clip_xmin,d2
        move.w  a3d_clip_ymin,d3
        subq.w  #1,d3
        mulu.w  #640,d3
        moveq   #0,d0
        move.w  a3d_clip_xmin,d0
        add.l   d0,d3
        lea     chunky_buf,a0
        add.l   d3,a0
        move.w  d2,d0
.wb_ht: move.b  #146,(a0)+
        dbf     d0,.wb_ht
        move.w  a3d_clip_ymax,d3
        addq.w  #1,d3
        mulu.w  #640,d3
        moveq   #0,d0
        move.w  a3d_clip_xmin,d0
        add.l   d0,d3
        lea     chunky_buf,a0
        add.l   d3,a0
        move.w  d2,d0
.wb_hb: move.b  #146,(a0)+
        dbf     d0,.wb_hb
.wb_dn: movem.l (sp)+,d0-d4/a0-a1
.wb_ret:rts


; ============================================================================
; Auto-namierzanie najblizszego zywego wroga (FACTION == 1) w przestrzeni 3D
; ============================================================================
fs2_cycle_next_enemy:
        movem.l d0-d1/a0,-(sp)
        moveq   #FS2_MAX_SHIPS-1,d1
.cn_lp: subq.w  #1,fs2_locked_idx
        bpl.s   .cn_ck
        move.w  #FS2_MAX_SHIPS-1,fs2_locked_idx
.cn_ck: move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        ble.s   .cn_nx
        cmp.b   #1,29(a0,d0.w)
        beq.s   .cn_dn
.cn_nx: dbf     d1,.cn_lp
.cn_dn: clr.b   fs2_lead_init
        movem.l (sp)+,d0-d1/a0
        rts

fs2_target_nearest_enemy:
        movem.l d0-d7/a0,-(sp)
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d7
        move.l  #$7fffffff,d6           ; minimalny dystans 3D
        move.w  fs2_locked_idx,d5       ; domyslnie zachowaj obecny indeks

.tn_lp: tst.w   24(a0)                  ; czy statek zyje?
        ble.s   .tn_nx
        cmp.b   #1,29(a0)               ; czy to wrog (Shivan)?
        bne.s   .tn_nx

        ; Oblicz dystans |dx| + |dy| + |dz| w >>14
        move.l  (a0),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dx_p
        neg.w   d0
.dx_p:  move.l  4(a0),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        bpl.s   .dy_p
        neg.w   d1
.dy_p:  add.w   d1,d0
        move.l  8(a0),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bpl.s   .dz_p
        neg.w   d2
.dz_p:  add.w   d2,d0
        ext.l   d0

        cmp.l   d6,d0
        bge.s   .tn_nx
        move.l  d0,d6
        move.w  d7,d5                   ; zapisz indeks najblizszego wroga

.tn_nx: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d7,.tn_lp

        move.w  d5,fs2_locked_idx
        clr.b   fs2_lead_init           ; natychmiast zresetuj EMA wyprzedzenia dla nowego celu!
        cmp.l   #$7fffffff,d6
        bne.s   .tn_ok
        clr.w   fs2_tgt_hull            ; brak zywych wrogow -> wyczysc MFD!
.tn_ok: movem.l (sp)+,d0-d7/a0
        rts

fs2_draw_target_and_lead:
        movem.l d0-d7/a0-a3,-(sp)
        clr.b   fs2_tgt_onscreen
        ; Nigdy nie rysuj ramki i celownika wyprzedzenia dla sojusznika (team != 1)!
        cmp.b   #1,29(a4)
        bne.w   .tl_dn
        tst.w   24(a4)
        ble.w   .tl_dn
        move.l  (a4),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a4),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a4),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        ; Zgodnosc 1:1 z transform_and_project_verts (uwzglednij offset kamery cam_ox/oy/oz!)
        sub.w   cam_ox,d0
        sub.w   cam_oy,d1
        sub.w   cam_oz,d2
        bsr.w   fs2_project_pt_3d
        cmp.w   #80,d5
        ble.w   .tl_dn
        cmp.w   #28,d3
        blt.w   .tl_dn
        cmp.w   #612,d3
        bgt.w   .tl_dn
        move.w  a3d_clip_ymin,d0
        add.w   #22,d0
        cmp.w   d0,d4
        blt.w   .tl_dn
        move.w  a3d_clip_ymax,d0
        sub.w   #22,d0
        cmp.w   d0,d4
        bgt.w   .tl_dn
        move.b  #1,fs2_tgt_onscreen
        move.w  d3,fs2_pbeam_tx
        move.w  d4,fs2_pbeam_ty
        move.w  d3,d0
        move.w  d4,d1
        lea     chunky_buf,a0
        move.w  d1,d3
        sub.w   #20,d3
        muls.w  #640,d3
        add.l   d0,d3
        moveq   #8,d4
.tl_t:  move.b  #255,-20(a0,d3.l)
        move.b  #255,12(a0,d3.l)
        addq.l  #1,d3
        dbf     d4,.tl_t
        move.w  d1,d3
        add.w   #20,d3
        muls.w  #640,d3
        add.l   d0,d3
        moveq   #8,d4
.tl_b:  move.b  #255,-20(a0,d3.l)
        move.b  #255,12(a0,d3.l)
        addq.l  #1,d3
        dbf     d4,.tl_b
        move.w  d1,d3
        sub.w   #20,d3
        muls.w  #640,d3
        add.l   d0,d3
        moveq   #7,d4
.tl_v:  move.b  #255,-20(a0,d3.l)
        move.b  #255,20(a0,d3.l)
        move.b  #255,32*640-20(a0,d3.l)
        move.b  #255,32*640+20(a0,d3.l)
        add.l   #640,d3
        dbf     d4,.tl_v

        ; Celownik wyprzedzenia (Lead Indicator):
        ; Dla stojacych okretow liniowych (type=2/3/5/6) zostaje na srodku celu;
        ; dla mysliwcow/bombowcow liczymy z prawdziwej predkosci A3D_E_VEL!
        move.b  28(a4),d0
        cmp.b   #2,d0
        beq.w   .tl_dn
        cmp.b   #3,d0
        beq.w   .tl_dn
        cmp.b   #5,d0
        beq.w   .tl_dn
        cmp.b   #6,d0
        beq.w   .tl_dn
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #6,d0
        lea     a3d_ents,a3
        adda.w  d0,a3
        move.l  A3D_E_VEL_X(a3),d0
        asr.l   #8,d0
        asr.l   #3,d0                   ; realne wyprzedzenie ~8 klatek (skala A3D_E_VEL << 14!)
        move.l  (a4),d1
        sub.l   cam_x,d1
        asr.l   #8,d1
        asr.l   #6,d1
        add.l   d1,d0                   ; dx_lead

        move.l  A3D_E_VEL_Y(a3),d1
        asr.l   #8,d1
        asr.l   #3,d1
        move.l  4(a4),d2
        sub.l   cam_y,d2
        asr.l   #8,d2
        asr.l   #6,d2
        add.l   d2,d1                   ; dy_lead

        move.l  A3D_E_VEL_Z(a3),d2
        asr.l   #8,d2
        asr.l   #3,d2
        move.l  8(a4),d3
        sub.l   cam_z,d3
        asr.l   #8,d3
        asr.l   #6,d3
        add.l   d3,d2                   ; dz_lead

        bsr.w   fs2_project_pt_3d
        cmp.w   #120,d5
        ble.w   .tl_dn
        cmp.w   #24,d3
        blt.w   .tl_dn
        cmp.w   #615,d3
        bgt.w   .tl_dn
        move.w  a3d_clip_ymin,d0
        add.w   #16,d0
        cmp.w   d0,d4
        blt.w   .tl_dn
        move.w  a3d_clip_ymax,d0
        sub.w   #16,d0
        cmp.w   d0,d4
        bgt.w   .tl_dn
        ; Wygladzanie EMA (3/4 stare + 1/4 nowe), zeby celownik wyprzedzenia nie skakal!
        tst.b   fs2_lead_init
        bne.s   .ld_ema
        move.b  #1,fs2_lead_init
        move.w  d3,fs2_lead_sx
        move.w  d4,fs2_lead_sy
        bra.s   .ld_drw
.ld_ema:move.w  fs2_lead_sx,d0
        move.w  d0,d1
        add.w   d0,d0
        add.w   d1,d0                   ; 3 * stare
        add.w   d3,d0
        asr.w   #2,d0
        move.w  d0,fs2_lead_sx
        move.w  d0,d3

        move.w  fs2_lead_sy,d0
        move.w  d0,d1
        add.w   d0,d0
        add.w   d1,d0                   ; 3 * stare
        add.w   d4,d0
        asr.w   #2,d0
        move.w  d0,fs2_lead_sy
        move.w  d0,d4
.ld_drw:
        ; Symetryczny, czytelny celownik wyprzedzenia (cyjan 154, ramiona +-6..+-12 px!)
        lea     chunky_buf,a0
        move.w  d4,d0
        muls.w  #640,d0
        add.l   d3,d0
        lea     (a0,d0.l),a1
        ; Poziome ramiona (lewe: -12..-6, prawe: +6..+12)
        moveq   #6,d4
.ld_h:  move.b  #154,-12(a1)
        move.b  #154,-12+640(a1)
        move.b  #154,6(a1)
        move.b  #154,6+640(a1)
        addq.l  #1,a1
        dbf     d4,.ld_h
        ; Pionowe ramiona (gorne: -12..-6, dolne: +6..+12)
        lea     (a0,d0.l),a1
        moveq   #6,d4
.ld_v:  move.b  #154,-12*640(a1)
        move.b  #154,-12*640+1(a1)
        move.b  #154,6*640(a1)
        move.b  #154,6*640+1(a1)
        lea     640(a1),a1
        dbf     d4,.ld_v
        ; Wyrazny bialy krzyzyk w srodku
        move.b  #255,(a0,d0.l)
        move.b  #255,-1(a0,d0.l)
        move.b  #255,1(a0,d0.l)
        move.b  #255,-640(a0,d0.l)
        move.b  #255,640(a0,d0.l)
        .tl_dn: movem.l (sp)+,d0-d7/a0-a3
        rts

; Pomocnicza projekcja 3D (d0,d1,d2) -> ekran (d3,d4), d5 = Z (>56 widoczne)
fs2_project_pt_3d:
        bra.w   fso_g3_rotate_and_project

fs2_init_campaign_mission:
        movem.l d0-d1/a0,-(sp)
        jsr     clear_chunky            ; czysty start obu buforow (zero kropek z tunelu na belce!)
        clr.w   fs2_kills
        clr.w   fs2_boom_timer
        clr.b   fs2_betty_hull_warned
        clr.b   solaris_inited          ; TM-050: przebuduj solaris_objs dla nowej misji!
        clr.b   fs2_sky_cache_ok        ; przelicz mglawice dla nowej misji!
        jsr     solaris_events_reset    ; wyzeruj fale, liczniki radia i Auto-ETS!
        clr.w   fs2_stage
        move.w  #100,player_shield
        ; TM-047: startowy ciag 55 (plynne wejscie do walki bez mijania formacji)
        move.b  #55,ship_throttle
        move.w  #1,fs2_msg_id
        clr.w   fs2_locked_idx
        clr.b   fs2_lead_init
        move.w  #180,fs2_msg_timer
        clr.w   user_yaw
        clr.w   user_pitch
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        bsr.w   fs2_flight_init_6dof

        ; Wyzeruj wszystkie 8 slotow statkow
        lea     fs2_ships,a0
        move.w  #(14*FS2_SHIP_SIZE/2)-1,d0
.ic_cl: clr.w   (a0)+
        dbf     d0,.ic_cl

        lea     fs2_bolts,a0
        move.w  #255,d0
.cl_bl: clr.l   (a0)+
        dbf     d0,.cl_bl
        lea     fs2_ships,a0
        ; ZAWSZE uzywaj prawdziwej, zwalidowanej tablicy statkow vp_camp_ships
        ; (fs2_disk_mis_buf+484 wskazywalo w srodek tekstu odprawy ASCII +324..+963!)
        ; Jesli aktywny POLIGON (klawisz 2 / Y w hangarze) -> laduj zwarta arene vp_polygon_ships!
        tst.b   fs2_is_polygon
        beq.s   .use_fb
        lea     vp_polygon_ships,a1
        bra.s   .vp_go
.use_fb:move.w  fs2_campaign_mission,d0
        and.w   #15,d0
        cmp.w   #9,d0
        ble.s   .vpm_ok
        moveq   #9,d0
.vpm_ok:lsl.w   #2,d0
        lea     vp_camp_ships,a1
        move.l  (a1,d0.w),a1
.vp_go:
        moveq   #13,d7
.vplp:  move.w  (a1)+,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,(a0)

        move.w  (a1)+,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,4(a0)

        move.w  (a1)+,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.l  d0,8(a0)
        clr.l   12(a0)
        clr.w   16(a0)
        move.w  #128,18(a0)
        clr.l   20(a0)
        move.w  (a1)+,d0
        move.b  d0,28(a0)
        move.w  (a1)+,d0
        move.b  d0,29(a0)
        move.w  (a1)+,d0
        move.w  d0,24(a0)
        move.w  d0,26(a0)
        clr.w   30(a0)
        adda.w  #32,a0
        dbf     d7,.vplp
        bsr.w   fs2_target_nearest_enemy
        movem.l (sp)+,d0-d1/a0
        rts


; ============================================================================
; REZYSER MISJI KAMPANII (ETAP 0: MYSLIWCE -> ETAP 1: SKOK FLOTY KRYON)
; ============================================================================
fs2_mission_director:
        movem.l d0-d2/a0-a1,-(sp)
        lea     fs2_ships,a0
        ; (Usunieto stary skrypt auto-uszkadzajacy sojusznikow co 32/64 klatki!)
.st_eval:
        move.w  fs2_stage,d0
        bne.w   .chk_st1

        ; ETAP 0: Sprawdz czy gracz zestrzelil pierwsza eskadre (fs2_kills >= 3) lub nie ma zywych wrogow
        cmp.w   #3,fs2_kills
        bge.s   .st0_go
        lea     fs2_ships,a1
        moveq   #13,d1
.c0_lp: cmp.b   #1,29(a1)
        bne.s   .c0_nx
        tst.w   24(a1)
        bgt.w   .md_dn
.c0_nx: adda.w  #32,a1
        dbf     d1,.c0_lp
.st0_go:
        ; Aktywuj Etap 1: Posilki wroga dokladnie 1800 jedn. PRZED nosem gracza (skala <<14!)
        ; i aktualizacja WYŁĄCZNIE slotow 4/5 w a3d_ents (zero resetowania calej sceny!)
        move.w  #1,fs2_stage
        movem.l d3-d6/a2-a3,-(sp)
        lea     cam_m00,a2
        ; Baza przed kamera: cam_pos + fwd * 1800 (<<14)
        move.w  12(a2),d3
        muls.w  #1800,d3
        asl.l   #6,d3                   ; (1800*fwd >> 8) << 14 = 1800*fwd << 6!
        add.l   cam_x,d3
        move.w  14(a2),d4
        muls.w  #1800,d4
        asl.l   #6,d4
        add.l   cam_y,d4
        move.w  16(a2),d5
        muls.w  #1800,d5
        asl.l   #6,d5
        add.l   cam_z,d5

        ; Slot 4: lekko w prawo (+400*right) tylko jesli ma max_hull > 0 i jest martwy!
        tst.w   4*FS2_SHIP_SIZE+26(a0)
        beq.s   .sp_s5
        tst.w   4*FS2_SHIP_SIZE+24(a0)
        bgt.s   .sp_s5
        move.w  4*FS2_SHIP_SIZE+26(a0),4*FS2_SHIP_SIZE+24(a0)
        move.w  (a2),d6
        muls.w  #400,d6
        asl.l   #6,d6
        add.l   d3,d6
        move.l  d6,4*FS2_SHIP_SIZE(a0)
        move.w  2(a2),d6
        muls.w  #400,d6
        asl.l   #6,d6
        add.l   d4,d6
        move.l  d6,4*FS2_SHIP_SIZE+4(a0)
        move.w  4(a2),d6
        muls.w  #400,d6
        asl.l   #6,d6
        add.l   d5,d6
        move.l  d6,4*FS2_SHIP_SIZE+8(a0)
        lea     a3d_ents+4*A3D_ENT_SIZE,a3
        move.l  4*FS2_SHIP_SIZE(a0),A3D_E_POS_X(a3)
        move.l  4*FS2_SHIP_SIZE+4(a0),A3D_E_POS_Y(a3)
        move.l  4*FS2_SHIP_SIZE+8(a0),A3D_E_POS_Z(a3)
        move.w  4*FS2_SHIP_SIZE+24(a0),A3D_E_HULL(a3)
        or.b    #A3D_ENT_F_ALIVE,A3D_E_FLAGS(a3)
        move.w  #-1,A3D_E_TGT_IDX(a3)
        clr.l   A3D_E_VEL_X(a3)
        clr.l   A3D_E_VEL_Y(a3)
        clr.l   A3D_E_VEL_Z(a3)

.sp_s5: ; Slot 5: lekko w lewo (-400*right) tylko jesli ma max_hull > 0 i jest martwy!
        tst.w   5*FS2_SHIP_SIZE+26(a0)
        beq.s   .sp_dn
        tst.w   5*FS2_SHIP_SIZE+24(a0)
        bgt.s   .sp_dn
        move.w  5*FS2_SHIP_SIZE+26(a0),5*FS2_SHIP_SIZE+24(a0)
        move.w  (a2),d6
        muls.w  #-400,d6
        asl.l   #6,d6
        add.l   d3,d6
        move.l  d6,5*FS2_SHIP_SIZE(a0)
        move.w  2(a2),d6
        muls.w  #-400,d6
        asl.l   #6,d6
        add.l   d4,d6
        move.l  d6,5*FS2_SHIP_SIZE+4(a0)
        move.w  4(a2),d6
        muls.w  #-400,d6
        asl.l   #6,d6
        add.l   d5,d6
        move.l  d6,5*FS2_SHIP_SIZE+8(a0)
        lea     a3d_ents+5*A3D_ENT_SIZE,a3
        move.l  5*FS2_SHIP_SIZE(a0),A3D_E_POS_X(a3)
        move.l  5*FS2_SHIP_SIZE+4(a0),A3D_E_POS_Y(a3)
        move.l  5*FS2_SHIP_SIZE+8(a0),A3D_E_POS_Z(a3)
        move.w  5*FS2_SHIP_SIZE+24(a0),A3D_E_HULL(a3)
        or.b    #A3D_ENT_F_ALIVE,A3D_E_FLAGS(a3)
        move.w  #-1,A3D_E_TGT_IDX(a3)
        clr.l   A3D_E_VEL_X(a3)
        clr.l   A3D_E_VEL_Y(a3)
        clr.l   A3D_E_VEL_Z(a3)
.sp_dn: movem.l (sp)+,d3-d6/a2-a3

.md_fx: move.w  #5,fs2_msg_id
        move.w  #220,fs2_msg_timer
        move.w  #18,fs2_boom_timer
        move.l  4*FS2_SHIP_SIZE(a0),fs2_boom_x
        move.l  4*FS2_SHIP_SIZE+4(a0),fs2_boom_y
        move.l  4*FS2_SHIP_SIZE+8(a0),fs2_boom_z
        jsr     fs2_play_boom_sfx
        jsr     fs2_play_betty_subspace
        move.w  #90,fs2_vortex_timer
        move.l  4*FS2_SHIP_SIZE(a0),fs2_vortex_x
        move.l  4*FS2_SHIP_SIZE+4(a0),fs2_vortex_y
        move.l  4*FS2_SHIP_SIZE+8(a0),fs2_vortex_z
        bsr.w   fs2_target_nearest_enemy
        bra.s   .md_dn

.chk_st1:
        cmp.w   #1,d0
        bne.s   .md_dn
        ; ETAP 1: Sprawdz czy gracz zestrzelil posilki (fs2_kills >= 6) lub wyeliminowal wszystkich wrogow
        cmp.w   #6,fs2_kills
        bge.s   .st1_go
        lea     fs2_ships,a1
        moveq   #13,d1
.c1_lp: cmp.b   #1,29(a1)
        bne.s   .c1_nx
        tst.w   24(a1)
        bgt.w   .md_dn
.c1_nx: adda.w  #32,a1
        dbf     d1,.c1_lp
.st1_go:
        move.w  #2,fs2_stage
        move.b  #150,spr_alert_timer    ; SPR7: pulsacyjny ALERT 2. fali (3 s @ 50 Hz)
.md_dn: movem.l (sp)+,d0-d2/a0-a1
        rts

; ============================================================================
; WIR PODPRZESTRZENNY 3D (SUBSPACE VORTEX) PRZY WEJSCIU OKRETOW Z NADPRZESTRZENI
; ============================================================================
fs2_draw_subspace_vortex:
        tst.w   fs2_vortex_timer
        ble.w   .vx_dn
        subq.w  #1,fs2_vortex_timer
        movem.l d0-d7/a0-a2,-(sp)

        move.l  fs2_vortex_x,d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  fs2_vortex_y,d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  fs2_vortex_z,d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bsr.w   fs2_project_pt_3d
        cmp.w   #80,d5
        ble.w   .vx_pop

        ; Oblicz promien wiru w zaleznosci od dystansu 3D
        moveq   #0,d6                   ; wyzeruj gorne 16 bitow przed divs.w!
        move.w  #14000,d6
        divs.w  d5,d6
        cmp.w   #42,d6
        ble.s   .vr_ok
        moveq   #42,d6
.vr_ok: cmp.w   #8,d6
        blt.w   .vx_pop

        lea     chunky_buf,a0
        lea     sin_tab_1024,a1
        moveq   #47,d7
        move.w  fs2_vortex_timer,d2
        lsl.w   #4,d2
.vx_lp: move.w  d2,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d1          ; sin
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d5          ; cos

        ; Zewnetrzny blekitny pierscien wiru (kolor 158)
        move.w  d1,d0
        muls.w  d6,d0
        asr.l   #8,d0
        add.w   d3,d0
        cmp.w   #30,d0
        blt.s   .vx_nx
        cmp.w   #610,d0
        bgt.s   .vx_nx
        move.w  d5,d1
        muls.w  d6,d1
        asr.l   #8,d1
        add.w   d4,d1
        move.w  a3d_clip_ymin,d5
        addq.w  #2,d5
        cmp.w   d5,d1
        blt.s   .vx_nx
        move.w  a3d_clip_ymax,d5
        subq.w  #2,d5
        cmp.w   d5,d1
        bgt.s   .vx_nx
        mulu.w  #640,d1
        add.w   d0,d1
        move.b  #158,(a0,d1.l)
        move.b  #255,1(a0,d1.l)
.vx_nx: add.w   #21,d2
        dbf     d7,.vx_lp

.vx_pop:movem.l (sp)+,d0-d7/a0-a2
.vx_dn: rts

        even

        section fs2_bss,data_p
        even
fs2_ships:      ds.b 14*32
fs2_bolts:      ds.b 64*24
fs2_hbeams:     ds.b 16*28              ; 16 aktywnych wiazek hitscan 3D (x1,y1,z1,x2,y2,z2,col,timer,pad)
fs2_cc_sx:      ds.l 1
fs2_cc_sy:      ds.l 1
fs2_cc_sz:      ds.l 1
fs2_proj_verts: ds.w 8192              ; zapas do 2730 wierzcholkow (pelne okrety bez dziur!)
fs2_fire_cd:    ds.w 1
fs2_msl_cd:     ds.w 1
fs2_boom_timer:  ds.w 1
fs2_boom_x:      ds.l 1
fs2_boom_y:      ds.l 1
fs2_boom_z:      ds.l 1
fs2_msg_id:     ds.w 1
fs2_msg_timer:  ds.w 1
fs2_vortex_timer: ds.w 1
fs2_vortex_x: ds.l 1
fs2_vortex_y: ds.l 1
fs2_vortex_z: ds.l 1
fs2_star_seed:  ds.l 1
fs2_locked_idx: ds.w 1
fs2_stage:      ds.w 1
fs2_kills:      ds.w 1
fs2_cam_x1:     ds.w 1
fs2_cam_y1:     ds.w 1
fs2_cam_z1:     ds.w 1
fs2_bx1:        ds.w 1
fs2_by1:        ds.w 1
fs2_bx2:        ds.w 1
fs2_by2:        ds.w 1
fs2_tgt_hull:   ds.w 1
fs2_tgt_dist:   ds.w 1
fs2_tgt_type:   ds.b 1
fs2_tgt_onscreen: ds.b 1
fs2_betty_hull_warned: ds.b 1
        even
fs2_ai_tx:      ds.l 1
fs2_ai_ty:      ds.l 1
fs2_ai_tz:      ds.l 1
        section rom_p,data_p
        even
fs2_starfield_3d:
        dc.w    -1136,-1844,205
        dc.w    -42,-220,-905
        dc.w    -1209,-1336,1408
        dc.w    -1788,-1804,-1281
        dc.w    -257,-143,-1831
        dc.w    -420,1388,-243
        dc.w    1631,230,-1995
        dc.w    -741,1414,739
        dc.w    228,-775,-285
        dc.w    709,-1211,-1289
        dc.w    1064,-1256,892
        dc.w    769,118,-1693
        dc.w    1715,-1026,1052
        dc.w    -1403,353,914
        dc.w    -473,-1479,-1673
        dc.w    -182,322,-1395
        dc.w    -141,-1221,1065
        dc.w    229,1666,940
        dc.w    -716,984,862
        dc.w    -332,139,-1464
        dc.w    -647,-43,-710
        dc.w    1738,1060,163
        dc.w    -249,608,-1590
        dc.w    -172,-1786,536
        dc.w    1238,145,-1506
        dc.w    -320,529,-307
        dc.w    2041,1193,1710
        dc.w    -878,121,-905
        dc.w    -28,104,1461
        dc.w    1223,917,-252
        dc.w    -915,1994,-1304
        dc.w    -1663,-1150,-796
        dc.w    -738,1410,-1528
        dc.w    1104,1078,1786
        dc.w    11,-1954,-1110
        dc.w    137,738,-1135
        dc.w    356,1513,-753
        dc.w    1668,-2022,109
        dc.w    -585,-1177,396
        dc.w    -419,-796,1015
        dc.w    -725,-2044,607
        dc.w    1954,-1889,-1132
        dc.w    925,471,-87
        dc.w    -1574,-75,-1403
        dc.w    -1347,1933,-1482
        dc.w    -1018,-997,1845
        dc.w    -696,123,1418
        dc.w    -313,-401,505
        dc.w    1220,1011,1540
        dc.w    1650,-1057,-18
        dc.w    -208,-1524,721
        dc.w    -1876,-163,-244
        dc.w    -1990,-1467,-1566
        dc.w    -173,-1496,-1791
        dc.w    658,-1468,-99
        dc.w    233,1928,-293
        dc.w    -965,1824,-58
        dc.w    1826,1286,-489
        dc.w    -1276,-1254,1483
        dc.w    854,1421,1319
        dc.w    1777,-1605,-1242
        dc.w    -1552,1250,731
        dc.w    -1153,-12,-479
        dc.w    -490,1627,-900
        dc.w    1408,-545,233
        dc.w    1741,-2,-1431
        dc.w    1582,-1246,-1634
        dc.w    -1928,-1284,-112
        dc.w    -686,1281,1930
        dc.w    1895,-297,1237
        dc.w    -1568,-700,1056
        dc.w    -2031,1150,124
        dc.w    1679,288,1417
        dc.w    1938,-780,-493
        dc.w    382,-265,-1569
        dc.w    -1549,521,-1580
        dc.w    -1638,1857,-759
        dc.w    -1583,-1392,-526
        dc.w    -1487,-1492,-122
        dc.w    1259,-1066,-32
        dc.w    -1723,-1377,1386
        dc.w    543,88,-375
        dc.w    525,-93,127
        dc.w    1194,-976,409
        dc.w    1697,542,-1454
        dc.w    -1972,1706,-1229
        dc.w    -1448,-302,124
        dc.w    -963,811,-1485
        dc.w    -47,979,286
        dc.w    -756,1541,430
        dc.w    -1984,404,-1200
        dc.w    -948,118,-1103
        dc.w    -1172,-775,183
        dc.w    260,-323,760
        dc.w    -381,114,1954
        dc.w    9,-1632,-1292
        dc.w    1421,218,-1687
        dc.w    -2019,684,-977
        dc.w    97,-725,1571
        dc.w    1455,-1969,-1132
        dc.w    -1432,-827,-1753
        dc.w    976,-835,1472
        dc.w    -1004,-1706,477
        dc.w    939,-1722,883
        dc.w    -328,-4,-1206
        dc.w    849,1281,-782
        dc.w    -109,-717,-598
        dc.w    1329,-1845,-579
        dc.w    673,1324,-16
        dc.w    137,-744,-1163
        dc.w    1085,-1731,1807
        dc.w    -226,-414,1722
        dc.w    816,452,-184
        dc.w    -222,-1855,-466
        dc.w    1216,641,234
        dc.w    -1480,238,828
        dc.w    1226,664,-1822
        dc.w    -1104,91,-586
        dc.w    126,-1735,-1160
        dc.w    1511,783,521
        dc.w    1526,-1101,1107
        dc.w    -491,38,-1685
        dc.w    1524,-2035,-434
        dc.w    935,1485,-1475
        dc.w    656,523,-1028
        dc.w    412,485,1297
        dc.w    624,1248,374
        dc.w    -1006,-477,1396
        section code,code
        section rom_p,data_p
        even
fs2_radar_ring_verts:
        dc.w    140,12,0
        dc.w    85,-12,0
        dc.w    99,12,99
        dc.w    60,-12,60
        dc.w    0,12,140
        dc.w    0,-12,85
        dc.w    -99,12,99
        dc.w    -60,-12,60
        dc.w    -140,12,0
        dc.w    -85,-12,0
        dc.w    -99,12,-99
        dc.w    -60,-12,-60
        dc.w    0,12,-140
        dc.w    0,-12,-85
        dc.w    99,12,-99
        dc.w    60,-12,-60
fs2_radar_ring_tris:
        dc.w    16
        dc.w    0,2,3,$0000,$3f00,$3f3f,0,13
        dc.w    0,3,1,$0000,$3f3f,$003f,0,11
        dc.w    2,4,5,$0000,$3f00,$3f3f,0,13
        dc.w    2,5,3,$0000,$3f3f,$003f,0,11
        dc.w    4,6,7,$0000,$3f00,$3f3f,0,13
        dc.w    4,7,5,$0000,$3f3f,$003f,0,11
        dc.w    6,8,9,$0000,$3f00,$3f3f,0,13
        dc.w    6,9,7,$0000,$3f3f,$003f,0,11
        dc.w    8,10,11,$0000,$3f00,$3f3f,0,13
        dc.w    8,11,9,$0000,$3f3f,$003f,0,11
        dc.w    10,12,13,$0000,$3f00,$3f3f,0,13
        dc.w    10,13,11,$0000,$3f3f,$003f,0,11
        dc.w    12,14,15,$0000,$3f00,$3f3f,0,13
        dc.w    12,15,13,$0000,$3f3f,$003f,0,11
        dc.w    14,0,1,$0000,$3f00,$3f3f,0,13
        dc.w    14,1,15,$0000,$3f3f,$003f,0,11
        section code,code
        section rom_p,data_p
        even
fs2_turret_verts:
        dc.w    -42,0,-42
        dc.w     42,0,-42
        dc.w     42,0, 42
        dc.w    -42,0, 42
        dc.w    -26,38,-26
        dc.w     26,38,-26
        dc.w     26,38, 26
        dc.w    -26,38, 26
        dc.w    -10,26, 95
        dc.w     10,26, 95
fs2_turret_tris:
        dc.w    10
        dc.w    0,1,5,$0000,$3f00,$3f3f,0,14
        dc.w    0,5,4,$0000,$3f3f,$003f,0,14
        dc.w    1,2,6,$0000,$3f00,$3f3f,0,12
        dc.w    1,6,5,$0000,$3f3f,$003f,0,12
        dc.w    2,3,7,$0000,$3f00,$3f3f,0,10
        dc.w    2,7,6,$0000,$3f3f,$003f,0,10
        dc.w    3,0,4,$0000,$3f00,$3f3f,0,12
        dc.w    3,4,7,$0000,$3f3f,$003f,0,12
        dc.w    4,5,6,$0000,$3f00,$3f3f,0,15
        dc.w    6,7,9,$0000,$3f00,$3f3f,0,15
        section code,code
