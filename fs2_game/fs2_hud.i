        section code,code
fs2_draw_cockpit_hud:
        movem.l d0-d3/a0-a1,-(sp)
        move.l  #$80808080,d2
        ; 1. Lewy panel celu (wewnatrz ramki X=14..234 -> 220 px = 55 longwordow, Y=401..471 -> 71 linii)
        lea     chunky_buf+408*640+16,a0
        moveq   #65,d1
.hb1_y: moveq   #12,d0
        move.l  a0,a1
.hb1_x: move.l  d2,(a1)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        dbf     d0,.hb1_x
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        lea     640(a0),a0
        dbf     d1,.hb1_y

        ; 2. Srodkowy radar (wewnatrz ramki X=242..398 -> 156 px = 39 longwordow, Y=385..475 -> 91 linii)
        lea     chunky_buf+385*640+242,a0
        moveq   #90,d1
.hb2_y: moveq   #8,d0
        move.l  a0,a1
.hb2_x: move.l  d2,(a1)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        dbf     d0,.hb2_x
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        lea     640(a0),a0
        dbf     d1,.hb2_y

        ; 3. Prawy panel tarcz (wewnatrz ramki X=406..626 -> 220 px = 55 longwordow, Y=401..471 -> 71 linii)
        lea     chunky_buf+408*640+408,a0
        moveq   #65,d1
.hb3_y: moveq   #12,d0
        move.l  a0,a1
.hb3_x: move.l  d2,(a1)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        dbf     d0,.hb3_x
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        lea     640(a0),a0
        dbf     d1,.hb3_y
        movem.l (sp)+,d0-d3/a0-a1
        movem.l d0-d7/a0-a5,-(sp)
        clr.w   cam_ox
        clr.w   cam_oy
        move.w  #-150,cam_oz
        clr.w   cam_sin
        move.w  #256,cam_cos

        clr.l   $dff140
        clr.l   $dff144
        clr.l   $dff148
        clr.l   $dff14c
        move.w  #$0020,$dff096

        tst.b   in_title_menu
        bne.w   .hud_end

        lea     chunky_buf,a5


        ; --- Sterylnie czysta rama owiewki i 3 zamkniete panele MFD konsoli ---
        move.w  ship_bank,d6
        asr.w   #1,d6

        ; 1. Gorny lewy i prawy naroznik owiewki
        moveq   #0,d0
        move.w  #84,d1
        sub.w   d6,d1
        move.w  #112,d2
        moveq   #0,d3
        bsr.w   hud_draw_strut

        move.w  #527,d0
        moveq   #0,d1
        move.w  #639,d2
        move.w  #84,d3
        add.w   d6,d3
        bsr.w   hud_draw_strut

        ; 2. Lewy panel MFD (X=8..238, Y=412..476) - idealny prostokat!
        moveq   #8,d0
        move.w  #412,d1
        move.w  #230,d2
        moveq   #64,d3
        bsr.w   hud_draw_rect

        ; 3. Srodkowy panel radaru (X=246..394, Y=386..476) - idealny prostokat!
        move.w  #246,d0
        move.w  #386,d1
        move.w  #148,d2
        moveq   #90,d3
        bsr.w   hud_draw_rect

        ; 4. Prawy panel MFD (X=402..631, Y=412..476) - idealny prostokat!
        move.w  #402,d0
        move.w  #412,d1
        move.w  #229,d2
        moveq   #64,d3
        bsr.w   hud_draw_rect

        ; --- Przestrzenny wskaznik kierunku do celu poza ekranem (ukryj gdy cel jest na ekranie!) ---
        tst.b   fs2_tgt_onscreen
        bne.w   .no_off_ind
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a4
        adda.w  d0,a4
        tst.w   24(a4)
        ble.w   .no_off_ind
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
        lea     cam_m00,a3
        move.w  d0,d3
        muls.w  (a3),d3
        move.w  d1,d4
        muls.w  2(a3),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a3),d4
        add.l   d4,d3
        asr.l   #8,d3           ; d3 = X_cam
        move.w  d0,d4
        muls.w  6(a3),d4
        move.w  d1,d5
        muls.w  8(a3),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a3),d5
        add.l   d5,d4
        asr.l   #8,d4           ; d4 = Y_cam
        ; Rzutuj kierunek na obwod celownika (promien 96 px od (320, 240))
        asr.w   #3,d3
        asr.w   #3,d4
        neg.w   d4
        cmp.w   #-96,d3
        bge.s   .oi_x1
        move.w  #-96,d3
.oi_x1: cmp.w   #96,d3
        ble.s   .oi_x2
        move.w  #96,d3
.oi_x2: cmp.w   #-84,d4
        bge.s   .oi_y1
        move.w  #-84,d4
.oi_y1: cmp.w   #84,d4
        ble.s   .oi_y2
        move.w  #84,d4
.oi_y2: add.w   #320,d3
        add.w   #240,d4
        muls.w  #640,d4
        ext.l   d3
        add.l   d3,d4
        move.b  #190,(a5,d4.l)
        move.b  #255,-1(a5,d4.l)
        move.b  #255,1(a5,d4.l)
        move.b  #255,-640(a5,d4.l)
        move.b  #255,640(a5,d4.l)
.no_off_ind:

        ; 6. Celownik FreeSpace Open (320, 240)
        move.b  #62,d3
        tst.b   target_locked
        beq.s   .xh_c
        move.b  #190,d3
.xh_c:  move.l  a5,a0
        adda.l  #240*640+320,a0
        move.b  #255,(a0)
        move.b  d3,-16(a0)
        move.b  d3,-14(a0)
        move.b  d3,-12(a0)
        move.b  d3,12(a0)
        move.b  d3,14(a0)
        move.b  d3,16(a0)
        move.b  d3,-14*640(a0)
        move.b  d3,-11*640(a0)
        move.b  d3,11*640(a0)
        move.b  d3,14*640(a0)
        tst.w   hit_marker_timer
        ble.s   .no_hm
        subq.w  #1,hit_marker_timer
        move.b  #190,-6*640-6(a0)
        move.b  #190,-5*640-5(a0)
        move.b  #190,-6*640+6(a0)
        move.b  #190,-5*640+5(a0)
        move.b  #190,5*640-5(a0)
        move.b  #190,6*640-6(a0)
        move.b  #190,5*640+5(a0)
        move.b  #190,6*640+6(a0)
.no_hm:

        lea     hud_ady(pc),a1
        lea     hud_adx(pc),a2
        moveq   #12,d7
.alp:   move.w  (a1)+,d0
        move.w  (a2)+,d1
        muls.w  #640,d0
        lea     (a0,d0.l),a3
        neg.w   d1
        move.b  #60,(a3,d1.w)
        move.b  #62,1(a3,d1.w)
        neg.w   d1
        move.b  #62,-1(a3,d1.w)
        move.b  #60,(a3,d1.w)
        dbf     d7,.alp

        ; --- NOWOSC: Holoprojektor 3D namierzonego celu w lewym MFD (X=214, Y=434) ---
        movem.l d0-d7/a0-a4,-(sp)
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a4
        adda.w  d0,a4
        tst.w   24(a4)
        bgt.s   .hl_ok
        jsr     fs2_target_nearest_enemy
        bra.w   .holo_dn
.hl_ok:

        ; Ramka holoprojektora w lewym MFD
        move.l  a5,a0
        adda.l  #414*640+186,a0
        moveq   #42,d0
.hl_h:  move.b  #146,(a0,d0.w)
        move.b  #146,40*640(a0,d0.w)
        dbf     d0,.hl_h

        ; Wybierz siatke wierzcholkow namierzonego typu statku
        move.b  28(a4),d0
        cmp.b   #5,d0
        beq.s   .hl_dei
        cmp.b   #4,d0
        beq.s   .hl_nep
        cmp.b   #3,d0
        beq.s   .hl_cap
        cmp.b   #2,d0
        beq.s   .hl_fen
        cmp.b   #1,d0
        beq.s   .hl_mar
        lea     fs2_hercules_verts,a1
        move.w  #fs2_hercules_vert_count,d7
        bra.s   .hl_go
.hl_mar:lea     fs2_mara_verts,a1
        move.w  #fs2_mara_vert_count,d7
        bra.s   .hl_go
.hl_fen:lea     fs2_fenris_verts,a1
        move.w  #fs2_fenris_vert_count,d7
        bra.s   .hl_go
.hl_cap:lea     fs2_capital_verts,a1
        move.w  #fs2_capital_vert_count,d7
        bra.s   .hl_go
.hl_nep:lea     fs2_nephilim_verts,a1
        move.w  #fs2_nephilim_vert_count,d7
        bra.s   .hl_go
.hl_dei:lea     fs2_deimos_verts,a1
        move.w  #fs2_deimos_vert_count,d7
.hl_go:
        ; Ramka okienka podgladu celu w lewym MFD (X=170..240, Y=418..474)
        move.l  a5,a0
        adda.l  #416*640+166,a0
        moveq   #66,d0
.bx_h:  move.b  #58,(a0,d0.w)
        move.b  #58,56*640(a0,d0.w)
        dbf     d0,.bx_h
        moveq   #56,d0
        move.l  a0,a2
.bx_v:  move.b  #58,(a2)
        move.b  #58,66(a2)
        adda.w  #640,a2
        dbf     d0,.bx_v

        ; Pelny, cieniowany model 3D namierzonego wroga w okienku MFD (X=205, Y=446)
        movem.l a4-a5,-(sp)
        move.b  fs2_tgt_type,d0
        cmp.b   #5,d0
        beq.w   .m3_dei
        cmp.b   #4,d0
        beq.s   .m3_nep
        cmp.b   #1,d0
; Domyslnie Qahtadnan Raider
.m3_mar:lea     fs2_mara_verts,a0
        lea     fs2_mara_mesh,a3
        move.w  #fs2_mara_vert_count,d7
        move.w  #6200,d6
        bra.s   .m3_go
.m3_nep:lea     fs2_nephilim_verts,a0
        lea     fs2_nephilim_mesh,a3
        move.w  #fs2_nephilim_vert_count,d7
        move.w  #6800,d6
        bra.s   .m3_go
.m3_dei:lea     fs2_deimos_verts,a0
        lea     fs2_deimos_mesh,a3
        move.w  #fs2_deimos_vert_count,d7
        move.w  #8800,d6
.m3_go:
        ; Wyczysc tlo i Z-bufor dokladnie w prostokacie okienka MFD (X=171..239, Y=419..473)
        lea     chunky_buf+417*640+167,a0
        lea     zbuf_3d+417*1280+166*2,a1
        moveq   #54,d1
        move.l  #$7fff7fff,d2
.m3_zb: moveq   #15,d0
.m3_zc: clr.l   (a0)+
        move.l  d2,(a1)+
        move.l  d2,(a1)+
        dbf     d0,.m3_zc
        clr.b   (a0)+
        lea     640-65(a0),a0
        lea     1280-128(a1),a1
        dbf     d1,.m3_zb

        ; Tymczasowo wylacz kamere 3D gracza i zoom, zeby mini-model stal idealnie w ramce MFD!
        move.b  cam_3d_active,-(sp)
        move.w  user_zoom,-(sp)
        clr.b   cam_3d_active
        clr.w   user_zoom
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   cam_sin
        move.w  #256,cam_cos

        lea     sin_tab_1024,a0
        move.w  vbl_tick+2,d0
        lsl.w   #2,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1          ; sin(a)
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d2          ; cos(a)
        lea     rot_m00,a0
        move.w  d2,(a0)
        clr.w   2(a0)
        move.w  d1,4(a0)
        clr.w   6(a0)
        move.w  #256,8(a0)
        clr.w   10(a0)
        neg.w   d1
        move.w  d1,12(a0)
        clr.w   14(a0)
        move.w  d2,16(a0)

        ; Matematycznie dokladny srodek okienka MFD (X=205, Y=446) dla d6=6400 (20 * 320):
        move.w  #6400,d6
        move.w  #-1512,d4               ; sx = 320 + (-1512 * 512 / 6400) = 199 (srodek ramki 166..232)!
        move.w  #-2575,d5               ; sy = 240 - (-2575 * 512 / 6400) = 446!

        ; Przywroc wskaznik wierzcholkow przed transformacja
        move.b  fs2_tgt_type,d0
        cmp.b   #5,d0
        beq.s   .v_dei
        cmp.b   #4,d0
        beq.s   .v_nep
        lea     fs2_mara_verts,a0
        bra.s   .v_prj
.v_nep: lea     fs2_nephilim_verts,a0
        bra.s   .v_prj
.v_dei: lea     fs2_deimos_verts,a0
.v_prj: lea     v2_proj_buf,a1
        jsr     transform_and_project_verts
        move.l  a3,a0
        lea     v2_proj_buf,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        move.w  (sp)+,user_zoom
        move.b  (sp)+,cam_3d_active
        movem.l (sp)+,a4-a5
.holo_dn:
        movem.l (sp)+,d0-d7/a0-a4

        ; 6b. Zakrzywione luki taktyczne FreeSpace 2 po bokach celownika (Energia broni + Ciag)
        lea     hud_arc_offsets(pc),a1
        move.w  weapon_energy,d2
        cmp.w   #63,d2
        ble.s   .wa_ok
        moveq   #63,d2
.wa_ok: moveq   #63,d3
.wa_lp: move.b  (a1)+,d0
        ext.w   d0
        move.w  #208,d1
        add.w   d3,d1
        muls.w  #640,d1
        add.l   #244,d1
        sub.w   d0,d1
        move.b  #58,(a5,d1.l)
        cmp.w   d2,d3
        bge.s   .wa_nx
        move.b  #159,1(a5,d1.l)
        move.b  #159,2(a5,d1.l)
.wa_nx: dbf     d3,.wa_lp

        lea     hud_arc_offsets(pc),a1
        moveq   #0,d2
        move.b  ship_throttle,d2
        lsr.w   #1,d2
        cmp.w   #63,d2
        ble.s   .ta_ok
        moveq   #63,d2
