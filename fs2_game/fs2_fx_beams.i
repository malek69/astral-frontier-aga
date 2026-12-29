        section code,code
; ============================================================================
; MODUL EFEKTOW 3D: EKSPLOZJE, FALE UDERZENIOWE I WIAZKI BEAM CANNONS
; ============================================================================
fs2_draw_explosion_3d:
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

        ext.l   d0
        ext.l   d3
        asl.l   #8,d3
        asl.l   #1,d3                   ; FOV 512 (zgodne z siatkami 3D i laserami!)
        divs.l  d0,d3
        add.w   #320,d3                 ; d3 = cx
        ext.l   d4
        asl.l   #8,d4
        asl.l   #1,d4
        divs.l  d0,d4
        neg.w   d4
        add.w   #240,d4                 ; d4 = cy

        cmp.w   #34,d3
        blt.w   .bm_pop
        cmp.w   #606,d3
        bgt.w   .bm_pop
        move.w  a3d_clip_ymin,d0
        add.w   #16,d0
        cmp.w   d0,d4
        blt.w   .bm_pop
        move.w  a3d_clip_ymax,d0
        sub.w   #16,d0
        cmp.w   d0,d4
        bgt.w   .bm_pop

        ; Wektorowy blysk fali uderzeniowej N-gon (Vector Engine bezposrednio na scenie 3D!)
        movem.l d3-d7/a0,-(sp)
        move.w  #20,d5
        sub.w   fs2_boom_timer,d5
        add.w   #2,d5
        lsl.w   #1,d5                   ; promien r = 4..44 px (rosnie w czasie!)
        move.w  d5,d7
        asr.w   #1,d7                   ; r/2 dla skosnych wierzcholkow
        lea     sv_dyn_poly,a0
        move.w  #8,(a0)+                ; 8-katna fala uderzeniowa!
        move.w  d3,(a0)+
        move.w  d4,d0
        sub.w   d5,d0
        move.w  d0,(a0)+
        move.w  d3,d0
        add.w   d7,d0
        move.w  d0,(a0)+
        move.w  d4,d0
        sub.w   d7,d0
        move.w  d0,(a0)+
        move.w  d3,d0
        add.w   d5,d0
        move.w  d0,(a0)+
        move.w  d4,(a0)+
        move.w  d3,d0
        add.w   d7,d0
        move.w  d0,(a0)+
        move.w  d4,d0
        add.w   d7,d0
        move.w  d0,(a0)+
        move.w  d3,(a0)+
        move.w  d4,d0
        add.w   d5,d0
        move.w  d0,(a0)+
        move.w  d3,d0
        sub.w   d7,d0
        move.w  d0,(a0)+
        move.w  d4,d0
        add.w   d7,d0
        move.w  d0,(a0)+
        move.w  d3,d0
        sub.w   d5,d0
        move.w  d0,(a0)+
        move.w  d4,(a0)+
        move.w  d3,d0
        sub.w   d7,d0
        move.w  d0,(a0)+
        move.w  d4,d0
        sub.w   d7,d0
        move.w  d0,(a0)+
        move.b  #190,d6                 ; zloty-pomaranczowy rozblysk
        cmp.w   #12,fs2_boom_timer
        ble.s   .bm_ng_go
        move.b  #255,d6                 ; poczatkowy bialy flash!
.bm_ng_go:
        lea     sv_dyn_poly,a0
        jsr     sv_fill_ngon
        movem.l (sp)+,d3-d7/a0

        ; Gorace biale jadro kuli ognia + zlota korona + ognista aura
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
        move.b  #255,-641(a0,d0.l)
        move.b  #255,-639(a0,d0.l)
        move.b  #255,639(a0,d0.l)
        move.b  #255,641(a0,d0.l)
        move.b  #25,-1281(a0,d0.l)
        move.b  #255,-1280(a0,d0.l)
        move.b  #25,-1279(a0,d0.l)
        move.b  #25,1279(a0,d0.l)
        move.b  #255,1280(a0,d0.l)
        move.b  #25,1281(a0,d0.l)
        move.b  #25,-642(a0,d0.l)
        move.b  #25,-638(a0,d0.l)
        move.b  #25,638(a0,d0.l)
        move.b  #25,642(a0,d0.l)
        move.b  #25,-3(a0,d0.l)
        move.b  #25,3(a0,d0.l)
        move.b  #190,-1920(a0,d0.l)
        move.b  #190,1920(a0,d0.l)
        move.b  #190,-1282(a0,d0.l)
        move.b  #190,-1278(a0,d0.l)
        move.b  #190,1278(a0,d0.l)
        move.b  #190,1282(a0,d0.l)
        move.b  #190,-4(a0,d0.l)
        move.b  #190,4(a0,d0.l)

        ; Ogniste odlamki 3D rozlatujace sie promieniscie z kuli ognia (32 odlamki)
        move.w  #20,d5
        sub.w   fs2_boom_timer,d5
        muls.w  #4,d5                   ; wiekszy promien odlamkow
        lea     sin_tab_1024,a1
        moveq   #31,d7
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
        move.b  #25,1(a0,d0.l)
        move.b  #190,640(a0,d0.l)
        move.b  #190,641(a0,d0.l)
