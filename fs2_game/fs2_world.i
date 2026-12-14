        section code,code
FS2_MAX_SHIPS   equ 14
FS2_SHIP_SIZE   equ 32
FS2_MAX_BOLTS   equ 16
FS2_BOLT_SIZE   equ 24

fs2_render_space_skybox:
        movem.l d0-d7/a0-a3,-(sp)
        ; Panoramiczna mglawica kosmiczna 360 st. (Neb01.pcx -> 256x256 z zawijaniem wg cam_yaw/cam_pitch)
        lea     chunky_buf,a1
        lea     fs2_sky_nebula,a2
        moveq   #0,d1                   ; wyzeruj starsze bity d1.w (indeks 0..255 w teksturze mglawicy!)
        move.w  cam_yaw,d4
        asl.w   #1,d4                   ; u_offset (0..255)
        move.w  cam_pitch,d5
        asl.w   #1,d5                   ; v_offset (0..255)
        moveq   #0,d6                   ; y = 0..309 (obszar szyby 640x310 nad kokpitem)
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
        move.w  #159,d2                 ; 160 x 4 piksele = 640 px (rozciagniecie 2.5x na pelny ekran!)
.nb_x:  move.w  d1,d0
        lsr.w   #8,d0
        and.w   #$ff,d0
        move.b  (a3,d0.w),d3
        add.w   #102,d1
        lsl.w   #8,d3
        move.w  d1,d0
        lsr.w   #8,d0
        and.w   #$ff,d0
        move.b  (a3,d0.w),d3
        add.w   #102,d1
        swap    d3
        move.w  d1,d0
        lsr.w   #8,d0
        and.w   #$ff,d0
        move.b  (a3,d0.w),d3
        add.w   #102,d1
        lsl.w   #8,d3
        move.w  d1,d0
        lsr.w   #8,d0
        and.w   #$ff,d0
        move.b  (a3,d0.w),d3
        add.w   #102,d1
        move.l  d3,(a1)+
        dbf     d2,.nb_x
        addq.w  #1,d6
        cmp.w   #480,d6
        blt.s   .nb_y

        bsr.w   fso_draw_3d_starfield
        bra.s   .sb_end
.sb_end:
        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_update_and_draw_world:
        move.b  kbd_held_raw(pc),d0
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
        bne.s   .chk_pr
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

        ; --- NOWOSC: Widok zewnetrzny 3D (Chase Cam - klawisz F2 / C) ---
        tst.b   fs2_chase_cam
        beq.w   .no_chase
        movem.l d0-d7/a0-a4,-(sp)
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  cam_yaw,d0
        move.w  cam_pitch,d1
        move.w  ship_bank,d2
        asr.w   #2,d2
        neg.w   d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        ; Pozycja mysliwca gracza przed kamera w trybie Chase Cam (380 jedn. przed kamera, -65 w dol)
        lea     cam_m00,a0
        move.w  12(a0),d4
        muls.w  #1950,d4
        asr.l   #8,d4
        move.w  6(a0),d0
        muls.w  #360,d0
        asr.l   #8,d0
        sub.w   d0,d4

        move.w  14(a0),d5
        muls.w  #1950,d5
        asr.l   #8,d5
        move.w  8(a0),d0
        muls.w  #140,d0
        asr.l   #8,d0
        sub.w   d0,d5

        move.w  16(a0),d6
        muls.w  #2150,d6
        asr.l   #8,d6
        move.w  10(a0),d0
        muls.w  #140,d0
        asr.l   #8,d0
        sub.w   d0,d6

        lea     fs2_hercules_verts,a0
        lea     v2_proj_buf,a1
        move.w  #fs2_hercules_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     v2_proj_buf,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        movem.l (sp)+,d0-d7/a0-a4
.no_chase:
        lea     fs2_ships,a4
        moveq   #FS2_MAX_SHIPS-1,d7

.sh_lp: tst.w   24(a4)
        ble.w   .sh_nx

        addq.w  #1,30(a4)
        cmp.b   #2,28(a4)
        bge.s   .mv_ship
        bsr.w   fs2_update_shivan_ai