.ta_ok: moveq   #63,d3
.ta_lp: move.b  (a1)+,d0
        ext.w   d0
        move.w  #208,d1
        add.w   d3,d1
        muls.w  #640,d1
        add.l   #396,d1
        add.w   d0,d1
        move.b  #58,(a5,d1.l)
        cmp.w   d2,d3
        bge.s   .ta_nx
        move.b  #62,-1(a5,d1.l)
        move.b  #62,-2(a5,d1.l)
.ta_nx: dbf     d3,.ta_lp

        ; 7. Okragly radar 3D z podwojna ramka na srodku konsoli (X=320, Y=436)
        move.l  a5,a0
        adda.l  #436*640+320,a0
        move.w  #-48,d0
.rax:   move.b  #58,(a0,d0.w)
        addq.w  #2,d0
        cmp.w   #48,d0
        ble.s   .rax
        move.w  #-36,d0
.ray:   move.w  d0,d1
        muls.w  #640,d1
        move.b  #58,(a0,d1.l)
        addq.w  #2,d0
        cmp.w   #36,d0
        ble.s   .ray

        lea     hud_rpts(pc),a1
        moveq   #23,d7
.rcp:   move.w  (a1)+,d0
        ext.l   d0
        move.w  (a1)+,d1
        muls.w  #640,d1
        add.l   d0,d1
        move.b  #62,(a0,d1.l)
        move.b  #62,1(a0,d1.l)
        move.b  #62,640(a0,d1.l)
        dbf     d7,.rcp

        ; 8. Teksty MFD (Lewy panel X=18..166 ->zero kolizji z oknem 3D celu!)
        moveq   #0,d0
        move.b  fs2_tgt_type,d0
        cmp.w   #5,d0
        ble.s   .tt_ok
        moveq   #1,d0
.tt_ok: lsl.w   #2,d0
        lea     hud_tgt_ptrs(pc),a0
        move.l  (a0,d0.w),a2
        move.l  a5,a3
        adda.l  #422*640+18,a3
        bsr.w   fs2_draw_mini_text

        moveq   #0,d0
        move.b  fs2_tgt_subsys,d0
        and.w   #3,d0
        lsl.w   #2,d0
        lea     hud_sub_ptrs(pc),a0
        move.l  (a0,d0.w),a2
        move.l  a5,a3
        adda.l  #436*640+18,a3
        bsr.w   fs2_draw_mini_text

        lea     hud_t_dst(pc),a2
        move.l  a5,a3
        adda.l  #450*640+18,a3
        bsr.w   fs2_draw_mini_text
        move.w  fs2_tgt_dist,d0
        lea     fs2_num_buf,a2
        bsr.w   fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        move.l  a5,a3
        adda.l  #450*640+114,a3
        bsr.w   fs2_draw_mini_text

        move.l  a5,a0
        adda.l  #465*640+18,a0
        move.w  fs2_tgt_hull,d2
        cmp.w   #144,d2
        ble.s   .hc_ok
        move.w  #144,d2
.hc_ok: move.b  #190,d3
        bsr.w   .hbar

        ; 9. Prawy panel MFD: Ikona tarcz 4-kwadrantowych (X=402..454) + telemetria (X=464)
        move.l  a5,a0
        adda.l  #420*640+402,a0
        moveq   #48,d0
.sh_bx: move.b  #158,10(a0,d0.w)          ; przedni luk tarczy
        move.b  #158,52*640+10(a0,d0.w)   ; tylny luk tarczy
        dbf     d0,.sh_bx
        moveq   #40,d0
        move.l  a0,a2
        adda.w  #6*640,a2
.sh_sd: move.b  #159,4(a2)                ; lewa burta tarczy
        move.b  #159,5(a2)
        move.b  #159,62(a2)               ; prawa burta tarczy
        move.b  #159,63(a2)
        adda.w  #640,a2
        dbf     d0,.sh_sd
        ; Sylwetka wlasnego mysliwca wewnatrz tarcz
        move.b  #62,20*640+33(a0)
        move.b  #62,21*640+33(a0)
        move.l  #$3e3e3e3e,24*640+32(a0)
        move.l  #$3e3e3e3e,27*640+28(a0)
        move.l  #$3e3e3e3e,27*640+36(a0)
        move.l  #$3e3e3e3e,31*640+24(a0)
        move.l  #$3e3e3e3e,31*640+40(a0)

        lea     hud_t_shd(pc),a2
        move.l  a5,a3
        adda.l  #422*640+474,a3
        bsr.w   fs2_draw_mini_text

        moveq   #0,d0
        move.b  fs2_wing_order,d0
        cmp.w   #2,d0
        ble.s   .wo_i
        moveq   #0,d0
.wo_i:  lsl.w   #2,d0
        lea     hud_wng_ptrs(pc),a0
        move.l  (a0,d0.w),a2
        move.l  a5,a3
        adda.l  #436*640+474,a3
        bsr.w   fs2_draw_mini_text

        lea     hud_t_kls(pc),a2
        move.l  a5,a3
        adda.l  #450*640+474,a3
        bsr.w   fs2_draw_mini_text
        move.w  fs2_kills,d0
        lea     fs2_num_buf,a2
        bsr.w   fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        move.l  a5,a3
        adda.l  #450*640+588,a3
        bsr.w   fs2_draw_mini_text

        move.l  a5,a0
        adda.l  #465*640+474,a0
        move.w  player_shield,d2
        cmp.w   #68,d2
        ble.s   .sc_ok
        moveq   #68,d2
.sc_ok: move.b  #159,d3
        bsr.w   .hbar
        move.l  a5,a0
        adda.l  #465*640+548,a0
        move.w  weapon_energy,d2
        cmp.w   #72,d2
        ble.s   .wc_ok
        moveq   #72,d2
.wc_ok: move.b  #62,d3
        bsr.w   .hbar

        ; 10. Gorny pasek telemetrii + sygnatury radaru
        lea     fs2_disk_mis_buf+4,a2
        move.l  a5,a3
        adda.l  #14*640+24,a3
        bsr.w   fs2_draw_mini_text

        moveq   #0,d0
        move.b  ship_throttle,d0
        lea     fs2_num_buf,a2
        bsr.w   fs2_u16_to_3dec
        lea     hud_t_spd(pc),a2
        move.l  a5,a3
        adda.l  #14*640+468,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_num_buf,a2
        move.l  a5,a3
        adda.l  #14*640+556,a3
        bsr.w   fs2_draw_mini_text

        lea     hud_t_ets(pc),a2
        move.l  a5,a3
        adda.l  #25*640+468,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_ets_buf(pc),a2
        move.b  ets_gun,d0
        add.b   #'0',d0
        move.b  d0,2(a2)
        move.b  ets_shd,d0
        add.b   #'0',d0
        move.b  d0,6(a2)
        move.b  ets_eng,d0
        add.b   #'0',d0
        move.b  d0,10(a2)
        move.l  a5,a3
        adda.l  #25*640+498,a3
        bsr.w   fs2_draw_mini_text

        ; --- PRAWDZIWY RADAR 3D FREESPACE (obrot cam_m00 + wysokosc Y) ---
        lea     fs2_ships,a4
        lea     cam_m00,a2
        moveq   #13,d7
.rdl:   tst.w   24(a4)
        ble.w   .rdn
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
        ; X_cam (lewo/prawo wzgledem nosa mysliwca)
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3
        asr.w   #6,d3           ; d3 = radar_x
        ; Y_cam (gora/dol wzgledem nosa mysliwca)
        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4
        asr.w   #7,d4           ; d4 = radar_elev (wysokosc nad/pod plaszczyzna)
        ; Z_cam (przod/tyl wzgledem nosa mysliwca)
        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        asr.w   #6,d0           ; d0 = radar_z (+ przod, - tyl)

        ; Klamra do wnetrza tarczy radaru
        cmp.w   #-34,d3
        bge.s   .rx1
        move.w  #-34,d3
.rx1:   cmp.w   #34,d3
        ble.s   .rx2
        move.w  #34,d3
.rx2:   cmp.w   #-30,d0
        bge.s   .rz1
        move.w  #-30,d0
.rz1:   cmp.w   #30,d0
        ble.s   .rz2
        move.w  #30,d0
.rz2:   cmp.w   #-14,d4
        bge.s   .ry1
        move.w  #-14,d4
.ry1:   cmp.w   #14,d4
        ble.s   .ry2
        move.w  #14,d4
.ry2:   add.w   #320,d3         ; X na ekranie
        ext.l   d3
        neg.w   d0
        add.w   #432,d0         ; Y bazy na plaszczyznie radaru
        ; Kolor: wrog = 190 (czerwony), sojusznik = 159 (niebieski), cel = 255 (bialy)
        move.b  #159,d5
        cmp.b   #1,29(a4)
        bne.s   .rc1
        move.b  #190,d5
.rc1:   cmp.w   fs2_locked_idx,d7
        bne.s   .rc2
        move.b  #255,d5
.rc2:   ; Rysuj slupek wysokosci 3D od plaszczyzny radaru (d0) do pozycji statku (d0 + d4)
        move.w  d0,d1
        add.w   d4,d1
        cmp.w   #394,d1
        bge.s   .rc3
        move.w  #394,d1
.rc3:   cmp.w   #470,d1
        ble.s   .rc4
        move.w  #470,d1
.rc4:   move.w  d1,d2
        muls.w  #640,d2
        add.l   d3,d2
        move.b  d5,(a5,d2.l)
        move.b  d5,1(a5,d2.l)
        move.b  d5,640(a5,d2.l)
        move.b  d5,641(a5,d2.l)
        ; Kropka bazy na tarczy radaru (pokazuje glebokosc przod/tyl)
        muls.w  #640,d0
        add.l   d3,d0
        move.b  #60,(a5,d0.l)
.rdn:   adda.w  #32,a4
        dbf     d7,.rdl

.hud_end:
        movem.l (sp)+,d0-d7/a0-a5
        rts

.hbar:  tst.w   d2
        ble.s   .hb_d
        subq.w  #1,d2
.hb_l:  move.b  d3,(a0)
        move.b  d3,640(a0)
        move.b  d3,1280(a0)
        addq.l  #1,a0
        dbf     d2,.hb_l
.hb_d:  rts

hud_draw_rect:
        ; Input: d0=x, d1=y, d2=width, d3=height (rysuje idealny prostokat 2px w chunky_buf)
        movem.l d0-d5/a0-a2,-(sp)
        lea     chunky_buf,a0
        move.w  d1,d4
        mulu.w  #640,d4
        add.l   d0,d4
        lea     (a0,d4.l),a0
        move.w  d3,d4
        mulu.w  #640,d4
        lea     (a0,d4.l),a1            ; dolna krawedz
        move.w  d2,d4
.hr_x:  move.b  #158,(a0,d4.w)
        move.b  #154,640(a0,d4.w)
        move.b  #158,(a1,d4.w)
        move.b  #154,-640(a1,d4.w)
        dbf     d4,.hr_x
        move.w  d3,d4
        move.l  a0,a2
.hr_y:  move.b  #158,(a2)
        move.b  #154,1(a2)
        move.b  #158,(a2,d2.w)
        move.b  #154,-1(a2,d2.w)
        adda.w  #640,a2
        dbf     d4,.hr_y
        movem.l (sp)+,d0-d5/a0-a2
        rts

hud_draw_strut:
        ; Czysty, bezbledny Bresenham od (d0,d1) do (d2,d3) z gruboscia 3x3 px
        movem.l d0-d7/a0-a2,-(sp)
        moveq   #1,d4                   ; sx = +1
        sub.w   d0,d2                   ; dx = x1 - x0
        bge.s   .bdx
        neg.w   d2
        moveq   #-1,d4                  ; sx = -1
.bdx:   moveq   #1,d5                   ; sy = +1
        sub.w   d1,d3                   ; dy = y1 - y0
        bge.s   .bdy
        neg.w   d3
        moveq   #-1,d5                  ; sy = -1
.bdy:   move.w  d2,d6
        sub.w   d3,d6                   ; err = dx - dy
        move.w  d2,d7
        cmp.w   d3,d7
        bge.s   .bcnt
        move.w  d3,d7
.bcnt:  lea     chunky_buf,a0
.blp:   cmp.w   #2,d0
        blt.s   .bsk
        cmp.w   #636,d0
        bgt.s   .bsk
        cmp.w   #2,d1
        blt.s   .bsk
        cmp.w   #475,d1
        bgt.s   .bsk
        move.w  d1,a1
        mulu.w  #640,d1
        add.w   d0,d1
        move.b  #146,-641(a0,d1.l)
        move.b  #152,-640(a0,d1.l)
        move.b  #146,-639(a0,d1.l)
        move.b  #152,-1(a0,d1.l)
        move.b  #158,(a0,d1.l)
        move.b  #152,1(a0,d1.l)
        move.b  #146,639(a0,d1.l)
        move.b  #152,640(a0,d1.l)
        move.b  #146,641(a0,d1.l)
        move.w  a1,d1
.bsk:   move.w  d6,a1
        add.w   a1,a1                   ; e2 = 2 * err
        move.w  d1,-(sp)
        move.w  d3,d1
        neg.w   d1
        cmp.w   d1,a1                   ; if e2 > -dy
        move.w  (sp)+,d1
        ble.s   .bny
        sub.w   d3,d6                   ; err -= dy
        add.w   d4,d0                   ; x += sx
.bny:   cmp.w   d2,a1                   ; if e2 < dx
        bge.s   .bnx
        add.w   d2,d6                   ; err += dx
        add.w   d5,d1                   ; y += sy
.bnx:   dbf     d7,.blp
        movem.l (sp)+,d0-d7/a0-a2
        rts

hud_mfd_box:
        movem.l d0-d5/a0-a1,-(sp)
        lea     chunky_buf,a0
        mulu.w  #640,d1
        adda.l  d1,a0
        adda.w  d0,a0
        move.w  d3,d4
        subq.w  #1,d4
.mf_y:  move.l  a0,a1
        move.w  d2,d5
        subq.w  #1,d5
.mf_x:  clr.b   (a1)+
        dbf     d5,.mf_x
        move.b  #150,(a0)
        move.b  #158,-1(a1)
        adda.w  #640,a0
        dbf     d4,.mf_y
        movem.l (sp)+,d0-d5/a0-a1
        rts


