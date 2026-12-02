        section code,code
; ============================================================================
; AETHER FALCON: VANGUARD v0.3 - KOKPIT FPP (ELITE / FRONTIER / PRIVATEER)
; ============================================================================
fs2_draw_cockpit_hud:
        movem.l d0-d7/a0-a5,-(sp)
        jsr     vec3d_clear_zbuf_fast
        clr.w   cam_ox
        clr.w   cam_oy
        move.w  #-150,cam_oz
        clr.w   cam_sin
        move.w  #256,cam_cos
        ;clr.b   cam_3d_active
        tst.b   in_title_menu
        bne.w   .hud_end

        ; 1. Celownik bojowy FPP na szybie kokpitu (X=160, Y=116)
        lea     chunky_buf,a0
        move.b  #158,d0                 ; Domyslny turkusowy celownik HUD
        tst.b   target_locked
        beq.s   .xh_dr
        move.b  #188,d0                 ; Czerwony lock-on!
        move.b  #190,108*320+150(a0)
        move.b  #190,108*320+151(a0)
        move.b  #190,109*320+150(a0)
        move.b  #190,108*320+169(a0)
        move.b  #190,108*320+170(a0)
        move.b  #190,109*320+170(a0)
        move.b  #190,124*320+150(a0)
        move.b  #190,124*320+151(a0)
        move.b  #190,123*320+150(a0)
        move.b  #190,124*320+169(a0)
        move.b  #190,124*320+170(a0)
        move.b  #190,123*320+170(a0)
.xh_dr: move.b  d0,111*320+160(a0)
        move.b  d0,112*320+160(a0)
        move.b  d0,120*320+160(a0)
        move.b  d0,121*320+160(a0)
        move.b  d0,116*320+153(a0)
        move.b  d0,116*320+154(a0)
        move.b  d0,116*320+166(a0)
        move.b  d0,116*320+167(a0)
        move.b  #255,116*320+160(a0)
        ; Wskaznik wirtualnego wolantu myszy (Freelancer / Privateer flight cursor)
        move.w  mouse_x(pc),d2
        cmp.w   #28,d2
        blt.s   .no_fc
        cmp.w   #292,d2
        bgt.s   .no_fc
        move.w  mouse_y(pc),d3
        cmp.w   #18,d3
        blt.s   .no_fc
        cmp.w   #190,d3
        bgt.s   .no_fc
        mulu.w  #320,d3
        add.w   d2,d3
        move.b  #255,(a0,d3.l)
        move.b  #190,-1(a0,d3.l)
        move.b  #190,1(a0,d3.l)
        move.b  #190,-320(a0,d3.l)
        move.b  #190,320(a0,d3.l)
        move.w  mouse_x(pc),d2
        add.w   #160,d2
        asr.w   #1,d2
        move.w  mouse_y(pc),d3
        add.w   #116,d3
        asr.w   #1,d3
        mulu.w  #320,d3
        add.w   d2,d3
        move.b  #158,(a0,d3.l)
.no_fc:
        ; Nowoczesny Hit-Marker (4 ukosne ramiona przy trafieniu celu)
        tst.w   hit_marker_timer
        beq.s   .no_hm
        subq.w  #1,hit_marker_timer
        move.b  #255,110*320+154(a0)
        move.b  #190,111*320+155(a0)
        move.b  #255,112*320+156(a0)
        move.b  #255,110*320+166(a0)
        move.b  #190,111*320+165(a0)
        move.b  #255,112*320+164(a0)
        move.b  #255,122*320+154(a0)
        move.b  #190,121*320+155(a0)
        move.b  #255,120*320+156(a0)
        move.b  #255,122*320+166(a0)
        move.b  #190,121*320+165(a0)
        move.b  #255,120*320+164(a0)
.no_hm:



        ; 3. Boczne slupki owiewki kokpitu (lewy i prawy skos)
        bsr.w   cockpit_draw_canopy_struts

        ; 4. Dolny panel przyrzadow kokpitu (Y=196..255)
        lea     chunky_buf+196*320,a0
        moveq   #59,d7
.cp_bg: moveq   #79,d6
.cp_bx: move.l  #$80808080,(a0)+        ; Ciemny grafit kokpitu (kolor 128)
        dbf     d6,.cp_bx
        dbf     d7,.cp_bg

        ; Metaliczna gorna krawedz kokpitu z podswietleniem (Y=196..198)
        lea     chunky_buf+196*320,a0
        move.w  #319,d6
.cp_rim:move.b  #152,(a0,d6.w)
        move.b  #158,320(a0,d6.w)
        move.b  #132,640(a0,d6.w)
        dbf     d6,.cp_rim

        ; 5. Lewy blok przyrzadow: TARCZA (SHD), ENERGIA BRONI (WPN), CIAG (THR)
        bsr.w   cockpit_draw_left_gauges

        ; 6. Centralny eliptyczny RADAR 3D ze slupkami wysokosci (X=160, Y=226)
        bsr.w   cockpit_draw_3d_radar

        ; 7. Prawy blok przyrzadow: PALIWO, LADOWNIA, TRYB ORBITA/PLANETA
        ; 4. slupek przepustnicy (THR 0..100%) po lewej (X=86)
        moveq   #0,d3
        move.b  ship_throttle,d3
        move.b  #156,d4
        tst.b   boost_held
        beq.s   .t4_c
        moveq   #100,d3
        move.b  #255,d4
.t4_c:  lea     chunky_buf+206*320+86,a1
        bsr.w   fs2_draw_vbar_ext
        tst.b   boost_held
        beq.s   .no_ab_l
        lea     fs2_lbl_ab(pc),a2
        lea     chunky_buf+134*320+126,a3
        bsr.w   fs2_draw_mini_text
        ; Blekitno-biale strugi plazmy dopalacza po obu stronach owiewki kokpitu
        lea     chunky_buf+40*320,a0
        moveq   #14,d1
