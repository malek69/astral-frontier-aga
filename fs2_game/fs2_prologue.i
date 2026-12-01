        section code,code
; ============================================================================
; PELNY PROLOG FABULARNY FREESPACE 2 AGA (TURBO 3-AKTOWE INTRO 3D 50 FPS)
; ============================================================================
fs2_run_full_prologue:
        movem.l d0-d7/a0-a4,-(sp)

.pr_intro:
        bsr.w   fs2_stage_intro_video

.pr_hall:
        bsr.w   fs2_stage_main_hall
        cmp.w   #2,d0
        beq.w   .pr_intro

        bsr.w   fs2_stage_cmd_briefing
        bsr.w   fs2_stage_mis_briefing

        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        movem.l (sp)+,d0-d7/a0-a4
        rts

fs2_stage_intro_video:
        move.w  #360,fs2_pr_timer
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   user_zoom

.iv_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        ; Stabilne tlo gwiazd z lekkim ruchem kamery (brak czarnego ekranu!)
        addq.w  #1,cam_yaw
        move.w  #12,cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox

        ; Wyczysc caly bufor glebi Z (zbuf_3d, 320x256 -> 40960 longow)
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.cl_zb: move.l  d1,(a0)+
        dbf     d0,.cl_zb

        move.w  #360,d2
        sub.w   fs2_pr_timer,d2         ; d2 = 0..360

        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        ble.w   .act2_or_3

        ; ====================================================================
        ; AKT 1 (d2=0..120): POJEDYNEK GTC FENRIS VS SD LUCIFER + LECACE SALWY
        ; ====================================================================
        lea     sin_tab_1024,a0
        move.w  d2,d0
        lsr.w   #1,d0
        add.w   #185,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        clr.w   2(a2)
        move.w  d3,4(a2)
        clr.w   6(a2)
        move.w  #256,8(a2)
        clr.w   10(a2)
        neg.w   d3
        move.w  d3,12(a2)
        clr.w   14(a2)
        move.w  d1,16(a2)

        ; SD Lucifer po prawej (Z: 4600 -> 3900)
        move.w  d2,d6
        muls.w  #6,d6
        neg.w   d6
        add.w   #4600,d6

        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #1020,d4
        move.w  #-310,d5
        jsr     transform_and_project_verts

        lea     fs2_capital_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; GTC Fenris po lewej (Z: 3900 -> 3500)
        move.w  d2,d6
        muls.w  #3,d6
        neg.w   d6
        add.w   #3900,d6

        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-960,d4
        move.w  #-270,d5
        jsr     transform_and_project_verts

        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Lecace impulsy laserowe i plazmowe (cykl 24-klatkowy -> wyrazny ruch pociskow!)
        moveq   #0,d0
        move.w  d2,d0
        divu.w  #24,d0
        swap    d0                      ; d0 = 0..23
        cmp.w   #1,d0
        bne.s   .a1_mv
        jsr     fs2_play_laser_sfx
.a1_mv: cmp.w   #12,d0
        bge.s   .a1_red

        ; Cyjanowy impuls laserowy GTVA lecacy z lewej (X=102) w prawo (X=198)
        lea     chunky_buf+84*320+102,a0
        move.w  d0,d3
        muls.w  #8,d3
        adda.w  d3,a0
        moveq   #18,d1
.b1_lp: move.b  #159,(a0)
        move.b  #255,1(a0)
        move.b  #159,320(a0)
        move.b  #255,2560(a0)
        addq.l  #1,a0
        dbf     d1,.b1_lp
        bra.w   .sub_box

.a1_red:
        ; Czerwony pocisk Shivan lecacy z prawej (X=204) w lewo (X=108)
        sub.w   #12,d0                  ; d0 = 0..11
        lea     chunky_buf+76*320+192,a0
        move.w  d0,d3
        muls.w  #8,d3
        suba.w  d3,a0
        moveq   #16,d1
