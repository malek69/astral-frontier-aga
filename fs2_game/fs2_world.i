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
        ; Panoramiczna mglawica kosmiczna 360 st. (Neb01.pcx -> 256x256 z zawijaniem wg cam_yaw/cam_pitch)
        lea     fs2_dup4_lut,a0
        lea     chunky_buf,a1
        lea     fs2_sky_nebula,a2
        moveq   #0,d1                   ; wyzeruj starsze bity d1.w (indeks 0..255 w teksturze mglawicy!)
        move.w  cam_yaw,d4
        asl.w   #1,d4                   ; u_offset (0..255)
        move.w  cam_pitch,d5
        asl.w   #1,d5                   ; v_offset (0..255)
        moveq   #0,d6                   ; y = 0..478 (krok 2: kazdy wiersz kopiowany na y i y+1!)
        move.w  #408,d7                 ; krok 8.8 u_step x4 (1 probka / 4 px = 2x szybciej!)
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
        move.w  #39,d2                  ; 40 x 16 px = 640 px (dup4_lut = 1 lookup / 4 px!)
        cnop    0,4
.nb_x:  REPT 4
        move.w  d1,d0
        lsr.w   #8,d0
        move.b  (a3,d0.w),d0            ; gora d0.w juz 0 ($00xx)
        move.l  (a0,d0.w*4),d3          ; 0xbbbbbbbb w 1 instrukcji!
        add.w   d7,d1
        move.l  d3,640(a1)              ; ten sam wiersz do linii y+1!
        move.l  d3,(a1)+                ; i do linii y
        ENDR
        dbf     d2,.nb_x
        lea     640(a1),a1              ; przeskocz juz wypelniona linie y+1
        addq.w  #2,d6
        cmp.w   #480,d6
        blt.w   .nb_y

        bsr.w   fso_draw_3d_starfield
.sb_end:
        movem.l (sp)+,d0-d7/a0-a3
        rts

        section fs2_bss,bss_p
        even
fs2_dup4_lut:   ds.l 256
fs2_dup4_ready: ds.b 1
        even
        section code,code

fs2_update_and_draw_world:
        move.b  kbd_held_raw,d0
        cmp.b   #$14,d0                 ; T = nastepny cel wroga
        bne.s   .chk_msl_key
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.s   .chk_fire_key
.chk_msl_key:
        cmp.b   #$37,d0                 ; M = wystrzel rakiete
        bne.s   .chk_fire_key
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_spawn_missile
.chk_fire_key:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     clear_zbuffer_v2
        clr.b   target_locked

        ; Klawisz E ($12) = auto-namierzanie najblizszego wroga (Shivan)
        cmp.b   #$12,kbd_held_raw
        bne.s   .chk_tk
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.s   .no_tgt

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

        ; Jesli aktualny cel nie zyje, automatycznie namierz najblizszego wroga
.chk_valid_t:
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        mulu.w  #FS2_SHIP_SIZE,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        bgt.s   .no_tgt
        bsr.w   fs2_target_nearest_enemy
.no_tgt:

        tst.w   fs2_fire_cd
        beq.s   .chk_fr
        subq.w  #1,fs2_fire_cd
        bra.w   .cam_pos
.chk_fr:tst.w   fs2_msl_cd
        beq.s   .chk_msl
        subq.w  #1,fs2_msl_cd
        bra.s   .chk_pr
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
        bne.s   .cam_pos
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
        jsr     solaris_ai_step
        jsr     solaris_physics_step
        jsr     solaris_sync_to_legacy

        jsr     solaris_tpp_enter
        lea     fs2_starfield_3d,a0
        move.w  #128,d7
        jsr     aura3d_draw_starfield

        lea     fs2_ships,a4
        moveq   #FS2_MAX_SHIPS-1,d7

.sh_lp: tst.w   24(a4)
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
        cmp.b   #5,d0
        beq.w   .m_dei
        cmp.b   #3,d0
        beq.w   .m_cap
        cmp.b   #6,d0
        beq.w   .m_dsk6
        cmp.b   #7,d0
        beq.w   .m_dsk7
        cmp.b   #2,d0
        beq.w   .m_fen
        cmp.b   #1,29(a4)
        bne.s   .m_fed
        cmp.b   #4,28(a4)
        beq.s   .m_nep
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d0
        lea     fs2_mara_mesh,a3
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
.m_dsk6:lea     fs2_disk_msh6_buf,a0
        cmp.l   #"MSH1",(a0)
        bne.s   .m_cap
        move.w  4(a0),d0
        addq.l  #8,a0
        move.w  d0,d1
        mulu.w  #6,d1
        lea     (a0,d1.l),a3
        bra.w   .m_go