.ab_st: move.b  #159,24(a0)
        move.b  #255,25(a0)
        move.b  #158,26(a0)
        move.b  #158,293(a0)
        move.b  #255,294(a0)
        move.b  #159,295(a0)
        adda.w  #320*10,a0
        dbf     d1,.ab_st
.no_ab_l:
        bsr.w   fs2_draw_right_bars
        bsr.w   fs2_draw_hud_labels
        bsr.w   fs2_draw_volition_radar
        bsr.w   fs2_draw_radio_comms
        bsr.w   fs2_draw_mission_obj
        bsr.w   fs2_draw_quad_shields
        bsr.w   fs2_draw_subsys_hud

.hud_end:
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ============================================================================
; Slupki owiewki kokpitu (nadaja perspektywe kabiny pilota FPP)
; ============================================================================
cockpit_draw_canopy_struts:
        lea     chunky_buf,a0
        ; Gorna belka owiewki GTF Hercules z trapezowym wyciem HUD (Y=0..6)
        move.w  #319,d6
.tp_ln: move.b  #130,(a0,d6.w)
        move.b  #136,320(a0,d6.w)
        move.b  #146,640(a0,d6.w)
        move.b  #130,960(a0,d6.w)
        dbf     d6,.tp_ln

        ; Grube, metalicznie cieniowane slupki owiewki z nitami (Y=4..195)
        lea     chunky_buf+4*320,a0
        moveq   #12,d5                  ; lewy X start = 12
        move.w  #303,d4                 ; prawy X start = 303
        move.w  #191,d7                 ; 192 linie wysokosci
.st_lp: ; Lewy slupek (5 px szerokosci: ciemna krawedz, korpus, jasny refleks)
        move.b  #130,(a0,d5.w)
        move.b  #138,1(a0,d5.w)
        move.b  #146,2(a0,d5.w)
        move.b  #156,3(a0,d5.w)
        move.b  #130,4(a0,d5.w)
        ; Prawy slupek (5 px szerokosci: odbicie lustrzane)
        move.b  #130,(a0,d4.w)
        move.b  #156,1(a0,d4.w)
        move.b  #146,2(a0,d4.w)
        move.b  #138,3(a0,d4.w)
        move.b  #130,4(a0,d4.w)
        ; Nity konstrukcyjne co 24 linie
        move.w  d7,d0
        and.w   #23,d0
        bne.s   .st_nt
        move.b  #255,2(a0,d5.w)
        move.b  #255,2(a0,d4.w)
.st_nt: ; Skośny pochyl owiewki do srodka (1 px co 6 linii)
        move.w  d7,d0
        and.w   #5,d0
        bne.s   .st_nx
        addq.w  #1,d5
        subq.w  #1,d4
.st_nx: adda.w  #320,a0
        dbf     d7,.st_lp

        ; Dolne boczne wzmocnienia naroznikow kabiny (Y=164..195)
        lea     chunky_buf+164*320,a0
        moveq   #31,d7
        moveq   #0,d5
        move.w  #319,d4
.br_lp: move.b  #146,(a0,d5.w)
        move.b  #134,1(a0,d5.w)
        move.b  #146,(a0,d4.w)
        move.b  #134,-1(a0,d4.w)
        addq.w  #1,d5
        subq.w  #1,d4
        adda.w  #320,a0
        dbf     d7,.br_lp
        rts

cockpit_draw_left_gauges:
        ; Pasek Tarczy (SHD)
        moveq   #0,d3
        move.b  ets_gun(pc),d3
        mulu.w  #45,d3
        move.b  #159,d4
        cmp.w   #30,d3
        bge.s   .sh_c
        move.b  #188,d4
.sh_c:  lea     chunky_buf+206*320+14,a1
        bsr.s   .draw_vbar

        ; Pasek Energii Broni (WPN)
        moveq   #0,d3
        move.b  ets_shd(pc),d3
        mulu.w  #45,d3
        move.b  #190,d4
        lea     chunky_buf+206*320+38,a1
        bsr.s   .draw_vbar

        ; Pasek Przepustnicy (THR 0..4 -> 0..100%)
        moveq   #0,d3
        move.b  ets_eng(pc),d3
        mulu.w  #45,d3
        move.b  #156,d4
        tst.b   boost_held
        beq.s   .th_c
        moveq   #100,d3
        move.b  #255,d4
.th_c:  lea     chunky_buf+206*320+62,a1
        bsr.s   .draw_vbar

        ; Etykiety pod slupkami (Y=246)
        lea     lbl_shd(pc),a2
        lea     chunky_buf+244*320+10,a3
        jsr     exo_hud_str
        lea     lbl_wpn(pc),a2
        lea     chunky_buf+244*320+34,a3
        jsr     exo_hud_str
        lea     lbl_thr(pc),a2
        lea     chunky_buf+244*320+58,a3
        jsr     exo_hud_str
        rts

.draw_vbar:
        ; a1 = lewy gorny rog ramki (8x36), d3 = wartosc 0..100, d4 = kolor
        move.l  a1,a2
        moveq   #35,d1
.vb_bg: moveq   #7,d0
.vb_bx: move.b  #130,(a2,d0.w)
        dbf     d0,.vb_bx
        adda.w  #320,a2
        dbf     d1,.vb_bg
        tst.w   d3
        ble.s   .vb_dn
        cmp.w   #100,d3
        ble.s   .vb_sc
        moveq   #100,d3
.vb_sc: mulu.w  #34,d3
        divu.w  #100,d3
        subq.w  #1,d3
        blt.s   .vb_dn
        adda.w  #34*320+1,a1
