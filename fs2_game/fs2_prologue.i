        section code,code
; ============================================================================
; PELNY PROLOG FABULARNY FREESPACE 2 AGA (3-AKTOWE INTRO 3D + WYBOR MISJI)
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

; Wywolywane po ukonczeniu misji kampanii (bez powtarzania 3-aktowego intra)
fs2_run_mission_briefings:
        movem.l d0-d7/a0-a4,-(sp)
.mb_hall:
        bsr.w   fs2_stage_main_hall
        cmp.w   #2,d0
        bne.s   .mb_nxt
        bsr.w   fs2_stage_intro_video
        bra.s   .mb_hall
.mb_nxt:bsr.w   fs2_stage_cmd_briefing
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

        addq.w  #1,cam_yaw
        move.w  #12,cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.cl_zb: move.l  d1,(a0)+
        dbf     d0,.cl_zb

        move.w  #360,d2
        sub.w   fs2_pr_timer,d2

        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        ble.w   .act2_or_3

        ; AKT 1: POJEDYNEK GTC FENRIS VS SD LUCIFER + LECACE SALWY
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

        moveq   #0,d0
        move.w  d2,d0
        divu.w  #24,d0
        swap    d0
        cmp.w   #1,d0
        bne.s   .a1_mv
        jsr     fs2_play_laser_sfx
.a1_mv: cmp.w   #12,d0
        bge.s   .a1_red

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

.a1_red:sub.w   #12,d0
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

        ; AKT 2: MYSLIWIEC GTF HERCULES Z BECZKA 3D
        sub.w   #120,d2
        lea     sin_tab_1024,a0
        move.w  d2,d0
        muls.w  #5,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1

        lea     rot_m00,a2
        move.w  d1,(a2)
        move.w  d3,2(a2)
        move.w  #50,4(a2)
        neg.w   d3
        move.w  d3,6(a2)
        move.w  d1,8(a2)
        clr.w   10(a2)
        move.w  #-50,12(a2)
        clr.w   14(a2)
        move.w  #250,16(a2)

        move.w  d2,d4
        muls.w  #10,d4
        sub.w   #600,d4

        move.w  d2,d6
        muls.w  #11,d6
        neg.w   d6
        add.w   #2800,d6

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
        ; AKT 3: KRAZOWNIK GTC FENRIS + LOGO GRY
        sub.w   #240,d2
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

; ============================================================================
; GLOWNA HALA GTVA Z WYBOREM ETAPU KAMPANII (SM1-01 / SM1-02 / SM1-03)
; ============================================================================
fs2_stage_main_hall:
.mh_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        addq.w  #2,fs2_mb_rot
        clr.w   cam_yaw
        clr.w   cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.mh_zb: move.l  d1,(a0)+
        dbf     d0,.mh_zb

        ; Zywy mysliwiec GTF Hercules 3D w doku orbitalnym Hali GTVA
        lea     sin_tab_1024,a0
        move.w  fs2_mb_rot,d0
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

        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-460,d5
        move.w  #2200,d6
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Ciemnoniebieski panel konsoli Hali GTVA (kolor 130)
        lea     chunky_buf+144*320+16,a0
        moveq   #98,d1
.mh_bx: move.w  #287,d0
.mh_b2: move.b  #130,(a0,d0.w)
        dbf     d0,.mh_b2
        adda.w  #320,a0
        dbf     d1,.mh_bx

        lea     chunky_buf+144*320+16,a0
        move.w  #287,d0
.mh_bh: move.b  #158,(a0,d0.w)
        move.b  #158,98*320(a0,d0.w)
        move.b  #148,14*320(a0,d0.w)
        dbf     d0,.mh_bh
        moveq   #98,d1
.mh_bv: move.b  #158,(a0)
        move.b  #158,287(a0)
        adda.w  #320,a0
        dbf     d1,.mh_bv

        lea     fs2_mh_t1(pc),a2
        lea     chunky_buf+150*320+56,a3
        jsr     fs2_draw_mini_text

        ; Wiersz wybranej misji kampanii: "MISJA X Z 6" + dynamiczny tytul z fs2_camp_titles
        move.w  fs2_campaign_mission,d0
        lsl.w   #2,d0
        lea     fs2_mh_m_ptrs(pc),a0
        move.l  (a0,d0.w),a2
        lea     chunky_buf+164*320+26,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_campaign_mission,d0
        lsl.w   #2,d0
        lea     fs2_camp_titles,a0
        move.l  (a0,d0.w),a2
        lea     chunky_buf+175*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t2(pc),a2
        lea     chunky_buf+188*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t3(pc),a2
        lea     chunky_buf+199*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t4(pc),a2
        lea     chunky_buf+210*320+26,a3
        jsr     fs2_draw_mini_text

        bsr.w   fs2_get_pilot_rank_ptr
        lea     chunky_buf+221*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mh_t5(pc),a2
        lea     chunky_buf+233*320+48,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        move.b  kbd_held_raw,d0
        ; Klawisz '2' ($03) = powtorz intro
        cmp.b   #$03,d0
        bne.s   .mh_nxt_m
        bsr.w   fs2_wait_release
        moveq   #2,d0
        rts

