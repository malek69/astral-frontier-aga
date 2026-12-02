        section code,code
FS2_MAX_SHIPS   equ 8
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
        moveq   #0,d6                   ; y = 0..195 (obszar szyby nad kokpitem)
.nb_y:  moveq   #0,d0
        move.w  d6,d0
        add.w   d5,d0
        and.w   #$ff,d0
        lsl.w   #8,d0
        lea     (a2,d0.l),a3            ; wiersz v w 256x256 mglawicy
        move.b  d4,d1                   ; biezace u (0..255, naturalne zawijanie po 256!)
        moveq   #79,d2                  ; 80 x 4 piksele = 320 px szerokosci
.nb_x:  move.b  (a3,d1.w),d3
        addq.b  #1,d1
        lsl.w   #8,d3
        move.b  (a3,d1.w),d3
        addq.b  #1,d1
        swap    d3
        move.b  (a3,d1.w),d3
        addq.b  #1,d1
        lsl.w   #8,d3
        move.b  (a3,d1.w),d3
        addq.b  #1,d1
        move.l  d3,(a1)+
        dbf     d2,.nb_x
        addq.w  #1,d6
        cmp.w   #196,d6
        blt.s   .nb_y
        ; Wyczysc dolny pas ekranu (Y=196..255) na czarno przed rysowaniem kokpitu/napisow
        move.w  #5119,d0
        moveq   #0,d1
.nb_bt: move.l  d1,(a1)+
        dbf     d0,.nb_bt

        lea     fs2_star_seed,a0
        lea     chunky_buf,a1
        move.w  cam_yaw,d4
        asl.w   #2,d4
        move.w  cam_pitch,d5
        asl.w   #2,d5
        moveq   #127,d7
.st_lp: move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.b  (a0)+,d2
        move.b  (a0)+,d3
        move.w  d4,d6
        lsr.w   d3,d6
        sub.w   d6,d0
        and.w   #511,d0
        cmp.w   #320,d0
        bge.s   .st_nx
        move.w  d5,d6
        lsr.w   d3,d6
        sub.w   d6,d1
        and.w   #255,d1
        cmp.w   #244,d1
        bge.s   .st_nx
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  d2,(a1,d1.l)
        tst.b   boost_held
        beq.s   .st_nb
        move.b  #255,1(a1,d1.l)
        move.b  #159,2(a1,d1.l)
        move.b  #158,3(a1,d1.l)
        move.b  #156,4(a1,d1.l)
        move.b  #152,5(a1,d1.l)
        move.b  #146,6(a1,d1.l)
        move.b  #140,7(a1,d1.l)
        bra.s   .st_nx
.st_nb: tst.b   d3
        bne.s   .st_nx
        move.b  #156,1(a1,d1.l)
.st_nx: dbf     d7,.st_lp
        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_update_and_draw_world:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     clear_zbuffer_v2
        clr.b   target_locked

        ; Klawisz E ($12) = auto-namierzanie najblizszego wroga (Shivan)
        cmp.b   #$12,kbd_held_raw
        bne.s   .chk_tk
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.s   .no_tgt

        ; Klawisz T ($14) = reczne przelaczanie wszystkich statkow
.chk_tk:cmp.b   #$14,kbd_held_raw
        bne.s   .chk_valid_t
        move.b  #$ff,kbd_held_raw
.nxt_t: subq.w  #1,fs2_locked_idx
        bpl.s   .chk_t
        move.w  #FS2_MAX_SHIPS-1,fs2_locked_idx
.chk_t: move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        tst.w   24(a0,d0.w)
        ble.s   .nxt_t
        bra.s   .no_tgt

        ; Jesli aktualny cel nie zyje, automatycznie namierz najblizszego wroga
.chk_valid_t:
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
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
        cmp.b   #$13,kbd_held_raw
        bne.s   .chk_pr
        move.b  #$ff,kbd_held_raw
        move.w  #45,fs2_msl_cd
        tst.w   fs2_wpn_secondary
        beq.s   .ms_sp
        move.w  #22,fs2_msl_cd
.ms_sp: bsr.w   fs2_spawn_missile
        move.w  #2,fs2_msg_id
        move.w  #120,fs2_msg_timer
        jsr     fs2_play_msl_sfx
.chk_pr:tst.b   fire_held
        bne.s   .do_fr
        cmp.b   #$40,kbd_held_raw
        bne.s   .cam_pos
.do_fr: cmp.w   #6,weapon_energy
        blt.s   .cam_pos
        tst.w   fs2_wpn_primary
        bne.s   .fr_pr
        subq.w  #3,weapon_energy
        move.w  #12,fs2_fire_cd
        cmp.b   #2,ets_gun
        bne.s   .fg_n1
        move.w  #8,fs2_fire_cd
.fg_n1:
        bra.s   .fr_go
.fr_pr: subq.w  #6,weapon_energy
        move.w  #19,fs2_fire_cd
        cmp.b   #2,ets_gun
        bne.s   .fg_n2
        move.w  #14,fs2_fire_cd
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
        beq.s   .m_dei
        cmp.b   #4,d0
        beq.s   .m_nep
        cmp.b   #3,d0
        beq.s   .m_cap
        cmp.b   #2,d0
        beq.s   .m_fen
        cmp.b   #1,d0
        beq.s   .m_herc
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d0
        lea     fs2_mara_mesh,a3
        bra.s   .m_go
.m_herc:lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d0
        lea     fs2_hercules_mesh,a3
        bra.s   .m_go
.m_fen: lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d0
        lea     fs2_fenris_mesh,a3
        bra.s   .m_go
.m_cap: lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d0
        lea     fs2_capital_mesh,a3
        bra.s   .m_go
.m_nep: lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d0
        lea     fs2_nephilim_mesh,a3
        bra.s   .m_go