.vb_fl: move.b  d4,(a1)
        move.b  d4,1(a1)
        move.b  d4,2(a1)
        move.b  d4,3(a1)
        move.b  d4,4(a1)
        move.b  d4,5(a1)
        suba.w  #320,a1
        dbf     d3,.vb_fl
.vb_dn: rts

; ============================================================================
; Centralny eliptyczny RADAR 3D ze slupkami wysokosci (X=112..208, Y=201..251)
; ============================================================================
cockpit_draw_3d_radar:
        ; Okragly / eliptyczny radar Volition FreeSpace 2 (centrum X=160, Y=226, Rx=46, Ry=22)
        lea     chunky_buf+202*320+112,a0
        moveq   #48,d7
.rd_bg: moveq   #95,d6
.rd_bx: clr.b   (a0,d6.w)
        dbf     d6,.rd_bx
        adda.w  #320,a0
        dbf     d7,.rd_bg

        ; Zewnetrzny i wewnetrzny okrag radaru (64 punkty z sin_tab_1024)
        lea     chunky_buf,a0
        lea     sin_tab_1024,a1
        moveq   #63,d7
        moveq   #0,d6
.rd_cr: move.w  d6,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d1          ; sin
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d2          ; cos
        ; Zewnetrzny pierscien (Rx=46, Ry=22)
        move.w  d1,d3
        muls.w  #46,d3
        asr.l   #8,d3
        add.w   #160,d3
        move.w  d2,d4
        muls.w  #22,d4
        asr.l   #8,d4
        add.w   #226,d4
        mulu.w  #320,d4
        add.w   d3,d4
        move.b  #158,(a0,d4.l)
        ; Wewnetrzny pierscien zasiegu (Rx=23, Ry=11)
        muls.w  #23,d1
        asr.l   #8,d1
        add.w   #160,d1
        muls.w  #11,d2
        asr.l   #8,d2
        add.w   #226,d2
        mulu.w  #320,d2
        add.w   d1,d2
        move.b  #134,(a0,d2.l)
        add.w   #16,d6
        dbf     d7,.rd_cr

        ; Krzyz osi radaru i punkt gracza
        moveq   #40,d6
.rd_ax: move.b  #136,226*320+140(a0,d6.w)
        dbf     d6,.rd_ax
        moveq   #20,d6
        lea     216*320+160(a0),a1
.rd_ay: move.b  #136,(a1)
        adda.w  #320,a1
        dbf     d6,.rd_ay
        move.b  #255,226*320+160(a0)

        ; Rysuj obiekty na radarze 3D ze slupkiem wysokosci (bases=190, crystals=159, drones=188)
        lea     sin_tab,a1
        move.w  cam_yaw(pc),d2
        and.w   #255,d2
        add.w   d2,d2
        move.w  (a1,d2.w),d3            ; fwd_x
        sub.w   #128,d2
        and.w   #510,d2
        move.w  (a1,d2.w),d4            ; fwd_y

        jsr     fs2_draw_live_radar
        rts
        tst.b   in_space_mode
        beq.s   .r3_pln
        lea     space_radar_targets(pc),a2
        move.b  #190,d6                 ; Zlota Stacja Coriolis (128,128)
        moveq   #5,d5
        bsr.s   .plot_3d_blip
        addq.l  #6,a2
        move.b  #159,d6                 ; Cyjanowa Brama Skokowa (164,96)
        moveq   #5,d5
        bsr.s   .plot_3d_blip
        bra.s   .r3_drn
.r3_pln:
        lea     exo_bases(pc),a2
        moveq   #7,d7
.r3_b:  move.b  #190,d6                 ; Zlote bazy na planecie
        moveq   #4,d5
        bsr.s   .plot_3d_blip
        addq.l  #6,a2
        dbf     d7,.r3_b

        lea     exo_crystals(pc),a2
        moveq   #7,d7
.r3_c:  tst.b   4(a2)
        bne.s   .r3_cn
        move.b  #159,d6                 ; Cyjanowe krysztaly Aetheru
        moveq   #2,d5
        bsr.s   .plot_3d_blip
.r3_cn: addq.l  #6,a2
        dbf     d7,.r3_c
.r3_drn:

        lea     exo_drones(pc),a2
        moveq   #7,d7
.r3_d:  tst.b   4(a2)
        bne.s   .r3_dn
        move.b  #188,d6                 ; Czerwoni piraci ze zmiennym slupkiem wysokosci 3D (-9..+9 px)
        moveq   #0,d5
        move.b  5(a2),d5
        move.w  d7,d0
        lsl.w   #5,d0
        add.w   d0,d5
        and.w   #255,d5
        add.w   d5,d5
        move.w  (a1,d5.w),d5
        asr.w   #5,d5
        neg.w   d5
        bsr.s   .plot_3d_blip
.r3_dn: addq.l  #6,a2
        dbf     d7,.r3_d
        rts

.plot_3d_blip:
        ; a2 = ptr (x.w, y.w), d3=fwd_x, d4=fwd_y, d5=alt_stick, d6=color
        movem.l d3-d7,-(sp)
        move.w  (a2),d0
        moveq   #0,d1
        move.b  cam_x+2(pc),d1
        sub.w   d1,d0
        ext.w   d0
        move.w  2(a2),d1
        moveq   #0,d2
        move.b  cam_y+2(pc),d2
        sub.w   d2,d1
        ext.w   d1
        ; forward = (dx*fwd_x + dy*fwd_y)>>8, right = (dy*fwd_x - dx*fwd_y)>>8
        move.w  d0,d7
        muls.w  d3,d7
        move.w  d1,d2
        muls.w  d4,d2
        add.l   d2,d7
        asr.l   #8,d7                   ; forward (-128..127)
        muls.w  d3,d1
        muls.w  d4,d0
        sub.l   d0,d1
        asr.l   #8,d1                   ; right (-128..127)
        ; Skala elipsy radaru 3D: X = 160 + right/3 (-42..+42), Y = 226 - forward/6 (-20..+20)
        divs.w  #3,d1
        cmp.w   #-43,d1
        bge.s   .bx1
        move.w  #-43,d1