.mv_ship:
        move.w  12(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #4,d0
        add.l   d0,(a4)
        move.w  14(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #4,d0
        add.l   d0,4(a4)
        move.w  16(a4),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #4,d0
        add.l   d0,8(a4)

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
        ; vortex on wave arrival only
        bsr.w   fs2_mission_director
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

fs2_update_shivan_ai:
        ; Uniwersalny wybor celu AI: szukaj najblizszego statku przeciwnej frakcji (lub gracza dla frakcji 1)
        move.l  #$7fffffff,d5           ; d5 = najlepszy dystans
        ; Prawdziwe dynamiczne AI (jak ai_chase w fs2_open):
        ; 1. Jesli statek jest sojusznikiem (FAC==0) i rozkaz V == 0 (ATAKUJ MOJ CEL), bierze cel gracza (fs2_locked_idx)!
        tst.b   29(a4)
        bne.s   .ai_enemy_pick
        tst.b   fs2_wing_order
        bne.s   .ai_scan_nearest
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        adda.w  d0,a0
        tst.w   24(a0)
        ble.s   .ai_scan_nearest
        tst.b   29(a0)
        beq.s   .ai_scan_nearest
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
        bra.w   .t_ok_ai

.ai_enemy_pick:
        ; Wrog (FAC==1): co drugi mysliwiec sciga gracza, pozostali szukaja najblizszego sojusznika!
        btst    #0,d7
        bne.s   .ai_scan_nearest
        move.l  cam_x,d1
        move.l  cam_y,d2
        move.l  cam_z,d3
        bra.s   .t_ok_ai

.ai_scan_nearest:
        ; Skanuj wszystkie zywe jednostki przeciwnej frakcji i wybierz najblizsza!
        move.l  #$7fffffff,d5
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d6
.sn_lp: tst.w   24(a0)
        ble.s   .sn_nx
        move.b  29(a4),d0
        cmp.b   29(a0),d0
        beq.s   .sn_nx                  ; pomijamy wlasna frakcje
        move.l  (a0),d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .sx_p
        neg.w   d0
.sx_p:  move.l  4(a0),d4
        sub.l   4(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .sy_p
        neg.w   d4
.sy_p:  add.w   d4,d0
        move.l  8(a0),d4
        sub.l   8(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .sz_p
        neg.w   d4
.sz_p:  add.w   d4,d0
        ext.l   d0
        cmp.l   d5,d0
        bge.s   .sn_nx
        move.l  d0,d5
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
.sn_nx: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d6,.sn_lp
        cmp.l   #$7fffffff,d5
        bne.s   .t_ok_ai
        move.l  cam_x,d1
        move.l  cam_y,d2
        move.l  cam_z,d3
.t_ok_ai:
        btst    #0,d7
        beq.s   .use_pl_t
        ; Nieparzysty wrog atakuje sojusznicza fregate TF-55 (slot 0) lub skrzydlowego Vipera (slot 1)!
        lea     fs2_ships,a0
        tst.w   24(a0)
        ble.s   .chk_s1
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
        bra.s   .use_pl_t
.chk_s1:lea     FS2_SHIP_SIZE(a0),a0
        tst.w   24(a0)
        ble.s   .use_pl_t
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
.use_pl_t:
        tst.b   29(a4)
        beq.s   .scan_s
        ; Dla wroga (frakcja 1): dystans poczatkowy do gracza
        move.l  cam_x,d0
        sub.l   (a4),d0
        bpl.s   .gx0
        neg.l   d0
.gx0:   move.l  cam_z,d4
        sub.l   8(a4),d4
        bpl.s   .gz0
        neg.l   d4
.gz0:   add.l   d4,d0
        move.l  d0,d5

.scan_s:lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d6
.fnd_e: cmpa.l  a0,a4
        beq.s   .nxt_e
        tst.w   24(a0)
        ble.s   .nxt_e
        move.b  29(a0),d0
        cmp.b   29(a4),d0
        beq.s   .nxt_e                  ; pomijamy wlasna frakcje
        move.l  (a0),d0
        sub.l   (a4),d0
        bpl.s   .sx0
        neg.l   d0
.sx0:   move.l  8(a0),d4
        sub.l   8(a4),d4
        bpl.s   .sz0
        neg.l   d4
.sz0:   add.l   d4,d0
        cmp.l   d5,d0
        bge.s   .nxt_e
        move.l  d0,d5
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
.nxt_e: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d6,.fnd_e
        move.l  d1,fs2_ai_tx
        move.l  d2,fs2_ai_ty
        move.l  d3,fs2_ai_tz
        sub.l   (a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.l   4(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.l   8(a4),d3
        asr.l   #8,d3
        asr.l   #6,d3
        ; Offset formacji z indeksu statku d7 (zapobiega zbijaniu sie wszystkich w jeden punkt!)
        move.w  d7,d0
        and.w   #3,d0
        subq.w  #1,d0
        muls.w  #210,d0
        add.w   d0,d1
        move.w  d7,d0
        and.w   #1,d0
        muls.w  #160,d0
        sub.w   #80,d0
        add.w   d0,d2

        ; Dystans przyblizony d6 = |dx| + |dy| + |dz|
        move.w  d1,d6
        bpl.s   .ax
        neg.w   d6
.ax:    move.w  d2,d0
        bpl.s   .ay
        neg.w   d0
.ay:    add.w   d0,d6
        move.w  d3,d0
        bpl.s   .az
        neg.w   d0
.az:    add.w   d0,d6

        ; Manewr odejscia 3D (Break-off Maneuver jak w fs2_open): gdy mysliwiec < 820 jedn., odskakuje w bok i w gore!
        cmp.w   #1350,d6
        bge.s   .no_breakoff
        cmp.b   #2,28(a4)
        beq.s   .no_breakoff
        cmp.b   #3,28(a4)
        beq.s   .no_breakoff
        btst    #0,d7
        beq.s   .bo_left
        add.w   #780,d1
        bra.s   .bo_up
.bo_left:
        sub.w   #780,d1
.bo_up: add.w   #360,d2
        neg.w   d3
.no_breakoff:

        ; --- FIZYCZNA KOLIZJA SFERYCZNA STATEK-STATEK (d^2 = dx^2 + dy^2 + dz^2 < 520^2) ---
        ; Zapobiega wlatywaniu do srodka obcego kadluba i wycinaniu trojkatow z bliska!
        cmp.w   #1450,d6
        bge.w   .no_ship_col

        move.w  d1,d0
        muls.w  d0,d0
        move.w  d2,d4
        muls.w  d4,d4
        add.l   d4,d0
        move.w  d3,d4
        muls.w  d4,d4
        add.l   d4,d0                   ; d0.l = dx^2 + dy^2 + dz^2
        cmp.l   #336400,d0              ; 520^2 = 270400 (promien sfery kolizji)
        bge.w   .no_ship_col

        ; Odbicie sprezyste w pelnej skali jednostek swiata (<< 14): zero przecinania kadlubow!
        move.w  d1,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,cam_x
        asr.l   #2,d0
        move.l  d0,ship_vx

        move.w  d2,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,cam_y
        asr.l   #2,d0
        move.l  d0,ship_vy

        move.w  d3,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,cam_z
        asr.l   #2,d0
        move.l  d0,ship_vz

        ; Odrzuc tez obcy statek w przeciwna strone
        move.w  d1,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        sub.l   d0,(a4)
        move.w  d2,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        sub.l   d0,4(a4)
        move.w  d3,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        sub.l   d0,8(a4)

        ; Wstrzas i obrazenia tylko przy kolizji z WROGIEM (frakcja 1), z cooldownem
        cmp.b   #1,29(a4)
        bne.s   .no_ship_col
        tst.w   fs2_boom_timer
        bne.s   .no_ship_col
        move.w  #18,fs2_boom_timer
        jsr     fs2_play_boom_sfx
        subq.w  #4,player_shield
        bpl.s   .no_ship_col
        clr.w   player_shield
        subq.w  #4,player_hull
.no_ship_col:

        ; Jesli statek jest bardzo blisko (< 650), wykonuje unik w gore/bok (przelot obok gracza!)
        cmp.w   #TBL_AI_EVASION_DIST,d6
        bge.s   .ai_pursue
        neg.w   d1
        neg.w   d3
        add.w   #220,d2
        btst    #0,d7
        beq.s   .ai_pursue
        neg.w   d2

.ai_pursue:
        ; Oblicz docelowy kat yaw (0..255) z atan2 przyblizonego (d1=dx, d3=dz)
        move.w  d1,d0
        move.w  d3,d4
        moveq   #0,d5
        tst.w   d4
        bge.s   .az_p
        move.w  #128,d5
        neg.w   d4
        neg.w   d0
.az_p:  cmp.w   #8,d4
        bge.s   .az_ok
        moveq   #8,d4
.az_ok: ext.l   d0
        asl.l   #5,d0
        divs.w  d4,d0
        cmp.w   #60,d0
        ble.s   .ay1
        moveq   #60,d0
.ay1:   cmp.w   #-60,d0
        bge.s   .ay2
        moveq   #-60,d0
.ay2:   add.w   d5,d0
        and.w   #255,d0         ; d0 = target_yaw

        ; Plynny skret yaw statku w strone target_yaw + przechył skrzydel (roll)
        move.w  18(a4),d4
        sub.w   d4,d0
        ext.w   d0
        cmp.w   #128,d0
        ble.s   .yw1
        sub.w   #256,d0
.yw1:   cmp.w   #-128,d0
        bge.s   .yw2
        add.w   #256,d0
.yw2:   asr.w   #4,d0           ; Predkosc skretu
        add.w   d0,18(a4)
        and.w   #255,18(a4)
        asl.w   #2,d0
        neg.w   d0
        move.w  d0,22(a4)       ; Przechyl na skrzydlo podczas skretu!

        ; Docelowy pitch (wznoszenie/nurkowanie)
        move.w  d2,d0
        asr.w   #4,d0
        cmp.w   #40,d0
        ble.s   .pt1
        moveq   #40,d0
.pt1:   cmp.w   #-40,d0
        bge.s   .pt2
        moveq   #-40,d0
.pt2:   neg.w   d0
        and.w   #255,d0
        move.w  d0,20(a4)

        ; Wylicz wektor predkosci (vx, vy, vz) wzdluz dziobu statku (yaw=18(a4), pitch=20(a4))
        lea     sin_tab,a0
        move.w  18(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1    ; sin(yaw)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3    ; cos(yaw)

        move.w  20(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d2
        neg.w   d2              ; -sin(pitch)

        ; Predkosc postepowa mysliwca (~28 jednostek)
        asr.w   #3,d1
        asr.w   #3,d2
        asr.w   #3,d3

.clamp_v:
        cmp.w   #TBL_MARA_MAX_VEL,d1
        ble.s   .vx1
        move.w  #TBL_MARA_MAX_VEL,d1
.vx1:   cmp.w   #-TBL_MARA_MAX_VEL,d1
        bge.s   .vx2
        move.w  #-TBL_MARA_MAX_VEL,d1
.vx2:   cmp.w   #32,d2
        ble.s   .vy1
        move.w  #32,d2
.vy1:   cmp.w   #-32,d2
        bge.s   .vy2
        move.w  #-32,d2
.vy2:   cmp.w   #TBL_MARA_MAX_VEL,d3
        ble.s   .vz1
        move.w  #TBL_MARA_MAX_VEL,d3
.vz1:   cmp.w   #-TBL_MARA_MAX_VEL,d3
        bge.s   .vz2
        move.w  #-TBL_MARA_MAX_VEL,d3
.vz2:   move.w  d1,12(a4)
        move.w  d2,14(a4)
        move.w  d3,16(a4)

        ; Ostrzal obu frakcji wg masek TBL_AI_FRIENDLY_MASK / TBL_AI_HOSTILE_MASK
        move.w  30(a4),d0
        tst.b   29(a4)
        beq.s   .fr_f
        and.w   #TBL_AI_HOSTILE_MASK,d0
        cmp.w   #20,d0
        bne.s   .ai_dn
        cmp.b   #2,28(a4)
        beq.s   .tgun_a              ; Wiezyczki obrony punktowej (TGUN) fregaty/krazownika
        cmp.b   #3,28(a4)
        beq.s   .tgun_a
        bsr.w   fso_ai_check_firing_cone
        tst.l   d0
        beq.s   .ai_dn
.tgun_a:
        bsr.w   fs2_spawn_enemy_bolt
        bra.s   .ai_dn
.fr_f:  and.w   #TBL_AI_FRIENDLY_MASK,d0
        cmp.w   #38,d0
        bne.s   .ai_dn
        cmp.b   #2,28(a4)
        beq.s   .tgun_b              ; Wiezyczki obrony punktowej (TGUN) fregaty/krazownika
        cmp.b   #3,28(a4)
        beq.s   .tgun_b
        bsr.w   fso_ai_check_firing_cone
        tst.l   d0
        beq.s   .ai_dn
.tgun_b:
        bsr.w   fs2_spawn_enemy_bolt
.ai_dn: rts

fs2_spawn_player_bolts:
        movem.l d0-d6/a0-a2,-(sp)
        bsr.w   fso_calc_bolt_vectors

        ; Lewy laser (wylot z lewej dolnej gondoli -> zbieznosc na celownik 320,240)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb1:   tst.w   18(a1)
        ble.s   .ok1
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb1
        bra.w   .sb_dn
.ok1:   move.w  fso_l_ox,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        add.l   cam_x,d3
        move.l  d3,(a1)

        move.w  fso_l_oy,d5
        ext.l   d5
        asl.l   #8,d5
        asl.l   #6,d5
        add.l   cam_y,d5
        move.l  d5,4(a1)

        move.w  fso_l_oz,d6
        ext.l   d6
        asl.l   #8,d6
        asl.l   #6,d6
        add.l   cam_z,d6
        move.l  d6,8(a1)

        move.w  fso_l_vx,12(a1)
        move.w  fso_l_vy,14(a1)
        move.w  fso_l_vz,16(a1)
        move.w  #110,18(a1)
        clr.b   20(a1)

        ; Prawy laser (wylot z prawej dolnej gondoli -> zbieznosc na celownik 320,240)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb2:   tst.w   18(a1)
        ble.s   .ok2
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb2
        bra.w   .sb_dn
.ok2:   move.w  fso_r_ox,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        add.l   cam_x,d3
        move.l  d3,(a1)

        move.w  fso_r_oy,d5
        ext.l   d5
        asl.l   #8,d5
        asl.l   #6,d5
        add.l   cam_y,d5
        move.l  d5,4(a1)

        move.w  fso_r_oz,d6
        ext.l   d6
        asl.l   #8,d6
        asl.l   #6,d6
        add.l   cam_z,d6
        move.l  d6,8(a1)

        move.w  fso_r_vx,12(a1)
        move.w  fso_r_vy,14(a1)
        move.w  fso_r_vz,16(a1)
        move.w  #110,18(a1)
        clr.b   20(a1)
.sb_dn: movem.l (sp)+,d0-d6/a0-a2
        rts

fs2_spawn_missile:
        movem.l d0-d5/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1
        move.w  14(a0),d4
        move.w  16(a0),d2
        nop

        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d3
.ms_lp: tst.w   18(a1)
        ble.s   .ms_ok
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d3,.ms_lp
        bra.s   .ms_dn

.ms_ok: move.l  cam_x,(a1)
        move.l  cam_y,4(a1)
        move.l  cam_z,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #95,18(a1)              ; dlugi zasieg rakiety (~2 sekundy)
        move.b  #2,20(a1)               ; OWNER = 2 (Rakieta naprowadzana MX-50)
.ms_dn: movem.l (sp)+,d0-d5/a0-a1
        rts

fs2_spawn_enemy_bolt:
        movem.l d0-d3/a1,-(sp)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d3
.eb_lp: tst.w   18(a1)
        ble.s   .eb_ok
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d3,.eb_lp
        bra.w   .eb_dn

.eb_ok: move.l  (a4),(a1)
        move.l  4(a4),4(a1)
        move.l  8(a4),8(a1)
        ; Wylicz kierunek do celu (fs2_ai_tx/ty/tz) z ograniczeniem kroku do +/-36 jedn./klatke
        move.l  fs2_ai_tx,d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #8,d0
        asr.l   #4,d0
        cmp.w   #36,d0
        ble.s   .eb_x1
        move.w  #36,d0
.eb_x1: cmp.w   #-36,d0
        bge.s   .eb_x2
        move.w  #-36,d0
.eb_x2: move.w  d0,12(a1)

        move.l  fs2_ai_ty,d0
        sub.l   4(a4),d0
        asr.l   #8,d0
        asr.l   #8,d0
        asr.l   #4,d0
        cmp.w   #36,d0
        ble.s   .eb_y1
        move.w  #36,d0
.eb_y1: cmp.w   #-36,d0
        bge.s   .eb_y2
        move.w  #-36,d0
.eb_y2: move.w  d0,14(a1)

        move.l  fs2_ai_tz,d0
        sub.l   8(a4),d0
        asr.l   #8,d0
        asr.l   #8,d0
        asr.l   #4,d0
        cmp.w   #36,d0
        ble.s   .eb_z1
        move.w  #36,d0
.eb_z1: cmp.w   #-36,d0
        bge.s   .eb_z2
        move.w  #-36,d0
.eb_z2: move.w  d0,16(a1)
        move.w  #160,18(a1)
        move.b  29(a4),20(a1)
.eb_dn: movem.l (sp)+,d0-d3/a1
        rts

fs2_update_and_draw_bolts:
        movem.l d0-d7/a0-a3,-(sp)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d7

.bl_lp: tst.w   18(a1)
        ble.w   .bl_nx
        subq.w  #1,18(a1)

        ; Jesli rakieta naprowadzana (OWNER == 2), koryguj kurs na namierzony cel!
        cmp.b   #2,20(a1)
        bne.w   .bl_mv
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a2
        adda.w  d0,a2
        tst.w   24(a2)
        ble.w   .bl_mv
        move.l  (a2),d0
        sub.l   (a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .mx_hi
        move.w  #96,d0
.mx_hi: cmp.w   #-96,d0
        bge.s   .mx_lo
        move.w  #-96,d0
.mx_lo: move.w  d0,12(a1)

        move.l  4(a2),d0
        sub.l   4(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .my_hi
        move.w  #96,d0
.my_hi: cmp.w   #-96,d0
        bge.s   .my_lo
        move.w  #-96,d0
.my_lo: move.w  d0,14(a1)

        move.l  8(a2),d0
        sub.l   8(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .mz_hi
        move.w  #96,d0
.mz_hi: cmp.w   #-96,d0
        bge.s   .mz_lo
        move.w  #-96,d0
.mz_lo: move.w  d0,16(a1)
.bl_mv:
        move.w  12(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        add.l   d0,(a1)
        move.w  14(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        add.l   d0,4(a1)
        move.w  16(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        add.l   d0,8(a1)

        lea     fs2_ships,a2
        moveq   #FS2_MAX_SHIPS-1,d6
.ht_lp: tst.w   24(a2)
        ble.w   .ht_nx
        move.b  20(a1),d0
        cmp.b   29(a2),d0
        beq.w   .ht_nx                  ; nie trafiamy statkow wlasnej frakcji!

        ; Wektor C - P0 (srodek statku (a2) minus pozycja pocisku (a1))
        move.l  (a2),d0
        sub.l   (a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a2),d1
        sub.l   4(a1),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a2),d2
        sub.l   8(a1),d2
        asr.l   #8,d2
        asr.l   #6,d2

        ; Wektor ruchu pocisku w tej klatce V = (12(a1), 14(a1), 16(a1)) / 2
        move.w  12(a1),d3
        asr.w   #1,d3
        move.w  14(a1),d4
        asr.w   #1,d4
        move.w  16(a1),d5
        asr.w   #1,d5

        ; Promien sfery kolizji R zalezny od klasy statku 28(a2):
        ; 0,1,4 (mysliwiec/bombowiec) = 140 | 2,5 (korweta/fregata) = 320 | 3 (krazownik/stacja) = 540
        move.w  #140,d6
        move.w  d0,-(sp)
        move.b  28(a2),d0
        cmp.b   #2,d0
        beq.s   .r_med
        cmp.b   #5,d0
        beq.s   .r_med
        cmp.b   #3,d0
        beq.s   .r_big
        cmp.b   #6,d0
        bne.s   .r_go
.r_big: move.w  #620,d6
        bra.s   .r_go
.r_med: move.w  #320,d6
.r_go:  move.w  (sp)+,d0
        movem.l d6-d7/a1-a2,-(sp)
        bsr.w   fso_fvi_ray_sphere
        movem.l (sp)+,d6-d7/a1-a2
        tst.l   d0
        beq.w   .ht_nx

        clr.w   18(a1)
        move.w  #6,hit_marker_timer
        tst.b   fs2_tgt_subsys
        beq.s   .no_subd
        sub.w   #12,24(a2)              ; obrazenia krytyczne wybranego podsystemu!
.no_subd:
        cmp.b   #2,20(a1)
        bne.s   .no_mbm
        move.w  #10,fs2_boom_timer
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        jsr     fs2_play_boom_sfx
.no_mbm:
        bset    #7,30(a2)
        move.w  #TBL_SUBACH_DMG,d0
        tst.w   fs2_wpn_primary
        beq.s   .chk_ms
        add.w   d0,d0                   ; Prometheus R zadaje 2x wieksze obrazenia!
.chk_ms:cmp.b   #2,20(a1)
        bne.s   .ap_dmg
        moveq   #60,d0                  ; Rakieta MX-50
        tst.w   fs2_wpn_secondary
        beq.s   .ap_dmg
        moveq   #45,d0                  ; Rakieta Hornet (szybka salwa)
.ap_dmg:sub.w   d0,24(a2)
        bgt.w   .bl_nx
        move.w  #16,fs2_boom_timer
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        jsr     fs2_play_boom_sfx
        addq.w  #1,fs2_kills
        move.w  #3,fs2_msg_id
        jsr     fs2_play_voice_kill
        move.w  #140,fs2_msg_timer
        bsr.w   fs2_target_nearest_enemy
        jsr     fs2_play_boom_sfx
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        clr.w   24(a2)
        bra.w   .bl_nx

.ht_nx: lea     FS2_SHIP_SIZE(a2),a2
        dbf     d6,.ht_lp
        cmp.b   #1,20(a1)
        bne.w   .proj_bolt

.chk_hit_pl:
        cmp.w   #72,18(a1)
        bgt.w   .proj_bolt              ; ochrona przed samostrzalem przy wylocie z lufy!
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        bpl.s   .pxp
        neg.w   d0
.pxp:   cmp.w   #110,d0
        bgt.w   .proj_bolt
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        bpl.s   .pzp
        neg.w   d2
.pzp:   cmp.w   #110,d2
        bgt.w   .proj_bolt
        clr.w   18(a1)
        ; Wyznacz trafiony kwadrant tarczy (0=Przod, 1=Tyl, 2=Lewa, 3=Prawa) przez rzut wektora pocisku na fvec i rvec!
        movem.l d0-d5/a0,-(sp)
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        lea     cam_m00,a0
        move.w  12(a0),d3
        move.w  14(a0),d4
        move.w  16(a0),d5
        bsr.w   fso_vm_vec_dot          ; d0.l = dot(to_bolt, fvec) (+ przod, - tyl)
        lea     fs2_shd_q0,a0
        tst.l   d0
        bge.s   .q_frt
        addq.l  #1,a0                   ; Q1 = Tyl
.q_frt: tst.b   (a0)
        beq.s   .q_bleed
        subq.b  #2,(a0)
        bcc.s   .q_ok
        clr.b   (a0)
.q_ok:  movem.l (sp)+,d0-d5/a0
        subq.w  #2,player_shield
        bpl.w   .bl_nx
        clr.w   player_shield
        bra.w   .bl_nx
.q_bleed:
        movem.l (sp)+,d0-d5/a0
        subq.w  #2,player_hull
        cmp.w   #35,player_hull
        bgt.s   .bh_ok
        tst.b   fs2_betty_hull_warned
        bne.s   .bh_ok
        move.b  #1,fs2_betty_hull_warned
        jsr     fs2_play_betty_hull
.bh_ok:
        bpl.w   .bl_nx
        move.w  #100,player_hull
        move.w  #100,player_hull
        move.w  #100,player_shield
        move.b  #75,ship_throttle
        bra.w   .bl_nx

.proj_bolt:
        ; Glowa pocisku w ukladzie kamery (rx1, ry1, rz1)
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bsr.w   .to_cam_3d
        cmp.w   #280,d5
        blt.w   .bl_nx                  ; odrzuc bliskie pociski zanim przetna pl. kamery
        move.w  d3,fs2_cam_x1
        move.w  d4,fs2_cam_y1
        move.w  d5,fs2_cam_z1

        ; Ogon pocisku w przestrzeni swiata (pos - vel) -> uklad kamery (rx2, ry2, rz2)
        move.w  12(a1),d6
        move.w  14(a1),d3
        move.w  16(a1),d4
        cmp.b   #2,20(a1)
        beq.s   .t_len
        ; Pelna dlugosc wiazki laserowej (256 jedn. swiata) dla wyraznego efektu 3D
        asl.w   #1,d6
        asl.w   #1,d3
        asl.w   #1,d4
.t_len: move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        sub.w   d6,d0

        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.w   d3,d1

        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.w   d4,d2
        bsr.w   .to_cam_3d

        ; Jesli ogon pocisku jest blisko lub za kamera (Z <= 65), odrzuc pocisk (nigdy nie zawijaj do celownika!)
        cmp.w   #280,d5
        ble.w   .bl_nx
        bra.s   .t_ok
        move.w  fs2_cam_z1,d6
        sub.w   d5,d6                   ; denom = z1 - z2 (> 0)
        ble.w   .bl_nx
        move.w  fs2_cam_z1,d0
        sub.w   #44,d0                  ; num = z1 - 44 (>= 0)

        sub.w   fs2_cam_x1,d3
        ext.l   d3
        muls.w  d0,d3
        divs.w  d6,d3
        add.w   fs2_cam_x1,d3

        sub.w   fs2_cam_y1,d4
        ext.l   d4
        muls.w  d0,d4
        divs.w  d6,d4
        add.w   fs2_cam_y1,d4
        move.w  #44,d5

.t_ok:  ; Rzutuj ogon (d3, d4, d5) -> fs2_bx2, fs2_by2 oraz przytnij do okna szyby
        ext.l   d3
        asl.l   #8,d3
        asl.l   #1,d3
        divs.l  d5,d3
        add.w   #320,d3
        ext.l   d4
        asl.l   #8,d4
        asl.l   #1,d4
        divs.l  d5,d4
        neg.w   d4
        add.w   #240,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx2
        move.w  d4,fs2_by2

        ; Jesli glowa pocisku jest blisko lub za kamera (fs2_cam_z1 <= 95), odrzuc caly pocisk!
        cmp.w   #280,fs2_cam_z1
        ble.w   .bl_nx
        ; Guard przed przepelnieniem divs.l (kat > 60 st. -> odrzuc pocisk zamiast zostawiac 320,240!)
        move.w  fs2_cam_z1,d6
        add.w   d6,d6
        move.w  fs2_cam_x1,d3
        bpl.s   .gx_p
        neg.w   d3
.gx_p:  cmp.w   d6,d3
        bge.w   .bl_nx
        move.w  fs2_cam_y1,d3
        bpl.s   .gy_p
        neg.w   d3
.gy_p:  cmp.w   d6,d3
        bge.w   .bl_nx

        ; Rzutuj glowe (fs2_cam_x1, fs2_cam_y1, fs2_cam_z1) -> fs2_bx1, fs2_by1
        move.w  fs2_cam_x1,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #1,d3
        divs.l  fs2_cam_z1,d3
        add.w   #320,d3
        move.w  fs2_cam_y1,d4
        ext.l   d4
        asl.l   #8,d4
        asl.l   #1,d4
        divs.l  fs2_cam_z1,d4
        neg.w   d4
        add.w   #240,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx1
        move.w  d4,fs2_by1

                ; Rysuj ciagla, lita wiazke plazmowa (algorytm Bresenhama - zero przerw i kropek!)
        lea     chunky_buf,a0
        move.b  #154,d2                 ; Cyjanowy laser SOLARIS
        tst.b   20(a1)
        beq.s   .sc_ok
        move.b  #188,d2                 ; Karmazynowy laser QAHTADNAN
        cmp.b   #2,20(a1)
        bne.s   .sc_ok
        move.b  #190,d2                 ; Ognista rakieta MX-50

.sc_ok: tst.b   20(a1)
        beq.s   .sc_go                  ; wlasne lasery gracza moga wychodzic w strone celownika
        move.w  fs2_bx1,d0
        sub.w   #320,d0
        bpl.s   .c1x
        neg.w   d0
.c1x:   cmp.w   #28,d0
        bge.s   .c2_chk
        move.w  fs2_by1,d0
        sub.w   #240,d0
        bpl.s   .c1y
        neg.w   d0
.c1y:   cmp.w   #28,d0
        blt.w   .bl_nx
.c2_chk:move.w  fs2_bx2,d0
        sub.w   #320,d0
        bpl.s   .c2x
        neg.w   d0
.c2x:   cmp.w   #28,d0
        bge.s   .sc_go
        move.w  fs2_by2,d0
        sub.w   #240,d0
        bpl.s   .c2y
        neg.w   d0
.c2y:   cmp.w   #28,d0
        blt.w   .bl_nx
.sc_go: move.w  d7,-(sp)
        move.w  fs2_bx1,d0              ; x0
        move.w  fs2_by1,d1              ; y0
        move.w  fs2_bx2,d3              ; x1
        move.w  fs2_by2,d4              ; y1

        ; dx = abs(x1 - x0), sx = sign(x1 - x0)
        moveq   #1,d5                   ; sx = +1
        sub.w   d0,d3                   ; d3 = x1 - x0
        bge.s   .dx_ok
        neg.w   d3
        moveq   #-1,d5                  ; sx = -1
.dx_ok: ; dy = -abs(y1 - y0), sy = sign(y1 - y0)
        move.w  #640,d6                 ; sy = +320 bajtow
        sub.w   d1,d4                   ; d4 = y1 - y0
        bge.s   .dy_ok
        neg.w   d4
        move.w  #-640,d6                ; sy = -320 bajtow
.dy_ok: neg.w   d4                      ; d4 = -abs(dy)

        ; Oblicz startowy offset w chunky_buf: a2 = a0 + y0*320 + x0
        mulu.w  #640,d1
        add.w   d0,d1
        lea     (a0,d1.l),a2

        ; Licznik krokow max(dx, -dy) ograniczony do 180 px (bezpieczenstwo)
        move.w  d3,d7
        move.w  d4,d0
        neg.w   d0
        cmp.w   d0,d7
        bge.s   .cnt_ok
        move.w  d0,d7
.cnt_ok:cmp.w   #480,d7
        ble.s   .cnt_c
        move.w  #480,d7
.cnt_c: move.w  d3,d0
        add.w   d4,d0                   ; err = dx + (-dy)

.br_lp: move.b  d2,-1(a2)
        move.b  #255,(a2)
        move.b  d2,1(a2)
        move.b  d2,-640(a2)
        move.b  #255,640(a2)
        move.b  d2,641(a2)
        move.b  d2,-641(a2)
        move.b  d2,642(a2)
        cmp.b   #2,20(a1)
        bne.s   .br_st
        move.b  #255,-1(a2)             ; grubsza smuga spalinowa dla rakiety MX-50
        move.b  #255,2(a2)

.br_st: move.w  d0,d1
        add.w   d1,d1                   ; e2 = 2 * err
        cmp.w   d4,d1                   ; if e2 >= -dy
        blt.s   .br_y
        add.w   d4,d0                   ; err += -dy
        adda.w  d5,a2                   ; x += sx
.br_y:  cmp.w   d3,d1                   ; if e2 <= dx
        bgt.s   .br_nx
        add.w   d3,d0                   ; err += dx
        adda.w  d6,a2                   ; y += sy
.br_nx: dbf     d7,.br_lp
        move.w  (sp)+,d7
        bra.w   .bl_nx

.to_cam_3d:
        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; rx

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; ry

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  d0,d5                   ; rz
        rts

.clamp_scr:
        cmp.w   #16,d3
        bge.s   .cx1
        move.w  #16,d3
.cx1:   cmp.w   #623,d3
        ble.s   .cx2
        move.w  #623,d3
.cx2:   cmp.w   #12,d4
        bge.s   .cy1
        move.w  #12,d4
.cy1:   cmp.w   #468,d4
        ble.s   .cy2
        move.w  #468,d4
.cy2:   rts

.bl_nx: lea     FS2_BOLT_SIZE(a1),a1
        dbf     d7,.bl_lp
        movem.l (sp)+,d0-d7/a0-a3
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
        .tl_dn: movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_frame_cnt:  dc.w 0
fs2_draw_capital_beams:
        addq.w  #1,fs2_frame_cnt
        movem.l d0-d7/a0-a5,-(sp)
        ; Szukaj pary walczacych okretow (np. krazownik/stacja vs okret/mysliwiec wroga) i rysuj pulsacyjna wiazke energetyczna!
        move.w  fs2_frame_cnt,d0
        and.w   #$7f,d0
        cmp.w   #36,d0
        bgt.w   .cb_dn                  ; wiazka strzela przez 36 klatek co ~2.5 sekundy

        lea     fs2_ships,a4
        moveq   #FS2_MAX_SHIPS-1,d7
        suba.l  a2,a2                   ; a2 = krazownik/stacja sojusznika (STYPE 3 lub 6, FAC 0)
        suba.l  a3,a3                   ; a3 = pierwszy zywy cel wroga (FAC 1)
.cb_find:
        tst.w   24(a4)
        ble.s   .cb_fnx
        cmp.b   #2,28(a4)
        beq.s   .cb_cap_cand
        cmp.b   #3,28(a4)
        beq.s   .cb_cap_cand
        cmp.b   #5,28(a4)
        beq.s   .cb_cap_cand
        cmp.b   #6,28(a4)
        bne.s   .cb_tgt_cand
.cb_cap_cand:
        move.l  a2,d0
        bne.s   .cb_tgt_cand
        move.l  a4,a2                   ; dowolny okret liniowy / korweta / stacja jako emiter wiazki!
        bra.s   .cb_fnx
.cb_tgt_cand:
        tst.w   24(a4)
        ble.s   .cb_fnx                  ; cel musi byc zywy (HP > 0)!
        move.l  a2,d0
        beq.s   .cb_fnx
        move.b  29(a2),d0
        cmp.b   29(a4),d0
        beq.s   .cb_fnx                  ; szukaj celu przeciwnej frakcji!
        move.l  a3,d0
        bne.s   .cb_fnx
        move.l  a4,a3
.cb_fnx:lea     FS2_SHIP_SIZE(a4),a4
        dbf     d7,.cb_find

        move.l  a2,d0
        beq.w   .cb_dn
        move.l  a3,d0
        beq.w   .cb_dn
        cmpa.l  a2,a3
        beq.w   .cb_dn                  ; nigdy nie strzelaj w siebie ani w pusty celownik!

        ; Rzutuj poczatek wiazki (a2) -> (fs2_bx1, fs2_by1), chroniac a2/a3 na stosie!
        movem.l a2-a3,-(sp)
        move.l  (a2),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a2),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a2),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bsr.w   fs2_project_pt_3d
        movem.l (sp)+,a2-a3
        cmp.w   #90,d5
        ble.w   .cb_dn
        cmp.w   #12,d3
        blt.w   .cb_dn
        cmp.w   #628,d3
        bgt.w   .cb_dn
        cmp.w   #12,d4
        blt.w   .cb_dn
        cmp.w   #468,d4
        bgt.w   .cb_dn
        move.w  d3,fs2_bx1
        move.w  d4,fs2_by1

        ; Rzutuj cel wiazki (a3) -> (fs2_bx2, fs2_by2)
        movem.l a2-a3,-(sp)
        move.l  (a3),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a3),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a3),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bsr.w   fs2_project_pt_3d
        movem.l (sp)+,a2-a3
        cmp.w   #90,d5
        ble.w   .cb_dn
        cmp.w   #12,d3
        blt.w   .cb_dn
        cmp.w   #628,d3
        bgt.w   .cb_dn
        cmp.w   #12,d4
        blt.w   .cb_dn
        cmp.w   #468,d4
        bgt.w   .cb_dn
        move.w  d3,fs2_bx2
        move.w  d4,fs2_by2

        ; Rysuj 5-pikselowa, pulsujaca wiazke energetyczna (Beam Cannon) z rozblyskiem na obu koncach!
        lea     chunky_buf,a0
        move.w  fs2_bx1,d0
        move.w  fs2_by1,d1
        move.w  fs2_bx2,d2
        move.w  fs2_by2,d3
        move.w  #255,d7
.bm_seg:move.w  d0,d4
        muls.w  d7,d4
        move.w  #255,d6
        sub.w   d7,d6
        move.w  d2,d5
        muls.w  d6,d5
        add.l   d5,d4
        asr.l   #8,d4                   ; x_i (256 segmentow = lity promien!)

        move.w  d1,d5
        muls.w  d7,d5
        move.w  fs2_by2,d3
        muls.w  d6,d3
        add.l   d3,d5
        asr.l   #8,d5                   ; y_i
        move.w  fs2_by2,d3

        muls.w  #640,d5
        add.l   d4,d5
        move.b  #158,-2(a0,d5.l)
        move.b  #159,-1(a0,d5.l)
        move.b  #255,(a0,d5.l)
        move.b  #159,1(a0,d5.l)
        move.b  #158,2(a0,d5.l)
        move.b  #159,-640(a0,d5.l)
        move.b  #159,640(a0,d5.l)
        dbf     d7,.bm_seg

        ; Zadaj niewielkie obrazenia ciagle od wiazki + iskry na celu!
        move.w  fs2_frame_cnt,d0
        and.w   #3,d0
        bne.s   .cb_dn
        subq.w  #3,24(a3)
        bgt.s   .cb_dn
        move.w  #18,fs2_boom_timer
        move.l  (a3),fs2_boom_x
        move.l  4(a3),fs2_boom_y
        move.l  8(a3),fs2_boom_z
        jsr     fs2_play_boom_sfx
        addq.w  #1,fs2_kills
.cb_dn: movem.l (sp)+,d0-d7/a0-a5
        rts

fs2_draw_explosion_3d:
        bsr.w   fs2_draw_capital_beams
        tst.w   fs2_boom_timer
        ble.w   .bm_dn
        subq.w  #1,fs2_boom_timer
        movem.l d0-d7/a0-a3,-(sp)
        move.l  fs2_boom_x,d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  fs2_boom_y,d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  fs2_boom_z,d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2

        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        cmp.w   #56,d0
        blt.w   .bm_pop

        ext.l   d3
        asl.l   #8,d3
        divs.w  d0,d3
        add.w   #320,d3                 ; d3 = cx
        ext.l   d4
        asl.l   #8,d4
        divs.w  d0,d4
        neg.w   d4
        add.w   #240,d4                 ; d4 = cy

        cmp.w   #34,d3
        blt.w   .bm_pop
        cmp.w   #620,d3
        bgt.w   .bm_pop
        cmp.w   #20,d4
        blt.w   .bm_pop
        cmp.w   #460,d4
        bgt.w   .bm_pop

        ; Gorace biale jadro kuli ognia
        lea     chunky_buf,a0
        move.w  d4,d0
        mulu.w  #640,d0
        add.w   d3,d0
        move.b  #255,(a0,d0.l)
        move.b  #255,-1(a0,d0.l)
        move.b  #255,1(a0,d0.l)
        move.b  #255,-2(a0,d0.l)
        move.b  #255,2(a0,d0.l)
        move.b  #255,-640(a0,d0.l)
        move.b  #255,640(a0,d0.l)
        move.b  #255,-1280(a0,d0.l)
        move.b  #255,1280(a0,d0.l)
        move.b  #190,-641(a0,d0.l)
        move.b  #190,-639(a0,d0.l)
        move.b  #190,639(a0,d0.l)
        move.b  #190,641(a0,d0.l)
        move.b  #190,-1282(a0,d0.l)
        move.b  #190,-1278(a0,d0.l)
        move.b  #190,1278(a0,d0.l)
        move.b  #190,1282(a0,d0.l)

        ; Ogniste odlamki 3D rozlatujace sie promieniscie z kuli ognia (16 odlamkow)
        move.w  #18,d5
        sub.w   fs2_boom_timer,d5
        muls.w  #3,d5                   ; promien odlamkow 3..54 px
        lea     sin_tab_1024,a1
        moveq   #15,d7
        moveq   #0,d6
.deb_lp:move.w  d6,d1
        and.w   #$3ff,d1
        add.w   d1,d1
        move.w  (a1,d1.w),d2
        muls.w  d5,d2
        asr.l   #8,d2
        asr.l   #2,d2
        add.w   d3,d2
        move.w  d6,d1
        add.w   #256,d1
        and.w   #$3ff,d1
        add.w   d1,d1
        move.w  (a1,d1.w),d0
        muls.w  d5,d0
        asr.l   #8,d0
        asr.l   #2,d0
        add.w   d4,d0
        cmp.w   #14,d2
        blt.s   .deb_nx
        cmp.w   #626,d2
        bgt.s   .deb_nx
        cmp.w   #14,d0
        blt.s   .deb_nx
        cmp.w   #466,d0
        bgt.s   .deb_nx
        muls.w  #640,d0
        add.l   d2,d0
        move.b  #255,(a0,d0.l)
        move.b  #190,1(a0,d0.l)
        move.b  #190,640(a0,d0.l)
.deb_nx:add.w   #64,d6
        dbf     d7,.deb_lp

        ; Rozszerzajacy sie pierscien fali uderzeniowej (Shockwave Ring - 16 punktow)
        move.w  #15,d5
        sub.w   fs2_boom_timer,d5       ; d5 = 1..14
        asl.w   #1,d5                   ; promien 2..28 px
        lea     sin_tab_1024,a1
        moveq   #63,d7
        moveq   #0,d6
.sw_lp: move.w  d6,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d1          ; sin
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d2          ; cos
        muls.w  d5,d1
        asr.l   #8,d1
        add.w   d3,d1                   ; px = cx + r*sin
        muls.w  d5,d2
        asr.l   #8,d2
        asr.w   #1,d2                   ; lekka perspektywa elipsy
        add.w   d4,d2                   ; py = cy + (r*cos)/2

        cmp.w   #26,d1
        blt.s   .sw_nx
        cmp.w   #620,d1
        bgt.s   .sw_nx
        cmp.w   #20,d2
        blt.s   .sw_nx
        cmp.w   #460,d2
        bgt.s   .sw_nx

        mulu.w  #640,d2
        add.w   d1,d2
        move.b  #255,(a0,d2.l)
        move.b  #255,1(a0,d2.l)

.sw_nx: add.w   #64,d6
        dbf     d7,.sw_lp

.bm_pop:movem.l (sp)+,d0-d7/a0-a3
.bm_dn: rts

; ============================================================================
; CIEZKIE DZIALA WIAZKOWE KRAZOWNIKOW 3D (BEAM CANNONS: TERSLASH & SRED)
; ============================================================================
fs2_draw_capital_beams_3d:
        move.w  vbl_tick+2,d0
        and.w   #127,d0
        cmp.w   #22,d0
        bge.w   .cbm_dn

        movem.l d0-d7/a0-a3,-(sp)
        lea     fs2_ships,a1

        ; 1. GTC Fenris (slot 1) -> strzela niebieska wiazka SOLARIS w aktywnego wroga
        tst.w   1*FS2_SHIP_SIZE+24(a1)
        ble.s   .chk_sh_bm

        ; Znajdz zywy cel Shivan (slot 4, 5, 0, 2 lub 7)
        lea     4*FS2_SHIP_SIZE(a1),a2
        tst.w   24(a2)
        bgt.s   .fen_fr
        lea     5*FS2_SHIP_SIZE(a1),a2
        tst.w   24(a2)
        bgt.s   .fen_fr
        lea     (a1),a2
        tst.w   24(a2)
        bgt.s   .fen_fr
        lea     2*FS2_SHIP_SIZE(a1),a2
        tst.w   24(a2)
        ble.s   .chk_sh_bm

.fen_fr:lea     1*FS2_SHIP_SIZE(a1),a0
        move.b  #154,d7                 ; kolor cyjanowy SOLARIS
        bsr.w   fs2_render_beam_segment

.chk_sh_bm:
        ; 2. SD Lucifer (slot 4) -> strzela czerwona wiazka Shivan w GTC Fenris
        lea     4*FS2_SHIP_SIZE(a1),a0
        tst.w   24(a0)
        ble.s   .cbm_pop
        lea     1*FS2_SHIP_SIZE(a1),a2
        tst.w   24(a2)
        ble.s   .cbm_pop
        move.b  #188,d7                 ; kolor karmazynowy QAHTADNAN
        bsr.w   fs2_render_beam_segment

.cbm_pop:
        movem.l (sp)+,d0-d7/a0-a3
.cbm_dn:rts

; Rysuje 16-punktowa wiazke energetyczna 3D od statku (a0) do statku (a2), kolor d7.b
fs2_render_beam_segment:
        movem.l d0-d6/a0-a3,-(sp)
        ; Rzutuj punkt startowy (a0) -> (d3, d4)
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
        bsr.w   fs2_project_pt_3d
        tst.w   d5
        ble.w   .rbs_dn
        move.w  d3,-(sp)                ; x1
        move.w  d4,-(sp)                ; y1

        ; Rzutuj punkt docelowy (a2) -> (d3, d4)
        move.l  (a2),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a2),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a2),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        bsr.w   fs2_project_pt_3d
        move.w  (sp)+,d1                ; y1
        move.w  (sp)+,d0                ; x1
        tst.w   d5
        ble.w   .rbs_dn

        ; Ciagla 64-krokowa wiazka energetyczna z poswiata (3 px) i rozblyskami na koncach
        sub.w   d0,d3                   ; dx
        sub.w   d1,d4                   ; dy
        lea     chunky_buf,a3
        moveq   #63,d6
.rbs_lp:move.w  d3,d2
        muls.w  d6,d2
        asr.w   #6,d2
        add.w   d0,d2                   ; px

        move.w  d4,d5
        muls.w  d6,d5
        asr.w   #6,d5
        add.w   d1,d5                   ; py

        cmp.w   #26,d2
        blt.s   .rbs_nx
        cmp.w   #620,d2
        bgt.s   .rbs_nx
        cmp.w   #20,d5
        blt.s   .rbs_nx
        cmp.w   #460,d5
        bgt.s   .rbs_nx

        mulu.w  #640,d5
        add.w   d2,d5
        move.b  #255,(a3,d5.l)
        move.b  d7,-1(a3,d5.l)
        move.b  d7,1(a3,d5.l)
        move.b  d7,-640(a3,d5.l)
        move.b  d7,640(a3,d5.l)
        ; Rozblysk na wylocie dziala (d6=63) i na tarczy celu (d6=0)
        tst.w   d6
        beq.s   .rbs_fl
        cmp.w   #63,d6
        bne.s   .rbs_nx
.rbs_fl:move.b  #255,-641(a3,d5.l)
        move.b  #255,-639(a3,d5.l)
        move.b  #255,639(a3,d5.l)
        move.b  #255,641(a3,d5.l)
        move.b  d7,-640(a3,d5.l)
        move.b  d7,640(a3,d5.l)
.rbs_nx:dbf     d6,.rbs_lp
.rbs_dn:movem.l (sp)+,d0-d6/a0-a3
        rts

; Pomocnicza projekcja 3D (d0,d1,d2) -> ekran (d3,d4), d5 = Z (>56 widoczne)
fs2_project_pt_3d:
        bra.w   fso_g3_rotate_and_project

fs2_init_campaign_mission:
        movem.l d0-d1/a0,-(sp)
        clr.w   fs2_kills
        clr.w   fs2_boom_timer
        clr.b   fs2_betty_hull_warned
        clr.w   fs2_stage
        move.w  #100,player_shield
        move.b  #75,ship_throttle
        move.w  #1,fs2_msg_id
        clr.w   fs2_locked_idx
        move.w  #180,fs2_msg_timer
        clr.w   user_yaw
        clr.w   user_pitch
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z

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
        lea     fs2_disk_mis_buf,a1
        cmp.l   #"SLRM",(a1)
        bne.s   .use_fb
        adda.w  #484,a1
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
        movem.l d0-d2/a0,-(sp)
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
        bra.w   .md_dn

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
.md_dn: movem.l (sp)+,d0-d2/a0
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

        section fs2_bss,bss_p
        even
fs2_ships:      ds.b 14*32
fs2_bolts:      ds.b 64*24
fs2_proj_verts: ds.w 4096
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
        section code,code

fs2_ai_tx:      ds.l 1
fs2_ai_ty:      ds.l 1
fs2_ai_tz:      ds.l 1