.deb_nx:add.w   #32,d6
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
        move.b  #25,640(a0,d2.l)
        move.b  #190,641(a0,d2.l)

.sw_nx: add.w   #64,d6
        dbf     d7,.sw_lp

.bm_pop:movem.l (sp)+,d0-d7/a0-a3
.bm_dn: rts

; ============================================================================
; CIEZKIE DZIALA WIAZKOWE KRAZOWNIKOW 3D (BEAM CANNONS: TERSLASH & SRED)
; ============================================================================
fs2_draw_capital_beams_3d:
        tst.b   fs2_tech_demo
        beq.s   .cbm_norm
        cmp.b   #4,fs2_td_stage
        beq.s   .cbm_go
.cbm_norm:
        move.w  vbl_tick+2,d0
        and.w   #63,d0
        cmp.w   #24,d0
        bge.w   .cbm_dn
.cbm_go:
.cbm_no_pos:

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

        ; Gruba, ciagla wiazka energetyczna 3D (dynamiczne kroki 16..256 — zero kropeczek!)
        sub.w   d0,d3                   ; dx
        sub.w   d1,d4                   ; dy
        move.w  d3,d6
        bpl.s   .rbs_adx
        neg.w   d6
.rbs_adx:
        move.w  d4,d5
        bpl.s   .rbs_ady
        neg.w   d5
.rbs_ady:
        cmp.w   d5,d6
        bge.s   .rbs_mx
        move.w  d5,d6                   ; d6 = max(|dx|, |dy|)
.rbs_mx:
        lsr.w   #1,d6                   ; 1 krok co 2 px (rdzen 2x2 jest ciagly!)
        cmp.w   #16,d6
        bge.s   .rbs_mn
        moveq   #16,d6
.rbs_mn:
        cmp.w   #255,d6
        ble.s   .rbs_ok
        move.w  #255,d6
.rbs_ok:
        move.w  d6,d5
        addq.w  #1,d5                   ; liczba krokow (17..256)
        ext.l   d3
        asl.l   #8,d3
        divs.l  d5,d3                   ; step_x (8-bit frac)
        ext.l   d4
        asl.l   #8,d4
        divs.l  d5,d4                   ; step_y (8-bit frac)
        ext.l   d0
        asl.l   #8,d0                   ; cur_x
        ext.l   d1
        asl.l   #8,d1                   ; cur_y
        lea     chunky_buf,a3
        move.w  d6,a2                   ; zapamietaj indeks startowy do rozblysku
.rbs_lp:
        move.l  d0,d2
        asr.l   #8,d2                   ; px
        cmp.w   #26,d2
        blt.w   .rbs_nx
        cmp.w   #618,d2
        bgt.w   .rbs_nx
        move.l  d1,d5
        asr.l   #8,d5                   ; py
        move.w  a3d_clip_ymin,d2
        addq.w  #2,d2
        cmp.w   d2,d5
        blt.w   .rbs_nx
        move.w  a3d_clip_ymax,d2
        subq.w  #2,d2
        cmp.w   d2,d5
        bgt.w   .rbs_nx
        move.l  d0,d2
        asr.l   #8,d2                   ; przywroc px po sprawdzeniu Y!

        mulu.w  #640,d5
        add.w   d2,d5
        ; Gruby swiecacy rdzen 2x2 (bialy 255) + kolorowa otoczka 4x4 (d7)
        move.b  d7,-640(a3,d5.l)
        move.b  d7,-639(a3,d5.l)
        move.b  d7,-1(a3,d5.l)
        move.b  #255,(a3,d5.l)
        move.b  #255,1(a3,d5.l)
        move.b  d7,2(a3,d5.l)
        move.b  d7,639(a3,d5.l)
        move.b  #255,640(a3,d5.l)
        move.b  #255,641(a3,d5.l)
        move.b  d7,642(a3,d5.l)
        move.b  d7,1280(a3,d5.l)
        move.b  d7,1281(a3,d5.l)
        ; Rozblysk na koncach (d6 == 0 lub d6 == start)
        tst.w   d6
        beq.s   .rbs_fl
        cmp.w   a2,d6
        bne.s   .rbs_nx
.rbs_fl:
        move.b  #255,-641(a3,d5.l)
        move.b  #255,-638(a3,d5.l)
        move.b  #255,1279(a3,d5.l)
        move.b  #255,1282(a3,d5.l)
.rbs_nx:
        add.l   d3,d0
        add.l   d4,d1
        dbf     d6,.rbs_lp
.rbs_dn:movem.l (sp)+,d0-d6/a0-a3
        rts