.bx1:   cmp.w   #43,d1
        ble.s   .bx2
        move.w  #43,d1
.bx2:   asr.w   #3,d7
        neg.w   d7
        cmp.w   #-18,d7
        bge.s   .by1
        move.w  #-18,d7
.by1:   cmp.w   #18,d7
        ble.s   .by2
        move.w  #18,d7
        asr.w   #2,d1
.by2:   add.w   #160,d1
        asr.w   #2,d7
        add.w   #226,d7
        mulu.w  #320,d7
        add.w   d1,d7
        ; Punkt bazowy na siatce + slupek wysokosci (d5)
        move.b  #134,(a0,d7.l)
        move.w  d5,d2
        muls.w  #320,d2
        sub.l   d2,d7
        move.b  d6,(a0,d7.l)
        move.b  d6,1(a0,d7.l)
        movem.l (sp)+,d3-d7
        rts

; ============================================================================
; Prawy panel telemetrii: PALIWO, LADOWNIA, UKLAD GWIEZDNY
; ============================================================================
cockpit_draw_right_telemetry:
        ; Nazwa ukladu gwiezdnego (Y=206, X=218)
        moveq   #0,d0
        move.b  current_system(pc),d0
        and.w   #7,d0
        lsl.w   #2,d0
        lea     sys_names_tbl(pc),a1
        move.l  (a1,d0.w),a2
        lea     chunky_buf+206*320+218,a3
        jsr     exo_hud_str

        ; Ladownia: CRG XX/YY T (Y=220, X=218)
        lea     lbl_crg(pc),a2
        lea     chunky_buf+220*320+218,a3
        jsr     exo_hud_str
        moveq   #0,d2
        move.b  cargo_used(pc),d2
        bsr.s   .pr_2d
        move.b  #"/",d0
        jsr     exo_hud_chr
        moveq   #0,d2
        move.b  cargo_cap(pc),d2
        bsr.s   .pr_2d

        ; Paliwo skokowe: FUEL XXX% (Y=234, X=218)
        lea     lbl_fuel(pc),a2
        lea     chunky_buf+234*320+218,a3
        jsr     exo_hud_str
        move.w  ship_fuel(pc),d2
        divu.w  #100,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        swap    d2
        and.l   #$ffff,d2
        bsr.s   .pr_2d

        ; Tryb lotu: [P] ORBIT / PLANET (Y=246, X=218)
        lea     lbl_orb(pc),a2
        jsr     fs2_draw_live_radar
        rts
        tst.b   in_space_mode
        bne.s   .md_p
        lea     lbl_pln(pc),a2
.md_p:  lea     chunky_buf+244*320+218,a3
        jsr     exo_hud_str
        rts

.pr_2d: divu.w  #10,d2
        move.b  d2,d0
        add.b   #"0",d0
        jsr     exo_hud_chr
        swap    d2
        move.b  d2,d0
        add.b   #"0",d0
        jmp     exo_hud_chr

in_title_menu:  dc.b 0,0
weapon_energy:  dc.w 100
ship_fuel:      dc.w 100
cargo_used:     dc.b 2
cargo_cap:      dc.b 8
        even
sys_names_tbl:
        dc.l sys_n0,sys_n1,sys_n2,sys_n3,sys_n4,sys_n5,sys_n0,sys_n0
sys_n0: dc.b "SOLIS PRIME",0
sys_n1: dc.b "KHARAK-IV",0
sys_n2: dc.b "VESPERS BELT",0
sys_n3: dc.b "GLACIES-9",0
sys_n4: dc.b "AETHER-OCEAN",0
sys_n5: dc.b "TARTARUS",0
space_radar_targets: dc.w 128,128,0, 164,96,0
lbl_shd:  dc.b "SHD",0
lbl_wpn:  dc.b "WPN",0
lbl_thr:  dc.b "THR",0
lbl_crg:  dc.b "CRG:",0
lbl_fuel: dc.b "FUEL:",0
        IFD LANG_PL
lbl_orb:  dc.b "[P] ORBITA",0
lbl_pln:  dc.b "[P] PLANETA",0
        ELSE
lbl_orb:  dc.b "[P] ORBIT",0
lbl_pln:  dc.b "[P] PLANET",0
        ENDC
        even

        even

fs2_draw_vbar_ext:
        move.l  a1,a2
        moveq   #35,d1
.vb_bg: moveq   #7,d0
.vb_bx: move.b  #130,(a2,d0.w)
        dbf     d0,.vb_bx
        adda.w  #320,a2
        dbf     d1,.vb_bg
        tst.w   d3
        ble.s   .vb_dn
        cmp.w   #100,d3
        ble.s   .vb_sc
        moveq   #100,d3
.vb_sc: mulu.w  #34,d3
        divu.w  #100,d3
        subq.w  #1,d3
        blt.s   .vb_dn
        adda.w  #34*320+1,a1
.vb_fl: move.b  d4,(a1)
        move.b  d4,1(a1)
        move.b  d4,2(a1)
        move.b  d4,3(a1)
        move.b  d4,4(a1)
        move.b  d4,5(a1)
        suba.w  #320,a1
        dbf     d3,.vb_fl
.vb_dn: rts