.mh_nxt_m:
        ; Klawisz '3' ($04) lub Strzalka w prawo ($4E) = nastepna misja kampanii
        cmp.b   #$04,d0
        beq.s   .mh_inc
        cmp.b   #$4e,d0
        bne.s   .mh_prv_m
.mh_inc:move.b  #$ff,kbd_held_raw
        move.w  fs2_campaign_mission,d1
        addq.w  #1,d1
        cmp.w   #10,d1
        blt.s   .mh_sv1
        moveq   #0,d1
.mh_sv1:move.w  d1,fs2_campaign_mission
        jsr     fs2_play_voice_engage
        bra.w   .mh_lp

.mh_prv_m:
        ; Klawisz '4' ($05) lub Strzalka w lewo ($4F) = poprzednia misja kampanii
        cmp.b   #$05,d0
        beq.s   .mh_dec
        cmp.b   #$4f,d0
        bne.s   .mh_chk1
.mh_dec:move.b  #$ff,kbd_held_raw
        move.w  fs2_campaign_mission,d1
        subq.w  #1,d1
        bpl.s   .mh_sv2
        moveq   #9,d1
.mh_sv2:move.w  d1,fs2_campaign_mission
        jsr     fs2_play_voice_engage
        bra.w   .mh_lp

.mh_chk1:
        btst    #6,CIAAPRA
        beq.s   .mh_go
        cmp.b   #$02,d0                 ; klawisz '1'
        beq.s   .mh_go
        cmp.b   #$40,d0                 ; Spacja
        beq.s   .mh_go
        cmp.b   #$44,d0                 ; Enter
        bne.w   .mh_lp

.mh_go: bsr.w   fs2_wait_release
        moveq   #1,d0
        rts

; ============================================================================
; ODPRAWA DOWODZTWA GTVA (DYNAMICZNA DLA WYBRANEJ MISJI KAMPANII)
; ============================================================================
fs2_stage_cmd_briefing:
.cb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        addq.w  #2,fs2_mb_rot
        clr.w   cam_yaw
        clr.w   cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.cb_zb: move.l  d1,(a0)+
        dbf     d0,.cb_zb

        ; Hologram taktyczny 3D krazownika GTC Fenris w odprawie dowodztwa
        lea     sin_tab_1024,a0
        move.w  fs2_mb_rot,d0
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

        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-540,d5
        move.w  #3100,d6
        jsr     transform_and_project_verts
        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Ciemnoniebieski panel konsoli odprawy dowodztwa (kolor 130)
        lea     chunky_buf+144*320+16,a0
        moveq   #98,d1
.cb_bx: move.w  #287,d0
.cb_b2: move.b  #130,(a0,d0.w)
        dbf     d0,.cb_b2
        adda.w  #320,a0
        dbf     d1,.cb_bx

        lea     chunky_buf+144*320+16,a0
        move.w  #287,d0
.cb_bh: move.b  #158,(a0,d0.w)
        move.b  #158,98*320(a0,d0.w)
        move.b  #148,14*320(a0,d0.w)
        dbf     d0,.cb_bh
        moveq   #98,d1
.cb_bv: move.b  #158,(a0)
        move.b  #158,287(a0)
        adda.w  #320,a0
        dbf     d1,.cb_bv

        lea     fs2_cb_hdr(pc),a2
        lea     chunky_buf+150*320+72,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_campaign_mission,d0
        mulu.w  #20,d0
        lea     fs2_camp_cmd_ptrs,a4
        adda.w  d0,a4

        move.l  (a4),a2
        lea     chunky_buf+165*320+26,a3
        jsr     fs2_draw_mini_text

        move.l  4(a4),a2
        lea     chunky_buf+176*320+26,a3
        jsr     fs2_draw_mini_text

        move.l  8(a4),a2
        lea     chunky_buf+187*320+26,a3
        jsr     fs2_draw_mini_text

        move.l  12(a4),a2
        lea     chunky_buf+198*320+26,a3
        jsr     fs2_draw_mini_text

        move.l  16(a4),a2
        lea     chunky_buf+209*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_cb_nxt(pc),a2
        lea     chunky_buf+233*320+44,a3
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