.m_dei: lea     fs2_deimos_verts,a0
        move.w  #fs2_deimos_vert_count,d0
        lea     fs2_deimos_mesh,a3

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

        ; Poswiata dysz silnikow (Thruster Glow: blekitna dla GTVA, ognista dla Shivan!)
        lea     fs2_proj_verts,a1
        move.w  (a1),d3                 ; sx rufy
        move.w  2(a1),d4                ; sy rufy
        move.w  4(a1),d5                ; sz
        cmp.w   #90,d5
        ble.s   .no_thg
        cmp.w   #1200,d5
        bge.s   .no_thg
        cmp.w   #26,d3
        blt.s   .no_thg
        cmp.w   #294,d3
        bgt.s   .no_thg
        cmp.w   #20,d4
        blt.s   .no_thg
        cmp.w   #188,d4
        bgt.s   .no_thg
        lea     chunky_buf,a0
        mulu.w  #320,d4
        add.w   d3,d4
        move.b  #158,d0                 ; blekit jonowy GTVA
        cmp.b   #1,29(a4)
        bne.s   .thg_c
        move.b  #188,d0                 ; ognisty pomarancz Shivan
.thg_c: move.b  #255,(a0,d4.l)
        move.b  d0,-1(a0,d4.l)
        move.b  d0,1(a0,d4.l)
        move.b  d0,-320(a0,d4.l)
        move.b  d0,320(a0,d4.l)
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
        move.w  d0,fs2_tgt_dist
        bsr.w   fs2_draw_target_and_lead

.sh_nx: lea     FS2_SHIP_SIZE(a4),a4
        dbf     d7,.sh_lp

        bsr.w   fs2_update_and_draw_bolts
        bsr.w   fs2_draw_explosion_3d
        bsr.w   fs2_draw_subspace_vortex
        bsr.w   fs2_mission_director
        movem.l (sp)+,d0-d7/a0-a5
        rts


; ============================================================================
; Auto-namierzanie najblizszego zywego wroga (FACTION == 1) w przestrzeni 3D
; ============================================================================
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
        ; Ustaw dziob statku (18(a4) = YAW 0..255) zgodnie z wektorem lotu (vx=12(a4), vz=16(a4))!
        move.w  12(a4),d0               ; vx
        move.w  16(a4),d1               ; vz
        moveq   #0,d2                   ; bazowy kat
        tst.w   d1
        bge.s   .z_pos
        move.w  #128,d2                 ; lot w strone -Z (180 st.)
        neg.w   d1
        neg.w   d0
.z_pos: cmp.w   #4,d1
        bge.s   .z_ok
        moveq   #4,d1
.z_ok:  ext.l   d0
        asl.l   #5,d0                   ; vx * 32
        divs.w  d1,d0                   ; przyblizony kat (-64..+64)
        cmp.w   #64,d0
        ble.s   .y_hi
        moveq   #64,d0
.y_hi:  cmp.w   #-64,d0
        bge.s   .y_lo
        moveq   #-64,d0