fs2_draw_right_bars:
        ; Pasek Tarcz Gracza (SHD) X=224, Y=208
        move.w  player_shield,d3
        move.b  #159,d4
        lea     chunky_buf+208*320+224,a1
        bsr.s   .hbar
        ; Pasek Energii Broni (WPN) X=224, Y=222
        move.w  weapon_energy,d3
        move.b  #190,d4
        lea     chunky_buf+222*320+224,a1
        bsr.s   .hbar
        ; Pasek Kadluba Namierzonego Celu (TGT) X=224, Y=236
        move.w  fs2_tgt_hull,d3
        move.b  #188,d4
        lea     chunky_buf+236*320+224,a1
        bsr.s   .hbar
        rts
.hbar:  moveq   #79,d0
.hb_bg: move.b  #130,(a1,d0.w)
        move.b  #130,320(a1,d0.w)
        move.b  #130,640(a1,d0.w)
        move.b  #130,960(a1,d0.w)
        move.b  #130,1280(a1,d0.w)
        dbf     d0,.hb_bg
        tst.w   d3
        ble.s   .hb_dn
        cmp.w   #100,d3
        ble.s   .hb_sc
        moveq   #100,d3
.hb_sc: mulu.w  #78,d3
        divu.w  #100,d3
        subq.w  #1,d3
        blt.s   .hb_dn
.hb_fl: move.b  d4,321(a1,d3.w)
        move.b  d4,641(a1,d3.w)
        move.b  d4,961(a1,d3.w)
        dbf     d3,.hb_fl
.hb_dn: rts

fs2_draw_hud_labels:
        lea     fs2_lbl_left(pc),a2
        lea     chunky_buf+245*320+10,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_lbl_shd(pc),a2
        lea     chunky_buf+202*320+224,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_lbl_wpn(pc),a2
        lea     chunky_buf+216*320+224,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_lbl_mara(pc),a2
        move.b  fs2_tgt_type,d0
        cmp.b   #1,d0
        bne.s   .t_fen
        lea     fs2_lbl_herc(pc),a2
        bra.s   .t_drw
.t_fen: cmp.b   #2,d0
        bne.s   .t_cap
        lea     fs2_lbl_fenr(pc),a2
        bra.s   .t_drw
.t_cap: cmp.b   #3,d0
        bne.s   .t_nep
        lea     fs2_lbl_cap(pc),a2
        bra.s   .t_drw
.t_nep: cmp.b   #4,d0
        bne.s   .t_dei
        lea     fs2_lbl_neph(pc),a2
        bra.s   .t_drw
.t_dei: cmp.b   #5,d0
        bne.s   .t_drw
        lea     fs2_lbl_deim(pc),a2
.t_drw: lea     chunky_buf+230*320+224,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_lbl_msl_rdy(pc),a2
        tst.w   fs2_msl_cd
        beq.s   .msl_tx
        lea     fs2_lbl_msl_fir(pc),a2
.msl_tx:lea     chunky_buf+245*320+224,a3
        bsr.w   fs2_draw_mini_text

        ; Dystans do celu (3 cyfry w metrach) obok nazwy statku (X=284, Y=230)
        move.w  fs2_tgt_dist,d0
        lea     fs2_num_buf(pc),a2
        bsr.w   fs2_u16_to_3dec
        lea     fs2_num_buf(pc),a2
        lea     chunky_buf+230*320+284,a3
        bsr.w   fs2_draw_mini_text

        ; Napis K: i licznik zestrzeleń (X=278, Y=245)
        lea     fs2_lbl_k(pc),a2
        lea     chunky_buf+245*320+274,a3
        bsr.w   fs2_draw_mini_text
        move.w  fs2_kills,d0
        lea     fs2_num_buf(pc),a2
        bsr.w   fs2_u16_to_3dec
        lea     fs2_num_buf(pc),a2
        lea     chunky_buf+245*320+286,a3
        bsr.w   fs2_draw_mini_text
        rts

; Konwertuje d0 (0..999) na 3 znaki ASCII w (a2)
fs2_u16_to_3dec:
        movem.l d0-d2/a2,-(sp)
        cmp.w   #999,d0
        ble.s   .u_ok
        move.w  #999,d0
.u_ok:  and.l   #$ffff,d0
        divu.w  #100,d0
        add.b   #48,d0
        move.b  d0,(a2)+
        swap    d0
        and.l   #$ffff,d0
        divu.w  #10,d0
        add.b   #48,d0
        move.b  d0,(a2)+
        swap    d0
        add.b   #48,d0
        move.b  d0,(a2)+
        clr.b   (a2)
        movem.l (sp)+,d0-d2/a2
        rts

fs2_lbl_k:      dc.b "K ",0
fs2_num_buf:    dc.b "000",0
        even

fs2_draw_mini_text:
        movem.l d0-d4/a0-a3,-(sp)
.ch_lp: moveq   #0,d0
        move.b  (a2)+,d0
        beq.s   .tx_dn
        cmp.b   #32,d0
        beq.s   .sp_ch
        cmp.b   #48,d0
        blt.s   .sp_ch
        cmp.b   #57,d0
        bgt.s   .chk_az
        sub.b   #22,d0                  ; cyfry 0..9 -> indeksy 26..35 w fs2_font5x5
        bra.s   .gl_ok
.chk_az:sub.b   #65,d0
        bcs.s   .sp_ch
        cmp.b   #25,d0
        bhi.s   .sp_ch
.gl_ok:
        mulu.w  #5,d0
        lea     fs2_font5x5(pc),a0
        add.w   d0,a0
        move.l  a3,a1
        moveq   #4,d1
.row_lp:move.b  (a0)+,d2
        moveq   #4,d3