; ============================================================================
; ODPRAWA TAKTYCZNA MISJI (DYNAMICZNA DLA WYBRANEJ MISJI KAMPANII)
; ============================================================================
fs2_stage_mis_briefing:
        clr.w   fs2_mb_rot
.mb_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        addq.w  #3,fs2_mb_rot

        lea     fs2_bg_brief,a0
        lea     chunky_buf,a1
        move.w  #20479,d0
.mb_cl: move.l  (a0)+,(a1)+
        dbf     d0,.mb_cl

        ; Okno podgladu taktycznego 3D w gornej czesci ekranu Brief.pcx (X=56..264, Y=18..134)
        lea     chunky_buf+18*320+56,a0
        moveq   #115,d1
.tb_bg: move.w  #207,d0
.tb_bx: clr.b   (a0,d0.w)
        dbf     d0,.tb_bx
        adda.w  #320,a0
        dbf     d1,.tb_bg

        lea     chunky_buf+18*320+56,a0
        move.w  #207,d0
.tb_bh: move.b  #158,(a0,d0.w)
        move.b  #158,115*320(a0,d0.w)
        dbf     d0,.tb_bh
        moveq   #115,d1
.tb_bv: move.b  #158,(a0)
        move.b  #158,207(a0)
        adda.w  #320,a0
        dbf     d1,.tb_bv

        ; Wyczysc Z-Buffer i wyrenderuj obracajacy sie model 3D celu biezacej misji
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.tb_zb: move.l  d1,(a0)+
        dbf     d0,.tb_zb

        clr.w   cam_yaw
        clr.w   cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        jsr     fs2_update_camera_matrix

        lea     sin_tab_1024,a0
        move.w  fs2_mb_rot,d0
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

        ; Wybierz model celu wg fs2_campaign_mission (0->Mara, 2/5/8/9->Lucifer, reszta->Nephilim)
        move.w  fs2_campaign_mission,d0
        beq.w   .tb_m0
        cmp.w   #2,d0
        beq.w   .tb_m2
        cmp.w   #5,d0
        beq.w   .tb_m2
        cmp.w   #8,d0
        beq.w   .tb_m2
        cmp.w   #9,d0
        beq.w   .tb_m2

        ; Bombowiec SB Nephilim
        lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-520,d5
        move.w  #2400,d6
        jsr     transform_and_project_verts
        lea     fs2_nephilim_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        lea     fs2_tb_lbl1(pc),a2
        bra.w   .tb_tx

.tb_m0: ; Zwiadowca SF Mara
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-480,d5
        move.w  #2150,d6
        jsr     transform_and_project_verts
        lea     fs2_mara_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        lea     fs2_tb_lbl0(pc),a2
        bra.w   .tb_tx

.tb_m2: ; Niszczyciel SD Lucifer
        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_proj_verts,a1
        clr.w   d4
        move.w  #-680,d5
        move.w  #3400,d6
        jsr     transform_and_project_verts
        lea     fs2_capital_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2
        lea     fs2_tb_lbl2(pc),a2

.tb_tx: lea     chunky_buf+124*320+76,a3
        jsr     fs2_draw_mini_text

        ; Odsloniete 75% oryginalnego obrazu FreeSpace 2 u gory, waska konsola tekstu u dolu (Y=144..244)
        lea     chunky_buf+144*320+16,a0
        moveq   #98,d1
.mb_bx: move.w  #287,d0
.mb_b2: move.b  #0,(a0,d0.w)
        dbf     d0,.mb_b2
        adda.w  #320,a0
        dbf     d1,.mb_bx

        lea     chunky_buf+144*320+16,a0
        move.w  #287,d0
.mb_bh: move.b  #190,(a0,d0.w)
        move.b  #190,98*320(a0,d0.w)
        move.b  #186,14*320(a0,d0.w)
        dbf     d0,.mb_bh
        moveq   #98,d1
