        section code,code
fs2_draw_cockpit_hud:
        movem.l d0-d7/a0-a5,-(sp)
        clr.w   cam_ox
        clr.w   cam_oy
        move.w  #-150,cam_oz
        clr.w   cam_sin
        move.w  #256,cam_cos

        ; Wyzerowanie danych spritow Amigi (usuniecie kursora myszy z ekranu)
        clr.l   $dff144
        clr.l   $dff14c
        move.w  #$0020,$dff096

        tst.b   in_title_menu
        bne.w   .hud_end

        lea     chunky_buf,a5
        ; Smukla rama owiewki FreeSpace Open (SCP) + niski trapezowy pulpit 3D (Y=416..479)
        move.l  a5,a0
        moveq   #0,d1
.st_lp: move.w  d1,d0
        lsr.w   #4,d0
        addq.w  #3,d0
        move.l  a0,a1
        move.l  a0,a2
        adda.w  #639,a2
.st_x:  move.b  #130,(a1)+
        move.b  #130,(a2)
        subq.l  #1,a2
        dbf     d0,.st_x
        move.b  #146,(a1)
        move.b  #146,(a2)
        adda.w  #640,a0
        addq.w  #1,d1
        cmp.w   #416,d1
        blt.s   .st_lp

        ; Dolny trapezowy pulpit 3D Viper Defender (Y=416..479)
        move.l  a5,a0
        adda.l  #416*640,a0
        moveq   #0,d1
.cp_y:  move.w  #64,d2
        sub.w   d1,d2
        lsr.w   #1,d2
        move.l  a0,a1
        adda.w  d2,a1
        move.w  #640,d3
        sub.w   d2,d3
        sub.w   d2,d3
        move.b  #132,d4
        cmp.w   #2,d1
        bgt.s   .cp_c
        move.b  #152,d4
.cp_c:  subq.w  #1,d3
.cp_x:  move.b  d4,(a1)+
        dbf     d3,.cp_x
        move.b  #154,(a0,d2.w)
        move.b  #154,-1(a1)
        adda.w  #640,a0
        addq.w  #1,d1
        cmp.w   #64,d1
        blt.s   .cp_y

        ; Wbudowane ekrany MFD w pulpicie 3D (lewy MFD, srodkowy radar, prawy MFD)
        move.w  #36,d0
        move.w  #422,d1
        move.w  #196,d2
        move.w  #54,d3
        bsr.w   hud_mfd_box
        move.w  #248,d0
        move.w  #386,d1
        move.w  #144,d2
        move.w  #90,d3
        bsr.w   hud_mfd_box
        move.w  #408,d0
        move.w  #422,d1
        move.w  #196,d2
        move.w  #54,d3
        bsr.w   hud_mfd_box

        move.b  #62,d3
        tst.b   target_locked
        beq.s   .xh_c
        move.b  #190,d3
.xh_c:  move.l  a5,a0
        adda.l  #200*640+320,a0
        move.b  #255,(a0)
        move.b  d3,-14(a0)
        move.b  d3,-13(a0)
        move.b  d3,-12(a0)
        move.b  d3,12(a0)
        move.b  d3,13(a0)
        move.b  d3,14(a0)
        move.b  d3,-12*640(a0)
        move.b  d3,-11*640(a0)
        move.b  d3,11*640(a0)
        move.b  d3,12*640(a0)

        ; Lewy luk HUD: PRZEPUSTNICA (ship_throttle), Prawy luk HUD: ENERGIA BRONI (weapon_energy)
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

        ; Gesty, okragly radar 3D na dole posrodku (X=320, Y=324)
        move.l  a5,a0
        adda.l  #431*640+320,a0
        move.w  #-44,d0
.rax:   move.b  #58,(a0,d0.w)
        addq.w  #2,d0
        cmp.w   #44,d0
        ble.s   .rax
        move.w  #-36,d0