.col_lp:btst    d3,d2
        beq.s   .no_px
        moveq   #4,d4
        sub.w   d3,d4
        move.b  #159,(a1,d4.w)
.no_px: dbf     d3,.col_lp
        adda.w  #320,a1
        dbf     d1,.row_lp
.sp_ch: addq.l  #6,a3
        bra.s   .ch_lp
.tx_dn: movem.l (sp)+,d0-d4/a0-a3
        rts

fs2_lbl_left:   dc.b "GUN SHD ENG THR",0
fs2_lbl_ab:     dc.b "AFTERBURNER",0
fs2_lbl_shd:    dc.b "TARCZA",0
fs2_lbl_wpn:    dc.b "BRON",0
fs2_lbl_mara:   dc.b "SF MARA",0
fs2_lbl_herc:   dc.b "HERCULES",0
fs2_lbl_fenr:   dc.b "FENRIS",0
fs2_lbl_cap:    dc.b "LUCIFER",0
fs2_lbl_neph:   dc.b "NEPHILIM",0
fs2_lbl_deim:   dc.b "DEIMOS",0
fs2_lbl_msl_rdy:dc.b "RAK GOT",0
fs2_lbl_msl_fir:dc.b "RAK LOT",0
        even
fs2_font5x5:
        dc.b 14,17,31,17,17, 30,17,30,17,30, 15,16,16,16,15, 30,17,17,17,30
        dc.b 31,16,30,16,31, 31,16,30,16,16, 15,16,23,17,15, 17,17,31,17,17
        dc.b 14,4,4,4,14,    7,2,2,18,12,    17,18,28,18,17, 16,16,16,16,31
        dc.b 17,27,21,17,17, 17,25,21,19,17, 14,17,17,17,14, 30,17,30,16,16
        dc.b 14,17,21,18,13, 30,17,30,18,17, 15,16,14,1,30,  31,4,4,4,4
        dc.b 17,17,17,17,14, 17,17,17,10,4,  17,17,21,27,17, 17,10,4,10,17
        dc.b 17,10,4,4,4,    31,2,4,8,31
        ; Cyfry 0..9 (indeksy 26..35)
        dc.b 14,19,21,25,14, 4,12,4,4,14,    14,17,6,8,31,    30,1,14,1,30
        dc.b 2,6,10,31,2,    31,16,30,1,30,   14,16,30,17,14, 31,1,2,4,8
        dc.b 14,17,14,17,14, 14,17,15,1,14
        even

fs2_draw_radio_comms:
        cmp.w   #35,player_shield
        bge.s   .chk_tm
        move.w  #4,fs2_msg_id
        move.w  #60,fs2_msg_timer
.chk_tm:tst.w   fs2_msg_timer
        ble.w   .cm_dn
        subq.w  #1,fs2_msg_timer

        ; Ciemnogranatowe tlo pod ramka komunikatu (X=10..215, Y=8..18)
        lea     chunky_buf+8*320+10,a0
        moveq   #10,d1
.rb_bg: move.w  #205,d0
.rb_bx: move.b  #130,(a0,d0.w)
        dbf     d0,.rb_bx
        adda.w  #320,a0
        dbf     d1,.rb_bg

        lea     chunky_buf+8*320+10,a0
        move.w  #205,d0
.rb_h:  move.b  #158,(a0,d0.w)
        move.b  #158,10*320(a0,d0.w)
        dbf     d0,.rb_h
        moveq   #10,d1
.rb_v:  move.b  #158,(a0)
        move.b  #158,205(a0)
        adda.w  #320,a0
        dbf     d1,.rb_v

        move.w  fs2_msg_id,d0
        lea     fs2_msg_1(pc),a2
        cmp.w   #2,d0
        bne.s   .m3
        lea     fs2_msg_2(pc),a2
        bra.s   .m_pr
.m3:    cmp.w   #3,d0
        bne.s   .m4
        lea     fs2_msg_3(pc),a2
        bra.s   .m_pr
.m4:    cmp.w   #4,d0
        bne.s   .m_pr
        lea     fs2_msg_4(pc),a2
.m_pr:  lea     chunky_buf+11*320+14,a3
        bsr.w   fs2_draw_mini_text
.cm_dn: rts

fs2_msg_1:      dc.b "DOWODZTWO ATAKOWAC ESKADRY SHIVAN",0
fs2_msg_2:      dc.b "ALFA JEDEN RAKIETA ODPALONA",0
fs2_msg_3:      dc.b "ALFA DWA CEL ZNISZCZONY",0
fs2_msg_4:      dc.b "ALARM KRYTYCZNY STAN TARCZ",0
        even

fs2_draw_mission_obj:
        ; Ciemnogranatowe tlo + obramowanie pod paskiem celu misji (X=10..215, Y=21..30)
        lea     chunky_buf+21*320+10,a0
        moveq   #9,d1
.ob_bg: move.w  #205,d0
.ob_bx: move.b  #130,(a0,d0.w)
        dbf     d0,.ob_bx
        adda.w  #320,a0
        dbf     d1,.ob_bg

        lea     chunky_buf+21*320+10,a0
        move.w  #205,d0
.ob_h:  move.b  #146,(a0,d0.w)
        move.b  #146,9*320(a0,d0.w)
        dbf     d0,.ob_h

        move.w  fs2_campaign_mission,d0
        lsl.w   #2,d0
        lea     fs2_camp_obj1_ptrs,a0
        tst.w   fs2_stage
        beq.s   .ob_ld
        lea     fs2_camp_obj2_ptrs,a0