.sh_bl: move.b  #190,(a0)
        move.b  #255,1(a0)
        move.b  #190,320(a0)
        addq.l  #1,a0
        dbf     d1,.sh_bl
        bra.w   .sub_box

.act2_or_3:
        cmp.w   #120,d0
        ble.w   .act3_scene

        ; ====================================================================
        ; AKT 2 (d2=120..240): JEDEN WYRAZNY MYSLIWIEC GTF HERCULES Z BECZKA 3D
        ; ====================================================================
        sub.w   #120,d2                 ; d2 = 0..120
        lea     sin_tab_1024,a0
        move.w  d2,d0
        muls.w  #5,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3          ; sin(roll)
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1          ; cos(roll)

        ; Macierz z obrotem beczki (roll) + lekkim pochyleniem w strone kamery
        lea     rot_m00,a2
        move.w  d1,(a2)                 ; m00 = cos(roll)
        move.w  d3,2(a2)                ; m01 = sin(roll)
        move.w  #50,4(a2)
        neg.w   d3
        move.w  d3,6(a2)                ; m10 = -sin(roll)
        move.w  d1,8(a2)                ; m11 = cos(roll)
        clr.w   10(a2)
        move.w  #-50,12(a2)
        clr.w   14(a2)
        move.w  #250,16(a2)

        ; Plynny przelot pojedynczego mysliwca od lewej-gory do prawej-przodu (zero plam!)
        move.w  d2,d4
        muls.w  #10,d4
        sub.w   #600,d4                 ; X: -600 -> +600

        move.w  d2,d6
        muls.w  #11,d6
        neg.w   d6
        add.w   #2800,d6                ; Z: 2800 -> 1480

        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-190,d5
        jsr     transform_and_project_verts

        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        bra.w   .sub_box

.act3_scene:
        ; ====================================================================
        ; AKT 3 (d2=240..360): MAJESTATYCZNY KRAZOWNIK GTC FENRIS + LOGO GRY
        ; ====================================================================
        sub.w   #240,d2                 ; d2 = 0..120
        lea     sin_tab_1024,a0
        move.w  d2,d0
        add.w   #80,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        clr.w   2(a2)
        move.w  d3,4(a2)
        clr.w   6(a2)
        move.w  #256,8(a2)
        clr.w   10(a2)
        neg.w   d3
        move.w  d3,12(a2)
        clr.w   14(a2)
        move.w  d1,16(a2)

        ; Jeden czysty krazownik GTC Fenris na srodku ekranu (Z: 3400 -> 2600)
        move.w  d2,d6
        muls.w  #6,d6
        neg.w   d6
        add.w   #3400,d6

        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-240,d5
        jsr     transform_and_project_verts

        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        lea     fs2_in_logo(pc),a2
        lea     chunky_buf+14*320+94,a3
        jsr     fs2_draw_mini_text

.sub_box:
        lea     chunky_buf+156*320+16,a0
        moveq   #62,d1
.iv_bg: move.w  #287,d0
.iv_bx: move.b  #130,(a0,d0.w)
        dbf     d0,.iv_bx
        adda.w  #320,a0
        dbf     d1,.iv_bg

        lea     chunky_buf+156*320+16,a0
        move.w  #287,d0
.iv_bh: move.b  #158,(a0,d0.w)
        move.b  #158,62*320(a0,d0.w)
        dbf     d0,.iv_bh
        moveq   #62,d1
.iv_bv: move.b  #158,(a0)
        move.b  #158,287(a0)
        adda.w  #320,a0
        dbf     d1,.iv_bv

        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        bgt.s   .txt_a1
        cmp.w   #120,d0
        bgt.s   .txt_a2

        lea     fs2_in_a3_0(pc),a2
        lea     chunky_buf+165*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a3_1(pc),a2
        lea     chunky_buf+179*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a3_2(pc),a2
        lea     chunky_buf+193*320+24,a3
        jsr     fs2_draw_mini_text
        bra.s   .txt_dn