.ray:   move.w  d0,d1
        muls.w  #640,d1
        move.b  #58,(a0,d1.l)
        addq.w  #3,d0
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

        ; Kompaktowe narozniki HUD celu (lewy dolny rog - bez wielkich pudelek!)
        move.l  a5,a0
        adda.l  #422*640+36,a0
        bsr.w   .corners
        move.l  a5,a0
        adda.l  #422*640+408,a0
        bsr.w   .corners

        lea     hud_t_tgt(pc),a2
        move.l  a5,a3
        adda.l  #428*640+46,a3
        bsr.w   fs2_draw_mini_text
        moveq   #0,d0
        move.b  fs2_tgt_subsys,d0
        and.w   #3,d0
        lsl.w   #2,d0
        lea     hud_sub_ptrs(pc),a0
        move.l  (a0,d0.w),a2
        move.l  a5,a3
        adda.l  #440*640+46,a3
        bsr.w   fs2_draw_mini_text

        lea     hud_t_shd(pc),a2
        move.l  a5,a3
        adda.l  #428*640+418,a3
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
        adda.l  #440*640+418,a3
        bsr.w   fs2_draw_mini_text

        moveq   #0,d0
        move.b  ship_throttle,d0
        lea     fs2_num_buf,a2
        bsr.w   fs2_u16_to_3dec
        lea     hud_t_spd(pc),a2
        move.l  a5,a3
        adda.l  #16*640+476,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_num_buf,a2
        move.l  a5,a3
        adda.l  #16*640+556,a3
        bsr.w   fs2_draw_mini_text

        lea     hud_t_cmd(pc),a2
        move.l  a5,a3
        adda.l  #16*640+20,a3
        bsr.w   fs2_draw_mini_text

        ; Dynamiczny pasek kadluba namierzonego celu (fs2_tgt_hull)
        move.l  a5,a0
        adda.l  #454*640+46,a0
        move.w  fs2_tgt_hull,d2
        move.b  #190,d3
        bsr.w   .hbar
        ; Pasek przepustnicy
        move.l  a5,a0
        adda.l  #464*640+46,a0
        moveq   #0,d2
        move.b  ship_throttle,d2
        move.b  #62,d3
        bsr.w   .hbar
        ; Pasek tarcz i energii broni gracza
        move.l  a5,a0
        adda.l  #454*640+418,a0
        move.w  player_shield,d2
        move.b  #159,d3
        bsr.w   .hbar
        move.l  a5,a0
        adda.l  #464*640+418,a0
        move.w  weapon_energy,d2
        move.b  #62,d3
        bsr.w   .hbar

        lea     hud_t_ets(pc),a2
        move.l  a5,a3
        adda.l  #28*640+476,a3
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
        adda.l  #28*640+506,a3
        bsr.w   fs2_draw_mini_text
        ; Kropki na radarze 3D w kolorach frakcji (blekit SOLARIS vs szkarlat Shivan)
        lea     fs2_ships,a4
        moveq   #13,d7
.rdl:   tst.w   24(a4)
        ble.s   .rdn
        move.l  (a4),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #8,d0
        asr.l   #5,d0
        move.l  8(a4),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #8,d2
        asr.l   #5,d2
        cmp.w   #-36,d0
        bge.s   .x1
        move.w  #-36,d0
.x1:    cmp.w   #36,d0
        ble.s   .x2
        move.w  #36,d0
.x2:    cmp.w   #-32,d2
        bge.s   .z1
        move.w  #-32,d2
.z1:    cmp.w   #32,d2
        ble.s   .z2
        move.w  #32,d2
.z2:    add.w   #320,d0
        neg.w   d2
        add.w   #431,d2
        muls.w  #640,d2
        add.l   d0,d2
        move.b  #159,d3                 ; SOLARIS = blekit
        cmp.b   #1,29(a4)
        bne.s   .rcol
        move.b  #190,d3                 ; Shivan = szkarlat
