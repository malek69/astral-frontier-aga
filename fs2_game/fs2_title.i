    clr.w   $dff0a8
    clr.w   $dff0b8
.chk_esc:
    cmp.b   #$45,d0
    beq.w   shutdown
    move.l  cd32_pad_buttons,d1
    btst    #CD32B_GREEN,d1         ; X + Y na padzie -> wyjscie (ESC)
    beq.s   .no_pxy
    btst    #CD32B_YELLOW,d1
    beq.s   .no_pxy
    move.l  cd32_pad_pressed,d1
    btst    #CD32B_GREEN,d1
    bne.w   shutdown
    btst    #CD32B_YELLOW,d1
    bne.w   shutdown
.no_pxy:
    bra.w   mainloop


; ============================================================================
; DEDYKOWANY EKRAN TYTULOWY FREESPACE 2 AGA / THEA1200 (ZAMIAST STAREGO DEMA)
; ============================================================================
fs2_show_title_screen:
        movem.l d0-d7/a0-a3,-(sp)
.tl_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick
        addq.w  #2,cam_yaw
        addq.w  #1,cam_pitch

        ; Rysuj mglawice i gwiazdy w tle (caly bufor 640x480 jest nadpisywany — bez zbednego clear!)
        jsr     fs2_render_space_skybox

        ; Ramka odprawy GTVA (X=24..296, Y=48..196)
        lea     chunky_buf+158*640+184,a0
        move.w  #271,d0
.bx_h:  move.b  #158,(a0,d0.w)
        move.b  #158,148*640(a0,d0.w)
        move.b  #148,28*640(a0,d0.w)
        dbf     d0,.bx_h
        move.w  #148,d1
.bx_v:  move.b  #158,(a0)
        move.b  #158,271(a0)
        adda.w  #640,a0
        dbf     d1,.bx_v

        ; Teksty ekranu tytulowego (czcionka 5x5)
        lea     fs2_ttl_1(pc),a2
        lea     chunky_buf+168*640+234,a3
        jsr     fs2_draw_mini_text

        lea     fs2_ttl_2(pc),a2
        lea     chunky_buf+198*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_ttl_3(pc),a2
        lea     chunky_buf+214*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_ttl_4(pc),a2
        lea     chunky_buf+230*640+200,a3
        jsr     fs2_draw_mini_text

        lea     chunky_buf+278*640+226,a3
        moveq   #'A',d0
        lea     fs2_ttl_5(pc),a2
        jsr     fs2_draw_pad_hint

        jsr     c2p_160x128_to_aga

        ; Start misji po kliknieciu LPM, A/Play na padzie lub nacisnieciu Spacji ($40) / Enter ($44)
        btst    #6,CIAAPRA
        beq.s   .tl_go
        move.l  cd32_pad_buttons,d0
        btst    #CD32B_RED,d0
        bne.s   .tl_go
        btst    #CD32B_PLAY,d0
        bne.s   .tl_go
        cmp.b   #$40,kbd_held_raw
        beq.s   .tl_go
        cmp.b   #$44,kbd_held_raw
        bne.w   .tl_lp

.tl_go: move.b  #$ff,kbd_held_raw
        ; Poczekaj az gracz pusci LPM, zeby nie wystrzelil w 1. klatce misji
.rel_m: btst    #6,CIAAPRA
        beq.s   .rel_m
        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_ttl_1:      dc.b "FREESPACE DWA EDYCJA AGA",0
fs2_ttl_2:      dc.b "SEKTOR CAPELLA  OBRONA GTVA",0
fs2_ttl_3:      dc.b "UZBROJENIE  DZIALKA SUBACH HL",0
fs2_ttl_4:      dc.b "RAKIETY  GLOWICE MX PIECDZIESIAT",0
fs2_ttl_5:      dc.b "START   SPACJA   LPM",0
        even


; ============================================================================
; EKRAN ZWYCIESTWA / PODSUMOWANIA MISJI GTVA (PO ZNISZCZENIU ESKADRY SHIVAN)
; ============================================================================
fs2_check_victory:
        tst.w   fs2_kills
        beq.w   .cv_dn
        cmp.w   #2,fs2_stage
        bne.w   .cv_dn
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_voice_victory

.vc_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick

        jsr     fs2_render_space_skybox

        ; Ramka podsumowania misji GTVA (X=24..296, Y=48..196)
        lea     chunky_buf+158*640+184,a0
        move.w  #271,d0
.vh_lp: move.b  #158,(a0,d0.w)
        move.b  #158,148*640(a0,d0.w)
        move.b  #148,28*640(a0,d0.w)
        dbf     d0,.vh_lp
        move.w  #148,d1
.vv_lp: move.b  #158,(a0)
        move.b  #158,271(a0)
        adda.w  #640,a0
        dbf     d1,.vv_lp

        lea     fs2_vic_1(pc),a2
        lea     chunky_buf+168*640+228,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_campaign_mission,d0
        cmp.w   #9,d0
        ble.s   .vc_p_ok
        lea     fs2_vic_2(pc),a2
        bra.s   .vc_p_dr
.vc_p_ok:
        lsl.w   #2,d0
        lea     fs2_camp_vic_ptrs,a0
        move.l  (a0,d0.w),a2
.vc_p_dr:
        lea     chunky_buf+198*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_3(pc),a2
        lea     chunky_buf+216*640+200,a3
        jsr     fs2_draw_mini_text