.txt_a2:lea     fs2_in_a2_0(pc),a2
        lea     chunky_buf+165*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a2_1(pc),a2
        lea     chunky_buf+179*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a2_2(pc),a2
        lea     chunky_buf+193*320+24,a3
        jsr     fs2_draw_mini_text
        bra.s   .txt_dn

.txt_a1:lea     fs2_in_a1_0(pc),a2
        lea     chunky_buf+165*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a1_1(pc),a2
        lea     chunky_buf+179*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_in_a1_2(pc),a2
        lea     chunky_buf+193*320+24,a3
        jsr     fs2_draw_mini_text

.txt_dn:lea     fs2_pr_skip(pc),a2
        lea     chunky_buf+226*320+66,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .iv_end
        cmp.b   #$40,kbd_held_raw
        beq.s   .iv_end

        subq.w  #1,fs2_pr_timer
        bgt.w   .iv_lp

.iv_end:bsr.w   fs2_wait_release
        rts

fs2_stage_main_hall:
.mh_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.mh_cl: move.l  d1,(a0)+
        dbf     d0,.mh_cl

        addq.w  #1,cam_yaw
        jsr     fs2_render_space_skybox

        lea     chunky_buf+36*320+20,a0
        move.w  #279,d0
.mh_bh: move.b  #158,(a0,d0.w)
        move.b  #158,174*320(a0,d0.w)
        move.b  #148,24*320(a0,d0.w)
        dbf     d0,.mh_bh
        move.w  #174,d1
.mh_bv: move.b  #158,(a0)
        move.b  #158,279(a0)
        adda.w  #320,a0
        dbf     d1,.mh_bv

        lea     fs2_mh_t1(pc),a2
        lea     chunky_buf+46*320+66,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t2(pc),a2
        lea     chunky_buf+76*320+36,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t3(pc),a2
        lea     chunky_buf+98*320+36,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t4(pc),a2
        lea     chunky_buf+120*320+36,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t5(pc),a2
        lea     chunky_buf+184*320+52,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        cmp.b   #$02,kbd_held_raw
        bne.s   .mh_chk1
        bsr.w   fs2_wait_release
        moveq   #2,d0
        rts

.mh_chk1:
        btst    #6,CIAAPRA
        beq.s   .mh_go
        cmp.b   #$40,kbd_held_raw
        beq.s   .mh_go
        cmp.b   #$44,kbd_held_raw
        bne.w   .mh_lp

.mh_go: bsr.w   fs2_wait_release
        moveq   #1,d0
        rts

fs2_stage_cmd_briefing:
.cb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.cb_cl: move.l  d1,(a0)+
        dbf     d0,.cb_cl

        addq.w  #1,cam_yaw
        jsr     fs2_render_space_skybox

        lea     chunky_buf+36*320+20,a0
        move.w  #279,d0
.cb_bh: move.b  #158,(a0,d0.w)
        move.b  #158,174*320(a0,d0.w)
        move.b  #148,24*320(a0,d0.w)
        dbf     d0,.cb_bh
        move.w  #174,d1
.cb_bv: move.b  #158,(a0)
        move.b  #158,279(a0)
        adda.w  #320,a0
        dbf     d1,.cb_bv

        lea     fs2_cb_hdr(pc),a2
        lea     chunky_buf+46*320+76,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cmd_l0,a2
        lea     chunky_buf+74*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cmd_l1,a2
        lea     chunky_buf+90*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cmd_l2,a2
        lea     chunky_buf+106*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cmd_l3,a2
        lea     chunky_buf+122*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cmd_l4,a2
        lea     chunky_buf+138*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cb_nxt(pc),a2
        lea     chunky_buf+184*320+44,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .cb_go
        cmp.b   #$40,kbd_held_raw
        beq.s   .cb_go
        cmp.b   #$44,kbd_held_raw
        bne.w   .cb_lp
.cb_go: bsr.w   fs2_wait_release
        rts