.rcol:  move.b  d3,(a5,d2.l)
        move.b  d3,1(a5,d2.l)
        move.b  d3,640(a5,d2.l)
        move.b  d3,641(a5,d2.l)
.rdn:   adda.w  #32,a4
        dbf     d7,.rdl

        ; Ramka sledzenia celu 3D [ ] na szybie FreeSpace Open
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a1
        adda.w  d0,a1
        tst.w   24(a1)
        ble.w   .no_tbox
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
        move.w  d0,d3
        muls.w  12(a0),d3
        move.w  d1,d4
        muls.w  14(a0),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  16(a0),d4
        add.l   d4,d3
        asr.l   #8,d3
        cmp.w   #80,d3
        blt.w   .no_tbox
        move.w  d0,d4
        muls.w  (a0),d4
        move.w  d1,d5
        muls.w  2(a0),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  4(a0),d5
        add.l   d5,d4
        asr.l   #8,d4
        move.w  d0,d5
        muls.w  6(a0),d5
        move.w  d1,d6
        muls.w  8(a0),d6
        add.l   d6,d5
        move.w  d2,d6
        muls.w  10(a0),d6
        add.l   d6,d5
        asr.l   #8,d5
        ext.l   d4
        asl.l   #8,d4
        divs.w  d3,d4
        add.w   #320,d4
        ext.l   d5
        asl.l   #8,d5
        divs.w  d3,d5
        neg.w   d5
        add.w   #200,d5
        cmp.w   #28,d4
        blt.s   .no_tbox
        cmp.w   #612,d4
        bgt.s   .no_tbox
        cmp.w   #28,d5
        blt.s   .no_tbox
        cmp.w   #388,d5
        bgt.s   .no_tbox
        mulu.w  #640,d5
        add.l   d4,d5
        lea     (a5,d5.l),a0
        move.b  #190,-18*640-18(a0)
        move.b  #190,-18*640-17(a0)
        move.b  #190,-18*640-16(a0)
        move.b  #190,-17*640-18(a0)
        move.b  #190,-18*640+18(a0)
        move.b  #190,-18*640+17(a0)
        move.b  #190,-18*640+16(a0)
        move.b  #190,-17*640+18(a0)
        move.b  #190,18*640-18(a0)
        move.b  #190,18*640-17(a0)
        move.b  #190,18*640-16(a0)
        move.b  #190,17*640-18(a0)
        move.b  #190,18*640+18(a0)
        move.b  #190,18*640+17(a0)
        move.b  #190,18*640+16(a0)
        move.b  #190,17*640+18(a0)
.no_tbox:
        ; Znacznik wyprzedzenia celu (FreeSpace Lead Indicator)
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a1
        adda.w  d0,a1
        tst.w   24(a1)
        ble.w   .no_lead
        cmp.b   #1,29(a1)
        bne.w   .no_lead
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
        ; Dodaj wektor predkosci celu * czas dolotu (vx*3, vy*3, vz*3)
        move.w  12(a1),d3
        muls.w  #3,d3
        asr.w   #4,d3
        add.w   d3,d0
        move.w  14(a1),d3
        muls.w  #3,d3
        asr.w   #4,d3
        add.w   d3,d1
        move.w  16(a1),d3
        muls.w  #3,d3
        asr.w   #4,d3
        add.w   d3,d2
        ; Rzutuj punkt wyprzedzenia przez macierz kamery cam_m00
        lea     cam_m00,a0
        move.w  d0,d3
        muls.w  12(a0),d3
        move.w  d1,d4
        muls.w  14(a0),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  16(a0),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; rz
        cmp.w   #80,d3
        blt.w   .no_lead
        move.w  d0,d4
        muls.w  (a0),d4
        move.w  d1,d5
        muls.w  2(a0),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  4(a0),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; rx
        move.w  d0,d5
        muls.w  6(a0),d5
        move.w  d1,d6
        muls.w  8(a0),d6
        add.l   d6,d5
        move.w  d2,d6
        muls.w  10(a0),d6
        add.l   d6,d5
        asr.l   #8,d5                   ; ry
        ext.l   d4
        asl.l   #8,d4
        divs.w  d3,d4
        add.w   #320,d4
        ext.l   d5
        asl.l   #8,d5
        divs.w  d3,d5
        neg.w   d5
        add.w   #200,d5
        cmp.w   #12,d4
        blt.s   .no_lead
        cmp.w   #628,d4
        bgt.s   .no_lead
        cmp.w   #12,d5
        blt.s   .no_lead
        cmp.w   #468,d5
        bgt.s   .no_lead
        mulu.w  #640,d5
        add.l   d4,d5
        lea     (a5,d5.l),a0
        move.b  #190,-5*640-5(a0)
        move.b  #190,-5*640-4(a0)
        move.b  #190,-5*640+4(a0)
        move.b  #190,-5*640+5(a0)
        move.b  #190,5*640-5(a0)
        move.b  #190,5*640-4(a0)
        move.b  #190,5*640+4(a0)
        move.b  #190,5*640+5(a0)
        move.b  #255,(a0)
        move.b  #255,-2(a0)
        move.b  #255,2(a0)
        move.b  #255,-2*640(a0)
        move.b  #255,2*640(a0)