.y_lo:  add.w   d2,d0
        and.w   #255,d0
        move.w  d0,18(a4)               ; dziob skierowany w kierunku lotu!

        ; Lekki przechył skrzydel (ROLL 22(a4)) proporcjonalny do predkosci bocznej vx
        move.w  12(a4),d0
        neg.w   d0
        asr.w   #1,d0
        and.w   #255,d0
        move.w  d0,22(a4)
        move.w  30(a4),d0

        ; Wektor od statku do gracza (w jednostkach >>14)
        move.l  cam_x,d1
        sub.l   (a4),d1
        asr.l   #8,d1
        asr.l   #6,d1                   ; dx
        move.l  cam_y,d2
        sub.l   4(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2                   ; dy
        move.l  cam_z,d3
        sub.l   8(a4),d3
        asr.l   #8,d3
        asr.l   #6,d3                   ; dz

        ; Dystans 3D |dx| + |dy| + |dz|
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
.az:    add.w   d0,d6                   ; dist3d

        ; Autentyczne AI walki mysliwskiej FreeSpace 2 (Attack Run -> Break-off -> Re-engage):
        ; Utrzymuje mysliwce w strefie bojowej przed graczem (780..1550) bez karuzeli wokol kabiny!
        move.w  30(a4),d0
        lsr.w   #6,d0                   ; faza manewru zmieniajaca sie plynnie co ~1.3 sekundy
        add.w   d7,d0
        and.w   #3,d0

        ; Bazowy wektor bocznego uniku (d4, d5) o umiarkowanej predkosci
        move.w  d3,d4
        asr.w   #5,d4
        move.w  d1,d5
        neg.w   d5
        asr.w   #5,d5
        btst    #1,d7
        beq.s   .ai_p0
        neg.w   d4
        neg.w   d5

.ai_p0: ; Zbyt blisko (< 780): wykonaj klasyczny odskok (Break-Off) od dziobu gracza
        cmp.w   #780,d6
        bge.s   .ai_mid
        neg.w   d1
        neg.w   d2
        neg.w   d3
        asr.w   #4,d1
        asr.w   #4,d2
        asr.w   #4,d3
        add.w   d4,d1
        add.w   d5,d3
        bra.s   .ai_cap

.ai_mid:; Strefa walki (780..1450): stabilny lot manewrowy z lekkim wirażem (latwy do poscigu!)
        cmp.w   #1450,d6
        bgt.s   .ai_far
        move.w  d4,d1
        asr.w   #1,d1
        move.w  d5,d3
        asr.w   #1,d3
        ; Lagodna zmiana wysokosci Y w zaleznosci od fazy
        moveq   #2,d2
        btst    #0,d0
        beq.s   .ai_cap
        neg.w   d2
        bra.s   .ai_cap

.ai_far:; Daleko (> 1450): nawrot i podejscie do ataku (Attack Run)
        asr.w   #5,d1
        asr.w   #5,d2
        asr.w   #5,d3
        add.w   d4,d1
        add.w   d5,d3

.ai_cap:; Ogranicz predkosc mysliwcow do plynnego tempa dogfightu (-18..+18)
        cmp.w   #18,d1
        ble.s   .ac_x1
        moveq   #18,d1
.ac_x1: cmp.w   #-18,d1
        bge.s   .ac_x2
        moveq   #-18,d1
.ac_x2: cmp.w   #18,d3
        ble.s   .ac_z1
        moveq   #18,d3
.ac_z1: cmp.w   #-18,d3
        bge.s   .clamp_v
        moveq   #-18,d3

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

        ; Ostrzal Shivan co ~1.3s z widocznymi wiazkami
        cmp.b   #1,29(a4)
        bne.s   .ai_dn
        move.w  30(a4),d0
        and.w   #63,d0
        cmp.w   #20,d0
        bne.s   .ai_dn
        bsr.w   fs2_spawn_enemy_bolt
.ai_dn: rts

fs2_spawn_player_bolts:
        movem.l d0-d6/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1               ; domyslny kierunek przodu X
        move.w  14(a0),d4               ; domyslny kierunek przodu Y
        move.w  16(a0),d2               ; domyslny kierunek przodu Z
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2

        ; Jesli namierzony wrog zyje i jest przed dziobem (rz > 120), skieruj wiazki prosto w niego
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a1
        adda.w  d0,a1
        tst.w   24(a1)
        ble.s   .aim_ok
        cmp.b   #1,29(a1)
        bne.s   .aim_ok

        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx
        move.l  4(a1),d3
        sub.l   cam_y,d3
        asr.l   #8,d3
        asr.l   #6,d3                   ; dy
        move.l  8(a1),d5
        sub.l   cam_z,d5
        asr.l   #8,d5
        asr.l   #6,d5                   ; dz

        move.w  d0,-(sp)
        move.w  d3,-(sp)
        move.w  d5,-(sp)
        muls.w  12(a0),d0
        muls.w  14(a0),d3
        add.l   d3,d0
        muls.w  16(a0),d5
        add.l   d5,d0
        asr.l   #8,d0                   ; rz
        move.w  (sp)+,d5
        move.w  (sp)+,d3
        cmp.w   #120,d0
        bge.s   .aim_tgt
        addq.l  #2,sp
        bra.s   .aim_ok

.aim_tgt:
        move.w  d0,-(sp)
        move.w  d3,d4
        ext.l   d4
        asl.l   #7,d4
        divs.w  (sp),d4
        move.w  d5,d2
        ext.l   d2
        asl.l   #7,d2
        divs.w  (sp),d2
        move.w  2(sp),d1
        ext.l   d1
        asl.l   #7,d1
        divs.w  (sp)+,d1
        addq.l  #2,sp

.aim_ok:
        ; Wektor prawego skrzydla bezposrednio z 1. wiersza macierzy kamery (m00, m01, m02)
        lea     cam_m00,a0
        move.w  (a0),d3                 ; right X
        asr.w   #4,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3                   ; wing_dx (16.16)

        move.w  2(a0),d5                ; right Y
        asr.w   #4,d5
        ext.l   d5
        asl.l   #8,d5
        asl.l   #6,d5                   ; wing_dy (16.16)

        move.w  4(a0),d6                ; right Z
        asr.w   #4,d6
        ext.l   d6
        asl.l   #8,d6
        asl.l   #6,d6                   ; wing_dz (16.16)

        ; Lewy laser (-wing)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb1:   tst.w   18(a1)
        ble.s   .ok1
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb1
        bra.w   .sb_dn
.ok1:   move.l  cam_x,(a1)
        sub.l   d3,(a1)
        move.l  cam_y,4(a1)
        sub.l   d5,4(a1)
        add.l   #18<<16,4(a1)
        move.l  cam_z,8(a1)
        sub.l   d6,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #55,18(a1)
        clr.b   20(a1)

        ; Prawy laser (+wing)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb2:   tst.w   18(a1)
        ble.s   .ok2
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb2
        bra.w   .sb_dn
.ok2:   move.l  cam_x,(a1)
        add.l   d3,(a1)
        move.l  cam_y,4(a1)
        add.l   d5,4(a1)
        add.l   #18<<16,4(a1)
        move.l  cam_z,8(a1)
        add.l   d6,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #55,18(a1)
        clr.b   20(a1)
.sb_dn: movem.l (sp)+,d0-d6/a0-a1
        rts

fs2_spawn_missile:
        movem.l d0-d5/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1
        move.w  14(a0),d4
        move.w  16(a0),d2
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2

        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d3
.ms_lp: tst.w   18(a1)
        ble.s   .ms_ok
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d3,.ms_lp
        bra.s   .ms_dn

.ms_ok: move.l  cam_x,(a1)
        move.l  cam_y,4(a1)
        add.l   #6<<16,4(a1)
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
        bra.s   .eb_dn

.eb_ok: move.l  (a4),(a1)
        move.l  4(a4),4(a1)
        move.l  8(a4),8(a1)
        move.l  cam_x,d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #3,d0
        move.w  d0,12(a1)
        move.l  cam_y,d1
        sub.l   4(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        asr.w   #3,d1
        move.w  d1,14(a1)
        move.l  cam_z,d2
        sub.l   8(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        asr.w   #3,d2
        move.w  d2,16(a1)
        move.w  #50,18(a1)
        move.b  #1,20(a1)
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
        asl.l   #6,d0
        add.l   d0,(a1)
        move.w  14(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,4(a1)
        move.w  16(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,8(a1)

        cmp.b   #1,20(a1)
        beq.w   .chk_hit_pl

        lea     fs2_ships,a2
        moveq   #FS2_MAX_SHIPS-1,d6
.ht_lp: tst.w   24(a2)
        ble.w   .ht_nx
        cmp.b   #1,29(a2)
        bne.w   .ht_nx
        move.l  (a1),d0
        sub.l   (a2),d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .dxp
        neg.w   d0
.dxp:   cmp.w   #320,d0
        bgt.w   .ht_nx
        move.l  4(a1),d1
        sub.l   4(a2),d1
        asr.l   #8,d1
        asr.l   #6,d1
        bpl.s   .dyp
        neg.w   d1
.dyp:   cmp.w   #320,d1
        bgt.w   .ht_nx
        move.l  8(a1),d2
        sub.l   8(a2),d2
        asr.l   #8,d2
        asr.l   #6,d2
        bpl.s   .dzp
        neg.w   d2
.dzp:   cmp.w   #320,d2
        bgt.w   .ht_nx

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
        move.w  #12,fs2_boom_timer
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
        bra.s   .proj_bolt

.chk_hit_pl:
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        bpl.s   .pxp
        neg.w   d0
.pxp:   cmp.w   #110,d0
        bgt.s   .proj_bolt
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        bpl.s   .pzp
        neg.w   d2
.pzp:   cmp.w   #110,d2
        bgt.s   .proj_bolt
        clr.w   18(a1)
        subq.w  #8,player_shield
        bpl.w   .bl_nx
        clr.w   player_shield
        subq.w  #8,player_hull
        bpl.w   .bl_nx
        move.w  #100,player_hull
        move.w  #100,player_shield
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
        cmp.w   #44,d5
        blt.w   .bl_nx                  ; glowa za kamera -> nie rysuj
        move.w  d3,fs2_cam_x1
        move.w  d4,fs2_cam_y1
        move.w  d5,fs2_cam_z1

        ; Ogon pocisku w przestrzeni swiata (pos - vel) -> uklad kamery (rx2, ry2, rz2)
        move.w  12(a1),d6
        move.w  14(a1),d3
        move.w  16(a1),d4
        cmp.b   #2,20(a1)
        beq.s   .t_len
        asr.w   #1,d6
        asr.w   #1,d3
        asr.w   #1,d4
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

        ; Przytnij ogon 3D do plaszczyzny bliskiej z_near = 44 (eliminuje linie na lewej krawedzi!)
        cmp.w   #44,d5
        bge.s   .t_ok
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
        divs.w  d5,d3
        add.w   #160,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d5,d4
        add.w   #116,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx2
        move.w  d4,fs2_by2

        ; Rzutuj glowe (fs2_cam_x1, fs2_cam_y1, fs2_cam_z1) -> fs2_bx1, fs2_by1
        move.w  fs2_cam_x1,d3
        ext.l   d3
        asl.l   #8,d3
        divs.w  fs2_cam_z1,d3
        add.w   #160,d3
        move.w  fs2_cam_y1,d4
        ext.l   d4
        asl.l   #8,d4
        divs.w  fs2_cam_z1,d4
        add.w   #116,d4
        bsr.w   .clamp_scr
        move.w  d3,fs2_bx1
        move.w  d4,fs2_by1

                ; Rysuj ciagla, lita wiazke plazmowa (algorytm Bresenhama - zero przerw i kropek!)
        lea     chunky_buf,a0
        move.b  #159,d2                 ; Cyjanowy laser Subach HL-7
        tst.b   20(a1)
        beq.s   .sc_ok
        move.b  #190,d2                 ; Czerwony laser Shivan
        cmp.b   #2,20(a1)
        bne.s   .sc_ok
        move.b  #188,d2                 ; Ognista rakieta MX-50

.sc_ok: move.w  d7,-(sp)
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
        move.w  #320,d6                 ; sy = +320 bajtow
        sub.w   d1,d4                   ; d4 = y1 - y0
        bge.s   .dy_ok
        neg.w   d4
        move.w  #-320,d6                ; sy = -320 bajtow
.dy_ok: neg.w   d4                      ; d4 = -abs(dy)

        ; Oblicz startowy offset w chunky_buf: a2 = a0 + y0*320 + x0
        mulu.w  #320,d1
        add.w   d0,d1
        lea     (a0,d1.l),a2

        ; Licznik krokow max(dx, -dy) ograniczony do 180 px (bezpieczenstwo)
        move.w  d3,d7
        move.w  d4,d0
        neg.w   d0
        cmp.w   d0,d7
        bge.s   .cnt_ok
        move.w  d0,d7
.cnt_ok:cmp.w   #180,d7
        ble.s   .cnt_c
        move.w  #180,d7
.cnt_c: move.w  d3,d0
        add.w   d4,d0                   ; err = dx + (-dy)

.br_lp: move.b  d2,(a2)
        move.b  d2,1(a2)
        move.b  #255,320(a2)            ; jasny rdzen wiazki
        cmp.b   #2,20(a1)
        bne.s   .br_st
        move.b  #190,-1(a2)             ; grubsza smuga spalinowa dla rakiety MX-50
        move.b  #190,2(a2)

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
.cx1:   cmp.w   #303,d3
        ble.s   .cx2
        move.w  #303,d3
.cx2:   cmp.w   #12,d4
        bge.s   .cy1
        move.w  #12,d4
.cy1:   cmp.w   #188,d4
        ble.s   .cy2
        move.w  #188,d4
.cy2:   rts

.bl_nx: lea     FS2_BOLT_SIZE(a1),a1
        dbf     d7,.bl_lp
        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_draw_target_and_lead:
        movem.l d0-d7/a0-a4,-(sp)
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a4
        adda.w  d0,a4
        tst.w   24(a4)
        ble.w   .tl_pop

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
        cmp.w   #56,d5
        ble.w   .tl_pop

        cmp.w   #34,d3
        blt.w   .tl_lead
        cmp.w   #286,d3
        bgt.w   .tl_lead
        cmp.w   #28,d4
        blt.w   .tl_lead
        cmp.w   #174,d4
        bgt.w   .tl_lead

        lea     chunky_buf,a0
        move.w  d3,d0
        move.w  d4,d1
        sub.w   #16,d0
        sub.w   #12,d1
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  #255,(a0,d1.l)
        move.b  #255,1(a0,d1.l)
        move.b  #255,2(a0,d1.l)
        move.b  #255,3(a0,d1.l)
        move.b  #255,320(a0,d1.l)
        move.b  #255,640(a0,d1.l)
        move.b  #255,960(a0,d1.l)
        move.b  #255,29(a0,d1.l)
        move.b  #255,30(a0,d1.l)
        move.b  #255,31(a0,d1.l)
        move.b  #255,32(a0,d1.l)
        move.b  #255,352(a0,d1.l)
        move.b  #255,672(a0,d1.l)
        move.b  #255,992(a0,d1.l)
        add.l   #24*320,d1
        move.b  #255,(a0,d1.l)
        move.b  #255,1(a0,d1.l)
        move.b  #255,2(a0,d1.l)
        move.b  #255,3(a0,d1.l)
        move.b  #255,-320(a0,d1.l)
        move.b  #255,-640(a0,d1.l)
        move.b  #255,-960(a0,d1.l)
        move.b  #255,29(a0,d1.l)
        move.b  #255,30(a0,d1.l)
        move.b  #255,31(a0,d1.l)
        move.b  #255,32(a0,d1.l)
        move.b  #255,-288(a0,d1.l)
        move.b  #255,-608(a0,d1.l)
        move.b  #255,-928(a0,d1.l)

        move.b  fs2_tgt_subsys,d0
        beq.s   .tl_lead
        cmp.b   #1,d0
        bne.s   .sub_2
        sub.w   #10,d3
        bra.s   .sub_mk
.sub_2: cmp.b   #2,d0
        bne.s   .sub_3
        subq.w  #7,d4
        bra.s   .sub_mk
.sub_3: add.w   #10,d3
.sub_mk:lea     chunky_buf,a0
        move.w  d4,d1
        mulu.w  #320,d1
        add.w   d3,d1
        move.b  #190,(a0,d1.l)
        move.b  #255,-1(a0,d1.l)
        move.b  #255,1(a0,d1.l)
        move.b  #255,-320(a0,d1.l)
        move.b  #255,320(a0,d1.l)

.tl_lead:
        move.w  12(a4),d0
        asr.w   #1,d0
        add.w   d0,d3
        move.w  14(a4),d1
        asr.w   #1,d1
        sub.w   d1,d4
        cmp.w   #30,d3
        blt.s   .tl_pop
        cmp.w   #290,d3
        bgt.s   .tl_pop
        cmp.w   #26,d4
        blt.s   .tl_pop
        cmp.w   #178,d4
        bgt.s   .tl_pop

        lea     chunky_buf,a0
        mulu.w  #320,d4
        add.w   d3,d4
        move.b  #190,-2(a0,d4.l)
        move.b  #190,2(a0,d4.l)
        move.b  #190,-640(a0,d4.l)
        move.b  #190,640(a0,d4.l)
        move.b  #255,-321(a0,d4.l)
        move.b  #255,-319(a0,d4.l)
        move.b  #255,319(a0,d4.l)
        move.b  #255,321(a0,d4.l)

.tl_pop:movem.l (sp)+,d0-d7/a0-a4
        rts

fs2_draw_live_radar:
        movem.l d0-d7/a0-a2,-(sp)
        lea     fs2_ships,a1
        lea     chunky_buf,a2
        moveq   #FS2_MAX_SHIPS-1,d7
.rd_lp: tst.w   24(a1)
        ble.w   .rd_nx

        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2

        lea     sin_tab,a0
        move.w  cam_yaw,d3
        and.w   #255,d3
        add.w   d3,d3
        move.w  (a0,d3.w),d4
        add.w   #128,d3
        and.w   #510,d3
        move.w  (a0,d3.w),d5

        move.w  d0,d6
        muls.w  d5,d6
        move.w  d2,d3
        muls.w  d4,d3
        sub.l   d3,d6
        asr.l   #8,d6

        muls.w  d4,d0
        muls.w  d5,d2
        add.l   d0,d2
        asr.l   #8,d2

        asr.w   #4,d6
        asr.w   #4,d2
        cmp.w   #-42,d6
        bge.s   .rx1
        move.w  #-42,d6
.rx1:   cmp.w   #42,d6
        ble.s   .rx2
        move.w  #42,d6
.rx2:   cmp.w   #-20,d2
        bge.s   .rz1
        move.w  #-20,d2
.rz1:   cmp.w   #20,d2
        ble.s   .rz2
        move.w  #20,d2
.rz2:   add.w   #160,d6
        neg.w   d2
        add.w   #226,d2

        move.b  #190,d3
        tst.b   29(a1)
        bne.s   .rc_ok
        move.b  #158,d3
.rc_ok: mulu.w  #320,d2
        add.w   d6,d2
        move.b  d3,(a2,d2.l)
        move.b  d3,1(a2,d2.l)
        tst.w   d1
        bpl.s   .r_dn
        move.b  #255,-320(a2,d2.l)
        bra.s   .rd_nx
.r_dn:  move.b  #255,320(a2,d2.l)

.rd_nx: lea     FS2_SHIP_SIZE(a1),a1
        dbf     d7,.rd_lp
        movem.l (sp)+,d0-d7/a0-a2
        rts

        section fs2_data,data_p
        even
fs2_locked_idx: dc.w FS2_MAX_SHIPS-1
fs2_fire_cd:    dc.w 0
fs2_msl_cd:     dc.w 0
fs2_bx1:        dc.w 0
fs2_cam_x1:     dc.w 0
fs2_cam_y1:     dc.w 0
fs2_cam_z1:     dc.w 0
fs2_by1:        dc.w 0
fs2_bx2:        dc.w 0
fs2_by2:        dc.w 0
fs2_msg_id:     dc.w 1
fs2_msg_timer:  dc.w 180
fs2_kills:      dc.w 0
fs2_stage:      dc.w 0
fs2_tgt_hull:   dc.w 100
fs2_tgt_dist:   dc.w 520
fs2_tgt_type:   dc.b 0,0
fs2_boom_timer: dc.w 0
fs2_boom_x:     dc.l 0
fs2_boom_y:     dc.l 0
fs2_boom_z:     dc.l 0

fs2_ships:
        ; Statek 0: Shivan SF Mara #1 (Etap 1 - zwiadowca)
        dc.l    50<<16, 15<<16, 760<<16
        dc.w    0, 0, 0, 128, 0, 0, 90, 90
        dc.b    0, 1
        dc.w    0
        ; Statek 1: GTVA GTC Fenris (sojuszniczy krazownik do obrony)
        dc.l    -1150<<16, -240<<16, 2500<<16
        dc.w    4, 0, -2, 64, 0, 0, 600, 600
        dc.b    2, 0
        dc.w    0
        ; Statek 2: Shivan SF Mara #2 (Etap 1 - drugi zwiadowca)
        dc.l    380<<16, 110<<16, 940<<16
        dc.w    0, 0, 0, 140, 0, 0, 90, 90
        dc.b    0, 1
        dc.w    0
        ; Statek 3: GTVA GTF Hercules (skrzydlowy Alpha 2)
        dc.l    -320<<16, 95<<16, 640<<16
        dc.w    0, 0, 0, 16, 0, 0, 150, 150
        dc.b    1, 0
        dc.w    0
        ; Statek 4: Shivan SD Lucifer (HP=0 na starcie -> wskakuje z nadprzestrzeni w Etapie 2!)
        dc.l    680<<16, -120<<16, 1850<<16
        dc.w    0, 0, 0, 192, 0, 0, 0, 220
        dc.b    3, 1
        dc.w    0
        dcb.b   3*FS2_SHIP_SIZE,0

fs2_star_seed:
        dc.w    374,84
        dc.b    255,0
        dc.w    340,196
        dc.b    158,1
        dc.w    368,157
        dc.b    146,2
        dc.w    400,104
        dc.b    255,0
        dc.w    373,55
        dc.b    158,1
        dc.w    435,204
        dc.b    146,2
        dc.w    66,178
        dc.b    255,0
        dc.w    413,206
        dc.b    158,1
        dc.w    318,9
        dc.b    146,2
        dc.w    361,60
        dc.b    255,0
        dc.w    471,126
        dc.b    158,1
        dc.w    175,160
        dc.b    146,2
        dc.w    468,135
        dc.b    255,0
        dc.w    205,34
        dc.b    158,1
        dc.w    44,36
        dc.b    146,2
        dc.w    417,27
        dc.b    255,0
        dc.w    17,100
        dc.b    158,1
        dc.w    201,53
        dc.b    146,2
        dc.w    291,100
        dc.b    255,0
        dc.w    463,160
        dc.b    158,1
        dc.w    12,170
        dc.b    146,2
        dc.w    442,117
        dc.b    255,0
        dc.w    46,157
        dc.b    158,1
        dc.w    218,92
        dc.b    146,2
        dc.w    189,25
        dc.b    255,0
        dc.w    506,233
        dc.b    158,1
        dc.w    25,249
        dc.b    146,2
        dc.w    361,131
        dc.b    255,0
        dc.w    268,34
        dc.b    158,1
        dc.w    133,30
        dc.b    146,2
        dc.w    174,161
        dc.b    255,0
        dc.w    80,98
        dc.b    158,1
        dc.w    450,129
        dc.b    146,2
        dc.w    54,76
        dc.b    255,0
        dc.w    437,178
        dc.b    158,1
        dc.w    43,220
        dc.b    146,2
        dc.w    294,79
        dc.b    255,0
        dc.w    57,236
        dc.b    158,1
        dc.w    355,194
        dc.b    146,2
        dc.w    70,106
        dc.b    255,0
        dc.w    360,134
        dc.b    158,1
        dc.w    218,98
        dc.b    146,2
        dc.w    139,247
        dc.b    255,0
        dc.w    401,219
        dc.b    158,1
        dc.w    258,81
        dc.b    146,2
        dc.w    226,170
        dc.b    255,0
        dc.w    402,99
        dc.b    158,1
        dc.w    427,81
        dc.b    146,2
        dc.w    480,164
        dc.b    255,0
        dc.w    40,15
        dc.b    158,1
        dc.w    196,223
        dc.b    146,2
        dc.w    314,161
        dc.b    255,0
        dc.w    412,183
        dc.b    158,1
        dc.w    230,156
        dc.b    146,2
        dc.w    450,194
        dc.b    255,0
        dc.w    389,73
        dc.b    158,1
        dc.w    282,121
        dc.b    146,2
        dc.w    394,43
        dc.b    255,0
        dc.w    471,1
        dc.b    158,1
        dc.w    350,43
        dc.b    146,2
        dc.w    281,251
        dc.b    255,0
        dc.w    398,71
        dc.b    158,1
        dc.w    38,193
        dc.b    146,2
        dc.w    200,227
        dc.b    255,0
        dc.w    116,124
        dc.b    158,1
        dc.w    308,26
        dc.b    146,2
        dc.w    503,108
        dc.b    255,0
        dc.w    364,168
        dc.b    158,1
        dc.w    283,52
        dc.b    146,2
        dc.w    156,22
        dc.b    255,0
        dc.w    508,151
        dc.b    158,1
        dc.w    16,76
        dc.b    146,2
        dc.w    151,238
        dc.b    255,0
        dc.w    82,250
        dc.b    158,1
        dc.w    468,10
        dc.b    146,2
        dc.w    179,98
        dc.b    255,0
        dc.w    166,121
        dc.b    158,1
        dc.w    228,21
        dc.b    146,2
        dc.w    451,236
        dc.b    255,0
        dc.w    415,157
        dc.b    158,1
        dc.w    320,12
        dc.b    146,2
        dc.w    436,180
        dc.b    255,0
        dc.w    104,86
        dc.b    158,1
        dc.w    83,7
        dc.b    146,2
        dc.w    306,99
        dc.b    255,0
        dc.w    160,100
        dc.b    158,1
        dc.w    109,40
        dc.b    146,2
        dc.w    163,207
        dc.b    255,0
        dc.w    251,30
        dc.b    158,1
        dc.w    440,116
        dc.b    146,2
        dc.w    425,168
        dc.b    255,0
        dc.w    472,242
        dc.b    158,1
        dc.w    198,37
        dc.b    146,2
        dc.w    75,34
        dc.b    255,0
        dc.w    139,184
        dc.b    158,1
        dc.w    279,193
        dc.b    146,2
        dc.w    28,0
        dc.b    255,0
        dc.w    250,30
        dc.b    158,1
        dc.w    117,203
        dc.b    146,2
        dc.w    285,146
        dc.b    255,0
        dc.w    159,3
        dc.b    158,1
        dc.w    424,153
        dc.b    146,2
        dc.w    497,190
        dc.b    255,0
        dc.w    39,165
        dc.b    158,1
        dc.w    13,28
        dc.b    146,2
        dc.w    91,27
        dc.b    255,0
        dc.w    383,223
        dc.b    158,1
        dc.w    431,203
        dc.b    146,2
        dc.w    484,88
        dc.b    255,0
        dc.w    12,254
        dc.b    158,1
        dc.w    188,97
        dc.b    146,2
        dc.w    75,217
        dc.b    255,0
        dc.w    193,45
        dc.b    158,1
        dc.w    161,213
        dc.b    146,2
        dc.w    227,41
        dc.b    255,0
        dc.w    228,95
        dc.b    158,1
        dc.w    447,10
        dc.b    146,2
        dc.w    435,156
        dc.b    255,0
        dc.w    106,164
        dc.b    158,1
        dc.w    288,26
        dc.b    146,2
        dc.w    502,187
        dc.b    255,0
        dc.w    333,12
        dc.b    158,1
        dc.w    369,169
        dc.b    146,2
        dc.w    221,52
        dc.b    255,0
        dc.w    27,31
        dc.b    158,1
        dc.w    411,203
        dc.b    146,2
        dc.w    39,204
        dc.b    255,0
        dc.w    0,20
        dc.b    158,1
        section fs2_bss,bss_p
        even
fs2_proj_verts: ds.w 2048
        section fs2_data,data_p
        even
fs2_bolts:      ds.b FS2_MAX_BOLTS*FS2_BOLT_SIZE

        section code,code
fs2_draw_explosion_3d:
        bsr.w   fs2_draw_capital_beams_3d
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
        add.w   #160,d3                 ; d3 = cx
        ext.l   d4
        asl.l   #8,d4
        divs.w  d0,d4
        add.w   #116,d4                 ; d4 = cy

        cmp.w   #34,d3
        blt.w   .bm_pop
        cmp.w   #286,d3
        bgt.w   .bm_pop
        cmp.w   #58,d4
        blt.w   .bm_pop
        cmp.w   #174,d4
        bgt.w   .bm_pop

        ; Gorace biale jadro kuli ognia
        lea     chunky_buf,a0
        move.w  d4,d0
        mulu.w  #320,d0
        add.w   d3,d0
        move.b  #255,(a0,d0.l)
        move.b  #255,-1(a0,d0.l)
        move.b  #255,1(a0,d0.l)
        move.b  #255,-320(a0,d0.l)
        move.b  #255,320(a0,d0.l)
        move.b  #190,-321(a0,d0.l)
        move.b  #190,-319(a0,d0.l)
        move.b  #190,319(a0,d0.l)
        move.b  #190,321(a0,d0.l)

        ; Rozszerzajacy sie pierscien fali uderzeniowej (Shockwave Ring - 16 punktow)
        move.w  #15,d5
        sub.w   fs2_boom_timer,d5       ; d5 = 1..14
        asl.w   #1,d5                   ; promien 2..28 px
        lea     sin_tab_1024,a1
        moveq   #15,d7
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
        cmp.w   #294,d1
        bgt.s   .sw_nx
        cmp.w   #54,d2
        blt.s   .sw_nx
        cmp.w   #180,d2
        bgt.s   .sw_nx

        mulu.w  #320,d2
        add.w   d1,d2
        move.b  #190,(a0,d2.l)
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

        ; 1. GTC Fenris (slot 1) -> strzela niebieska wiazka GTVA w aktywnego wroga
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
        move.b  #159,d7                 ; kolor cyjanowy GTVA
        bsr.w   fs2_render_beam_segment

.chk_sh_bm:
        ; 2. SD Lucifer (slot 4) -> strzela czerwona wiazka Shivan w GTC Fenris
        lea     4*FS2_SHIP_SIZE(a1),a0
        tst.w   24(a0)
        ble.s   .cbm_pop
        lea     1*FS2_SHIP_SIZE(a1),a2
        tst.w   24(a2)
        ble.s   .cbm_pop
        move.b  #190,d7                 ; kolor karmazynowy Shivan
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
        cmp.w   #294,d2
        bgt.s   .rbs_nx
        cmp.w   #54,d5
        blt.s   .rbs_nx
        cmp.w   #180,d5
        bgt.s   .rbs_nx

        mulu.w  #320,d5
        add.w   d2,d5
        move.b  #255,(a3,d5.l)
        move.b  d7,-1(a3,d5.l)
        move.b  d7,1(a3,d5.l)
        move.b  d7,-320(a3,d5.l)
        move.b  d7,320(a3,d5.l)
        ; Rozblysk na wylocie dziala (d6=63) i na tarczy celu (d6=0)
        tst.w   d6
        beq.s   .rbs_fl
        cmp.w   #63,d6
        bne.s   .rbs_nx
.rbs_fl:move.b  #255,-321(a3,d5.l)
        move.b  #255,-319(a3,d5.l)
        move.b  #255,319(a3,d5.l)
        move.b  #255,321(a3,d5.l)
        move.b  d7,-640(a3,d5.l)
        move.b  d7,640(a3,d5.l)
.rbs_nx:dbf     d6,.rbs_lp
.rbs_dn:movem.l (sp)+,d0-d6/a0-a3
        rts

; Pomocnicza projekcja 3D (d0,d1,d2) -> ekran (d3,d4), d5 = Z (>56 widoczne)
fs2_project_pt_3d:
        lea     cam_m00,a3
        move.w  d0,d3
        muls.w  (a3),d3
        move.w  d1,d4
        muls.w  2(a3),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a3),d4
        add.l   d4,d3
        asr.l   #8,d3

        move.w  d0,d4
        muls.w  6(a3),d4
        move.w  d1,d5
        muls.w  8(a3),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a3),d5
        add.l   d5,d4
        asr.l   #8,d4

        muls.w  12(a3),d0
        muls.w  14(a3),d1
        add.l   d1,d0
        muls.w  16(a3),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  d0,d5
        cmp.w   #56,d5
        ble.s   .pp_dn

        ext.l   d3
        asl.l   #8,d3
        divs.w  d5,d3
        add.w   #160,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d5,d4
        add.w   #116,d4
.pp_dn: rts

; ============================================================================
; INICJALIZACJA ESKADR I JEDNOSTEK DLA WYBRANEJ MISJI KAMPANII (0, 1, 2)
; ============================================================================
fs2_init_campaign_mission:
        movem.l d0-d1/a0,-(sp)
        clr.w   fs2_kills
        clr.w   fs2_stage
        move.w  #100,player_shield
        move.w  #1,fs2_msg_id
        move.w  #180,fs2_msg_timer
        clr.w   user_yaw
        clr.w   user_pitch
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z

        ; Wyzeruj wszystkie 8 slotow statkow
        lea     fs2_ships,a0
        move.w  #(8*FS2_SHIP_SIZE/2)-1,d0
.ic_cl: clr.w   (a0)+
        dbf     d0,.ic_cl

        lea     fs2_ships,a0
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

        ; --- MISJA 0 (SM1-01): SEKTOR CAPELLA ---
        ; Slot 0: Shivan SF Mara #1
        move.l  #50<<16,(a0)
        move.l  #15<<16,4(a0)
        move.l  #760<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #90,24(a0)
        move.w  #90,26(a0)
        move.b  #0,28(a0)
        move.b  #1,29(a0)

        ; Slot 1: GTVA GTC Fenris (eskorta)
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

        ; Slot 3: GTVA GTF Hercules (Alpha 2)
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
        ; --- MISJA 2 (SM1-03): SZTURM NA FLOTE (3 MYSLIWCE -> 2 NISZCZYCIELE LUCIFER) ---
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

        ; Slot 6: Korweta uderzeniowa GTVA GTCv Deimos (type_id=5) wspierajaca Fenrisa
        lea     6*FS2_SHIP_SIZE(a0),a1
        move.l  #1580<<16,(a1)
        move.l  #-360<<16,4(a1)
        move.l  #3100<<16,8(a1)
        move.w  #240,18(a1)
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
        move.w  #240,18(a1)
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
        move.w  #240,18(a1)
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
        ; --- MISJA 5 (SM1-06): FINALOWA BITWA O BRAME CAPELLA ---
        move.l  #-280<<16,(a0)
        move.l  #-160<<16,4(a0)
        move.l  #1050<<16,8(a0)
        move.w  #128,18(a0)
        move.w  #155,24(a0)
        move.w  #155,26(a0)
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
        move.w  #155,24(a1)
        move.w  #155,26(a1)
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
        move.w  #240,18(a1)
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
; REZYSER MISJI KAMPANII (ETAP 0: MYSLIWCE -> ETAP 1: SKOK FLOTY SHIVAN)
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

        ; ETAP 0: Sprawdz czy wszystkie mysliwce Shivan (slot 0, 2, 7) zostaly zniszczone
        tst.w   24(a0)
        bgt.w   .md_dn
        tst.w   2*FS2_SHIP_SIZE+24(a0)
        bgt.w   .md_dn
        tst.w   7*FS2_SHIP_SIZE+24(a0)
        bgt.w   .md_dn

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
        jsr     fs2_play_voice_alert
        move.w  #90,fs2_vortex_timer
        move.l  (a0),fs2_vortex_x
        move.l  4(a0),fs2_vortex_y
        move.l  8(a0),fs2_vortex_z
        bsr.w   fs2_target_nearest_enemy
        bra.s   .md_dn

.chk_st1:
        cmp.w   #1,d0
        bne.s   .md_dn
        ; ETAP 1: Sprawdz czy wszystkie okrety liniowe Shivan (slot 4 i slot 5) zostaly zniszczone
        tst.w   4*FS2_SHIP_SIZE+24(a0)
        bgt.w   .md_dn
        tst.w   5*FS2_SHIP_SIZE+24(a0)
        bgt.w   .md_dn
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
        cmp.w   #26,d0
        blt.s   .vx_nx
        cmp.w   #294,d0
        bgt.s   .vx_nx
        move.w  d5,d1
        muls.w  d6,d1
        asr.l   #8,d1
        add.w   d4,d1
        cmp.w   #20,d1
        blt.s   .vx_nx
        cmp.w   #188,d1
        bgt.s   .vx_nx
        mulu.w  #320,d1
        add.w   d0,d1
        move.b  #158,(a0,d1.l)
        move.b  #255,1(a0,d1.l)
.vx_nx: add.w   #21,d2
        dbf     d7,.vx_lp

.vx_pop:movem.l (sp)+,d0-d7/a0-a2
.vx_dn: rts

fs2_vortex_timer:dc.w 0
fs2_vortex_x:    dc.l 0
fs2_vortex_y:    dc.l 0
fs2_vortex_z:    dc.l 0
        even