fs2_draw_mini_text:
        movem.l d0-d4/a0-a3,-(sp)
.mt_lp: moveq   #0,d0
        move.b  (a2)+,d0
        beq.s   .mt_dn
        cmp.b   #32,d0
        beq.s   .mt_sp
        sub.w   #48,d0
        bmi.s   .mt_sp
        cmp.w   #42,d0
        bgt.s   .mt_sp
        mulu.w  #5,d0
        lea     hud_fnt5x5(pc),a0
        add.w   d0,a0
        move.l  a3,a1
        moveq   #4,d1
.mt_y:  move.b  (a0)+,d2
        moveq   #4,d3
.mt_x:  btst    d3,d2
        beq.s   .mt_nx
        move.b  #255,(a1)
.mt_nx: addq.l  #1,a1
        dbf     d3,.mt_x
        adda.w  #640-5,a1
        dbf     d1,.mt_y
.mt_sp: addq.l  #6,a3
        bra.s   .mt_lp
.mt_dn: movem.l (sp)+,d0-d4/a0-a3
        rts

fs2_u16_to_3dec:
        movem.l d0-d2/a2,-(sp)
        and.l   #$ffff,d0
        divu.w  #100,d0
        add.b   #'0',d0
        move.b  d0,(a2)+
        clr.w   d0
        swap    d0
        divu.w  #10,d0
        add.b   #'0',d0
        move.b  d0,(a2)+
        swap    d0
        add.b   #'0',d0
        move.b  d0,(a2)+
        clr.b   (a2)
        movem.l (sp)+,d0-d2/a2
        rts

hud_fnt5x5:
        dc.b 14,17,17,17,14, 4,12,4,4,14, 14,17,6,8,31, 30,1,14,1,30, 2,6,10,31,2
        dc.b 31,16,30,1,30, 14,16,30,17,14, 31,1,2,4,8, 14,17,14,17,14, 14,17,15,1,14
        dc.b 0,4,0,4,0, 0,4,0,4,8, 2,4,8,4,2, 0,31,0,31,0, 8,4,2,4,8, 14,17,2,4,4, 14,17,21,22,12
        dc.b 14,17,31,17,17, 30,17,30,17,30, 14,17,16,17,14, 28,18,17,18,28, 31,16,28,16,31
        dc.b 31,16,28,16,16, 14,16,23,17,14, 17,17,31,17,17, 14,4,4,4,14, 1,1,1,17,14
        dc.b 17,18,28,18,17, 16,16,16,16,31, 17,27,21,17,17, 17,25,21,19,17, 14,17,17,17,14
        dc.b 30,17,30,16,16, 14,17,21,18,13, 30,17,30,18,17, 15,16,14,1,30, 31,4,4,4,4
        dc.b 17,17,17,17,14, 17,17,17,10,4, 17,17,21,27,17, 17,10,4,10,17, 17,17,10,4,4, 31,2,4,8,31
hud_ady:   dc.w -24,-20,-16,-12,-8,-4,0,4,8,12,16,20,24
hud_adx:   dc.w 26,30,33,36,38,39,40,39,38,36,33,30,26
hud_rpts:  dc.w 42,0, 40,11, 36,21, 30,30, 21,36, 11,40, 0,42, -11,40, -21,36, -30,30, -36,21, -40,11
        dc.w -42,0, -40,-11, -36,-21, -30,-30, -21,-36, -11,-40, 0,-42, 11,-40, 21,-36, 30,-30, 36,-21, 40,-11
hud_arc_offsets:
        dc.b 14,13,12,11,10,9,8,7,6,6,5,5,4,4,3,3
        dc.b 2,2,2,1,1,1,1,0,0,0,0,0,0,0,0,0
        dc.b 0,0,0,0,0,0,0,0,0,1,1,1,1,2,2,2
        dc.b 3,3,4,4,5,5,6,6,7,8,9,10,11,12,13,14
        even
hud_tgt_ptrs: dc.l hud_tgt0,hud_tgt1,hud_tgt2,hud_tgt3,hud_tgt4,hud_tgt5
hud_tgt0:     dc.b "QAHTADNAN RAIDER",0
hud_tgt1:     dc.b "QAHTADNAN RAIDER",0
hud_tgt2:     dc.b "QAHTADNAN DESTROYER",0
hud_tgt3:     dc.b "QAHTADNAN DESTROYER",0
hud_tgt4:     dc.b "QAHTADNAN BOMBER",0
hud_tgt5:     dc.b "QAHTADNAN DESTROYER",0
hud_sub_ptrs: dc.l hud_sub0,hud_sub1,hud_sub2,hud_sub3
hud_sub0:     dc.b "SYS: KADLUB GLOWNY",0
hud_sub1:     dc.b "PODSYS  SILNIKI NAPEDOWE",0
hud_sub2:     dc.b "PODSYS  WIEZYCZKI LASER",0
hud_sub3:     dc.b "PODSYS  GENERATOR TARCZ",0
hud_wng_ptrs: dc.l hud_wng0,hud_wng1,hud_wng2
hud_wng0:     dc.b "ALPHA  ATAKUJ MOJ CEL",0
hud_wng1:     dc.b "ALPHA  OSLANIAJ MNIE",0
hud_wng2:     dc.b "ALPHA  FORMACJA ESKADRY",0
hud_t_dst:  dc.b "DYSTANS",0
hud_t_kls:    dc.b "ZESTRZELENIA",0
hud_t_spd:    dc.b "CIAG SILNIKA",0
hud_t_ets:    dc.b "ETS",0
fs2_ets_buf:  dc.b "B 1 T 1 S 1",0
hud_t_sub: dc.b "SYS: KADLUB GLOWNY",0
hud_t_shd: dc.b "TARCZE VIPER DEFENDER",0
hud_t_alp: dc.b "ESKADRA ALPHA  1 2 3 4",0
hud_t_cmd: dc.b "DOWODZTWO SOLARIS  OPERACJA SOLARIS",0
        even
        section fs2_hud_vars,data_p
        even
fs2_num_buf:    dc.b "000",0,0,0
weapon_energy:  dc.w 100
in_title_menu:  dc.b 0,0
        section code,code

; ORYGINALNY KOKPIT 3D Z MODA SOLARIS (cockpit.pof - sciany skierowane do wnetrza kabiny)
        section fs2_cockpit_mesh,data_p
        even
fs2_cockpit_vert_count equ 421
fs2_cockpit_verts:
        dc.w    -111,98,-288
        dc.w    -116,103,-291
        dc.w    -163,8,-290
        dc.w    0,99,-290
        dc.w    -116,103,-32
        dc.w    -108,3,-283
        dc.w    -106,97,-69
        dc.w    -148,36,-234
        dc.w    -156,20,-234
        dc.w    -158,6,-101
        dc.w    -125,78,-65
        dc.w    -151,30,-92
        dc.w    -108,3,-244
        dc.w    -74,46,-130
        dc.w    -77,-1,-243
        dc.w    -104,-1,-243
        dc.w    -104,75,-74
        dc.w    -93,46,-128
        dc.w    -71,67,-76
        dc.w    -79,43,-143
        dc.w    0,-13,-288
        dc.w    7,48,-156
        dc.w    11,68,-288
        dc.w    -23,68,-288
        dc.w    -112,96,-34
        dc.w    -73,99,-283
        dc.w    -73,3,-283
        dc.w    -75,97,-69
        dc.w    -12,52,-150
        dc.w    -33,93,-288
        dc.w    -73,3,-244
        dc.w    -33,77,-159
        dc.w    -33,13,-182
        dc.w    0,14,-187
        dc.w    -63,79,-163
        dc.w    -63,12,-175
        dc.w    -33,30,-167
        dc.w    -63,5,-152
        dc.w    -32,3,-159
        dc.w    -64,97,-137
        dc.w    -12,10,-149
        dc.w    -7,48,-139
        dc.w    0,74,-131
        dc.w    8,9,-150
        dc.w    -93,58,-111
        dc.w    -83,60,-110
        dc.w    -47,71,-121
        dc.w    -61,72,-125
        dc.w    8,97,-41
        dc.w    -64,3,-140
        dc.w    -163,-14,-290
        dc.w    -104,-1,-283
        dc.w    -116,-90,-327
        dc.w    -101,-97,-326
        dc.w    -106,-95,-225
        dc.w    -94,-116,-325
        dc.w    -116,-90,-225
        dc.w    -157,-9,-101
        dc.w    -159,4,-170
        dc.w    -138,-43,-185
        dc.w    -145,-48,-185
        dc.w    -103,-102,-163
        dc.w    -77,-1,-283
        dc.w    0,-98,-324
        dc.w    0,-117,-324
        dc.w    -71,-110,-226
        dc.w    0,-110,-206
        dc.w    -100,-102,-72
        dc.w    -43,-110,-206
        dc.w    -71,-118,-226
        dc.w    -97,-116,-73
        dc.w    0,-118,-206
        dc.w    -157,3,-152
        dc.w    -159,-9,-170
        dc.w    -157,-8,-152
        dc.w    -139,-45,-93
        dc.w    -143,-49,-93
        dc.w    -107,-96,-88
        dc.w    -79,-117,-81
        dc.w    -33,-2,-185
        dc.w    0,-2,-185
        dc.w    -21,-2,-163
        dc.w    -32,-3,-164
        dc.w    10,-3,-164
        dc.w    -43,-118,-206
        dc.w    -158,5,-123
        dc.w    -157,-9,-123
        dc.w    -79,-109,-76
        dc.w    -143,16,-67
        dc.w    -93,53,-112
        dc.w    -84,53,-112
        dc.w    -63,68,-40
        dc.w    -18,72,-75
        dc.w    11,73,-73
        dc.w    -135,-43,-67
        dc.w    -119,-80,-88
        dc.w    -126,-58,-72
        dc.w    -114,-89,-68
        dc.w    -111,-84,-88
        dc.w    -115,-87,-87
        dc.w    -108,-84,-70
        dc.w    -68,-117,-87
        dc.w    -68,-111,-87
        dc.w    -54,-117,-87
        dc.w    -49,-112,-87
        dc.w    7,-104,-72
        dc.w    0,-118,-72
        dc.w    -14,-115,-94
        dc.w    12,-116,-93
        dc.w    12,-111,-95
        dc.w    -14,-111,-96
        dc.w    -9,-103,-72
        dc.w    114,99,-291
        dc.w    162,8,-290
        dc.w    33,93,-288
        dc.w    114,99,-33
        dc.w    73,3,-283
        dc.w    73,99,-283
        dc.w    75,97,-69
        dc.w    33,77,-159
        dc.w    73,3,-244
        dc.w    33,13,-182
        dc.w    77,-1,-243
        dc.w    70,67,-76
        dc.w    33,30,-167
        dc.w    63,12,-175
        dc.w    63,79,-163
        dc.w    31,3,-159
        dc.w    62,5,-152
        dc.w    6,48,-139
        dc.w    64,97,-137
        dc.w    65,45,-131
        dc.w    109,99,-286
        dc.w    108,3,-283
        dc.w    106,97,-69
        dc.w    147,36,-234
        dc.w    155,20,-234
        dc.w    158,6,-101
        dc.w    124,78,-65
        dc.w    104,-1,-243
        dc.w    108,3,-244
        dc.w    104,75,-74
        dc.w    91,46,-128
        dc.w    150,30,-92
        dc.w    46,71,-121
        dc.w    61,72,-125
        dc.w    61,53,-142
        dc.w    91,58,-111
        dc.w    64,3,-140
        dc.w    77,-1,-283
        dc.w    104,-1,-283
        dc.w    162,-14,-290
        dc.w    101,-97,-326
        dc.w    94,-116,-325
        dc.w    71,-110,-226
        dc.w    99,-102,-72
        dc.w    71,-118,-226
        dc.w    43,-110,-206
        dc.w    43,-118,-206
        dc.w    96,-116,-73
        dc.w    116,-90,-327
        dc.w    105,-95,-225
        dc.w    116,-90,-225
        dc.w    159,4,-170
        dc.w    156,-9,-101
        dc.w    138,-43,-185
        dc.w    145,-48,-185
        dc.w    103,-102,-163
        dc.w    32,-3,-164
        dc.w    33,-2,-185
        dc.w    138,-45,-93
        dc.w    143,-49,-93
        dc.w    156,3,-152
        dc.w    156,-8,-152
        dc.w    159,-9,-170
        dc.w    105,-98,-88
        dc.w    78,-117,-81
        dc.w    78,-109,-76
        dc.w    156,-9,-123
        dc.w    157,5,-123
        dc.w    63,68,-40
        dc.w    90,53,-112
        dc.w    81,67,-105
        dc.w    141,16,-68
        dc.w    48,-112,-87
        dc.w    53,-117,-87
        dc.w    68,-111,-87
        dc.w    68,-117,-87
        dc.w    134,-43,-67
        dc.w    118,-80,-88
        dc.w    125,-58,-72
        dc.w    114,-89,-68
        dc.w    111,-84,-88
        dc.w    113,-87,-87
        dc.w    107,-84,-70
        dc.w    -129,34,-45
        dc.w    -131,28,-67
        dc.w    -130,15,-68
        dc.w    -127,20,-53
        dc.w    -142,20,-55
        dc.w    -118,71,-10
        dc.w    -98,88,-14
        dc.w    -100,75,40
        dc.w    -110,61,25
        dc.w    -105,46,40
        dc.w    -114,42,24
        dc.w    -101,36,21
        dc.w    -77,57,156
        dc.w    -85,32,88
        dc.w    -94,15,23
        dc.w    -92,16,44
        dc.w    -63,97,-35
        dc.w    -18,75,-44
        dc.w    -30,90,-17
        dc.w    -18,97,-42
        dc.w    -71,69,65
        dc.w    -35,85,3
        dc.w    -35,79,29
        dc.w    15,76,-45
        dc.w    -11,49,-30
        dc.w    -9,45,-20
        dc.w    7,49,-30
        dc.w    7,44,-19
        dc.w    -13,63,-12
        dc.w    10,65,-12
        dc.w    -13,71,39
        dc.w    -7,37,19
        dc.w    -13,62,6
        dc.w    8,63,64
        dc.w    6,37,19
        dc.w    8,36,38
        dc.w    -11,38,40
        dc.w    -148,-9,-64
        dc.w    -141,-41,-59
        dc.w    -118,1,-17
        dc.w    -127,-8,-40
        dc.w    -124,-6,-21
        dc.w    -97,-14,157
        dc.w    -138,-34,-39
        dc.w    -98,-16,93
        dc.w    -123,-27,24
        dc.w    -96,-21,127
        dc.w    -90,4,64
        dc.w    -72,6,118
        dc.w    -108,-2,54
        dc.w    -97,-6,71
        dc.w    -94,-66,41
        dc.w    -93,-76,16
        dc.w    -81,-82,15
        dc.w    -81,-103,-40
        dc.w    -79,-93,-14
        dc.w    -78,-90,5
        dc.w    -47,-106,-63
        dc.w    -47,-113,-60
        dc.w    -41,-108,-54
        dc.w    3,-104,-51
        dc.w    -6,-102,-50
        dc.w    13,71,39
        dc.w    13,62,6
        dc.w    34,79,29
        dc.w    63,97,-35
        dc.w    30,90,-17
        dc.w    34,85,3
        dc.w    97,88,-14
        dc.w    70,69,65
        dc.w    90,15,44
        dc.w    94,15,23
        dc.w    129,15,-68
        dc.w    126,20,-53
        dc.w    117,71,-10
        dc.w    128,34,-45
        dc.w    99,75,40
        dc.w    112,63,26
        dc.w    108,60,25
        dc.w    103,45,41
        dc.w    114,42,24
        dc.w    100,36,21
        dc.w    77,57,156
        dc.w    85,32,88
        dc.w    131,28,-67
        dc.w    141,20,-55
        dc.w    117,1,-17
        dc.w    126,-8,-40
        dc.w    89,4,63
        dc.w    72,6,118
        dc.w    123,-6,-21
        dc.w    141,-41,-59
        dc.w    107,-2,54
        dc.w    96,-6,71
        dc.w    95,-21,127
        dc.w    147,-9,-64
        dc.w    123,-27,24
        dc.w    93,-76,16
        dc.w    93,-66,41
        dc.w    80,-102,-38
        dc.w    80,-82,15
        dc.w    41,-108,-54
        dc.w    47,-113,-60
        dc.w    47,-106,-63
        dc.w    78,-93,-14
        dc.w    78,-90,5
        dc.w    84,-106,-51
        dc.w    97,-14,157
        dc.w    135,-36,-43
        dc.w    140,-32,-33
        dc.w    97,-16,93
        dc.w    -95,69,64
        dc.w    -100,51,63
        dc.w    -74,76,45
        dc.w    -69,44,125
        dc.w    -89,37,122
        dc.w    -70,30,75
        dc.w    -78,14,61
        dc.w    -65,13,87
        dc.w    -40,62,67
        dc.w    -19,60,67
        dc.w    -15,62,91
        dc.w    -11,33,61
        dc.w    -14,10,62
        dc.w    -11,14,45
        dc.w    8,13,46
        dc.w    12,10,62
        dc.w    -97,8,157
        dc.w    -70,-17,105
        dc.w    -65,61,89
        dc.w    -59,51,94
        dc.w    -64,36,150
        dc.w    -62,57,134
        dc.w    -70,26,149
        dc.w    -69,-19,147
        dc.w    -76,9,182
        dc.w    -58,39,185
        dc.w    -69,-13,121
        dc.w    -78,-13,185
        dc.w    -42,51,93
        dc.w    -32,57,85
        dc.w    6,57,151
        dc.w    -13,57,145
        dc.w    -12,15,86
        dc.w    -13,38,118
        dc.w    0,40,150
        dc.w    -15,-11,99
        dc.w    9,-13,99
        dc.w    -8,12,181
        dc.w    -28,48,106
        dc.w    -19,57,134
        dc.w    -28,32,150
        dc.w    -13,40,181
        dc.w    6,12,180
        dc.w    6,39,183
        dc.w    -44,-20,121
        dc.w    0,-10,179
        dc.w    -3,-1,181
        dc.w    -90,-50,87
        dc.w    -89,-61,80
        dc.w    -43,-50,70
        dc.w    -40,-33,100
        dc.w    -75,-42,129
        dc.w    -83,-53,86
        dc.w    -81,-64,68
        dc.w    -45,-59,56
        dc.w    -43,-68,37
        dc.w    -90,-35,129
        dc.w    -42,-21,105
        dc.w    -70,-37,146
        dc.w    -38,-18,159
        dc.w    -37,-45,128
        dc.w    -40,-37,148
        dc.w    -22,-35,100
        dc.w    13,-35,101
        dc.w    19,-49,122
        dc.w    -38,-22,170
        dc.w    0,-36,158
        dc.w    0,-17,167
        dc.w    15,62,91
        dc.w    10,33,61
        dc.w    38,62,68
        dc.w    74,76,45
        dc.w    94,69,64
        dc.w    100,51,63
        dc.w    112,53,30
        dc.w    69,44,125
        dc.w    69,30,75
        dc.w    89,37,122
        dc.w    76,15,61
        dc.w    65,13,87
        dc.w    32,57,85
        dc.w    38,50,96
        dc.w    58,51,94
        dc.w    64,61,89
        dc.w    12,38,118
        dc.w    12,15,86
        dc.w    19,57,134
        dc.w    63,36,150
        dc.w    28,32,150
        dc.w    62,57,134
        dc.w    58,39,185
        dc.w    43,-20,121
        dc.w    68,-13,121
        dc.w    76,9,182
        dc.w    78,-13,185
        dc.w    69,-17,105
        dc.w    97,8,157
        dc.w    70,26,149
        dc.w    68,-19,147
        dc.w    39,-33,100
        dc.w    42,-50,70
        dc.w    42,-68,37
        dc.w    45,-59,56
        dc.w    80,-64,68
        dc.w    83,-53,86
        dc.w    74,-42,129
        dc.w    88,-61,80
        dc.w    89,-50,87
        dc.w    41,-21,105
        dc.w    36,-45,128
        dc.w    39,-37,148
        dc.w    37,-18,159
        dc.w    37,-22,170
        dc.w    69,-37,146
        dc.w    90,-35,129