.ob_ld: move.l  (a0,d0.w),a2
.ob_drw:lea     chunky_buf+23*320+14,a3
        bsr.w   fs2_draw_mini_text

        ; Monitor eskorty: kadlub krazownika GTC Fenris (X=224, Y=11)
        lea     fs2_lbl_esc(pc),a2
        lea     chunky_buf+11*320+224,a3
        bsr.w   fs2_draw_mini_text
        lea     fs2_ships,a0
        move.w  1*FS2_SHIP_SIZE+24(a0),d0
        bpl.s   .es_ok
        moveq   #0,d0
.es_ok: lea     fs2_num_buf(pc),a2
        bsr.w   fs2_u16_to_3dec
        lea     fs2_num_buf(pc),a2
        lea     chunky_buf+11*320+274,a3
        bsr.w   fs2_draw_mini_text
        rts

fs2_lbl_esc:    dc.b "FENRIS",0
        even

fs2_obj_1:      dc.b "CEL ZNISZCZ ZWIADOWCOW SHIVAN",0
fs2_obj_2:      dc.b "CEL ZNISZCZ OKRET SD LUCIFER",0
fs2_msg_5:      dc.b "ALARM NISZCZYCIEL LUCIFER WCHODZI",0
        even

; ============================================================================
; VOLITION radar.cpp (radar_plot_object) + hudtarget.cpp (offscreen indicator)
; ============================================================================
fs2_draw_volition_radar:
        movem.l d0-d7/a0-a3,-(sp)
        ; Wyczysc wnetrze tarczy radaru (X=121..199, Y=207..241), zachowujac krzyz osi
        lea     chunky_buf+207*320+121,a0
        moveq   #34,d1
.cl_r:  moveq   #78,d0
.cl_x:  cmp.b   #158,(a0,d0.w)          ; nie kasuj linii krzyza i ramki radaru
        beq.s   .cl_sk
        clr.b   (a0,d0.w)
.cl_sk: dbf     d0,.cl_x
        adda.w  #320,a0
        dbf     d1,.cl_r

        lea     fs2_ships,a1
        lea     cam_m00,a2
        moveq   #FS2_MAX_SHIPS-1,d7

.rd_lp: tst.w   24(a1)                  ; czy statek zyje?
        ble.w   .rd_nx

        ; Wektor wzgledem gracza (dx, dy, dz) w jednostkach >>14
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

        ; Obrot do ukladu kamery (rx = prawo/lewo, ry = gora/dol, rz = przod/tyl)
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; d3 = rx

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; d4 = ry

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0                   ; d0 = rz (>0 przed dziobem, <0 za plecami)

        ; Zachowaj rx, ry, rz w d5/d6/d0 dla wskaznika poza ekranem
        move.w  d3,fs2_rd_rx
        move.w  d4,fs2_rd_ry
        move.w  d0,fs2_rd_rz

        ; Skalowanie na tarcze radaru (zasieg ~2500 jednostek -> +-38 px X, +-16 px Y)
        asr.w   #6,d3                   ; rx / 64
        asr.w   #7,d4                   ; ry / 128

        ; Cele za plecami (rz < 0) wypychamy na zewnetrzny pierscien tarczy radaru
        tst.w   d0
        bge.s   .rd_clamp
        asl.w   #1,d3
        asl.w   #1,d4

.rd_clamp:
        cmp.w   #38,d3
        ble.s   .rx_hi
        move.w  #38,d3
.rx_hi: cmp.w   #-38,d3
        bge.s   .rx_lo
        move.w  #-38,d3
.rx_lo: cmp.w   #16,d4
        ble.s   .ry_hi
        move.w  #16,d4
.ry_hi: cmp.w   #-16,d4
        bge.s   .ry_lo
        move.w  #-16,d4
.ry_lo: add.w   #160,d3                 ; centrum X radaru
        add.w   #224,d4                 ; centrum Y radaru

        ; Kolor blipu: 190 = czerwony wrog (Shivan), 159 = jasnoniebieski sojusznik (GTVA)
        move.b  #159,d2
        cmp.b   #1,29(a1)
        bne.s   .rc_ok
        move.b  #190,d2

.rc_ok: lea     chunky_buf,a0
        mulu.w  #320,d4
        add.w   d3,d4
        move.b  d2,(a0,d4.l)
        move.b  d2,1(a0,d4.l)
        move.b  d2,320(a0,d4.l)
        move.b  d2,321(a0,d4.l)
        ; Pionowy slupek wysokosci (Z/Y stem) jak w oryginale FreeSpace 2!
        move.w  fs2_rd_ry,d5
        cmp.w   #120,d5
        bgt.s   .st_up
        cmp.w   #-120,d5
        bge.s   .st_dn
        move.b  d2,640(a0,d4.l)
        move.b  d2,960(a0,d4.l)
        bra.s   .st_dn
.st_up: move.b  d2,-320(a0,d4.l)
        move.b  d2,-640(a0,d4.l)
.st_dn:

        ; Jesli to aktualnie namierzony cel (fs2_locked_idx), dodaj biale nawiasy na radarze + strzalke poza ekranem!
        cmp.w   fs2_locked_idx,d7
        bne.w   .rd_nx
        move.b  #255,-322(a0,d4.l)
        move.b  #255,-317(a0,d4.l)
        move.b  #255,638(a0,d4.l)
        move.b  #255,643(a0,d4.l)

        ; Sprawdz czy cel jest poza szyba kokpitu (rz < 30 lub poza X/Y)
        move.w  fs2_rd_rx,d3
        move.w  fs2_rd_ry,d4
        move.w  fs2_rd_rz,d0
        cmp.w   #30,d0
        blt.s   .off_ind
        ext.l   d3
        asl.l   #8,d3
        divs.w  d0,d3
        add.w   #160,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d0,d4
        add.w   #116,d4
        cmp.w   #26,d3
        blt.s   .off_ind
        cmp.w   #294,d3
        bgt.s   .off_ind
        cmp.w   #20,d4
        blt.s   .off_ind
        cmp.w   #184,d4
        bgt.s   .off_ind
        bra.s   .rd_nx