.m_dsk7:lea     fs2_disk_msh7_buf,a0
        cmp.l   #"MSH1",(a0)
        bne.w   .m_herc
        move.w  4(a0),d0
        addq.l  #8,a0
        move.w  d0,d1
        mulu.w  #6,d1
        lea     (a0,d1.l),a3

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
        lea     cam_m00,a2
        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  #460,d1
        cmp.b   #2,28(a4)
        blt.s   .chk_rz
        move.w  #1250,d1                ; duze okrety liniowe (Fenris/Lucifer) przycinane przy 1250
.chk_rz:cmp.w   d1,d0
        blt.s   .rej_m

        ; Sprawdz stozek widzenia (Frustum Culling X): odrzuc bryly daleko z boku, ktorych wierzcholki przepełniaja divs.w!
        move.l  (a4),d1
        sub.l   cam_x,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  4(a4),d2
        sub.l   cam_y,d2
        asr.l   #8,d2
        asr.l   #6,d2
        move.l  8(a4),d3
        sub.l   cam_z,d3
        asr.l   #8,d3
        asr.l   #6,d3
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
.rej_m: movem.l (sp)+,d0-d3/a2
        bra.w   .sh_nx
.do_prj:
        ; LOD_MID (~1100 tris) dla srednich dystansow (rz >= 2200), LOD1 przy rz >= 7500
        ; (Pelne LOD0 zostaje w intro i prologu!)
        cmp.w   #2200,d0
        blt.w   .lod0_go
        cmp.w   #7500,d0
        bge.s   .chk_lod1
        move.b  28(a4),d1
        cmp.b   #2,d1
        beq.s   .lodm_fen
        cmp.b   #3,d1
        beq.s   .lodm_cap
        cmp.b   #5,d1
        beq.s   .lodm_dei
        bra.w   .lod0_go
.lodm_fen:
        lea     fs2_fenris_lodm_verts,a0
        move.w  #fs2_fenris_lodm_vert_count,d0
        lea     fs2_fenris_lodm_mesh,a3
        bra.s   .lod0_go
.lodm_cap:
        lea     fs2_capital_lodm_verts,a0
        move.w  #fs2_capital_lodm_vert_count,d0
        lea     fs2_capital_lodm_mesh,a3
        bra.s   .lod0_go
.lodm_dei:
        lea     fs2_deimos_lodm_verts,a0
        move.w  #fs2_deimos_lodm_vert_count,d0
        lea     fs2_deimos_lodm_mesh,a3
        bra.s   .lod0_go
.chk_lod1:
        move.b  28(a4),d1
        cmp.b   #2,d1
        beq.s   .lod1_fen
        cmp.b   #3,d1
        beq.s   .lod1_cap
        cmp.b   #5,d1
        beq.s   .lod1_dei
        bra.s   .lod0_go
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

        ; Jesli to okret liniowy lub stacja (type >= 2), narysuj obracajacy sie pierscien radarowy 3D (draw_subobject_v2)!
        cmp.b   #2,28(a4)
        blt.w   .no_thg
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
        move.l  8(a4),d0
        sub.l   cam_z,d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dz_p
        neg.w   d0
.dz_p:  lsr.w   #2,d0
        cmp.w   #999,d0
        ble.s   .dz_ok
        move.w  #999,d0
.dz_ok: move.w  d0,fs2_tgt_dist
        bsr.w   fs2_draw_target_and_lead

.sh_nx: lea     FS2_SHIP_SIZE(a4),a4
        dbf     d7,.sh_lp

        bsr.w   fs2_update_and_draw_bolts
        bsr.w   fs2_draw_explosion_3d
        jsr     aura3d_update_draw_particles
        ; vortex on wave arrival only
        bsr.w   fs2_mission_director
        tst.b   fs2_chase_cam           ; przywroc pozycje gracza po renderowaniu F2!
        beq.s   .no_cc_restore
        move.l  fs2_cc_sx,cam_x
        move.l  fs2_cc_sy,cam_y
        move.l  fs2_cc_sz,cam_z
