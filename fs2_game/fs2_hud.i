        section code,code
fs2_draw_cockpit_hud:
.hud_normal:
        ; Synchronizuj licznik pasa HUD-a z c2p_hud_split_to_aga (zero zbednego rysowania w polowie klatek!)
        move.b  c2p_hud_cnt,d0
        addq.b  #1,d0
        and.b   #3,d0
        move.b  d0,c2p_hud_cnt
        cmp.b   #2,d0
        shs     c2p_hud_now
        eor.b   #1,c2p_hud_now          ; 1 = w tej klatce rysujemy i wysylamy pas Y=384..479
        tst.b   c2p_hud_now
        beq.w   .skip_hud_clr
        movem.l d0-d7/a0-a5,-(sp)
        ; Cale pasmo konsoli HUD (X=0..639, Y=384..479 -> 61440 B = 64 * 20 * 48 B)
        ; Szybkie czyszczenie 12-rejestrowym movem.l zamiast 3 osobnych petli!
        lea     chunky_buf+307200,a0
        move.l  #$80808080,d0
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
        move.w  #64-1,a1
.hb_clr:
        REPT 20
        movem.l d0-d7/a2-a5,-(a0)
        ENDR
        subq.w  #1,a1
        cmpa.w  #-1,a1
        bne.s   .hb_clr
        ; Podwojna pozioma linia odciecia konsoli na Y=384 (jasna ramka + cien)
        lea     chunky_buf+384*640,a0
        move.l  #$92929292,d0           ; kolor 146 (ramka MFD)
        move.l  #$90909090,d1           ; kolor 144 (cien pod ramka)
        move.w  #159,d2                 ; 160 * 4 = 640 px
.hb_ln: move.l  d0,(a0)+
        move.l  d1,636(a0)
        dbf     d2,.hb_ln
        movem.l (sp)+,d0-d7/a0-a5
.skip_hud_clr:

        ; Waski gorny pasek taktyczny HUD (Y=0..27, 17920 B) — RYSUJ TYLKO ZMIANY (dirty-check)!
        ; W 98% klatek lotu oszczedza 17920 B zapisu do pamieci!
        move.b  se_wave,d0
        cmp.b   hud_tb_lwave,d0
        bne.s   .ht_do_dirty
        move.l  se_msg_ptr,d0
        tst.w   se_msg_timer
        bne.s   .ht_chk_ptr
        moveq   #0,d0
.ht_chk_ptr:
        cmp.l   hud_tb_lptr,d0
        beq.w   .ht_skip_all
.ht_do_dirty:
        move.b  se_wave,hud_tb_lwave
        move.l  se_msg_ptr,d0
        tst.w   se_msg_timer
        bne.s   .ht_sv_p
        moveq   #0,d0
.ht_sv_p:
        move.l  d0,hud_tb_lptr
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #27,d0
        lea     chunky_buf,a0
        move.l  #$80808080,d1
.ht_row:move.w  #159,d2                 ; 160 * 4 = 640 B (dokladnie 28 linii = 17920 B!)
.ht_col:move.l  d1,(a0)+
        dbf     d2,.ht_col
        dbf     d0,.ht_row
        lea     chunky_buf+26*640,a0
        move.l  #$90909090,d0           ; cien nad ramka
        move.l  #$92929292,d1           ; jasna ramka MFD na Y=27
        move.w  #159,d2
.ht_ln: move.l  d0,(a0)+
        move.l  d1,636(a0)
        dbf     d2,.ht_ln
        ; Tekst radiowy na belce (jezeli aktywny)
        tst.w   se_msg_timer
        beq.s   .ht_no_msg
        move.l  se_msg_ptr,d0
        beq.s   .ht_no_msg
        move.l  d0,a2
        lea     chunky_buf+8*640+16,a3
        jsr     fs2_draw_mini_text
.ht_no_msg:
        ; Wskaznik fali (FALA 1/3..3/3) w prawym rogu belki
        moveq   #0,d0
        move.b  se_wave,d0
        cmp.b   #2,d0
        ble.s   .ht_wv_ok
        moveq   #2,d0
.ht_wv_ok:
        add.b   #'1',d0
        lea     hud_wave_lbl,a2
        move.b  d0,5(a2)
        lea     chunky_buf+8*640+540,a3
        jsr     fs2_draw_mini_text
        movem.l (sp)+,d0-d7/a0-a5