fs2_stage_mis_briefing:
.mb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.mb_cl: move.l  d1,(a0)+
        dbf     d0,.mb_cl

        addq.w  #1,cam_yaw
        jsr     fs2_render_space_skybox

        lea     chunky_buf+36*320+20,a0
        move.w  #279,d0
.mb_bh: move.b  #190,(a0,d0.w)
        move.b  #190,174*320(a0,d0.w)
        move.b  #186,24*320(a0,d0.w)
        dbf     d0,.mb_bh
        move.w  #174,d1
.mb_bv: move.b  #190,(a0)
        move.b  #190,279(a0)
        adda.w  #320,a0
        dbf     d1,.mb_bv

        lea     fs2_mb_hdr(pc),a2
        lea     chunky_buf+46*320+58,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mis_l0,a2
        lea     chunky_buf+72*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mis_l1,a2
        lea     chunky_buf+86*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mis_l2,a2
        lea     chunky_buf+100*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mis_l3,a2
        lea     chunky_buf+114*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_eqp(pc),a2
        lea     chunky_buf+144*320+32,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_go(pc),a2
        lea     chunky_buf+184*320+48,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .mb_go2
        cmp.b   #$40,kbd_held_raw
        beq.s   .mb_go2
        cmp.b   #$44,kbd_held_raw
        bne.w   .mb_lp
.mb_go2:bsr.w   fs2_wait_release
        rts

fs2_wait_release:
        move.b  #$ff,kbd_held_raw
.wr_lp: btst    #6,CIAAPRA
        beq.s   .wr_lp
        rts

fs2_pr_timer:   dc.w 0

fs2_in_a1_0:    dc.b "TRZYDZIESCI DWA LATA MINELY OD",0
fs2_in_a1_1:    dc.b "WIELKIEJ WOJNY SHIVANIE ZNIKNELI",0
fs2_in_a1_2:    dc.b "A MY ZYJEMY WSROD RUIN HISTORII",0

fs2_in_a2_0:    dc.b "STARSI NAZYWAJA NAS POKOLENIEM",0
fs2_in_a2_1:    dc.b "STRACONYCH KTORE ZNA DAWNA ZIEMIE",0
fs2_in_a2_2:    dc.b "TYLKO Z OPOWIESCI O ZLOTYM WIEKU",0

fs2_in_a3_0:    dc.b "TERAZ TWORZYMY NOWY SOJUSZ GTVA",0
fs2_in_a3_1:    dc.b "BY STRZEC ZIMNEJ OTCHLANI KOSMOSU",0
fs2_in_a3_2:    dc.b "I OCALIC PRZYSZLOSC NASZEJ RASY",0

fs2_in_logo:    dc.b "FREESPACE DWA  EDYCJA AGA",0
fs2_pr_skip:    dc.b "OGIEN LUB SPACJA POMIN INTRO",0
fs2_mh_t1:      dc.b "FREESPACE DWA  HALA GLOWNA GTVA",0
fs2_mh_t2:      dc.b "1  KAMPANIA GTVA  ODPRAWA MISJI",0
fs2_mh_t3:      dc.b "2  POWTORZ INTRO FILMOWE",0
fs2_mh_t4:      dc.b "SEKTOR CAPELLA  ESKADRA ALFA",0
fs2_mh_t5:      dc.b "WCISNIJ OGIEN ABY PRZEJSC DALEJ",0

fs2_cb_hdr:     dc.b "ODPRAWA DOWODZTWA GTVA",0
fs2_cb_nxt:     dc.b "OGIEN LUB SPACJA  ODPRAWA MISJI",0

fs2_mb_hdr:     dc.b "ODPRAWA MISJI  SEKTOR CAPELLA",0
fs2_mb_eqp:     dc.b "UZBROJENIE SUBACH HL7 PLUS MX50",0
fs2_mb_go:      dc.b "WCISNIJ OGIEN ABY WYSTARTOWAC",0
        even