.mb_bv: move.b  #190,(a0)
        move.b  #190,287(a0)
        adda.w  #320,a0
        dbf     d1,.mb_bv

        move.w  fs2_campaign_mission,d0
        lsl.w   #2,d0
        lea     fs2_camp_titles,a0
        move.l  (a0,d0.w),a2
        lea     chunky_buf+150*320+48,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_campaign_mission,d0
        mulu.w  #20,d0
        lea     fs2_camp_mis_ptrs,a4
        adda.w  d0,a4

        move.l  (a4),a2
        lea     chunky_buf+164*320+26,a3
        jsr     fs2_draw_mini_text

        move.l  4(a4),a2
        lea     chunky_buf+174*320+26,a3
        jsr     fs2_draw_mini_text

        move.l  8(a4),a2
        lea     chunky_buf+184*320+26,a3
        jsr     fs2_draw_mini_text

        move.l  12(a4),a2
        lea     chunky_buf+194*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_eqp_p0(pc),a2
        tst.w   fs2_wpn_primary
        beq.s   .mb_pdr
        lea     fs2_mb_eqp_p1(pc),a2
.mb_pdr:lea     chunky_buf+205*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_eqp_s0(pc),a2
        tst.w   fs2_wpn_secondary
        beq.s   .mb_sdr
        lea     fs2_mb_eqp_s1(pc),a2
.mb_sdr:lea     chunky_buf+215*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_hint(pc),a2
        lea     chunky_buf+225*320+26,a3
        jsr     fs2_draw_mini_text

        lea     fs2_mb_go(pc),a2
        lea     chunky_buf+234*320+48,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        move.b  kbd_held_raw,d0
        cmp.b   #$02,d0                 ; klawisz '1' = zmien dzialka
        beq.s   .mb_swp
        cmp.b   #$11,d0                 ; klawisz 'W' = zmien dzialka
        bne.s   .mb_c2
.mb_swp:move.b  #$ff,kbd_held_raw
        eor.w   #1,fs2_wpn_primary
        jsr     fs2_play_laser_sfx
        bra.w   .mb_lp

.mb_c2: cmp.b   #$03,d0                 ; klawisz '2' = zmien rakiety
        beq.s   .mb_sws
        cmp.b   #$37,d0                 ; klawisz 'M' = zmien rakiety
        bne.s   .mb_c3
.mb_sws:move.b  #$ff,kbd_held_raw
        eor.w   #1,fs2_wpn_secondary
        jsr     fs2_play_msl_sfx
        bra.w   .mb_lp

.mb_c3: btst    #6,CIAAPRA
        beq.s   .mb_go2
        cmp.b   #$40,d0
        beq.s   .mb_go2
        cmp.b   #$44,d0
        bne.w   .mb_lp
.mb_go2:bsr.w   fs2_wait_release
        rts

fs2_wait_release:
        move.b  #$ff,kbd_held_raw
.wr_lp: btst    #6,CIAAPRA
        beq.s   .wr_lp
        rts

fs2_campaign_mission:   dc.w 0
fs2_total_kills:        dc.w 0
fs2_wpn_primary:        dc.w 0
fs2_wpn_secondary:      dc.w 0
fs2_pr_timer:           dc.w 0
fs2_mb_rot:             dc.w 0

fs2_in_a1_0:    dc.b "TRZYDZIESCI DWA LATA MINELY OD",0
fs2_in_a1_1:    dc.b "WIELKIEJ WOJNY SHIVANIE ZNIKNELI",0
fs2_in_a1_2:    dc.b "A MY ZYJEMY WSROD RUIN HISTORII",0

fs2_in_a2_0:    dc.b "STARSI NAZYWAJA NAS POKOLENIEM",0
fs2_in_a2_1:    dc.b "STRACONYCH KTORE ZNA DAWNA ZIEMIE",0
fs2_in_a2_2:    dc.b "TYLKO Z OPOWIESCI O ZLOTYM WIEKU",0

fs2_in_a3_0:    dc.b "TERAZ TWORZYMY NOWY SOJUSZ GTVA",0
fs2_in_a3_1:    dc.b "BY STRZEC ZIMNEJ OTCHLANI KOSMOSU",0
fs2_in_a3_2:    dc.b "I OCALIC PRZYSZLOSC NASZEJ RASY",0

fs2_in_logo:    dc.b "FREESPACE 2  EDYCJA AGA",0
fs2_pr_skip:    dc.b "OGIEN LUB SPACJA POMIN INTRO",0
fs2_mh_t1:      dc.b "FREESPACE 2  HALA GLOWNA GTVA",0
        even