.ht_skip_all:
        movem.l d0-d7/a0-a5,-(sp)
        clr.w   cam_ox
        clr.w   cam_oy
        move.w  #-150,cam_oz
        clr.w   cam_sin
        move.w  #256,cam_cos

        ; (SPR0..SPR7 sterowane przez bm_update_sprites w 50 Hz — NIE wylaczamy DMAF_SPRITE!)


        tst.b   in_title_menu
        bne.w   .hud_end

        lea     chunky_buf,a5


        ; --- Sterylnie czysta rama owiewki i 3 zamkniete panele MFD konsoli ---
        move.w  ship_bank,d6
        asr.w   #1,d6

        ; 1. Gorny lewy i prawy naroznik owiewki
        ; 1. Rozporki szyby kokpitu TYLKO w widoku FPP i OD Y=28 (nie wchodza na gorna belke!)
        tst.b   fs2_chase_cam
        bne.s   .skip_struts
        moveq   #0,d0
        move.w  #102,d1
        sub.w   d6,d1
        move.w  #88,d2
        moveq   #28,d3
        bsr.w   hud_draw_strut

        move.w  #551,d0
        moveq   #28,d1
        move.w  #639,d2
        move.w  #102,d3
        add.w   d6,d3
        bsr.w   hud_draw_strut