.no_cc_restore:
        movem.l (sp)+,d0-d7/a0-a5
        rts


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
.cn_dn: movem.l (sp)+,d0-d1/a0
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
        movem.l (sp)+,d0-d7/a0
        rts

fs2_draw_target_and_lead:
        movem.l d0-d7/a0-a3,-(sp)
        clr.b   fs2_tgt_onscreen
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
        bsr.w   fs2_project_pt_3d
        cmp.w   #80,d5
        ble.w   .tl_dn
        cmp.w   #28,d3
        blt.w   .tl_dn
        cmp.w   #612,d3
        bgt.w   .tl_dn
        cmp.w   #28,d4
        blt.w   .tl_dn
        cmp.w   #452,d4
        bgt.w   .tl_dn
        move.b  #1,fs2_tgt_onscreen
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

        ; TM-068: Prawdziwy wskaznik wyprzedzenia (Lead Indicator FSO!)
        ;   P_lead = P_target + V_target * 12 (przeliczone do >>14: vel >> 2 * 12 = vel * 3)
        move.w  12(a4),d0
        ext.l   d0
        muls.w  #3,d0
        move.l  (a4),d1
        sub.l   cam_x,d1
        asr.l   #8,d1
        asr.l   #6,d1
        add.l   d1,d0                   ; dx_lead

        move.w  14(a4),d1
        ext.l   d1
        muls.w  #3,d1
        move.l  4(a4),d2
        sub.l   cam_y,d2
        asr.l   #8,d2
        asr.l   #6,d2
        add.l   d2,d1                   ; dy_lead

        move.w  16(a4),d2
        ext.l   d2
        muls.w  #3,d2
        move.l  8(a4),d3
        sub.l   cam_z,d3
        asr.l   #8,d3
        asr.l   #6,d3
        add.l   d3,d2                   ; dz_lead

        bsr.w   fs2_project_pt_3d
        cmp.w   #120,d5
        ble.w   .tl_dn
        cmp.w   #16,d3
        blt.w   .tl_dn
        cmp.w   #624,d3
        bgt.w   .tl_dn
        cmp.w   #16,d4
        blt.w   .tl_dn
        cmp.w   #464,d4
        bgt.w   .tl_dn
        ; Rysuj cyjanowy celownik wyprzedzenia (+) w kolorze 154 (IFF Solaris!)
        lea     chunky_buf,a0
        move.w  d4,d0
        muls.w  #640,d0
        add.l   d3,d0
        move.b  #154,-6(a0,d0.l)
        move.b  #154,-5(a0,d0.l)
        move.b  #154,-4(a0,d0.l)
        move.b  #154,4(a0,d0.l)
        move.b  #154,5(a0,d0.l)
        move.b  #154,6(a0,d0.l)
        move.b  #154,-6*640(a0,d0.l)
        move.b  #154,-5*640(a0,d0.l)
        move.b  #154,-4*640(a0,d0.l)
        move.b  #154,4*640(a0,d0.l)
        move.b  #154,5*640(a0,d0.l)
        move.b  #154,6*640(a0,d0.l)
        move.b  #255,(a0,d0.l)          ; bialy punkt srodkowy wyprzedzenia
        .tl_dn: movem.l (sp)+,d0-d7/a0-a3
        rts

; Pomocnicza projekcja 3D (d0,d1,d2) -> ekran (d3,d4), d5 = Z (>56 widoczne)
fs2_project_pt_3d:
        bra.w   fso_g3_rotate_and_project