fs2_get_pilot_rank_ptr:
        move.w  fs2_total_kills,d0
        lea     fs2_rk_0(pc),a2
        cmp.w   #3,d0
        blt.s   .rk_dn
        lea     fs2_rk_1(pc),a2
        cmp.w   #7,d0
        blt.s   .rk_dn
        lea     fs2_rk_2(pc),a2
        cmp.w   #13,d0
        blt.s   .rk_dn
        lea     fs2_rk_3(pc),a2
        cmp.w   #21,d0
        blt.s   .rk_dn
        lea     fs2_rk_4(pc),a2
.rk_dn: rts

fs2_rk_0:       dc.b "RANGA GTVA  CHORAZY ESKADRY",0
fs2_rk_1:       dc.b "RANGA GTVA  PORUCZNIK FLOTY",0
fs2_rk_2:       dc.b "RANGA GTVA  KAPITAN ESKADRY",0
fs2_rk_3:       dc.b "RANGA GTVA  MAJOR SIL GTVA",0
fs2_rk_4:       dc.b "RANGA GTVA  PULKOWNIK AS GTVA",0
        even
fs2_mh_m_ptrs:  dc.l fs2_mh_m0,fs2_mh_m1,fs2_mh_m2,fs2_mh_m3,fs2_mh_m4,fs2_mh_m5,fs2_mh_m6,fs2_mh_m7,fs2_mh_m8,fs2_mh_m9
fs2_mh_m0:      dc.b "ROZDZIAL 1  MISJA 1 Z 10",0
fs2_mh_m1:      dc.b "ROZDZIAL 1  MISJA 2 Z 10",0
fs2_mh_m2:      dc.b "ROZDZIAL 1  MISJA 3 Z 10",0
fs2_mh_m3:      dc.b "ROZDZIAL 2  MISJA 4 Z 10",0
fs2_mh_m4:      dc.b "ROZDZIAL 2  MISJA 5 Z 10",0
fs2_mh_m5:      dc.b "ROZDZIAL 2  MISJA 6 Z 10",0
fs2_mh_m6:      dc.b "ROZDZIAL 3  MISJA 7 Z 10",0
fs2_mh_m7:      dc.b "ROZDZIAL 3  MISJA 8 Z 10",0
fs2_mh_m8:      dc.b "ROZDZIAL 3  MISJA 9 Z 10",0
fs2_mh_m9:      dc.b "ROZDZIAL 3  MISJA 10 Z 10",0
fs2_mh_t2:      dc.b "1 OGIEN  START ODPRAWY MISJI",0
fs2_mh_t3:      dc.b "2  POWTORZ INTRO FILMOWE",0
fs2_mh_t4:      dc.b "3 4 LUB LEWO PRAWO  ZMIEN MISJE",0
fs2_mh_t5:      dc.b "WCISNIJ OGIEN ABY PRZEJSC DALEJ",0

fs2_cb_hdr:     dc.b "ODPRAWA DOWODZTWA GTVA",0
fs2_cb_nxt:     dc.b "OGIEN LUB SPACJA  ODPRAWA MISJI",0

fs2_mb_eqp_p0:  dc.b "1 DZIALKA  SUBACH HL7  SZYBKIE",0
fs2_mb_eqp_p1:  dc.b "1 DZIALKA  PROMETHEUS R  CIEZKIE",0
fs2_mb_eqp_s0:  dc.b "2 RAKIETY  MX50  CIEZKIE GLOWICE",0
fs2_mb_eqp_s1:  dc.b "2 RAKIETY  HORNET  SZYBKA SALWA",0
fs2_mb_hint:    dc.b "KLAWISZ 1 LUB 2  ZMIANA BRONI",0
fs2_mb_go:      dc.b "WCISNIJ OGIEN ABY WYSTARTOWAC",0
fs2_tb_lbl0:    dc.b "CEL TAKTYCZNY  SHIVAN SF MARA",0
fs2_tb_lbl1:    dc.b "CEL TAKTYCZNY  BOMBOWIEC NEPHILIM",0
fs2_tb_lbl2:    dc.b "CEL TAKTYCZNY  NISZCZYCIEL LUCIFER",0
        even

; ============================================================================
; PRZERYWNIK FABULARNY FINALU ROZDZIALU 1 (WIR PODPRZESTRZENNY + ESKADRA GTVA)
; ============================================================================
fs2_stage_chapter1_outro:
        movem.l d0-d7/a0-a4,-(sp)
        move.w  #260,fs2_pr_timer
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        clr.w   ship_bank
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        jsr     fs2_play_voice_kill