.skip_struts:

        ; 2-4. Ramki MFD tylko gdy pas Y=384..479 jest wysylany w tej klatce!
        tst.b   c2p_hud_now
        beq.s   .skip_mfd_rect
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
.skip_mfd_rect:

        ; --- Przestrzenny wskaznik kierunku do celu (WIELKA ZOLTA STRZALKA #25 gdy cel POZA ekranem!) ---
        move.b  #1,spr_hud_active
        move.b  #15,spr_hud_timeout
        clr.b   spr_dir_mask
        clr.b   spr_lock_flag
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
        move.w  d0,d5
        muls.w  12(a3),d5
        move.w  d1,d6
        muls.w  14(a3),d6
        add.l   d6,d5
        move.w  d2,d6
        muls.w  16(a3),d6
        add.l   d6,d5
        asr.l   #8,d5           ; d5 = Z_cam (<0 = za plecami!)
        neg.w   d4              ; dy ekranowe (gora = ujemne)
        ; Jesli cel dokladnie za plecami, wymus kierunek w prawo
        tst.w   d5
        bpl.s   .ar_dir
        move.w  d3,d0
        bpl.s   .zb_x
        neg.w   d0
.zb_x:  move.w  d4,d1
        bpl.s   .zb_y
        neg.w   d1
.zb_y:  cmp.w   #12,d0
        bge.s   .ar_dir
        cmp.w   #12,d1
        bge.s   .ar_dir
        move.w  #100,d3
.ar_dir:
        ; JEDNA duza, wyrazna strzalka naprowadzajaca tuz obok celownika (promien 44 px!)
        move.w  d3,d0
        bpl.s   .ar_ax
        neg.w   d0
.ar_ax: move.w  d4,d1
        bpl.s   .ar_ay
        neg.w   d1
.ar_ay: cmp.w   d1,d0
        blt.w   .ar_vert
        tst.w   d3
        bmi.s   .ar_left
        ; --- PRAWO (->) w (368, 240) - WIELKA ZOLTA (#25 = #FFFF00) ---
        bset    #1,spr_dir_mask
        lea     240*640+368(a5),a0
        moveq   #15,d0
.rp_sh: move.b  #25,-1280(a0)
        move.b  #25,-640(a0)
        move.b  #25,(a0)
        move.b  #25,640(a0)
        move.b  #25,1280(a0)
        addq.l  #1,a0
        dbf     d0,.rp_sh
        moveq   #10,d1
        move.l  a0,a1
        move.l  a0,a2
.rp_hd: move.b  #25,(a1)
        move.b  #25,1(a1)
        move.b  #25,2(a1)
        move.b  #25,(a2)
        move.b  #25,1(a2)
        move.b  #25,2(a2)
        lea     -641(a1),a1
        lea     639(a2),a2
        dbf     d1,.rp_hd
        bra.w   .no_off_ind
.ar_left:
        ; --- LEWO (<-) w (272, 240) - WIELKA ZOLTA (#25 = #FFFF00) ---
        bset    #0,spr_dir_mask
        lea     240*640+272(a5),a0
        moveq   #15,d0
.lp_sh: move.b  #25,-1280(a0)
        move.b  #25,-640(a0)
        move.b  #25,(a0)
        move.b  #25,640(a0)
        move.b  #25,1280(a0)
        subq.l  #1,a0
        dbf     d0,.lp_sh
        moveq   #10,d1
        move.l  a0,a1
        move.l  a0,a2
.lp_hd: move.b  #25,(a1)
        move.b  #25,-1(a1)
        move.b  #25,-2(a1)
        move.b  #25,(a2)
        move.b  #25,-1(a2)
        move.b  #25,-2(a2)
        lea     -639(a1),a1
        lea     641(a2),a2
        dbf     d1,.lp_hd
        bra.w   .no_off_ind
.ar_vert:
        tst.w   d4
        bgt.s   .ar_dn
        ; --- GORA (^) w (320, 192) - WIELKA ZOLTA (#25 = #FFFF00) ---
        bset    #2,spr_dir_mask
        lea     192*640+320(a5),a0
        moveq   #15,d0
.up_sh: move.b  #25,-2(a0)
        move.b  #25,-1(a0)
        move.b  #25,(a0)
        move.b  #25,1(a0)
        move.b  #25,2(a0)
        lea     -640(a0),a0
        dbf     d0,.up_sh
        moveq   #10,d1
        move.l  a0,a1
        move.l  a0,a2
.up_hd: move.b  #25,(a1)
        move.b  #25,-640(a1)
        move.b  #25,-1280(a1)
        move.b  #25,(a2)
        move.b  #25,-640(a2)
        move.b  #25,-1280(a2)
        lea     639(a1),a1
        lea     641(a2),a2
        dbf     d1,.up_hd
        bra.s   .no_off_ind
.ar_dn:
        ; --- DOL (v) w (320, 288) - WIELKA ZOLTA (#25 = #FFFF00) ---
        bset    #3,spr_dir_mask
        lea     288*640+320(a5),a0
        moveq   #15,d0
.dn_sh: move.b  #25,-2(a0)
        move.b  #25,-1(a0)
        move.b  #25,(a0)
        move.b  #25,1(a0)
        move.b  #25,2(a0)
        lea     640(a0),a0
        dbf     d0,.dn_sh
        moveq   #10,d1
        move.l  a0,a1
        move.l  a0,a2
.dn_hd: move.b  #25,(a1)
        move.b  #25,640(a1)
        move.b  #25,1280(a1)
        move.b  #25,(a2)
        move.b  #25,640(a2)
        move.b  #25,1280(a2)
        lea     -641(a1),a1
        lea     -639(a2),a2
        dbf     d1,.dn_hd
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
        move.b  #10,spr_hit_timer       ; SPR1: sprzetowy hit marker X 50 Hz
        move.b  #190,-6*640-6(a0)
        move.b  #190,-5*640-5(a0)
        move.b  #190,-6*640+6(a0)
        move.b  #190,-5*640+5(a0)
        move.b  #190,5*640-5(a0)
        move.b  #190,6*640-6(a0)
        move.b  #190,5*640+5(a0)
        move.b  #190,6*640+6(a0)
.no_hm:
        ; v2.0.7: wskaznik LOCK (SPR2 50 Hz + napis pod celownikiem)
        tst.b   fs2_tgt_onscreen
        beq.s   .no_lk_txt
        move.b  #1,spr_lock_flag        ; SPR2: sprzetowy LOCK 50 Hz
        btst    #2,vbl_tick+3
        beq.s   .no_lk_txt
        movem.l d0-d3/a0-a3,-(sp)
        lea     chunky_buf+260*640+308,a3
        lea     fs2_hud_lock_lbl,a2
        jsr     fs2_draw_mini_text
        movem.l (sp)+,d0-d3/a0-a3
.no_lk_txt:

        ; DUZY portret Solarisa 56x64 pod belka (0% CPU gdy cisza na radiu!)
        tst.w   se_msg_timer
        beq.s   .no_rad_txt
        move.l  se_msg_ptr,d0
        beq.s   .no_rad_txt
        movem.l d0-d5/a0-a1,-(sp)
        bsr.w   hud_draw_talking_face
        movem.l (sp)+,d0-d5/a0-a1
.no_rad_txt:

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

        ; Ultralekki schemat taktyczny 2D celu w okienku MFD (X=167..231, Y=417..471)
        ; Zero obliczen 3D, zero Z-bufora, zero draw_mesh_v2!
        lea     chunky_buf+417*640+167,a0
        moveq   #54,d1
        moveq   #0,d2
.m2_cl: moveq   #15,d0
.m2_cx: move.l  d2,(a0)+
        dbf     d0,.m2_cx
        clr.b   (a0)+
        lea     640-65(a0),a0
        dbf     d1,.m2_cl

        ; Wybierz sylwetke 2D (24x16 px w skali 2x = 48x32 px) wg fs2_tgt_type
        move.b  fs2_tgt_type,d0
        cmp.b   #5,d0
        beq.s   .m2_cap
        cmp.b   #3,d0
        beq.s   .m2_cap
        cmp.b   #2,d0
        beq.s   .m2_cap
        cmp.b   #6,d0
        beq.s   .m2_cap
        cmp.b   #4,d0
        beq.s   .m2_bmb
        lea     hud_ico2d_fgt(pc),a0
        move.b  #188,d4                 ; karmazyn/czerwony (mysliwiec)
        bra.s   .m2_drw
.m2_bmb:lea     hud_ico2d_bmb(pc),a0
        move.b  #190,d4                 ; pomarancz/zloto (bombowiec)
        bra.s   .m2_drw
.m2_cap:lea     hud_ico2d_cap(pc),a0
        move.b  #186,d4                 ; zloty/czerwony (okret liniowy)
.m2_drw:
        ; Narysuj ikone 24x16 w skali 2x (48x32 px) wycentrowana w (175, 428)
        lea     chunky_buf+428*640+175,a1
        moveq   #15,d1                  ; 16 wierszy
.m2_ry: move.b  (a0)+,d2                ; lewy bajt (8 px)
        move.b  (a0)+,d3                ; srodkowy bajt (8 px)
        move.b  (a0)+,d5                ; prawy bajt (8 px)
        move.l  a1,a2
        moveq   #7,d0
.m2_b0: btst    d0,d2
        beq.s   .m2_s0
        move.b  d4,(a2)
        move.b  d4,1(a2)
        move.b  d4,640(a2)
        move.b  d4,641(a2)
.m2_s0: addq.l  #2,a2
        dbf     d0,.m2_b0
        moveq   #7,d0
.m2_b1: btst    d0,d3
        beq.s   .m2_s1
        move.b  d4,(a2)
        move.b  d4,1(a2)
        move.b  d4,640(a2)
        move.b  d4,641(a2)
.m2_s1: addq.l  #2,a2
        dbf     d0,.m2_b1
        moveq   #7,d0
.m2_b2: btst    d0,d5
        beq.s   .m2_s2
        move.b  d4,(a2)
        move.b  d4,1(a2)
        move.b  d4,640(a2)
        move.b  d4,641(a2)
.m2_s2: addq.l  #2,a2
        dbf     d0,.m2_b2
        lea     1280(a1),a1
        dbf     d1,.m2_ry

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

        ; 8. Teksty MFD (Lewy panel X=18..166 -> sprawdzaj REALNA druzyne team=29(a4) i HP!)
        tst.w   fs2_tgt_hull
        bgt.s   .tt_live
        lea     hud_tgt_none(pc),a2
        bra.s   .tt_drw
.tt_live:
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        cmp.b   #1,29(a0,d0.w)
        beq.s   .tt_ene
        lea     hud_tgt_ally(pc),a2
        bra.s   .tt_drw
.tt_ene:
        moveq   #0,d0
        move.b  fs2_tgt_type,d0
        cmp.w   #7,d0
        ble.s   .tt_ok
        moveq   #3,d0                   ; fallback -> QAHTADNAN DESTROYER
.tt_ok: lsl.w   #2,d0
        lea     hud_tgt_ptrs(pc),a0
        move.l  (a0,d0.w),a2
.tt_drw:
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

        ; --- Wizualizacja 4 kwadrantow tarcz wokol sylwetki (Q0=Przod, Q1=Tyl, Q2=Lewa, Q3=Prawa) ---
        ; Q0 (Przod - gora, X=424, Y=417)
        moveq   #0,d2
        move.b  fs2_shd_q0,d2
        beq.s   .no_q0
        move.b  #159,d3
        cmp.b   #14,d2
        bgt.s   .c_q0
        move.b  #190,d3
.c_q0:  move.l  a5,a0
        adda.l  #417*640+424,a0
        subq.w  #1,d2
.lq0:   move.b  d3,(a0)
        move.b  d3,640(a0)
        addq.l  #1,a0
        dbf     d2,.lq0
.no_q0:
        ; Q1 (Tyl - dol, X=424, Y=466)
        moveq   #0,d2
        move.b  fs2_shd_q1,d2
        beq.s   .no_q1
        move.b  #159,d3
        cmp.b   #14,d2
        bgt.s   .c_q1
        move.b  #190,d3
.c_q1:  move.l  a5,a0
        adda.l  #466*640+424,a0
        subq.w  #1,d2
.lq1:   move.b  d3,(a0)
        move.b  d3,640(a0)
        addq.l  #1,a0
        dbf     d2,.lq1
.no_q1:
        ; Q2 (Lewa burta, X=412, Y=428)
        moveq   #0,d2
        move.b  fs2_shd_q2,d2
        beq.s   .no_q2
        move.b  #159,d3
        cmp.b   #14,d2
        bgt.s   .c_q2
        move.b  #190,d3
.c_q2:  move.l  a5,a0
        adda.l  #428*640+412,a0
        subq.w  #1,d2
.lq2:   move.b  d3,(a0)
        move.b  d3,1(a0)
        adda.w  #640,a0
        dbf     d2,.lq2
.no_q2:
        ; Q3 (Prawa burta, X=460, Y=428)
        moveq   #0,d2
        move.b  fs2_shd_q3,d2
        beq.s   .no_q3
        move.b  #159,d3
        cmp.b   #14,d2
        bgt.s   .c_q3
        move.b  #190,d3
.c_q3:  move.l  a5,a0
        adda.l  #428*640+460,a0
        subq.w  #1,d2
.lq3:   move.b  d3,(a0)
        move.b  d3,1(a0)
        adda.w  #640,a0
        dbf     d2,.lq3
.no_q3:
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


; ============================================================================
; hud_draw_talking_face: DUZY kodowany portret Solarisa 56x64 (X=12, Y=34)
;   Pojawia sie TYLKO podczas transmisji radiowej (0% CPU gdy cisza!).
;   se_speaker: 0 = Alpha (ziel./cyjan), 1 = Artemis (nieb.), 2 = Betty (czerw.)
; ============================================================================
hud_draw_talking_face:
        movem.l d0-d5/a0-a1,-(sp)
        lea     chunky_buf+34*640+12,a0
        ; 1. Tlo okienka 56x64 + podwojna ramka MFD #146/#158
        moveq   #63,d1
.hf_bg: move.l  a0,a1
        moveq   #55,d0
        move.b  #132,d2
        cmp.w   #63,d1
        beq.s   .hf_bd
        tst.w   d1
        bne.s   .hf_bx
.hf_bd: move.b  #146,d2
.hf_bx: move.b  d2,(a1)+
        dbf     d0,.hf_bx
        move.b  #146,(a0)
        move.b  #146,55(a0)
        lea     640(a0),a0
        dbf     d1,.hf_bg

        ; 2. Kolory nadawcy (se_speaker)
        move.b  #154,d3                 ; Alpha: cyjanowy wizjer
        move.b  #55,d4                  ; Alpha: zielony helm
        move.b  se_speaker,d0
        beq.s   .hf_col_ok
        cmp.b   #1,d0
        bne.s   .hf_sp2
        move.b  #158,d3                 ; Artemis: jasny niebieski wizjer
        move.b  #111,d4                 ; Artemis: granatowy helm oficera
        bra.s   .hf_col_ok
.hf_sp2:move.b  #190,d3                 ; Betty: zloto-pomaranczowy wizjer
        move.b  #184,d4                 ; Betty: czerwony modul AI
.hf_col_ok:

        ; 3. Kopula helmu / glowa (28x24 na X=26, Y=42)
        lea     chunky_buf+42*640+26,a0
        moveq   #23,d1
.hf_hl: move.l  a0,a1
        moveq   #27,d0
.hf_hx: move.b  d4,(a1)+
        dbf     d0,.hf_hx
        lea     640(a0),a0
        dbf     d1,.hf_hl

        ; 4. Szeroki wizjer z bialym odblaskiem (24x8 na X=28, Y=48)
        lea     chunky_buf+48*640+28,a0
        moveq   #7,d1
.hf_vz: move.l  a0,a1
        moveq   #23,d0
.hf_vx: move.b  d3,(a1)+
        dbf     d0,.hf_vx
        lea     640(a0),a0
        dbf     d1,.hf_vz
        lea     chunky_buf+49*640+30,a0
        move.b  #255,(a0)
        move.b  #255,1(a0)
        move.b  #255,2(a0)
        move.b  #255,640(a0)
        move.b  #255,641(a0)

        ; 5. Ramiona / skafander (40x18 na X=20, Y=74)
        lea     chunky_buf+74*640+20,a0
        moveq   #17,d1
.hf_sh: move.l  a0,a1
        moveq   #39,d0
.hf_sx: move.b  d4,(a1)+
        dbf     d0,.hf_sx
        lea     640(a0),a0
        dbf     d1,.hf_sh

        ; 6. Animowane usta / modulator glosu (3 stany z hw_vbl_cnt!)
        move.w  hw_vbl_cnt+2,d0
        lsr.w   #2,d0
        and.w   #3,d0
        lea     chunky_buf+62*640+33,a0
        move.b  #255,d5
        cmp.w   #0,d0
        beq.s   .hf_m0
        cmp.w   #2,d0
        beq.s   .hf_m2
        ; Usta otwarte: 14x3 px
        moveq   #13,d1
.hf_m1: move.b  d5,(a0,d1.w)
        move.b  d3,640(a0,d1.w)
        move.b  d3,1280(a0,d1.w)
        dbf     d1,.hf_m1
        bra.s   .hf_tx
.hf_m0: ; Usta zamkniete: cienka kreska 14x1
        moveq   #13,d1
.hf_m0l:move.b  d3,(a0,d1.w)
        dbf     d1,.hf_m0l
        bra.s   .hf_tx
.hf_m2: ; Szerokie otwarcie (mocny akcent): 14x5
        moveq   #13,d1
.hf_m2l:move.b  d3,-640(a0,d1.w)
        move.b  d5,(a0,d1.w)
        move.b  d5,640(a0,d1.w)
        move.b  d3,1280(a0,d1.w)
        move.b  d3,1920(a0,d1.w)
        dbf     d1,.hf_m2l

.hf_tx: ; 7. Migajaca dioda transmisji radia TX (X=58..63, Y=38..41)
        btst    #2,hw_vbl_cnt+3
        beq.s   .hf_dn
        lea     chunky_buf+38*640+58,a0
        moveq   #3,d1
.hf_td: move.b  #190,(a0)
        move.b  #190,1(a0)
        move.b  #190,2(a0)
        move.b  #190,3(a0)
        lea     640(a0),a0
        dbf     d1,.hf_td
.hf_dn: movem.l (sp)+,d0-d5/a0-a1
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
        move.b  #255,640(a1)            ; 2x wyzszy, czytelny font 5x10 (koniec migotania na LACE!)
.mt_nx: addq.l  #1,a1
        dbf     d3,.mt_x
        adda.w  #1280-5,a1              ; krok 2 linii w pionie (wysokosc znaku = 10 px)
        dbf     d1,.mt_y
.mt_sp: addq.l  #6,a3
        bra.s   .mt_lp
.mt_dn: movem.l (sp)+,d0-d4/a0-a3
        rts

; ============================================================================
; fs2_draw_pad_badge: duza okragla ikonka przycisku pada 15x15 px (styl THEA1200)
; Wycentrowana pionowo wzgledem czcionki 5x10 (offset y = -2 px)
; Wejscie: d0.b = 'A'/'B'/'X'/'Y', a3 = pozycja tekstu w chunky_buf
; Wyjscie: a3 przesuniete o 19 px w prawo (gotowe na tekst obok ikonki!)
; ============================================================================
fs2_draw_pad_badge:
        movem.l d0-d5/a0-a2,-(sp)
        move.b  #184,d4                 ; domyslnie A = czerwony (203,80,14)
        move.b  #255,d5                 ; kolor literki (bialy)
        cmp.b   #'B',d0
        bne.s   .pb_x
        move.b  #111,d4                 ; B = niebieski (36,85,255)
        bra.s   .pb_col
.pb_x:  cmp.b   #'X',d0
        bne.s   .pb_y
        move.b  #55,d4                  ; X = zielony (36,170,85)
        bra.s   .pb_col
.pb_y:  cmp.b   #'Y',d0
        bne.s   .pb_col
        move.b  #49,d4                  ; Y = zolty (255,170,85)
        move.b  #192,d5                 ; ciemna literka na zoltym tle
.pb_col:
        ; Start 2 linie wyzej (centrowanie 15 px ikonki z 10 px fontem)
        lea     -2*640(a3),a2

        ; Ramka okraglego przycisku 15x15 px (biala obwodka 1 px)
        lea     .pb_ring(pc),a0
        move.l  a2,a1
        moveq   #14,d1
.pr_r:  move.w  (a0)+,d2                ; bity 14..0
        moveq   #14,d3
.pr_c:  btst    d3,d2
        beq.s   .pr_sk
        move.b  #255,(a1)
.pr_sk: addq.l  #1,a1
        dbf     d3,.pr_c
        adda.w  #640-15,a1
        dbf     d1,.pr_r

        ; Wypelnienie kola 15x15 px kolorem przycisku THEA1200
        lea     .pb_mask(pc),a0
        move.l  a2,a1
        moveq   #14,d1
.pb_r:  move.w  (a0)+,d2                ; bity 14..0
        moveq   #14,d3
.pb_c:  btst    d3,d2
        beq.s   .pb_sk
        move.b  d4,(a1)
.pb_sk: addq.l  #1,a1
        dbf     d3,.pb_c
        adda.w  #640-15,a1
        dbf     d1,.pb_r

        ; Duza literka A/B/X/Y (5x10 px, jak czcionka tekstu!) wycentrowana (+5,+2)
        sub.w   #48,d0
        mulu.w  #5,d0
        lea     hud_fnt5x5(pc),a0
        add.w   d0,a0
        lea     2*640+5(a2),a1
        moveq   #4,d1
.pl_y:  move.b  (a0)+,d2
        moveq   #4,d3
.pl_x:  btst    d3,d2
        beq.s   .pl_sk
        move.b  d5,(a1)
        move.b  d5,640(a1)
.pl_sk: addq.l  #1,a1
        dbf     d3,.pl_x
        adda.w  #1280-5,a1
        dbf     d1,.pl_y

        movem.l (sp)+,d0-d5/a0-a2
        adda.w  #19,a3
        rts
.pb_ring:
        dc.w    %000011111110000
        dc.w    %001100000001100
        dc.w    %010000000000010
        dc.w    %010000000000010
        dc.w    %100000000000001
        dc.w    %100000000000001
        dc.w    %100000000000001
        dc.w    %100000000000001
        dc.w    %100000000000001
        dc.w    %100000000000001
        dc.w    %100000000000001
        dc.w    %010000000000010
        dc.w    %010000000000010
        dc.w    %001100000001100
        dc.w    %000011111110000
.pb_mask:
        dc.w    %000000000000000
        dc.w    %000011111110000
        dc.w    %001111111111100
        dc.w    %001111111111100
        dc.w    %011111111111110
        dc.w    %011111111111110
        dc.w    %011111111111110
        dc.w    %011111111111110
        dc.w    %011111111111110
        dc.w    %011111111111110
        dc.w    %011111111111110
        dc.w    %001111111111100
        dc.w    %001111111111100
        dc.w    %000011111110000
        dc.w    %000000000000000
        even

; fs2_draw_pad_hint: rysuje (przycisk) + tekst obok
; Wejscie: d0.b = 'A'/'B'/'X'/'Y', a2 = tekst, a3 = adres w chunky_buf
fs2_draw_pad_hint:
        bsr.w   fs2_draw_pad_badge
        bsr.w   fs2_draw_mini_text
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
hud_tgt_ptrs: dc.l hud_tgt0,hud_tgt1,hud_tgt2,hud_tgt3,hud_tgt4,hud_tgt5,hud_tgt6,hud_tgt7
hud_tgt0:     dc.b "QAHTADNAN RAIDER",0
hud_tgt1:     dc.b "QAHTADNAN RAIDER",0
hud_tgt2:     dc.b "QAHTADNAN DESTROYER",0
hud_tgt3:     dc.b "QAHTADNAN DESTROYER",0
hud_tgt4:     dc.b "QAHTADNAN BOMBER",0
hud_tgt5:     dc.b "QAHTADNAN DESTROYER",0
hud_tgt6:     dc.b "QAHTADNAN CRUISER",0
hud_tgt7:     dc.b "QAHTADNAN STRIKER",0
        even
hud_tgt_ally: dc.b "SOJUSZNIK GTVA",0
hud_tgt_none: dc.b "BRAK WROGOW",0
        even
; Sylwetki taktyczne 2D (24x16 = 3 bajty x 16 wierszy = 48 B kazda)
hud_ico2d_fgt:
        dc.b %00000000,%00011000,%00000000
        dc.b %00000000,%00011000,%00000000
        dc.b %00000000,%00111100,%00000000
        dc.b %00000000,%00100100,%00000000
        dc.b %00000000,%01111110,%00000000
        dc.b %00000001,%11111111,%10000000
        dc.b %00000111,%11000011,%11100000
        dc.b %00011111,%11111111,%11111000
        dc.b %01111111,%11111111,%11111110
        dc.b %11100011,%11111111,%11000111
        dc.b %11000001,%11111111,%10000011
        dc.b %00000001,%11000011,%10000000
        dc.b %00000000,%11011011,%00000000
        dc.b %00000000,%01100110,%00000000
        dc.b %00000000,%00100100,%00000000
        dc.b %00000000,%00000000,%00000000
hud_ico2d_bmb:
        dc.b %00000000,%00000000,%00000000
        dc.b %00000000,%00111100,%00000000
        dc.b %00000000,%01111110,%00000000
        dc.b %00000110,%01100110,%01100000
        dc.b %00001111,%11111111,%11110000
        dc.b %00111111,%11111111,%11111100
        dc.b %01111111,%11000011,%11111110
        dc.b %11111111,%11111111,%11111111
        dc.b %11111111,%11111111,%11111111
        dc.b %01111011,%11111111,%11011110
        dc.b %00110011,%11111111,%11001100
        dc.b %00000011,%11011011,%11000000
        dc.b %00000001,%11011011,%10000000
        dc.b %00000001,%10011001,%10000000
        dc.b %00000000,%00000000,%00000000
        dc.b %00000000,%00000000,%00000000
hud_ico2d_cap:
        dc.b %00000000,%00000000,%00000000
        dc.b %00000000,%00000000,%00000000
        dc.b %00000000,%00111100,%00000000
        dc.b %00000000,%01111110,%00000000
        dc.b %00000111,%11111111,%11100000
        dc.b %00011111,%11000011,%11111000
        dc.b %01111111,%11111111,%11111110
        dc.b %11111111,%11111111,%11111111
        dc.b %11111111,%11111111,%11111111
        dc.b %01111111,%11111111,%11111110
        dc.b %00011111,%11011011,%11111000
        dc.b %00000111,%11000011,%11100000
        dc.b %00000000,%01111110,%00000000
        dc.b %00000000,%00000000,%00000000
        dc.b %00000000,%00000000,%00000000
        dc.b %00000000,%00000000,%00000000
        even
hud_sub_ptrs: dc.l hud_sub0,hud_sub1,hud_sub2,hud_sub3
hud_sub0:     dc.b "SYS: KADLUB GLOWNY",0
hud_sub1:     dc.b "PODSYS  SILNIKI NAPEDOWE",0
hud_sub2:     dc.b "PODSYS  WIEZYCZKI LASER",0
hud_sub3:     dc.b "PODSYS  GENERATOR TARCZ",0
hud_wng_ptrs: dc.l hud_wng0,hud_wng1,hud_wng2
hud_wng0:     dc.b "ALPHA  ATAKUJ MOJ CEL",0
hud_wng1:     dc.b "ALPHA  OSLANIAJ MNIE",0
hud_wng2:     dc.b "ALPHA  FORMACJA ESKADRY",0
        even

fs2_draw_tech_demo_banner:
        rts
        movem.l d0-d3/a0-a3,-(sp)
        ; czysty napis bez ramki
        lea     chunky_buf,a5
        moveq   #0,d0
        move.b  fs2_td_stage,d0
        cmp.b   #5,d0
        ble.s   .td_st_ok
        moveq   #0,d0
.td_st_ok:
        lsl.w   #3,d0
        lea     td_titles(pc),a0
        move.l  (a0,d0.w),a2
        move.l  a5,a3
        adda.l  #15*640+130,a3
        bsr.w   fs2_draw_mini_text
        move.l  4(a0,d0.w),a2
        move.l  a5,a3
        adda.l  #28*640+130,a3
        bsr.w   fs2_draw_mini_text
        movem.l (sp)+,d0-d3/a0-a3
        rts

td_titles:
        dc.l    td_t0, td_d0
        dc.l    td_t1, td_d1
        dc.l    td_t2, td_d2
        dc.l    td_t3, td_d3
        dc.l    td_t4, td_d4
        dc.l    td_t5, td_d5
td_t0:  dc.b "OPERACJA SOLARIS  ETAP 1 Z 6 : PATROL ESKADRY ALPHA",0
td_d0:  dc.b "SEKTOR ALBION  WYKRYTO KONTAKTY NA RADARZE",0
td_t1:  dc.b "OPERACJA SOLARIS  ETAP 2 Z 6 : VIPER DEFENDER MK-IV",0
td_d1:  dc.b "MANEWR UNIKOWY 360  WEJSCIE W STREFE OGNIA",0
td_t2:  dc.b "OPERACJA SOLARIS  ETAP 3 Z 6 : STARCIE KOLOWE",0
td_d2:  dc.b "PRZELOT ESKADRY  ODEJSCIE PO LUKU I NAWROT",0
td_t3:  dc.b "OPERACJA SOLARIS  ETAP 4 Z 6 : ATAK DZIALAMI SUBACH",0
td_d3:  dc.b "TRAFIENIA W TARCZE  PRZEBICIE PANCERZA WROGA",0
td_t4:  dc.b "OPERACJA SOLARIS  ETAP 5 Z 6 : BITWA OKRETOW LINIOWYCH",0
td_d4:  dc.b "SALWA RAKIET MX-50  WIAZKI ENERGETYCZNE BEAM",0
td_t5:  dc.b "OPERACJA SOLARIS  ETAP 6 Z 6 : TRANSMISJA DOWODZTWA",0
td_d5:  dc.b "SEKTOR ZABEZPIECZONY  [F10 = PRZEJMIJ STERY]",0
        even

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
hud_wave_lbl: dc.b "FALA 1/3",0
hud_tb_lwave: dc.b $ff
        even
hud_tb_lptr:  dc.l $ffffffff
        even
        even
fs2_hud_lock_lbl: dc.b "LOCK",0
        even
        even
fs2_num_buf:    dc.b "000",0,0,0
weapon_energy:  dc.w 100
in_title_menu:  dc.b 0,0
        section code,code