fs2_init_campaign_mission:
        movem.l d0-d1/a0,-(sp)
        clr.w   fs2_kills
        clr.w   fs2_boom_timer
        clr.b   fs2_betty_hull_warned
        clr.b   solaris_inited          ; TM-050: przebuduj solaris_objs dla nowej misji!
        clr.w   fs2_stage
        move.w  #100,player_shield
        ; TM-047: startowy ciag 55 (plynne wejscie do walki bez mijania formacji)
        move.b  #55,ship_throttle
        move.w  #1,fs2_msg_id
        clr.w   fs2_locked_idx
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

        move.w  fs2_campaign_mission,d0
        cmp.w   #1,d0
        beq.w   .init_m1
        cmp.w   #2,d0
        beq.w   .init_m2
        cmp.w   #3,d0
        beq.w   .init_m3
        cmp.w   #4,d0
        beq.w   .init_m4
        cmp.w   #5,d0
        beq.w   .init_m5
        cmp.w   #6,d0
        beq.w   .init_m3
        cmp.w   #7,d0
        beq.w   .init_m4
        cmp.w   #8,d0
        beq.w   .init_m5
        cmp.w   #9,d0
        beq.w   .init_m5

        ; --- MISJA 0 (SM1-01): SEKTOR VEGA ---
        ; Slot 0: Shivan SF Mara #1
        move.l  #50<<16,(a0)
        move.l  #15<<16,4(a0)
        move.l  #760<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #90,24(a0)
        move.w  #90,26(a0)
        move.b  #0,28(a0)
        move.b  #1,29(a0)

        ; Slot 1: SOLARIS GTC Fenris (eskorta)
        lea     1*FS2_SHIP_SIZE(a0),a1
        move.l  #-1150<<16,(a1)
        move.l  #-240<<16,4(a1)
        move.l  #2500<<16,8(a1)
        move.w  #4,12(a1)
        move.w  #-2,16(a1)
        move.w  #64,18(a1)
        move.w  #600,24(a1)
        move.w  #600,26(a1)
        move.b  #2,28(a1)
        move.b  #0,29(a1)

        ; Slot 2: Shivan SF Mara #2
        lea     2*FS2_SHIP_SIZE(a0),a1
        move.l  #380<<16,(a1)
        move.l  #110<<16,4(a1)
        move.l  #940<<16,8(a1)
        move.w  #140,18(a1)
        move.w  #90,24(a1)
        move.w  #90,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        ; Slot 3: SOLARIS GTF Hercules (Alpha 2)
        lea     3*FS2_SHIP_SIZE(a0),a1
        move.l  #-320<<16,(a1)
        move.l  #95<<16,4(a1)
        move.l  #640<<16,8(a1)
        move.w  #16,18(a1)
        move.w  #150,24(a1)
        move.w  #150,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        ; Slot 4: Shivan SD Lucifer (HP=0 na starcie -> Etap 2)
        lea     4*FS2_SHIP_SIZE(a0),a1
        move.l  #680<<16,(a1)
        move.l  #-120<<16,4(a1)
        move.l  #1850<<16,8(a1)
        move.w  #192,18(a1)
        move.w  #220,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        bra.w   .ic_dn

.init_m1:
        ; --- MISJA 1 (SM1-02): KONWOJ OMEGA (3 MYSLIWCE SZEROKO ROZSTAWIONE -> 2 KRAZOWNIKI) ---
        move.l  #-140<<16,(a0)
        move.l  #-180<<16,4(a0)
        move.l  #1150<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #110,24(a0)
        move.w  #110,26(a0)
        move.b  #0,28(a0)
        move.b  #1,29(a0)

        lea     1*FS2_SHIP_SIZE(a0),a1
        move.l  #-1650<<16,(a1)
        move.l  #-340<<16,4(a1)
        move.l  #3200<<16,8(a1)
        move.w  #3,12(a1)
        move.w  #-2,16(a1)
        move.w  #64,18(a1)
        move.w  #650,24(a1)
        move.w  #650,26(a1)
        move.b  #2,28(a1)
        move.b  #0,29(a1)

        lea     2*FS2_SHIP_SIZE(a0),a1
        move.l  #460<<16,(a1)
        move.l  #120<<16,4(a1)
        move.l  #1280<<16,8(a1)
        move.w  #160,18(a1)
        move.w  #110,24(a1)
        move.w  #110,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     3*FS2_SHIP_SIZE(a0),a1
        move.l  #-580<<16,(a1)
        move.l  #160<<16,4(a1)
        move.l  #920<<16,8(a1)
        move.w  #16,18(a1)
        move.w  #170,24(a1)
        move.w  #170,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        ; Slot 7: Ciezki bombowiec Shivan SB Nephilim (type_id=4) po prawej-gorze
        lea     7*FS2_SHIP_SIZE(a0),a1
        move.l  #920<<16,(a1)
        move.l  #-220<<16,4(a1)
        move.l  #1650<<16,8(a1)
        move.w  #104,18(a1)
        move.w  #140,24(a1)
        move.w  #140,26(a1)
        move.b  #4,28(a1)
        move.b  #1,29(a1)

        ; Slot 4 & 5: Dwa krazowniki szturmowe Shivan w Etapie 2
        lea     4*FS2_SHIP_SIZE(a0),a1
        move.w  #180,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        lea     5*FS2_SHIP_SIZE(a0),a1
        move.w  #180,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        bra.w   .ic_dn