fs2_cockpit_mesh:
        dc.w    881
        dc.w    3,48,4,$7e30,$0460,$2c68,0,8
        dc.w    4,1,3,$2c68,$2c30,$7e30,0,8
        dc.w    24,48,3,$2e66,$0460,$7e30,0,3
        dc.w    115,112,3,$4e66,$4e30,$7e30,0,3
        dc.w    3,0,24,$7e30,$3032,$2e66,0,3
        dc.w    2,1,4,$0a30,$2c30,$2c68,0,6
        dc.w    115,112,113,$4e66,$4e30,$7030,0,8
        dc.w    115,48,3,$4e66,$0460,$7e30,0,8
        dc.w    207,4,48,$486c,$2c68,$0460,0,8
        dc.w    9,4,207,$0e36,$2c68,$486c,0,6
        dc.w    277,115,137,$346c,$4e66,$6e36,0,7
        dc.w    132,133,134,$4c34,$4a36,$4a4e,0,7
        dc.w    5,0,6,$3236,$3032,$324e,0,5
        dc.w    48,115,277,$0460,$4e66,$346c,0,8
        dc.w    25,26,27,$4a36,$4a36,$484e,0,7
        dc.w    116,117,118,$3236,$3236,$344e,0,5
        dc.w    4,9,2,$2c68,$0e36,$0a30,0,6
        dc.w    113,137,115,$7030,$6e36,$4e66,0,8
        dc.w    2,3,20,$0a30,$7e30,$7e32,0,5
        dc.w    20,3,113,$7e32,$7e30,$7030,0,5
        dc.w    48,336,207,$0460,$0268,$486c,0,8
        dc.w    50,20,63,$0a30,$7e32,$7e18,0,4
        dc.w    63,20,151,$7e18,$7e32,$7030,0,4
        dc.w    0,7,10,$3032,$1658,$2650,0,5
        dc.w    138,135,112,$5650,$6658,$4e30,0,4
        dc.w    207,322,9,$486c,$3a6e,$0e36,0,6
        dc.w    137,402,277,$6e36,$426e,$346c,0,7
        dc.w    277,336,48,$346c,$0268,$0460,0,8
        dc.w    50,53,54,$0a30,$3618,$325e,0,8
        dc.w    161,152,151,$485e,$4618,$7030,0,7
        dc.w    65,53,63,$4c5e,$3618,$7e18,0,8
        dc.w    152,154,63,$4618,$305e,$7e18,0,8
        dc.w    132,113,3,$4c34,$7030,$7e30,0,4
        dc.w    2,0,3,$0a30,$3032,$7e30,0,5
        dc.w    69,64,55,$4c5e,$7e18,$3c18,0,3
        dc.w    64,156,153,$7e18,$305e,$4018,0,3
        dc.w    151,152,63,$7030,$4618,$7e18,0,4
        dc.w    63,53,50,$7e18,$3618,$0a30,0,4
        dc.w    56,52,50,$2c5e,$2c16,$0a30,0,4
        dc.w    151,160,162,$7030,$5016,$505e,0,5
        dc.w    65,63,66,$4c5e,$7e18,$7e6c,0,8
        dc.w    66,63,154,$7e6c,$7e18,$305e,0,8
        dc.w    71,64,69,$7e6c,$7e18,$4c5e,0,3
        dc.w    156,64,71,$305e,$7e18,$7e6c,0,3
        dc.w    50,57,76,$0a30,$0e36,$183c,0,4
        dc.w    67,53,65,$384c,$3618,$4c5e,0,8
        dc.w    171,164,151,$643c,$6c36,$7030,0,6
        dc.w    151,165,161,$7030,$607a,$485e,0,7
        dc.w    54,59,50,$325e,$1c7a,$0a30,0,8
        dc.w    154,152,155,$305e,$4618,$444c,0,8
        dc.w    75,57,50,$1c3c,$0e36,$0a30,0,8
        dc.w    151,164,170,$7030,$6c36,$603c,0,7
        dc.w    11,10,8,$143c,$2650,$1058,0,5
        dc.w    138,143,136,$5650,$683c,$6c58,0,4
        dc.w    50,60,56,$0a30,$187a,$2c5e,0,4
        dc.w    162,166,151,$505e,$647a,$7030,0,5
        dc.w    69,55,70,$4c5e,$3c18,$3a4a,0,3
        dc.w    159,153,156,$424a,$4018,$305e,0,4
        dc.w    112,115,138,$4e30,$4e66,$5650,0,4
        dc.w    9,322,237,$0e36,$3a6e,$3a6e,0,5
        dc.w    302,402,137,$426e,$426e,$6e36,0,6
        dc.w    113,112,135,$7030,$4e30,$6658,0,4
        dc.w    7,0,2,$1658,$3032,$0a30,0,5
        dc.w    10,24,0,$2650,$2e66,$3032,0,5
        dc.w    77,70,55,$3240,$3a4a,$3c18,0,4
        dc.w    311,317,340,$4c34,$762a,$7e68,0,8
        dc.w    340,375,382,$7e68,$062a,$2e34,0,8
        dc.w    348,330,332,$027e,$487e,$4e54,0,8
        dc.w    153,159,175,$4018,$424a,$4840,0,6
        dc.w    21,119,114,$0210,$160e,$1632,0,5
        dc.w    131,130,180,$2c22,$2c1c,$2a62,0,5
        dc.w    13,39,91,$4a22,$501c,$5262,0,6
        dc.w    340,326,311,$7e68,$5068,$4c34,0,8
        dc.w    217,228,48,$6612,$042c,$0460,0,4
        dc.w    382,393,340,$2e34,$2a68,$7e68,0,8
        dc.w    123,120,118,$3048,$3252,$344e,0,6
        dc.w    30,18,27,$4a52,$4c48,$484e,0,7
        dc.w    238,57,239,$1c62,$0e36,$3840,0,5
        dc.w    21,22,23,$0210,$0632,$6e32,0,4
        dc.w    398,399,348,$2e54,$347e,$027e,0,8
        dc.w    114,22,21,$1632,$0632,$0210,0,5
        dc.w    305,164,304,$4240,$6c36,$6266,0,7
        dc.w    57,50,2,$0e36,$0a30,$0a30,0,5
        dc.w    113,151,164,$7030,$7030,$6c36,0,7
        dc.w    29,31,28,$6632,$660e,$7614,0,4
        dc.w    137,164,302,$6e36,$6c36,$426e,0,6
        dc.w    237,57,9,$3a6e,$0e36,$0e36,0,5
        dc.w    312,328,329,$462a,$4c68,$4e66,0,5
        dc.w    404,403,384,$2e66,$3068,$342a,0,7
        dc.w    201,215,217,$3874,$4c2c,$6612,0,4
        dc.w    259,264,263,$1612,$302c,$4274,0,4
        dc.w    125,126,21,$2a02,$2a0a,$0210,0,8
        dc.w    400,351,349,$3602,$7e7c,$0200,0,4
        dc.w    349,351,333,$0200,$7e7c,$4602,0,4
        dc.w    28,23,29,$7614,$6e32,$6632,0,4
        dc.w    115,270,137,$4e66,$585e,$6e36,0,6
        dc.w    28,34,35,$7614,$520a,$5202,0,8
        dc.w    12,5,6,$3252,$3236,$324e,0,5
        dc.w    26,30,27,$4a36,$4a52,$484e,0,7
        dc.w    120,116,118,$3252,$3236,$344e,0,5
        dc.w    133,140,134,$4a36,$4a52,$4a4e,0,7
        dc.w    20,50,2,$7e32,$0a30,$0a30,0,5
        dc.w    113,151,20,$7030,$7030,$7e32,0,5
        dc.w    364,333,351,$4c66,$4602,$7e7c,0,3
        dc.w    351,400,419,$7e7c,$3602,$2e66,0,3
        dc.w    143,137,136,$683c,$6e36,$6c58,0,5
        dc.w    195,24,9,$225e,$2e66,$0e36,0,7
        dc.w    55,52,56,$3c18,$2c16,$2c5e,0,4
        dc.w    162,160,153,$505e,$5016,$4018,0,5
        dc.w    9,11,8,$0e36,$143c,$1058,0,6
        dc.w    50,59,75,$0a30,$1c7a,$1c3c,0,8
        dc.w    16,12,6,$344a,$3252,$324e,0,5
        dc.w    140,141,134,$4a52,$484a,$4a4e,0,6
        dc.w    326,330,348,$5068,$487e,$027e,0,5
        dc.w    76,60,50,$183c,$187a,$0a30,0,4
        dc.w    151,166,171,$7030,$647a,$643c,0,6
        dc.w    170,165,151,$603c,$607a,$7030,0,7
        dc.w    13,14,15,$4a22,$4852,$3452,0,3
        dc.w    155,177,154,$444c,$3648,$305e,0,8
        dc.w    65,87,67,$4c5e,$4648,$384c,0,8
        dc.w    131,142,139,$2c22,$3e24,$4852,0,3
        dc.w    139,122,131,$4852,$3452,$2c22,0,3
        dc.w    37,13,41,$5212,$4a22,$7a1c,0,4
        dc.w    289,302,164,$4258,$426e,$6c36,0,4
        dc.w    10,7,8,$2650,$1658,$1058,0,6
        dc.w    135,138,136,$6658,$5650,$6c58,0,4
        dc.w    39,211,91,$501c,$5266,$5262,0,5
        dc.w    130,260,180,$2c1c,$2a66,$2a62,0,5
        dc.w    331,207,336,$5402,$486c,$0268,0,8
        dc.w    274,270,269,$461c,$585e,$5076,0,6
        dc.w    48,228,259,$0460,$042c,$1612,0,4
        dc.w    348,399,393,$027e,$347e,$2a68,0,5
        dc.w    57,237,241,$0e36,$3a6e,$3a58,0,3
        dc.w    164,137,113,$6c36,$6e36,$7030,0,6
        dc.w    2,9,57,$0a30,$0e36,$0e36,0,5
        dc.w    93,42,46,$064a,$7e22,$5c28,0,4
        dc.w    200,195,204,$2a76,$225e,$341a,0,7
        dc.w    316,228,306,$743e,$042c,$3a2c,0,4
        dc.w    348,321,342,$027e,$062a,$0444,0,7
        dc.w    23,28,21,$6e32,$7614,$0210,0,3
        dc.w    144,93,123,$1e28,$064a,$3048,0,3
        dc.w    213,48,24,$6872,$0460,$2e66,0,4
        dc.w    39,35,13,$501c,$5202,$4a22,0,6
        dc.w    375,320,348,$062a,$041e,$027e,0,6
        dc.w    131,128,129,$2c22,$2a12,$021c,0,4
        dc.w    348,340,326,$027e,$7e68,$5068,0,5
        dc.w    58,2,50,$0e06,$0a30,$0a30,0,7
        dc.w    151,113,163,$7030,$7030,$6e06,0,5
        dc.w    233,97,57,$1a54,$2e4e,$0e36,0,4
        dc.w    191,286,164,$4e4e,$6254,$6c36,0,6
        dc.w    236,232,241,$2670,$1650,$3a58,0,4
        dc.w    289,290,285,$4258,$6650,$5670,0,4
        dc.w    137,113,136,$6e36,$7030,$6c58,0,4
        dc.w    343,319,317,$787e,$761e,$762a,0,5
        dc.w    8,2,9,$1058,$0a30,$0e36,0,6
        dc.w    341,318,343,$7444,$742a,$787e,0,6
        dc.w    393,340,348,$2a68,$7e68,$027e,0,5
        dc.w    144,42,93,$1e28,$7e22,$064a,0,3
        dc.w    156,176,159,$305e,$3644,$424a,0,3
        dc.w    70,78,69,$3a4a,$4644,$4c5e,0,3
        dc.w    305,291,282,$4240,$5610,$5862,0,4
        dc.w    141,139,142,$484a,$4852,$3e24,0,4
        dc.w    94,57,67,$1e4e,$0e36,$384c,0,8
        dc.w    155,164,188,$444c,$6c36,$5c4e,0,7
        dc.w    336,277,396,$0268,$346c,$2802,0,7
        dc.w    115,48,261,$4e66,$0460,$1472,0,4
        dc.w    130,125,131,$2c1c,$2a02,$2c22,0,7
        dc.w    235,240,239,$2462,$2610,$3840,0,6
        dc.w    330,309,243,$487e,$4e56,$4c52,0,6
        dc.w    381,399,284,$2e56,$347e,$3252,0,5
        dc.w    18,92,46,$4c48,$7248,$5c28,0,4
        dc.w    15,17,13,$3452,$3c24,$4a22,0,3
        dc.w    351,372,364,$7e7c,$7e6e,$4c66,0,3
        dc.w    336,349,331,$0268,$0200,$5402,0,8
        dc.w    378,228,374,$402c,$042c,$083e,0,4
        dc.w    419,372,351,$2e66,$7e6e,$7e7c,0,3
        dc.w    239,57,235,$3840,$0e36,$2462,0,8
        dc.w    282,164,305,$5862,$6c36,$4240,0,8
        dc.w    53,67,77,$3618,$384c,$3240,0,8
        dc.w    55,54,61,$3c18,$325e,$360a,0,4
        dc.w    128,125,130,$2a12,$2a02,$2c1c,0,5
        dc.w    37,35,39,$5212,$5202,$501c,0,5
        dc.w    17,15,16,$3c24,$3452,$344a,0,3
        dc.w    167,161,153,$460a,$485e,$4018,0,6
        dc.w    128,43,129,$2a12,$0414,$021c,0,4
        dc.w    334,326,346,$6040,$5068,$6a68,0,4
        dc.w    345,340,228,$705c,$7e68,$042c,0,4
        dc.w    197,209,206,$224e,$3c0e,$360c,0,8
        dc.w    19,47,42,$4618,$5226,$7e22,0,4
        dc.w    180,123,93,$2a62,$3048,$064a,0,3
        dc.w    276,266,267,$440c,$400e,$5a4e,0,6
        dc.w    109,105,87,$063a,$024c,$4648,0,8
        dc.w    374,390,381,$083e,$0652,$2e56,0,5
        dc.w    146,21,42,$2a1a,$0210,$7e22,0,3
        dc.w    309,339,316,$4e56,$7452,$743e,0,5
        dc.w    309,310,205,$4e56,$3e54,$2e10,0,8
        dc.w    275,383,381,$4e10,$3e54,$2e56,0,8
        dc.w    241,245,236,$3a58,$3a30,$2670,0,5
        dc.w    285,288,289,$5670,$4230,$4258,0,4
        dc.w    316,324,309,$743e,$503e,$4e56,0,4
        dc.w    342,341,352,$0444,$7444,$7c7e,0,3
        dc.w    393,387,394,$2a68,$1842,$1268,0,4
        dc.w    217,314,228,$6612,$622e,$042c,0,4
        dc.w    40,37,41,$7614,$5212,$7a1c,0,4
        dc.w    245,241,243,$3a30,$3a58,$4c52,0,5
        dc.w    381,389,374,$2e56,$2c3e,$083e,0,4
        dc.w    324,306,326,$503e,$3a2c,$5068,0,4
        dc.w    393,378,389,$2a68,$402c,$2c3e,0,4
        dc.w    42,28,19,$7e22,$7614,$4618,0,3
        dc.w    164,282,303,$6c36,$5862,$5e60,0,5
        dc.w    331,349,330,$5402,$0200,$487e,0,4
        dc.w    284,289,288,$3252,$4258,$4230,0,4
        dc.w    306,215,201,$3a2c,$4c2c,$3874,0,4
        dc.w    263,264,378,$4274,$302c,$402c,0,4
        dc.w    53,63,64,$3618,$7e18,$7e18,0,5
        dc.w    64,63,152,$7e18,$7e18,$4618,0,5
        dc.w    332,350,348,$4e54,$5e54,$027e,0,8
        dc.w    396,349,336,$2802,$0200,$0268,0,8
        dc.w    92,18,91,$7248,$4c48,$5262,0,4
        dc.w    238,235,57,$1c62,$2462,$0e36,0,6
        dc.w    228,340,392,$042c,$7e68,$0c5c,0,5
        dc.w    269,270,115,$5076,$585e,$4e66,0,5
        dc.w    348,397,398,$027e,$1c54,$2e54,0,8
        dc.w    348,390,375,$027e,$0652,$062a,0,6
        dc.w    381,270,275,$2e56,$585e,$4e10,0,8
        dc.w    317,339,343,$762a,$7452,$787e,0,5
        dc.w    270,381,278,$585e,$2e56,$3a3c,0,5
        dc.w    342,351,348,$0444,$7e7c,$027e,0,6
        dc.w    208,309,195,$423c,$4e56,$225e,0,6
        dc.w    24,195,200,$2e66,$225e,$2a76,0,6
        dc.w    379,378,393,$442a,$402c,$2a68,0,5
        dc.w    240,235,238,$2610,$2462,$1c62,0,6
        dc.w    241,239,57,$3a58,$3840,$0e36,0,4
        dc.w    289,305,164,$4258,$4240,$6c36,0,8
        dc.w    343,339,347,$787e,$7452,$747e,0,5
        dc.w    306,307,326,$3a2c,$382a,$5068,0,7
        dc.w    64,55,53,$7e18,$3c18,$3618,0,5
        dc.w    152,153,64,$4618,$4018,$7e18,0,5
        dc.w    108,78,106,$063c,$4644,$7e4c,0,4
        dc.w    281,265,287,$5072,$3e1e,$4a24,0,4
        dc.w    244,210,234,$3224,$3c1e,$2a72,0,5
        dc.w    333,330,349,$4602,$487e,$0200,0,5
        dc.w    175,155,152,$4840,$444c,$4618,0,8
        dc.w    390,348,349,$0652,$027e,$0200,0,7
        dc.w    205,195,309,$2e10,$225e,$4e56,0,8
        dc.w    367,372,370,$6266,$7e6e,$0c54,0,3
        dc.w    13,37,39,$4a22,$5212,$501c,0,6
        dc.w    304,282,291,$6266,$5862,$5610,0,4
        dc.w    33,21,36,$7e7a,$0210,$6608,0,8
        dc.w    375,390,228,$062a,$0652,$042c,0,7
        dc.w    327,326,340,$525c,$5068,$7e68,0,6
        dc.w    177,105,109,$3648,$024c,$063a,0,8
        dc.w    217,216,201,$6612,$6600,$3874,0,4
        dc.w    263,262,259,$4274,$1600,$1612,0,4
        dc.w    330,322,207,$487e,$3a6e,$486c,0,5
        dc.w    277,402,399,$346c,$426e,$347e,0,7
        dc.w    209,197,243,$3c0e,$224e,$4c52,0,4
        dc.w    340,393,395,$7e68,$2a68,$2a5c,0,5
        dc.w    48,260,180,$0460,$2a66,$2a62,0,4
        dc.w    234,197,232,$2a72,$224e,$1650,0,5
        dc.w    290,267,281,$6650,$5a4e,$5072,0,4
        dc.w    374,390,349,$083e,$0652,$0200,0,7
        dc.w    164,155,175,$6c36,$444c,$4840,0,7
        dc.w    284,267,266,$3252,$5a4e,$400e,0,4
        dc.w    384,321,391,$342a,$062a,$063a,0,3
        dc.w    339,317,315,$7452,$762a,$702e,0,5
        dc.w    349,396,399,$0200,$2802,$347e,0,4
        dc.w    338,318,312,$763a,$742a,$462a,0,3
        dc.w    339,316,347,$7452,$743e,$747e,0,5
        dc.w    383,393,399,$3e54,$2a68,$347e,0,4
        dc.w    42,145,146,$7e22,$2a26,$2a1a,0,3
        dc.w    50,73,58,$0a30,$0e06,$0e06,0,7
        dc.w    163,174,151,$6e06,$6e06,$7030,0,5
        dc.w    176,108,106,$3644,$063c,$7e4c,0,4
        dc.w    261,263,115,$1472,$4274,$4e66,0,4
        dc.w    365,363,323,$646e,$6048,$4c48,0,3
        dc.w    401,414,417,$2e48,$1c48,$186e,0,3
        dc.w    35,34,39,$5202,$520a,$501c,0,5
        dc.w    125,126,130,$2a02,$2a0a,$2c1c,0,5
        dc.w    77,67,57,$3240,$384c,$0e36,0,8
        dc.w    24,201,213,$2e66,$3874,$6872,0,4
        dc.w    326,310,330,$5068,$3e54,$487e,0,5
        dc.w    226,220,225,$7a0c,$7870,$741a,0,5
        dc.w    349,399,400,$0200,$347e,$3602,0,5
        dc.w    312,318,317,$462a,$742a,$762a,0,7
        dc.w    375,321,384,$062a,$062a,$342a,0,7
        dc.w    222,229,257,$0270,$020c,$081a,0,6
        dc.w    57,94,238,$0e36,$1e4e,$1c62,0,8
        dc.w    77,61,53,$3240,$360a,$3618,0,4
        dc.w    366,370,369,$6458,$0c54,$0846,0,4
        dc.w    206,195,197,$360c,$225e,$224e,0,8
        dc.w    267,270,276,$5a4e,$585e,$440c,0,7
        dc.w    197,234,242,$224e,$2a72,$3e2c,0,6
        dc.w    330,310,309,$487e,$3e54,$4e56,0,7
        dc.w    383,399,381,$3e54,$347e,$2e56,0,8
        dc.w    283,281,267,$3e2a,$5072,$5a4e,0,5
        dc.w    91,212,92,$5262,$725e,$7248,0,3
        dc.w    243,313,209,$4c52,$503c,$3c0e,0,4
        dc.w    266,385,284,$400e,$2c3c,$3252,0,4
        dc.w    78,253,106,$4644,$5c54,$7e4c,0,3
        dc.w    106,297,176,$7e4c,$2054,$3644,0,3
        dc.w    264,259,376,$302c,$1612,$182e,0,4
        dc.w    201,200,202,$3874,$2a76,$381a,0,5
        dc.w    271,269,263,$441a,$5076,$4274,0,4
        dc.w    391,385,384,$063a,$2c3c,$342a,0,4
        dc.w    312,313,338,$462a,$503c,$763a,0,4
        dc.w    213,201,216,$6872,$3874,$6600,0,4
        dc.w    328,312,311,$4c68,$462a,$4c34,0,6
        dc.w    159,295,292,$424a,$3608,$400a,0,4
        dc.w    263,261,262,$4274,$1472,$1600,0,4
        dc.w    207,331,330,$486c,$5402,$487e,0,5
        dc.w    399,396,277,$347e,$2802,$346c,0,6
        dc.w    93,218,180,$064a,$085e,$2a62,0,3
        dc.w    124,21,33,$1608,$0210,$7e7a,0,8
        dc.w    381,390,392,$2e56,$0652,$0c5c,0,3
        dc.w    131,128,130,$2c22,$2a12,$2c1c,0,5
        dc.w    42,43,40,$7e22,$0414,$7614,0,4
        dc.w    317,311,312,$762a,$4c34,$462a,0,8
        dc.w    91,211,214,$5262,$5266,$7260,0,4
        dc.w    345,339,309,$705c,$7452,$4e56,0,3
        dc.w    217,215,314,$6612,$4c2c,$622e,0,4
        dc.w    204,210,311,$341a,$3c1e,$4c34,0,8
        dc.w    248,67,249,$4408,$384c,$4462,0,8
        dc.w    265,274,382,$3e1e,$461c,$2e34,0,7
        dc.w    383,379,393,$3e54,$442a,$2a68,0,4
        dc.w    123,131,122,$3048,$2c22,$3452,0,8
        dc.w    370,372,416,$0c54,$7e6e,$1a66,0,3
        dc.w    155,292,295,$444c,$400a,$3608,0,8
        dc.w    323,329,365,$4c48,$4e66,$646e,0,4
        dc.w    417,404,401,$186e,$2e66,$2e48,0,3
        dc.w    384,382,375,$342a,$2e34,$062a,0,8
        dc.w    248,70,247,$4408,$3a4a,$3c0a,0,3
        dc.w    382,384,403,$2e34,$342a,$3068,0,8
        dc.w    276,278,382,$440c,$3a3c,$2e34,0,8
        dc.w    384,401,404,$342a,$2e48,$2e66,0,6
        dc.w    375,228,229,$062a,$042c,$020c,0,7
        dc.w    46,92,93,$5c28,$7248,$064a,0,3
        dc.w    371,351,372,$6476,$7e7c,$7e6e,0,3
        dc.w    419,400,302,$2e66,$3602,$426e,0,4
        dc.w    306,324,316,$3a2c,$503e,$743e,0,4
        dc.w    376,259,228,$182e,$1612,$042c,0,4
        dc.w    307,310,326,$382a,$3e54,$5068,0,4
        dc.w    313,243,309,$503c,$4c52,$4e56,0,6
        dc.w    381,284,385,$2e56,$3252,$2c3c,0,5
        dc.w    398,284,399,$2e54,$3252,$347e,0,6
        dc.w    329,323,312,$4e66,$4c48,$462a,0,5
        dc.w    70,67,247,$3a4a,$384c,$3c0a,0,5
        dc.w    292,155,159,$400a,$444c,$424a,0,6
        dc.w    301,155,295,$3a5a,$444c,$3608,0,8
        dc.w    333,364,237,$4602,$4c66,$3a6e,0,3
        dc.w    243,332,330,$4c52,$4e54,$487e,0,7
        dc.w    374,389,378,$083e,$2c3e,$402c,0,4
        dc.w    372,351,418,$7e6e,$7e7c,$1876,0,3
        dc.w    247,67,248,$3c0a,$384c,$4408,0,8
        dc.w    311,208,206,$4c34,$423c,$360c,0,8
        dc.w    153,161,162,$4018,$485e,$505e,0,4
        dc.w    16,18,45,$344a,$4c48,$4430,0,3
        dc.w    315,317,226,$702e,$762a,$7a0c,0,5
        dc.w    225,315,226,$741a,$702e,$7a0c,0,5
        dc.w    303,188,164,$5e60,$5c4e,$6c36,0,7
        dc.w    78,87,65,$4644,$4648,$4c5e,0,7
        dc.w    154,177,176,$305e,$3648,$3644,0,5
        dc.w    164,155,191,$6c36,$444c,$4e4e,0,6
        dc.w    370,366,367,$0c54,$6458,$6266,0,3
        dc.w    388,387,393,$2840,$1842,$2a68,0,4
        dc.w    65,69,78,$4c5e,$4c5e,$4644,0,7
        dc.w    176,156,154,$3644,$305e,$305e,0,5
        dc.w    343,352,341,$787e,$7c7e,$7444,0,4
        dc.w    309,208,313,$4e56,$423c,$503c,0,8
        dc.w    385,278,381,$2c3c,$3a3c,$2e56,0,8
        dc.w    42,21,43,$7e22,$0210,$0414,0,7
        dc.w    210,242,234,$3c1e,$3e2c,$2a72,0,6
        dc.w    48,216,217,$0460,$6600,$6612,0,4
        dc.w    342,321,318,$0444,$062a,$742a,0,5
        dc.w    67,57,97,$384c,$0e36,$2e4e,0,5
        dc.w    35,37,13,$5202,$5212,$4a22,0,7
        dc.w    56,54,55,$2c5e,$325e,$3c18,0,3
        dc.w    143,138,115,$683c,$5650,$4e66,0,4
        dc.w    24,10,11,$2e66,$2650,$143c,0,6
        dc.w    254,255,106,$6058,$005a,$7e4c,0,3
        dc.w    281,283,265,$5072,$3e2a,$3e1e,0,7
        dc.w    15,14,62,$3452,$4852,$4836,0,3
        dc.w    62,51,15,$4836,$3436,$3452,0,3
        dc.w    149,122,139,$3436,$3452,$4852,0,3
        dc.w    139,150,149,$4852,$4836,$3436,0,3
        dc.w    311,206,204,$4c34,$360c,$341a,0,3
        dc.w    125,128,131,$2a02,$2a12,$2c22,0,7
        dc.w    151,152,160,$7030,$4618,$5016,0,8
        dc.w    295,292,410,$3608,$400a,$383a,0,8
        dc.w    52,53,50,$2c16,$3618,$0a30,0,8
        dc.w    95,57,67,$2a40,$0e36,$384c,0,4
        dc.w    155,164,189,$444c,$6c36,$5240,0,5
        dc.w    16,15,12,$344a,$3452,$3252,0,3
        dc.w    140,139,141,$4a52,$4852,$484a,0,5
        dc.w    372,367,371,$7e6e,$6266,$6476,0,3
        dc.w    369,368,366,$0846,$6e44,$6458,0,4
        dc.w    228,257,229,$042c,$081a,$020c,0,6
        dc.w    115,263,271,$4e66,$4274,$441a,0,4
        dc.w    152,167,175,$4618,$460a,$4840,0,6
        dc.w    182,123,141,$3834,$3048,$484a,0,4
        dc.w    419,302,289,$2e66,$426e,$4258,0,4
        dc.w    61,54,53,$360a,$325e,$3618,0,8
        dc.w    418,416,372,$1876,$1a66,$7e6e,0,3
        dc.w    18,30,14,$4c48,$4a52,$4852,0,5
        dc.w    122,120,123,$3452,$3252,$3048,0,3
        dc.w    341,342,318,$7444,$0444,$742a,0,4
        dc.w    274,276,382,$461c,$440c,$2e34,0,4
        dc.w    241,237,364,$3a58,$3a6e,$4c66,0,3
        dc.w    67,105,252,$384c,$024c,$5c52,0,8
        dc.w    123,182,131,$3048,$3834,$2c22,0,4
        dc.w    131,129,21,$2c22,$021c,$0210,0,8
        dc.w    340,345,327,$7e68,$705c,$525c,0,5
        dc.w    395,392,340,$2a5c,$0c5c,$7e68,0,5
        dc.w    2,8,7,$0a30,$1058,$1658,0,6
        dc.w    135,136,113,$6658,$6c58,$7030,0,4
        dc.w    214,212,91,$7260,$725e,$5262,0,5
        dc.w    363,365,367,$6048,$646e,$6266,0,5
        dc.w    417,414,416,$186e,$1c48,$1a66,0,7
        dc.w    358,247,248,$443a,$3c0a,$4408,0,8
        dc.w    180,218,48,$2a62,$085e,$0460,0,4
        dc.w    376,387,264,$182e,$1842,$302c,0,4
        dc.w    183,290,164,$624e,$6650,$6c36,0,5
        dc.w    278,276,270,$3a3c,$440c,$585e,0,8
        dc.w    334,325,326,$6040,$5440,$5068,0,4
        dc.w    336,374,349,$0268,$083e,$0200,0,7
        dc.w    238,233,57,$1c62,$1a54,$0e36,0,4
        dc.w    57,232,88,$0e36,$1650,$184e,0,6
        dc.w    106,255,296,$7e4c,$005a,$1c58,0,3
        dc.w    258,229,257,$0802,$020c,$081a,0,6
        dc.w    226,227,225,$7a0c,$7402,$741a,0,5
        dc.w    40,28,42,$7614,$7614,$7e22,0,5
        dc.w    6,27,18,$324e,$484e,$4c48,0,4
        dc.w    123,118,134,$3048,$344e,$4a4e,0,4
        dc.w    364,367,350,$4c66,$6266,$5e54,0,5
        dc.w    397,416,419,$1c54,$1a66,$2e66,0,5
        dc.w    411,420,412,$325a,$3e5a,$3c36,0,4
        dc.w    152,161,167,$4618,$485e,$460a,0,7
        dc.w    249,70,248,$4462,$3a4a,$4408,0,3
        dc.w    131,180,123,$2c22,$2a62,$3048,0,5
        dc.w    412,292,295,$3c36,$400a,$3608,0,4
        dc.w    105,255,254,$024c,$005a,$6058,0,8
        dc.w    374,392,390,$083e,$0c5c,$0652,0,6
        dc.w    212,218,93,$725e,$085e,$064a,0,3
        dc.w    313,312,323,$503c,$462a,$4c48,0,6
        dc.w    11,9,24,$143c,$0e36,$2e66,0,7
        dc.w    13,19,28,$4a22,$4618,$7614,0,8
        dc.w    241,364,332,$3a58,$4c66,$4e54,0,5
        dc.w    398,419,289,$2e54,$2e66,$4258,0,5
        dc.w    242,243,197,$3e2c,$4c52,$224e,0,7
        dc.w    339,345,316,$7452,$705c,$743e,0,7
        dc.w    195,206,208,$225e,$360c,$423c,0,8
        dc.w    267,284,283,$5a4e,$3252,$3e2a,0,6
        dc.w    403,393,382,$3068,$2a68,$2e34,0,8
        dc.w    320,375,229,$041e,$062a,$020c,0,7
        dc.w    93,92,212,$064a,$7248,$725e,0,3
        dc.w    334,314,215,$6040,$622e,$4c2c,0,4
        dc.w    354,362,357,$3e36,$3e5a,$485a,0,3
        dc.w    326,327,324,$5068,$525c,$503e,0,6
        dc.w    228,316,345,$042c,$743e,$705c,0,4
        dc.w    350,332,364,$5e54,$4e54,$4c66,0,5
        dc.w    419,398,397,$2e66,$2e54,$1c54,0,5
        dc.w    113,137,172,$7030,$6e36,$6c12,0,7
        dc.w    389,395,393,$2c3e,$2a5c,$2a68,0,5
        dc.w    82,83,80,$680a,$060a,$7e7a,0,4
        dc.w    248,247,354,$4408,$3c0a,$3e36,0,3
        dc.w    401,384,385,$2e48,$342a,$2c3c,0,5
        dc.w    105,155,298,$024c,$444c,$2052,0,8
        dc.w    317,319,226,$762a,$761e,$7a0c,0,6
        dc.w    115,137,143,$4e66,$6e36,$683c,0,5
        dc.w    311,326,328,$4c34,$5068,$4c68,0,7
        dc.w    69,84,71,$4c5e,$606c,$7e6c,0,3
        dc.w    66,68,65,$7e6c,$606c,$4c5e,0,8
        dc.w    154,157,66,$305e,$1c6c,$7e6c,0,8
        dc.w    71,158,156,$7e6c,$1c6c,$305e,0,3
        dc.w    229,224,222,$020c,$0676,$0270,0,6
        dc.w    142,131,182,$3e24,$2c22,$3834,0,3
        dc.w    24,201,202,$2e66,$3874,$381a,0,8
        dc.w    28,41,13,$7614,$7a1c,$4a22,0,8
        dc.w    105,67,87,$024c,$384c,$4648,0,8
        dc.w    119,21,126,$160e,$0210,$2a0a,0,7
        dc.w    367,366,357,$6266,$6458,$485a,0,3
        dc.w    411,415,416,$325a,$1858,$1a66,0,3
        dc.w    235,234,198,$2462,$2a72,$2458,0,7
        dc.w    268,281,282,$5858,$5072,$5862,0,5
        dc.w    72,9,2,$0e12,$0e36,$0a30,0,8
        dc.w    78,70,106,$4644,$3a4a,$7e4c,0,3
        dc.w    59,60,76,$1c7a,$187a,$183c,0,4
        dc.w    171,166,165,$643c,$647a,$607a,0,4
        dc.w    296,255,105,$1c58,$005a,$024c,0,8
        dc.w    91,18,13,$5262,$4c48,$4a22,0,8
        dc.w    249,67,87,$4462,$384c,$4648,0,8
        dc.w    106,159,176,$7e4c,$424a,$3644,0,3
        dc.w    369,415,405,$0846,$1858,$1a44,0,4
        dc.w    223,226,220,$7476,$7a0c,$7870,0,5
        dc.w    288,283,284,$4230,$3e2a,$3252,0,4
        dc.w    0,1,2,$3032,$2c30,$0a30,0,7
        dc.w    123,145,144,$3048,$2a26,$1e28,0,4
        dc.w    137,164,173,$6e36,$6c36,$6c12,0,6
        dc.w    164,286,303,$6c36,$6254,$5e60,0,6
        dc.w    413,420,411,$3e3c,$3e5a,$325a,0,8
        dc.w    125,121,127,$2a02,$167e,$140e,0,4
        dc.w    78,70,249,$4644,$3a4a,$4462,0,3
        dc.w    243,242,245,$4c52,$3e2c,$3a30,0,5
        dc.w    74,57,9,$0e12,$0e36,$0e36,0,7
        dc.w    383,275,274,$3e54,$4e10,$461c,0,4
        dc.w    38,32,35,$680e,$667e,$5202,0,4
        dc.w    295,159,301,$3608,$424a,$3a5a,0,3
        dc.w    127,128,125,$140e,$2a12,$2a02,0,4
        dc.w    36,32,33,$6608,$667e,$7e7a,0,8
        dc.w    33,121,124,$7e7a,$167e,$1608,0,8
        dc.w    35,37,38,$5202,$5212,$680e,0,4
        dc.w    352,351,342,$7c7e,$7e7c,$0444,0,5
        dc.w    134,141,123,$4a4e,$484a,$3048,0,4
        dc.w    333,237,322,$4602,$3a6e,$3a6e,0,5
        dc.w    402,302,400,$426e,$426e,$3602,0,6
        dc.w    316,337,347,$743e,$7464,$747e,0,5
        dc.w    271,378,274,$441a,$402c,$461c,0,5
        dc.w    28,31,34,$7614,$660e,$520a,0,7
        dc.w    115,263,269,$4e66,$4274,$5076,0,5
        dc.w    46,47,18,$5c28,$5226,$4c48,0,4
        dc.w    357,362,353,$485a,$3e5a,$3e3c,0,8
        dc.w    322,330,333,$3a6e,$487e,$4602,0,5
        dc.w    400,399,402,$3602,$347e,$426e,0,6
        dc.w    18,16,6,$4c48,$344a,$324e,0,4
        dc.w    204,306,202,$341a,$3a2c,$381a,0,7
        dc.w    21,146,131,$0210,$2a1a,$2c22,0,7
        dc.w    224,221,257,$0676,$0268,$081a,0,6
        dc.w    203,202,200,$3010,$381a,$2a76,0,6
        dc.w    48,218,212,$0460,$085e,$725e,0,4
        dc.w    303,304,164,$5e60,$6266,$6c36,0,5
        dc.w    231,226,225,$761a,$7a0c,$741a,0,5
        dc.w    155,105,177,$444c,$024c,$3648,0,8
        dc.w    390,374,228,$0652,$083e,$042c,0,6
        dc.w    259,262,48,$1612,$1600,$0460,0,4
        dc.w    80,79,82,$7e7a,$667a,$680a,0,4
        dc.w    168,169,80,$140a,$167a,$7e7a,0,4
        dc.w    269,271,272,$5076,$441a,$4e10,0,4
        dc.w    36,35,32,$6608,$5202,$667e,0,8
        dc.w    125,124,121,$2a02,$1608,$167e,0,8
        dc.w    389,381,395,$2c3e,$2e56,$2a5c,0,8
        dc.w    204,205,310,$341a,$2e10,$3e54,0,5
        dc.w    327,309,324,$525c,$4e56,$503e,0,6
        dc.w    348,320,321,$027e,$041e,$062a,0,8
        dc.w    318,319,343,$742a,$761e,$787e,0,7
        dc.w    364,357,366,$4c66,$485a,$6458,0,8
        dc.w    415,411,419,$1858,$325a,$2e66,0,8
        dc.w    274,265,276,$461c,$3e1e,$440c,0,6
        dc.w    13,45,18,$4a22,$4430,$4c48,0,3
        dc.w    309,327,345,$4e56,$525c,$705c,0,3
        dc.w    392,395,381,$0c5c,$2a5c,$2e56,0,3
        dc.w    200,201,24,$2a76,$3874,$2e66,0,5
        dc.w    229,230,257,$020c,$0418,$081a,0,7
        dc.w    21,28,36,$0210,$7614,$6608,0,8
        dc.w    274,379,383,$461c,$442a,$3e54,0,6
        dc.w    245,244,236,$3a30,$3224,$2670,0,8
        dc.w    285,287,288,$5670,$4a24,$4230,0,8
        dc.w    43,21,129,$0414,$0210,$021c,0,5
        dc.w    210,204,206,$3c1e,$341a,$360c,0,8
        dc.w    346,344,334,$6a68,$6a4a,$6040,0,4
        dc.w    213,216,48,$6872,$6600,$0460,0,4
        dc.w    257,374,336,$081a,$083e,$0268,0,8
        dc.w    1,0,3,$2c30,$3032,$7e30,0,6
        dc.w    264,387,388,$302c,$1842,$2840,0,5
        dc.w    366,367,364,$6458,$6266,$4c66,0,8
        dc.w    419,416,415,$2e66,$1a66,$1858,0,8
        dc.w    234,236,244,$2a72,$2670,$3224,0,5
        dc.w    287,285,281,$4a24,$5670,$5072,0,4
        dc.w    316,339,315,$743e,$7452,$702e,0,5
        dc.w    222,220,226,$0270,$7870,$7a0c,0,4
        dc.w    161,165,166,$485e,$607a,$647a,0,3
        dc.w    310,307,204,$3e54,$382a,$341a,0,7
        dc.w    60,59,54,$187a,$1c7a,$325e,0,4
        dc.w    308,202,306,$4a1e,$381a,$3a2c,0,4
        dc.w    38,37,43,$680e,$5212,$0414,0,3
        dc.w    171,189,164,$643c,$5240,$6c36,0,5
        dc.w    292,412,413,$400a,$3c36,$3e3c,0,6
        dc.w    353,354,247,$3e3c,$3e36,$3c0a,0,5
        dc.w    356,363,367,$6244,$6048,$6266,0,5
        dc.w    414,405,416,$1c48,$1a44,$1a66,0,6
        dc.w    359,354,357,$442e,$3e36,$485a,0,3
        dc.w    411,412,409,$325a,$3c36,$362e,0,3
        dc.w    378,271,377,$402c,$441a,$321e,0,4
        dc.w    334,315,314,$6040,$702e,$622e,0,4
        dc.w    221,222,257,$0268,$0270,$081a,0,7
        dc.w    334,215,325,$6040,$4c2c,$5440,0,4
        dc.w    165,170,171,$607a,$603c,$643c,0,4
        dc.w    83,81,40,$060a,$700a,$7614,0,3
        dc.w    141,147,182,$484a,$3e30,$3834,0,3
        dc.w    240,238,239,$2610,$1c62,$3840,0,8
        dc.w    219,223,225,$7668,$7476,$741a,0,5
        dc.w    166,162,161,$647a,$505e,$485e,0,4
        dc.w    212,214,48,$725e,$7260,$0460,0,4
        dc.w    164,137,183,$6c36,$6e36,$624e,0,6
        dc.w    358,353,247,$443a,$3e3c,$3c0a,0,8
        dc.w    88,9,57,$184e,$0e36,$0e36,0,7
        dc.w    289,284,398,$4258,$3252,$2e54,0,7
        dc.w    173,172,137,$6c12,$6c12,$6e36,0,5
        dc.w    9,72,74,$0e36,$0e12,$0e12,0,7
        dc.w    332,243,241,$4e54,$4c52,$3a58,0,7
        dc.w    254,252,105,$6058,$5c52,$024c,0,8
        dc.w    13,49,37,$4a22,$501a,$5212,0,5
        dc.w    356,366,368,$6244,$6458,$6e44,0,4
        dc.w    95,76,57,$2a40,$183c,$0e36,0,5
        dc.w    80,33,32,$7e7a,$7e7a,$667e,0,7
        dc.w    121,33,80,$167e,$7e7a,$7e7a,0,7
        dc.w    265,288,287,$3e1e,$4230,$4a24,0,4
        dc.w    244,245,210,$3224,$3a30,$3c1e,0,5
        dc.w    175,167,153,$4840,$460a,$4018,0,5
        dc.w    301,159,176,$3a5a,$424a,$3644,0,3
        dc.w    365,373,351,$646e,$7e74,$7e7c,0,8
        dc.w    131,148,128,$2c22,$2c1a,$2a12,0,5
        dc.w    270,274,275,$585e,$461c,$4e10,0,3
        dc.w    177,155,301,$3648,$444c,$3a5a,0,8
        dc.w    54,56,60,$325e,$2c5e,$187a,0,3
        dc.w    357,364,367,$485a,$4c66,$6266,0,3
        dc.w    416,419,411,$1a66,$2e66,$325a,0,3
        dc.w    220,219,225,$7870,$7668,$741a,0,4
        dc.w    76,75,59,$183c,$1c3c,$1c7a,0,5
        dc.w    319,231,226,$761e,$761a,$7a0c,0,7
        dc.w    351,373,417,$7e7c,$7e74,$186e,0,8
        dc.w    271,274,273,$441a,$461c,$4a10,0,6
        dc.w    306,215,308,$3a2c,$4c2c,$4a1e,0,4
        dc.w    377,264,378,$321e,$302c,$402c,0,4
        dc.w    32,79,80,$667e,$667a,$7e7a,0,8
        dc.w    80,169,121,$7e7a,$167a,$167e,0,8
        dc.w    41,28,40,$7a1c,$7614,$7614,0,7
        dc.w    226,229,222,$7a0c,$020c,$0270,0,4
        dc.w    232,57,241,$1650,$0e36,$3a58,0,8
        dc.w    289,164,290,$4258,$6c36,$6650,0,7
        dc.w    67,252,87,$384c,$5c52,$4648,0,3
        dc.w    292,413,410,$400a,$3e3c,$383a,0,8
        dc.w    43,128,127,$0414,$2a12,$140e,0,3
        dc.w    204,202,203,$341a,$381a,$3010,0,7
        dc.w    298,155,177,$2052,$444c,$3648,0,3
        dc.w    286,191,194,$6254,$4e4e,$4a4c,0,4
        dc.w    366,356,367,$6458,$6244,$6266,0,5
        dc.w    405,415,416,$1a44,$1858,$1a66,0,6
        dc.w    87,104,109,$4648,$5c40,$063a,0,8
        dc.w    351,371,365,$7e7c,$6476,$646e,0,8
        dc.w    210,206,209,$3c1e,$360c,$3c0e,0,8
        dc.w    417,418,351,$186e,$1876,$7e7c,0,8
        dc.w    266,276,265,$400e,$440c,$3e1e,0,6
        dc.w    80,83,168,$7e7a,$060a,$140a,0,4
        dc.w    35,36,28,$5202,$6608,$7614,0,8
        dc.w    224,223,220,$0676,$7476,$7870,0,8
        dc.w    354,359,248,$3e36,$442e,$4408,0,3
        dc.w    295,409,412,$3608,$362e,$3c36,0,3
        dc.w    45,13,17,$4430,$4a22,$3c24,0,3
        dc.w    369,370,415,$0846,$0c54,$1858,0,5
        dc.w    100,97,233,$324c,$2e4e,$1a54,0,5
        dc.w    271,380,274,$441a,$4e14,$461c,0,6
        dc.w    106,253,254,$7e4c,$5c54,$6058,0,3
        dc.w    296,297,106,$1c58,$2054,$7e4c,0,3
        dc.w    194,188,286,$4a4c,$5c4e,$6254,0,6
        dc.w    9,88,195,$0e36,$184e,$225e,0,6
        dc.w    219,221,224,$7668,$0268,$0676,0,8
        dc.w    229,230,320,$020c,$0418,$041e,0,5
        dc.w    45,44,16,$4430,$3c30,$344a,0,3
        dc.w    307,306,204,$382a,$3a2c,$341a,0,6
        dc.w    105,298,296,$024c,$2052,$1c58,0,8
        dc.w    233,94,100,$1a54,$1e4e,$324c,0,7
        dc.w    318,321,320,$742a,$062a,$041e,0,4
        dc.w    305,304,291,$4240,$6266,$5610,0,8
        dc.w    409,410,411,$362e,$383a,$325a,0,8
        dc.w    228,314,215,$042c,$622e,$4c2c,0,6
        dc.w    274,378,379,$461c,$402c,$442a,0,5
        dc.w    316,315,225,$743e,$702e,$741a,0,7
        dc.w    204,195,205,$341a,$225e,$2e10,0,4
        dc.w    183,137,270,$624e,$6e36,$585e,0,6
        dc.w    168,83,43,$140a,$060a,$0414,0,3
        dc.w    226,231,230,$7a0c,$761a,$0418,0,3
        dc.w    88,197,195,$184e,$224e,$225e,0,8
        dc.w    210,312,311,$3c1e,$462a,$4c34,0,8
        dc.w    204,203,200,$341a,$3010,$2a76,0,7
        dc.w    164,151,174,$6c36,$7030,$6e06,0,6
        dc.w    121,169,127,$167e,$167a,$140e,0,7
        dc.w    38,79,32,$680e,$667a,$667e,0,5
        dc.w    357,358,359,$485a,$443a,$442e,0,8
        dc.w    175,189,164,$4840,$5240,$6c36,0,6
        dc.w    420,289,419,$3e5a,$4258,$2e66,0,7
        dc.w    228,374,257,$042c,$083e,$081a,0,4
        dc.w    40,43,83,$7614,$0414,$060a,0,3
        dc.w    232,236,234,$1650,$2670,$2a72,0,6
        dc.w    281,285,290,$5072,$5670,$6650,0,5
        dc.w    241,362,364,$3a58,$3e5a,$4c66,0,8
        dc.w    353,362,354,$3e3c,$3e5a,$3e36,0,5
        dc.w    189,175,155,$5240,$4840,$444c,0,5
        dc.w    269,273,274,$5076,$4a10,$461c,0,6
        dc.w    270,267,183,$585e,$5a4e,$624e,0,8
        dc.w    420,413,412,$3e5a,$3e3c,$3c36,0,6
        dc.w    57,95,77,$0e36,$2a40,$3240,0,5
        dc.w    262,261,48,$1600,$1472,$0460,0,4
        dc.w    73,50,57,$0e06,$0a30,$0e36,0,7
        dc.w    416,415,370,$1a66,$1858,$0c54,0,3
        dc.w    144,145,42,$1e28,$2a26,$7e22,0,4
        dc.w    353,358,357,$3e3c,$443a,$485a,0,8
        dc.w    84,68,66,$606c,$606c,$7e6c,0,5
        dc.w    66,71,84,$7e6c,$7e6c,$606c,0,5
        dc.w    158,71,66,$1c6c,$7e6c,$7e6c,0,5
        dc.w    66,157,158,$7e6c,$1c6c,$1c6c,0,5
        dc.w    42,47,46,$7e22,$5226,$5c28,0,4
        dc.w    382,384,265,$2e34,$342a,$3e1e,0,7
        dc.w    303,282,304,$5e60,$5862,$6266,0,4
        dc.w    320,319,318,$041e,$761e,$742a,0,4
        dc.w    197,88,232,$224e,$184e,$1650,0,7
        dc.w    137,164,178,$6e36,$6c36,$6c26,0,6
        dc.w    13,17,89,$4a22,$3c24,$3c2e,0,3
        dc.w    86,57,9,$0e26,$0e36,$0e36,0,7
        dc.w    363,341,342,$6048,$7444,$0444,0,6
        dc.w    201,202,306,$3874,$381a,$3a2c,0,4
        dc.w    378,271,263,$402c,$441a,$4274,0,4
        dc.w    264,376,228,$302c,$182e,$042c,0,7
        dc.w    67,77,95,$384c,$3240,$2a40,0,4
        dc.w    420,419,411,$3e5a,$2e66,$325a,0,8
        dc.w    78,87,252,$4644,$4648,$5c52,0,3
        dc.w    224,220,219,$0676,$7870,$7668,0,6
        dc.w    141,142,147,$484a,$3e24,$3e30,0,3
        dc.w    316,225,337,$743e,$741a,$7464,0,7
        dc.w    172,163,113,$6c12,$6e06,$7030,0,4
        dc.w    290,183,267,$6650,$624e,$5a4e,0,7
        dc.w    178,179,137,$6c26,$6e26,$6e36,0,5
        dc.w    9,85,86,$0e36,$0e26,$0e26,0,7
        dc.w    410,409,295,$383a,$362e,$3608,0,7
        dc.w    411,410,413,$325a,$383a,$3e3c,0,8
        dc.w    298,177,176,$2052,$3648,$3644,0,4
        dc.w    364,362,357,$4c66,$3e5a,$485a,0,8
        dc.w    252,253,78,$5c52,$5c54,$4644,0,5
        dc.w    249,248,251,$4462,$4408,$4602,0,4
        dc.w    270,279,267,$585e,$5a4e,$5a4e,0,6
        dc.w    176,297,298,$3644,$2054,$2052,0,6
        dc.w    197,196,195,$224e,$224e,$225e,0,5
        dc.w    248,359,358,$4408,$442e,$443a,0,8
        dc.w    44,17,16,$3c30,$3c24,$344a,0,4
        dc.w    69,65,68,$4c5e,$4c5e,$606c,0,4
        dc.w    68,84,69,$606c,$606c,$4c5e,0,4
        dc.w    157,154,156,$1c6c,$305e,$305e,0,5
        dc.w    156,158,157,$305e,$1c6c,$1c6c,0,5
        dc.w    279,270,268,$5a4e,$585e,$5858,0,6
        dc.w    43,40,38,$0414,$7614,$680e,0,8
        dc.w    110,109,104,$743a,$063a,$5c40,0,8
        dc.w    198,195,196,$2458,$225e,$224e,0,7
        dc.w    294,176,177,$3664,$3644,$3648,0,5
        dc.w    221,222,224,$0268,$0270,$0676,0,7
        dc.w    209,312,210,$3c0e,$462a,$3c1e,0,8
        dc.w    87,78,249,$4648,$4644,$4462,0,7
        dc.w    105,255,108,$024c,$005a,$063c,0,5
        dc.w    189,171,170,$5240,$643c,$603c,0,7
        dc.w    67,96,94,$384c,$244c,$1e4e,0,4
        dc.w    188,190,155,$5c4e,$564c,$444c,0,5
        dc.w    14,13,18,$4852,$4a22,$4c48,0,3
        dc.w    365,371,367,$646e,$6476,$6266,0,5
        dc.w    418,417,416,$1876,$186e,$1a66,0,7
        dc.w    300,295,294,$3602,$3608,$3664,0,5
        dc.w    77,67,70,$3240,$384c,$3a4a,0,4
        dc.w    111,256,107,$784c,$7a5a,$743c,0,6
        dc.w    230,229,226,$0418,$020c,$7a0c,0,4
        dc.w    108,103,78,$063c,$5840,$4644,0,3
        dc.w    155,175,159,$444c,$4840,$424a,0,6
        dc.w    108,107,103,$063c,$743c,$5840,0,4
        dc.w    174,163,172,$6e06,$6e06,$6c12,0,5
        dc.w    53,52,55,$3618,$2c16,$3c18,0,7
        dc.w    153,160,152,$4018,$5016,$4618,0,7
        dc.w    72,58,73,$0e12,$0e06,$0e06,0,7
        dc.w    295,294,301,$3608,$3664,$3a5a,0,8
        dc.w    324,325,215,$503e,$5440,$4c2c,0,4
        dc.w    264,388,389,$302c,$2840,$2c3e,0,5
        dc.w    15,51,5,$3452,$3436,$3236,0,4
        dc.w    62,14,30,$4836,$4852,$4a52,0,5
        dc.w    120,122,149,$3252,$3452,$3436,0,4
        dc.w    133,150,139,$4a36,$4836,$4852,0,5
        dc.w    265,384,266,$3e1e,$342a,$400e,0,8
        dc.w    416,372,419,$1a66,$7e6e,$2e66,0,3
        dc.w    182,147,142,$3834,$3e30,$3e24,0,3
        dc.w    177,184,186,$3648,$2040,$2e40,0,8
        dc.w    364,372,367,$4c66,$7e6e,$6266,0,3
        dc.w    75,76,95,$1c3c,$183c,$2a40,0,7
        dc.w    5,12,15,$3236,$3252,$3452,0,4
        dc.w    30,26,62,$4a52,$4a36,$4836,0,5
        dc.w    149,116,120,$3436,$3236,$3252,0,4
        dc.w    139,140,133,$4852,$4a52,$4a36,0,5
        dc.w    219,220,223,$7668,$7870,$7476,0,7
        dc.w    242,245,239,$3e2c,$3a30,$3840,0,5
        dc.w    222,221,219,$0270,$0268,$7668,0,4
        dc.w    392,374,228,$0c5c,$083e,$042c,0,4
        dc.w    109,184,177,$063a,$2040,$3648,0,8
        dc.w    104,87,102,$5c40,$4648,$4e40,0,8
        dc.w    288,283,305,$4230,$3e2a,$4240,0,4
        dc.w    176,294,301,$3644,$3664,$3a5a,0,3
        dc.w    88,197,198,$184e,$224e,$2458,0,8
        dc.w    17,44,45,$3c24,$3c30,$4430,0,3
        dc.w    108,185,184,$063c,$2440,$2040,0,8
        dc.w    183,280,268,$624e,$6258,$5858,0,8
        dc.w    172,173,174,$6c12,$6c12,$6e06,0,5
        dc.w    73,74,72,$0e06,$0e12,$0e12,0,7
        dc.w    268,267,279,$5858,$5a4e,$5a4e,0,6
        dc.w    184,109,108,$2040,$063a,$063c,0,6
        dc.w    96,100,94,$244c,$324c,$1e4e,0,8
        dc.w    194,190,188,$4a4c,$564c,$5c4e,0,7
        dc.w    104,103,107,$5c40,$5840,$743c,0,8
        dc.w    196,197,198,$224e,$224e,$2458,0,7
        dc.w    376,386,387,$182e,$143a,$1842,0,4
        dc.w    301,294,177,$3a5a,$3664,$3648,0,8
        dc.w    268,267,183,$5858,$5a4e,$624e,0,8
        dc.w    40,81,82,$7614,$700a,$680a,0,3
        dc.w    269,272,273,$5076,$4e10,$4a10,0,7
        dc.w    350,363,356,$5e54,$6048,$6244,0,7
        dc.w    397,414,405,$1c54,$1c48,$1a44,0,7
        dc.w    198,199,88,$2458,$1a58,$184e,0,8
        dc.w    40,43,37,$7614,$0414,$5212,0,3
        dc.w    195,198,197,$225e,$2458,$224e,0,4
        dc.w    267,268,270,$5a4e,$5858,$585e,0,6
        dc.w    215,306,228,$4c2c,$3a2c,$042c,0,8
        dc.w    2,58,72,$0a30,$0e06,$0e12,0,3
        dc.w    89,90,13,$3c2e,$422e,$4a22,0,3
        dc.w    155,194,191,$444c,$4a4c,$4e4e,0,5
        dc.w    43,127,168,$0414,$140e,$140a,0,3
        dc.w    219,220,222,$7668,$7870,$0270,0,4
        dc.w    174,173,164,$6e06,$6c12,$6c36,0,3
        dc.w    228,378,264,$042c,$402c,$302c,0,8
        dc.w    246,247,353,$3c1c,$3c0a,$3e3c,0,8
        dc.w    303,286,188,$5e60,$6254,$5c4e,0,3
        dc.w    235,236,234,$2462,$2670,$2a72,0,5
        dc.w    285,282,281,$5670,$5862,$5072,0,4
        dc.w    107,110,104,$743c,$743a,$5c40,0,6
        dc.w    82,38,40,$680a,$680e,$7614,0,3
        dc.w    97,100,67,$2e4e,$324c,$384c,0,5
        dc.w    100,96,67,$324c,$244c,$384c,0,8
        dc.w    190,194,155,$564c,$4a4c,$444c,0,7
        dc.w    94,233,238,$1e4e,$1a54,$1c62,0,3
        dc.w    57,75,95,$0e36,$1c3c,$2a40,0,5
        dc.w    170,164,189,$603c,$6c36,$5240,0,6
        dc.w    21,124,125,$0210,$1608,$2a02,0,8
        dc.w    13,90,45,$4a22,$422e,$4430,0,5
        dc.w    250,251,248,$4674,$4602,$4408,0,8
        dc.w    107,108,109,$743c,$063c,$063a,0,6
        dc.w    169,168,127,$167a,$140a,$140e,0,7
        dc.w    109,105,108,$063a,$024c,$063c,0,5
        dc.w    38,82,79,$680e,$680a,$667a,0,5
        dc.w    295,300,299,$3608,$3602,$3674,0,6
        dc.w    413,292,293,$3e3c,$400a,$401c,0,8
        dc.w    57,74,73,$0e36,$0e12,$0e06,0,4
        dc.w    334,335,315,$6040,$683a,$702e,0,4
        dc.w    408,407,406,$1e26,$1c18,$1c30,0,3
        dc.w    250,248,249,$4674,$4408,$4462,0,8
        dc.w    109,110,107,$063a,$743a,$743c,0,6
        dc.w    271,273,272,$441a,$4a10,$4e10,0,8
        dc.w    87,78,101,$4648,$4644,$4e40,0,8
        dc.w    110,111,107,$743a,$784c,$743c,0,5
        dc.w    294,295,299,$3664,$3608,$3674,0,8
        dc.w    251,250,249,$4602,$4674,$4462,0,7
        dc.w    294,299,300,$3664,$3674,$3602,0,4
        dc.w    187,176,177,$2e40,$3644,$3648,0,8
        dc.w    186,184,185,$2e40,$2040,$2440,0,7
        dc.w    103,104,102,$5840,$5c40,$4e40,0,7
        dc.w    185,108,176,$2440,$063c,$3644,0,3
        dc.w    266,384,385,$400e,$342a,$2c3c,0,5
        dc.w    101,102,87,$4e40,$4e40,$4648,0,6
        dc.w    185,187,186,$2440,$2e40,$2e40,0,7
        dc.w    187,185,176,$2e40,$2440,$3644,0,3
        dc.w    177,186,187,$3648,$2e40,$2e40,0,7
        dc.w    360,361,355,$5e26,$6018,$6030,0,8
        dc.w    103,101,78,$5840,$4e40,$4644,0,3
        dc.w    102,101,103,$4e40,$4e40,$5840,0,7
        dc.w    55,61,77,$3c18,$360a,$3240,0,4
        dc.w    95,98,77,$2a40,$3040,$3240,0,5
        dc.w    313,312,209,$503c,$462a,$3c0e,0,8
        dc.w    181,142,147,$3e2e,$3e24,$3e30,0,6
        dc.w    175,192,189,$4840,$4c40,$5240,0,5
        dc.w    253,252,254,$5c54,$5c52,$6058,0,5
        dc.w    296,298,297,$1c58,$2052,$2054,0,6
        dc.w    89,17,44,$3c2e,$3c24,$3c30,0,5
        dc.w    369,356,368,$0846,$6244,$6e44,0,8
        dc.w    44,45,90,$3c30,$4430,$422e,0,4
        dc.w    77,98,99,$3240,$3040,$2c40,0,7
        dc.w    81,83,82,$700a,$060a,$680a,0,3
        dc.w    175,193,192,$4840,$4e40,$4c40,0,7
        dc.w    90,89,44,$422e,$3c2e,$3c30,0,4
        dc.w    95,99,98,$2a40,$2c40,$3040,0,7
        dc.w    192,193,189,$4c40,$4e40,$5240,0,7
        dc.w    99,95,77,$2c40,$2a40,$3240,0,7
        dc.w    175,189,193,$4840,$5240,$4e40,0,7
        section code,code