.no_lead:
.hud_end:
        movem.l (sp)+,d0-d7/a0-a5
        rts

.corners:
        moveq   #10,d0
.cr_h:  move.b  #60,(a0,d0.w)
        move.b  #60,138(a0,d0.w)
        move.b  #60,58*640(a0,d0.w)
        move.b  #60,58*640+138(a0,d0.w)
        dbf     d0,.cr_h
        moveq   #8,d0
.cr_v:  move.b  #60,(a0)
        move.b  #60,148(a0)
        move.b  #60,50*640(a0)
        move.b  #60,50*640+148(a0)
        adda.w  #640,a0
        dbf     d0,.cr_v
        rts

.hbar:  cmp.w   #120,d2
        ble.s   .hb1
        move.w  #120,d2
.hb1:   subq.w  #1,d2
        bmi.s   .hb2
.hbl:   move.b  d3,(a0,d2.w)
        move.b  d3,640(a0,d2.w)
        move.b  d3,1280(a0,d2.w)
        dbf     d2,.hbl
.hb2:   rts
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
hud_t_tgt: dc.b "CEL  KRYON RAIDER KRYON",0
hud_sub_ptrs: dc.l hud_sub0,hud_sub1,hud_sub2,hud_sub3
hud_sub0:     dc.b "PODSYS  KADLUB GLOWNY",0
hud_sub1:     dc.b "PODSYS  SILNIKI NAPEDOWE",0
hud_sub2:     dc.b "PODSYS  WIEZYCZKI LASER",0
hud_sub3:     dc.b "PODSYS  GENERATOR TARCZ",0
hud_wng_ptrs: dc.l hud_wng0,hud_wng1,hud_wng2
hud_wng0:     dc.b "ALPHA  ATAKUJ MOJ CEL",0
hud_wng1:     dc.b "ALPHA  OSLANIAJ MNIE",0
hud_wng2:     dc.b "ALPHA  FORMACJA ESKADRY",0
hud_t_spd:    dc.b "CIAG SILNIKA",0
hud_t_ets:    dc.b "ETS",0
fs2_ets_buf:  dc.b "B 1 T 1 S 1",0
hud_t_sub: dc.b "PODSYS  KADLUB GLOWNY",0
hud_t_shd: dc.b "TARCZE VIPER DEFENDER",0
hud_t_alp: dc.b "ESKADRA ALPHA  1 2 3 4",0
hud_t_cmd: dc.b "DOWODZTWO SOLARIS  SEKTOR VEGA",0
        even
        section fs2_hud_vars,data_p
        even
fs2_num_buf:    dc.b "000",0,0,0
weapon_energy:  dc.w 100
in_title_menu:  dc.b 0,0
        section code,code