.init_m2:
        ; --- MISJA 2 (SM1-03): SZTURM NA FLOTE (3 MYSLIWCE -> 2 NISZCZYCIELE LEVIATHAN) ---
        move.l  #-220<<16,(a0)
        move.l  #60<<16,4(a0)
        move.l  #850<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #125,24(a0)
        move.w  #125,26(a0)
        move.b  #0,28(a0)
        move.b  #1,29(a0)

        lea     1*FS2_SHIP_SIZE(a0),a1
        move.l  #-900<<16,(a1)
        move.l  #-180<<16,4(a1)
        move.l  #2200<<16,8(a1)
        move.w  #3,12(a1)
        move.w  #-2,16(a1)
        move.w  #64,18(a1)
        move.w  #750,24(a1)
        move.w  #750,26(a1)
        move.b  #2,28(a1)
        move.b  #0,29(a1)

        lea     2*FS2_SHIP_SIZE(a0),a1
        move.l  #340<<16,(a1)
        move.l  #-70<<16,4(a1)
        move.l  #950<<16,8(a1)
        move.w  #140,18(a1)
        move.w  #125,24(a1)
        move.w  #125,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     3*FS2_SHIP_SIZE(a0),a1
        move.l  #-300<<16,(a1)
        move.l  #80<<16,4(a1)
        move.l  #600<<16,8(a1)
        move.w  #16,18(a1)
        move.w  #190,24(a1)
        move.w  #190,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        ; Slot 6: Korweta uderzeniowa SOLARIS GTCv Deimos (type_id=5) wspierajaca Fenrisa
        lea     6*FS2_SHIP_SIZE(a0),a1
        move.l  #1580<<16,(a1)
        move.l  #-360<<16,4(a1)
        move.l  #3100<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #520,24(a1)
        move.w  #520,26(a1)
        move.b  #5,28(a1)
        move.b  #0,29(a1)

        ; Slot 7: Trzeci mysliwiec eskorty Shivan
        lea     7*FS2_SHIP_SIZE(a0),a1
        move.l  #560<<16,(a1)
        move.l  #150<<16,4(a1)
        move.l  #1150<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #130,24(a1)
        move.w  #130,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        ; Slot 4 & 5: Dwa niszczyciele klasy Lucifer w Etapie 2
        lea     4*FS2_SHIP_SIZE(a0),a1
        move.w  #250,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        lea     5*FS2_SHIP_SIZE(a0),a1
        move.w  #250,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)

.init_m3:
        ; --- MISJA 3 (SM1-04): ZASADZKA W MGLAWICY ---
        move.l  #-260<<16,(a0)
        move.l  #-140<<16,4(a0)
        move.l  #1100<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #135,24(a0)
        move.w  #135,26(a0)
        move.b  #0,28(a0)
        move.b  #1,29(a0)

        lea     1*FS2_SHIP_SIZE(a0),a1
        move.l  #-1550<<16,(a1)
        move.l  #-300<<16,4(a1)
        move.l  #3000<<16,8(a1)
        move.w  #3,12(a1)
        move.w  #-2,16(a1)
        move.w  #64,18(a1)
        move.w  #700,24(a1)
        move.w  #700,26(a1)
        move.b  #2,28(a1)
        move.b  #0,29(a1)

        lea     2*FS2_SHIP_SIZE(a0),a1
        move.l  #480<<16,(a1)
        move.l  #110<<16,4(a1)
        move.l  #1300<<16,8(a1)
        move.w  #150,18(a1)
        move.w  #135,24(a1)
        move.w  #135,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     3*FS2_SHIP_SIZE(a0),a1
        move.l  #-520<<16,(a1)
        move.l  #140<<16,4(a1)
        move.l  #860<<16,8(a1)
        move.w  #16,18(a1)
        move.w  #200,24(a1)
        move.w  #200,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        lea     6*FS2_SHIP_SIZE(a0),a1
        move.l  #320<<16,(a1)
        move.l  #130<<16,4(a1)
        move.l  #780<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #200,24(a1)
        move.w  #200,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        lea     7*FS2_SHIP_SIZE(a0),a1
        move.l  #950<<16,(a1)
        move.l  #-200<<16,4(a1)
        move.l  #1600<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #140,24(a1)
        move.w  #140,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     4*FS2_SHIP_SIZE(a0),a1
        move.w  #270,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        bra.w   .ic_dn