.co_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        addq.w  #1,cam_yaw
        move.w  #8,cam_pitch
        clr.w   cam_yaw_10
        clr.w   cam_pitch_10
        jsr     fs2_update_camera_matrix
        jsr     fs2_render_space_skybox

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.co_zb: move.l  d1,(a0)+
        dbf     d0,.co_zb

        move.w  #260,d2
        sub.w   fs2_pr_timer,d2         ; d2 = 0..260

        ; 3-warstwowy wir bramy podprzestrzennej (Subspace Vortex) na niebie (X=226, Y=76)
        lea     chunky_buf,a0
        lea     sin_tab_1024,a1
        move.b  #255,76*320+226(a0)
        move.b  #159,76*320+225(a0)
        move.b  #159,76*320+227(a0)
        move.b  #159,75*320+226(a0)
        move.b  #159,77*320+226(a0)
        move.w  d2,d5
        and.w   #15,d5
        add.w   #18,d5                  ; promien zewnetrzny 18..33 px
        moveq   #47,d7
        move.w  d2,d6
        asl.w   #3,d6
.vx_lp: move.w  d6,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d1
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a1,d0.w*2),d3
        ; Pierscien zewnetrzny (cyjan + biel)
        move.w  d1,d4
        muls.w  d5,d4
        asr.l   #8,d4
        add.w   #226,d4
        move.w  d3,d0
        muls.w  d5,d0
        asr.l   #8,d0
        asr.w   #1,d0
        add.w   #76,d0
        mulu.w  #320,d0
        add.w   d4,d0
        move.b  #158,(a0,d0.l)
        move.b  #255,1(a0,d0.l)
        ; Pierscien wewnetrzny (1/2 promienia)
        muls.w  d5,d1
        asr.l   #8,d1
        asr.l   #1,d1
        add.w   #226,d1
        muls.w  d5,d3
        asr.l   #8,d3
        asr.l   #1,d3
        asr.w   #1,d3
        add.w   #76,d3
        mulu.w  #320,d3
        add.w   d1,d3
        move.b  #159,(a0,d3.l)
        add.w   #21,d6
        dbf     d7,.vx_lp

        ; Macierz obrotu krazownika GTC Fenris
        lea     sin_tab_1024,a0
        move.w  d2,d0
        add.w   #60,d0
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

        move.w  d2,d6
        muls.w  #3,d6
        neg.w   d6
        add.w   #3100,d6

        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-720,d4
        move.w  #-150,d5
        jsr     transform_and_project_verts

        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Przelot zwycieskiego mysliwca GTF Hercules wysokim lukiem nad brama
        move.w  d2,d4
        muls.w  #4,d4
        sub.w   #260,d4
        move.w  d2,d6
        muls.w  #3,d6
        neg.w   d6
        add.w   #2400,d6

        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        move.w  #-520,d5
        jsr     transform_and_project_verts

        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Ramka napisow fabularnych finalu Rozdzialu 1
        lea     chunky_buf+156*320+16,a0
        moveq   #62,d1
.co_bg: move.w  #287,d0
.co_bx: move.b  #130,(a0,d0.w)
        dbf     d0,.co_bx
        adda.w  #320,a0
        dbf     d1,.co_bg

        lea     chunky_buf+156*320+16,a0
        move.w  #287,d0
.co_bh: move.b  #158,(a0,d0.w)
        move.b  #158,62*320(a0,d0.w)
        dbf     d0,.co_bh

        lea     fs2_co_0(pc),a2
        lea     chunky_buf+165*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_co_1(pc),a2
        lea     chunky_buf+179*320+24,a3
        jsr     fs2_draw_mini_text
        lea     fs2_co_2(pc),a2
        lea     chunky_buf+193*320+24,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .co_end
        cmp.b   #$40,kbd_held_raw
        beq.s   .co_end

        subq.w  #1,fs2_pr_timer
        bgt.w   .co_lp

.co_end:bsr.w   fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a4
        rts

fs2_co_0:       dc.b "ROZDZIAL PIERWSZY UKONCZONY",0
fs2_co_1:       dc.b "FLOTA SHIVAN ODPERA ZA BRAME",0
fs2_co_2:       dc.b "SOJUSZ GTVA UTRZYMAL SEKTOR",0
        even

        section fs2_stream_bss,bss_p
        even
fs2_bg_hall:    ds.b    320*256
fs2_bg_cmd:     ds.b    320*256
fs2_bg_brief:   ds.b    320*256
fs2_bg_win:     ds.b    320*256
fs2_bg_intel:   ds.b    320*256
fs2_sky_nebula: ds.b    256*256
        section code,code