.off_ind:
        ; Znacznik kierunkowy na krawedzi szyby pokazujacy strone obrotu do celu
        move.w  #160,d5
        move.w  fs2_rd_rx,d3
        beq.s   .oi_y
        bpl.s   .oi_r
        move.w  #20,d5
        bra.s   .oi_y
.oi_r:  move.w  #298,d5
.oi_y:  move.w  #102,d6
        move.w  fs2_rd_ry,d4
        beq.s   .oi_drw
        bpl.s   .oi_dn
        move.w  #22,d6
        bra.s   .oi_drw
.oi_dn: move.w  #180,d6
.oi_drw:mulu.w  #320,d6
        add.w   d5,d6
        move.b  #190,(a0,d6.l)
        move.b  #255,-1(a0,d6.l)
        move.b  #255,1(a0,d6.l)
        move.b  #255,-320(a0,d6.l)
        move.b  #255,320(a0,d6.l)

.rd_nx: lea     FS2_SHIP_SIZE(a1),a1
        dbf     d7,.rd_lp

        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_rd_rx:      dc.w 0
fs2_rd_ry:      dc.w 0
fs2_rd_rz:      dc.w 0
        even

; ============================================================================
; WSKAZNIK 4-KWADRANTOWYCH TARCZ KIERUNKOWYCH (X=212, Y=206..238)
; ============================================================================
fs2_draw_quad_shields:
        movem.l d0-d3/a0,-(sp)
        ; Synchronizuj kwadranty z aktualnym player_shield (0..100 -> 0..25 na kwadrant)
        move.w  player_shield,d0
        bpl.s   .qs_ok
        moveq   #0,d0
.qs_ok: lsr.w   #2,d0
        move.b  d0,fs2_shd_q0
        move.b  d0,fs2_shd_q1
        move.b  d0,fs2_shd_q2
        move.b  d0,fs2_shd_q3

        lea     chunky_buf+218*320+212,a0
        ; Sylwetka mysliwca w centrum tarczy
        move.b  #255,-320(a0)
        move.b  #158,(a0)
        move.b  #158,-1(a0)
        move.b  #158,1(a0)
        move.b  #158,320(a0)

        ; Kolor kwadrantu: 159 (jasny blekit) >= 12, 188 (pomaranczowy alarm) < 12
        move.b  #159,d1
        cmp.b   #12,fs2_shd_q0
        bge.s   .qc_drw
        move.b  #188,d1
.qc_drw:; Luk przedni (Y-6)
        move.b  d1,-1922(a0)
        move.b  d1,-1921(a0)
        move.b  d1,-1920(a0)
        move.b  d1,-1919(a0)
        move.b  d1,-1918(a0)
        ; Luk tylny (Y+6)
        move.b  d1,1918(a0)
        move.b  d1,1919(a0)
        move.b  d1,1920(a0)
        move.b  d1,1921(a0)
        move.b  d1,1922(a0)
        ; Luk lewy (X-5)
        move.b  d1,-645(a0)
        move.b  d1,-325(a0)
        move.b  d1,-5(a0)
        move.b  d1,315(a0)
        move.b  d1,635(a0)
        ; Luk prawy (X+5)
        move.b  d1,-635(a0)
        move.b  d1,-315(a0)
        move.b  d1,5(a0)
        move.b  d1,325(a0)
        move.b  d1,645(a0)
        movem.l (sp)+,d0-d3/a0
        rts

; ============================================================================
; WYSWIETLACZ NAMIERZONEGO PODSYSTEMU + ROZKAZU ESKADRY ALPHA (KROK 2 & 4)
; ============================================================================
fs2_draw_subsys_hud:
        movem.l d0/a2-a3,-(sp)
        move.b  fs2_tgt_subsys,d0
        lea     fs2_sub_0(pc),a2
        cmp.b   #1,d0
        bne.s   .sb2
        lea     fs2_sub_1(pc),a2
        bra.s   .sb_dr
.sb2:   cmp.b   #2,d0
        bne.s   .sb3
        lea     fs2_sub_2(pc),a2
        bra.s   .sb_dr
.sb3:   cmp.b   #3,d0
        bne.s   .sb_dr
        lea     fs2_sub_3(pc),a2
.sb_dr: lea     chunky_buf+187*320+118,a3
        bsr.w   fs2_draw_mini_text

        ; Aktywny rozkaz dla eskadry Alpha (lewy gorny naroznik pod celami Y=34)
        move.b  fs2_wing_order,d0
        lea     fs2_wo_0(pc),a2
        cmp.b   #1,d0
        bne.s   .wo2
        lea     fs2_wo_1(pc),a2
        bra.s   .wo_dr
.wo2:   cmp.b   #2,d0
        bne.s   .wo_dr
        lea     fs2_wo_2(pc),a2
.wo_dr: lea     chunky_buf+34*320+14,a3
        bsr.w   fs2_draw_mini_text
        movem.l (sp)+,d0/a2-a3
        rts

fs2_sub_0:      dc.b "CEL KADLUB",0
fs2_sub_1:      dc.b "CEL SILNIKI",0
fs2_sub_2:      dc.b "CEL WIEZYCZKI",0
fs2_sub_3:      dc.b "CEL GEN TARCZ",0
fs2_wo_0:       dc.b "ALFA ATAKUJ MOJ CEL",0
fs2_wo_1:       dc.b "ALFA OSLANIAJ MNIE",0
fs2_wo_2:       dc.b "ALFA NISZCZ BOMBOWCE",0
        even