.init_m4:
        ; --- MISJA 4 (SM1-05): OBRONA WEZLA SKOKU ---
        move.l  #-240<<16,(a0)
        move.l  #-150<<16,4(a0)
        move.l  #1080<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #145,24(a0)
        move.w  #145,26(a0)
        move.b  #0,28(a0)
        move.b  #1,29(a0)

        lea     1*FS2_SHIP_SIZE(a0),a1
        move.l  #-1500<<16,(a1)
        move.l  #-280<<16,4(a1)
        move.l  #2900<<16,8(a1)
        move.w  #3,12(a1)
        move.w  #-2,16(a1)
        move.w  #64,18(a1)
        move.w  #750,24(a1)
        move.w  #750,26(a1)
        move.b  #2,28(a1)
        move.b  #0,29(a1)

        lea     2*FS2_SHIP_SIZE(a0),a1
        move.l  #490<<16,(a1)
        move.l  #120<<16,4(a1)
        move.l  #1280<<16,8(a1)
        move.w  #150,18(a1)
        move.w  #145,24(a1)
        move.w  #145,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     3*FS2_SHIP_SIZE(a0),a1
        move.l  #-500<<16,(a1)
        move.l  #130<<16,4(a1)
        move.l  #820<<16,8(a1)
        move.w  #16,18(a1)
        move.w  #210,24(a1)
        move.w  #210,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        lea     6*FS2_SHIP_SIZE(a0),a1
        move.l  #340<<16,(a1)
        move.l  #120<<16,4(a1)
        move.l  #760<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #210,24(a1)
        move.w  #210,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        lea     7*FS2_SHIP_SIZE(a0),a1
        move.l  #920<<16,(a1)
        move.l  #-190<<16,4(a1)
        move.l  #1580<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #150,24(a1)
        move.w  #150,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     4*FS2_SHIP_SIZE(a0),a1
        move.w  #230,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        lea     5*FS2_SHIP_SIZE(a0),a1
        move.w  #230,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        bra.w   .ic_dn

.init_m5:
        ; --- MISJA 5 (SM1-06): FINALOWA BITWA O BRAME VEGA ---
        move.l  #-280<<16,(a0)
        move.l  #-160<<16,4(a0)
        move.l  #1050<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #240,24(a0)
        move.w  #240,26(a0)
        move.b  #0,28(a0)
        move.b  #1,29(a0)

        lea     1*FS2_SHIP_SIZE(a0),a1
        move.l  #-1450<<16,(a1)
        move.l  #-260<<16,4(a1)
        move.l  #2800<<16,8(a1)
        move.w  #3,12(a1)
        move.w  #-2,16(a1)
        move.w  #64,18(a1)
        move.w  #850,24(a1)
        move.w  #850,26(a1)
        move.b  #2,28(a1)
        move.b  #0,29(a1)

        lea     2*FS2_SHIP_SIZE(a0),a1
        move.l  #510<<16,(a1)
        move.l  #130<<16,4(a1)
        move.l  #1250<<16,8(a1)
        move.w  #150,18(a1)
        move.w  #240,24(a1)
        move.w  #240,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     3*FS2_SHIP_SIZE(a0),a1
        move.l  #-480<<16,(a1)
        move.l  #120<<16,4(a1)
        move.l  #800<<16,8(a1)
        move.w  #16,18(a1)
        move.w  #230,24(a1)
        move.w  #230,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        lea     6*FS2_SHIP_SIZE(a0),a1
        move.l  #360<<16,(a1)
        move.l  #120<<16,4(a1)
        move.l  #740<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #230,24(a1)
        move.w  #230,26(a1)
        move.b  #1,28(a1)
        move.b  #0,29(a1)

        lea     7*FS2_SHIP_SIZE(a0),a1
        move.l  #940<<16,(a1)
        move.l  #-180<<16,4(a1)
        move.l  #1540<<16,8(a1)
        move.w  #110,18(a1)
        move.w  #160,24(a1)
        move.w  #160,26(a1)
        move.b  #0,28(a1)
        move.b  #1,29(a1)

        lea     4*FS2_SHIP_SIZE(a0),a1
        move.w  #280,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)
        lea     5*FS2_SHIP_SIZE(a0),a1
        move.w  #280,26(a1)
        move.b  #3,28(a1)
        move.b  #1,29(a1)

.ic_dn: bsr.w   fs2_target_nearest_enemy
        movem.l (sp)+,d0-d1/a0
        rts

; ============================================================================
; REZYSER MISJI KAMPANII (ETAP 0: MYSLIWCE -> ETAP 1: SKOK FLOTY KRYON)
; ============================================================================
fs2_mission_director:
        movem.l d0-d2/a0-a1,-(sp)
        lea     fs2_ships,a0

        tst.w   3*FS2_SHIP_SIZE+24(a0)
        ble.s   .al_dn
        move.w  vbl_tick+2,d0
        and.w   #31,d0
        bne.s   .al_dn
        tst.b   fs2_wing_order
        bne.s   .al_std
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     (a0,d0.w),a1
        cmp.b   #1,29(a1)
        bne.s   .al_std
        tst.w   24(a1)
        ble.s   .al_std
        subq.w  #7,24(a1)               ; Alpha 2 atakuje zablokowany cel gracza!
        bra.s   .al_dn
.al_std:
        tst.w   24(a0)
        ble.s   .al_t2
        subq.w  #5,24(a0)
        bra.s   .al_dn
.al_t2: tst.w   2*FS2_SHIP_SIZE+24(a0)
        ble.s   .al_t7
        subq.w  #5,2*FS2_SHIP_SIZE+24(a0)
        bra.s   .al_dn
.al_t7: tst.w   7*FS2_SHIP_SIZE+24(a0)
        ble.s   .al_dn
        subq.w  #5,7*FS2_SHIP_SIZE+24(a0)
.al_dn:

        move.w  vbl_tick+2,d0
        and.w   #63,d0
        bne.s   .chk_fen_hp
        tst.w   24(a0)
        bgt.s   .hit_fen
        tst.w   2*FS2_SHIP_SIZE+24(a0)
        bgt.s   .hit_fen
        tst.w   7*FS2_SHIP_SIZE+24(a0)
        bgt.s   .hit_fen
        tst.w   4*FS2_SHIP_SIZE+24(a0)
        bgt.s   .hit_fen
        tst.w   5*FS2_SHIP_SIZE+24(a0)
        ble.s   .chk_fen_hp
.hit_fen:
        subq.w  #8,1*FS2_SHIP_SIZE+24(a0)

.chk_fen_hp:
        tst.w   1*FS2_SHIP_SIZE+24(a0)
        bgt.s   .st_eval
        clr.w   player_shield
        ; Nie blokuj zakonczenia misji po stracie sojusznika!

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

        ; Aktywuj Etap 1: Skok okretow liniowych Shivan (slot 4 oraz w Misji 2/3 takze slot 5)
        move.w  #1,fs2_stage
        move.w  4*FS2_SHIP_SIZE+26(a0),4*FS2_SHIP_SIZE+24(a0)
        move.l  cam_x,d1
        add.l   #420<<16,d1
        move.l  d1,4*FS2_SHIP_SIZE(a0)
        move.l  cam_z,d1
        add.l   #1250<<16,d1
        move.l  d1,4*FS2_SHIP_SIZE+8(a0)

        tst.w   5*FS2_SHIP_SIZE+26(a0)
        beq.s   .md_fx
        move.w  5*FS2_SHIP_SIZE+26(a0),5*FS2_SHIP_SIZE+24(a0)
        move.l  cam_x,d1
        sub.l   #480<<16,d1
        move.l  d1,5*FS2_SHIP_SIZE(a0)
        move.l  cam_z,d1
        add.l   #1480<<16,d1
        move.l  d1,5*FS2_SHIP_SIZE+8(a0)

.md_fx: move.w  #5,fs2_msg_id
        move.w  #220,fs2_msg_timer
        move.w  #18,fs2_boom_timer
        move.l  4*FS2_SHIP_SIZE(a0),fs2_boom_x
        move.l  4*FS2_SHIP_SIZE+4(a0),fs2_boom_y
        move.l  4*FS2_SHIP_SIZE+8(a0),fs2_boom_z
        jsr     fs2_play_boom_sfx
        jsr     fs2_play_betty_subspace
        move.w  #90,fs2_vortex_timer
        move.l  (a0),fs2_vortex_x
        move.l  4(a0),fs2_vortex_y
        move.l  8(a0),fs2_vortex_z
        clr.b   solaris_inited          ; zsynchronizuj nowa fale (slot 4 i 5) do a3d_ents!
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
        cmp.w   #20,d1
        blt.s   .vx_nx
        cmp.w   #460,d1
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
