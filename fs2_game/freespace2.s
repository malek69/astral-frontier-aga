BPL_SIZE equ 40*256
    machine 68020
    section code,code

start:
    movem.l d0-a6,-(sp)
    bsr.w   fs2_load_savegame
    bsr.w   fs2_preload_disk_screens
    move.w  fs2_campaign_mission,d0
    bsr.w   fs2_load_disk_mission
    bsr.w   fs2_load_disk_meshes
    bsr.w   fs2_select_intro_music
    lea     fs2_hp_st_fn(pc),a0
    lea     fs2_hp_station_buf,a1
    move.l  #16384,d0
    bsr.w   fs2_load_file_dos
    lea     fs2_hp_ar_fn(pc),a0
    lea     fs2_hp_artemis_buf,a1
    move.l  #16384,d0
    bsr.w   fs2_load_file_dos
    lea     fs2_hp_vp_fn(pc),a0
    lea     fs2_hp_viper_buf,a1
    move.l  #12288,d0
    bsr.w   fs2_load_file_dos
    jsr     sys_takeover
    tst.l   d0
    beq.w   exit_program

    move.l  #0,vbl_tick
    jsr     hud_fps_init
    move.l  4.w,a6
    move.l  #$00001111,d0
    move.l  d0,d1
    jsr     -648(a6)
    jsr     thea1200_init_hw
    jsr     fs2_audio_init

    lea     aga_pal256,a0
    jsr     load_aga_256_palette

    move.b  #1,in_space_mode
    move.b  #1,cam_3d_active

    jsr     fs2_run_full_prologue
    jsr     fs2_init_campaign_mission
    clr.w   user_yaw
    clr.w   user_pitch
    clr.l   cam_x
    clr.l   cam_y
    clr.l   cam_z
    clr.b   cine_active
    clr.b   fire_held
    move.b  #$ff,kbd_held_raw
    jsr     fs2_play_voice_engage

mainloop:
    jsr     wait_vbl
    clr.b   fire_held
    jsr     input_update_controls
    jsr     thea1200_read_peripherals
    btst    #6,CIAAPRA
    bne.s   .no_lmb
    st      fire_held
.no_lmb:

    jsr     fs2_flight_update_360
    nop ; 6DoF matrix in fs2_flight_update_360
    jsr     fs2_render_space_skybox
    jsr     fs2_update_and_draw_world
    ;jsr     vec3d_update_particles
    jsr     fs2_draw_cockpit_hud
    jsr     fs2_audio_tick
    bsr.w   fs2_check_victory
    bsr.w   fs2_check_defeat

    jsr     c2p_160x128_to_aga
    jsr     hud_fps_tick
    ;jsr     hud_draw_overlay

    move.b  kbd_held_raw(pc),d0
    cmp.b   #$59,d0                 ; F10 = wycisz / wlacz muzyke (nie koliduje z M = rakieta!)
    bne.s   .chk_esc
    move.b  #$ff,kbd_held_raw
    eor.b   #1,fs2_music_mute
    bne.s   .mute_off
    move.w  #64,$dff0a8
    move.w  #64,$dff0b8
    move.w  #$8203,$dff096
    bra.s   .chk_esc
.mute_off:
    move.w  #$0003,$dff096
    clr.w   $dff0a8
    clr.w   $dff0b8
.chk_esc:
    cmp.b   #$45,d0
    beq.w   shutdown
    bra.w   mainloop


; ============================================================================
; DEDYKOWANY EKRAN TYTULOWY FREESPACE 2 AGA / THEA1200 (ZAMIAST STAREGO DEMA)
; ============================================================================
fs2_show_title_screen:
        movem.l d0-d7/a0-a3,-(sp)
.tl_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music

        ; Wyczysc ekran na gleboka czern kosmosu
        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.cl_t:  move.l  d1,(a0)+
        dbf     d0,.cl_t

        ; Rysuj gwiazdy w tle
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

        lea     fs2_ttl_5(pc),a2
        lea     chunky_buf+278*640+226,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        ; Start misji po kliknieciu LPM lub nacisnieciu Spacji ($40) / Enter ($44)
        btst    #6,CIAAPRA
        beq.s   .tl_go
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
fs2_ttl_5:      dc.b "WCISNIJ OGNIEN LUB SPACJE ABY START",0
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
        jsr     pt_music
        jsr     fs2_audio_tick

        lea     chunky_buf,a0
        lea     chunky_buf,a1
        move.w  #20479,d0
.cl_v:  move.l  (a0)+,(a1)+
        dbf     d0,.cl_v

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
        lsl.w   #2,d0
        lea     fs2_camp_vic_ptrs,a0
        move.l  (a0,d0.w),a2
        lea     chunky_buf+198*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_3(pc),a2
        lea     chunky_buf+216*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_4(pc),a2
        lea     chunky_buf+234*640+200,a3
        jsr     fs2_draw_mini_text

        move.w  fs2_kills,d0
        lea     fs2_num_buf,a2
        jsr     fs2_u16_to_3dec
        lea     fs2_num_buf,a2
        lea     chunky_buf+234*640+354,a3
        jsr     fs2_draw_mini_text

        jsr     fs2_get_pilot_rank_ptr
        lea     chunky_buf+254*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_vic_5(pc),a2
        lea     chunky_buf+278*640+220,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .vc_rst
        cmp.b   #$40,kbd_held_raw
        beq.s   .vc_rst
        cmp.b   #$45,kbd_held_raw
        beq.s   .vc_rst
        bra.w   .vc_lp

.vc_rst:move.b  #$ff,kbd_held_raw
.rel_v: btst    #6,CIAAPRA
        beq.s   .rel_v
        move.w  fs2_kills,d0
        add.w   d0,fs2_total_kills
        move.w  fs2_campaign_mission,d0
        addq.w  #1,d0
        cmp.w   #3,d0
        bne.s   .vc_c6
        jsr     fs2_stage_chapter1_outro
        moveq   #3,d0
        bra.s   .vc_nxm
.vc_c6: cmp.w   #6,d0
        bne.s   .vc_c10
        jsr     fs2_stage_chapter1_outro
        moveq   #6,d0
        bra.s   .vc_nxm
.vc_c10:cmp.w   #29,d0
        blt.s   .vc_nxm
        bsr.w   fs2_load_disk_mission
        jsr     fs2_stage_chapter1_outro
        moveq   #0,d0
.vc_nxm:move.w  d0,fs2_campaign_mission
        jsr     fs2_run_mission_briefings
        jsr     fs2_init_campaign_mission
        movem.l (sp)+,d0-d7/a0-a3
.cv_dn: rts

fs2_vic_1:      dc.b "OPERACJA SOLARIS ZAKONCZONA",0
fs2_vic_2:      dc.b "SEKTOR CAPELLA ZABEZPIECZONY",0
fs2_vic_3:      dc.b "ESKADRA VIPER UTRZYMALA POZYCJE",0
fs2_vic_4:      dc.b "POTWIERDZONE ZESTRZELENIA",0
fs2_vic_5:      dc.b "WCISNIJ OGNIEN LUB SPACJE ABY GRAC",0
        even


; ============================================================================
; EKRAN PORAZKI / KATAPULTOWANIA GTVA (GDY TARCZE GRACZA SPADNA DO ZERA)
; ============================================================================
fs2_check_defeat:
        tst.w   player_hull
        bgt.w   .cd_dn
        movem.l d0-d7/a0-a3,-(sp)
        jsr     fs2_play_boom_sfx

.df_lp: jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        lea     chunky_buf,a0
        move.w  #20479,d0
        moveq   #0,d1
.cl_d:  move.l  d1,(a0)+
        dbf     d0,.cl_d

        jsr     fs2_render_space_skybox

        ; Czerwono-pomaranczowa ramka alarmowa (X=24..296, Y=48..196)
        lea     chunky_buf+158*640+184,a0
        move.w  #271,d0
.dh_lp: move.b  #190,(a0,d0.w)
        move.b  #190,148*640(a0,d0.w)
        move.b  #186,28*640(a0,d0.w)
        dbf     d0,.dh_lp
        move.w  #148,d1
.dv_lp: move.b  #190,(a0)
        move.b  #190,271(a0)
        adda.w  #640,a0
        dbf     d1,.dv_lp

        lea     fs2_def_1(pc),a2
        lea     chunky_buf+168*640+228,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_2(pc),a2
        lea     chunky_buf+198*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_3(pc),a2
        lea     chunky_buf+216*640+200,a3
        jsr     fs2_draw_mini_text

        lea     fs2_def_4(pc),a2
        lea     chunky_buf+278*640+216,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga

        btst    #6,CIAAPRA
        beq.s   .df_rst
        cmp.b   #$40,kbd_held_raw
        beq.s   .df_rst
        cmp.b   #$45,kbd_held_raw
        beq.s   .df_rst
        bra.w   .df_lp

.df_rst:move.b  #$ff,kbd_held_raw
.rel_d: btst    #6,CIAAPRA
        beq.s   .rel_d
        jsr     fs2_init_campaign_mission
        movem.l (sp)+,d0-d7/a0-a3
.cd_dn: rts

fs2_def_1:      dc.b "KADLUB PRZEBITY  KATAPULTOWANIE",0
fs2_def_2:      dc.b "MYSLIWIEC VIPER DEFENDER ZNISZCZONY",0
fs2_def_3:      dc.b "SEKTOR DURIUS UTRACONY",0
fs2_def_4:      dc.b "WCISNIJ OGNIEN LUB SPACJE ABY PONOWIC",0
        even

; ============================================================================
; TRWALY ZAPIS I ODCZYT STANU KAMPANII NA DYSK (fs2_save.dat via dos.library)
; ============================================================================


; ============================================================================
; BEZPIECZNE DOCZYTYWANIE 5 EKRANOW Z DYSKU (data/*.raw) PRZED sys_takeover
; ============================================================================
fs2_preload_disk_screens:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  4.w,a6
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        tst.l   d0
        beq.w   .pd_dn
        move.l  d0,a6                   ; a6 = DOSBase

        lea     fs2_fn_hall(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_cmd(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_brief(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_win(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_intel(pc),a0
        lea     chunky_buf,a1
        bsr.s   .read_one

        lea     fs2_fn_neb(pc),a0
        lea     chunky_buf,a1
        move.l  #65536,d5
        bsr.s   .read_sz

        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
.pd_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

.read_one:
        move.l  #81920,d5
.read_sz:
        movem.l d1-d4/a0-a1,-(sp)
        move.l  a1,d4                   ; docelowy bufor Fast RAM
        move.l  a0,d1                   ; nazwa pliku data/*.raw
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d3                   ; fh
        beq.s   .ro_dn
        move.l  d3,d1
        move.l  d4,d2
        move.l  d5,d3                   ; rozmiar w bajtach
        move.l  d0,-(sp)
        jsr     -42(a6)                 ; Read()
        move.l  (sp)+,d1
        jsr     -36(a6)                 ; Close()
.ro_dn: movem.l (sp)+,d1-d4/a0-a1
        rts

fs2_fn_hall:    dc.b "data/bg_hall.raw",0
fs2_fn_cmd:     dc.b "data/bg_cmd.raw",0
fs2_fn_brief:   dc.b "data/bg_brief.raw",0
fs2_fn_win:     dc.b "data/bg_win.raw",0
fs2_fn_intel:   dc.b "data/bg_intel.raw",0
fs2_fn_neb:     dc.b "data/sky_nebula.raw",0
        even

fs2_load_savegame:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  4.w,a6
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        tst.l   d0
        beq.s   .ls_dn
        move.l  d0,a6                   ; a6 = DOSBase
        move.l  #fs2_save_name,d1
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d4                   ; file handle
        beq.s   .ls_cls_lib
        move.l  d4,d1
        move.l  #fs2_save_buf,d2
        moveq   #16,d3
        jsr     -42(a6)                 ; Read(fh, buf, 16)
        cmp.l   #16,d0
        bne.s   .ls_cls_f
        lea     fs2_save_buf(pc),a0
        cmp.l   #"FS2S",(a0)
        bne.s   .ls_cls_f
        move.w  4(a0),d0
        cmp.w   #29,d0
        bge.s   .ls_k
        move.w  d0,fs2_campaign_mission
.ls_k:  move.w  6(a0),fs2_total_kills
        move.w  8(a0),d0
        and.w   #1,d0
        move.w  d0,fs2_wpn_primary
        move.w  10(a0),d0
        and.w   #1,d0
        move.w  d0,fs2_wpn_secondary
.ls_cls_f:
        move.l  d4,d1
        jsr     -36(a6)                 ; Close()
.ls_cls_lib:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
.ls_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

fs2_write_savegame:
        movem.l d0-d7/a0-a6,-(sp)
        lea     fs2_save_buf(pc),a0
        move.l  #"FS2S",(a0)
        move.w  fs2_campaign_mission,4(a0)
        move.w  fs2_total_kills,6(a0)
        move.w  fs2_wpn_primary,8(a0)
        move.w  fs2_wpn_secondary,10(a0)
        clr.l   12(a0)

        move.l  4.w,a6
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        tst.l   d0
        beq.s   .ws_dn
        move.l  d0,a6
        move.l  #fs2_save_name,d1
        move.l  #1006,d2                ; MODE_NEWFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d4
        beq.s   .ws_cls_lib
        move.l  d4,d1
        move.l  #fs2_save_buf,d2
        moveq   #16,d3
        jsr     -48(a6)                 ; Write(fh, buf, 16)
        move.l  d4,d1
        jsr     -36(a6)                 ; Close()
.ws_cls_lib:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
.ws_dn: movem.l (sp)+,d0-d7/a0-a6
        rts

fs2_load_disk_music_buf:
        movem.l d1/a0-a2,-(sp)
        move.l  a1,a2
        move.l  #1250000,d0
        bsr.w   fs2_load_file_dos
        subq.l  #4,d0
        cmp.l   #1024,d0
        ble.s   .ldm_0
        move.l  (a2),d1
        beq.s   .ldm_0
        cmp.l   d0,d1
        ble.s   .ldm_ok
        move.l  d0,d1
.ldm_ok:move.l  d1,d0
        bra.s   .ldm_rt
.ldm_0: moveq   #0,d0
.ldm_rt:movem.l (sp)+,d1/a0-a2
        rts

fs2_select_intro_music:
        clr.l   p14_mus_len
        lea     fs2_mus_intro_fn(pc),a0
        lea     fs2_disk_mus_buf,a1
        bsr.w   fs2_load_disk_music_buf
        tst.l   d0
        beq.s   .sim_dn
        lea     fs2_disk_mus_buf+4,a0
        move.l  a0,p14_mus_base
        move.l  a0,p14_mus_ptr
        clr.l   p14_mus_pos
        move.l  d0,p14_mus_len
.sim_dn:rts

fs2_select_battle_music:
        clr.l   p14_mus_len
        lea     fs2_mus_battle_fn(pc),a0
        lea     fs2_disk_mus_buf,a1
        bsr.w   fs2_load_disk_music_buf
        tst.l   d0
        beq.s   .sbm_dn
        lea     fs2_disk_mus_buf+4,a0
        move.l  a0,p14_mus_base
        move.l  a0,p14_mus_ptr
        clr.l   p14_mus_pos
        move.l  d0,p14_mus_len
.sbm_dn:rts

fs2_intro_mus_len:  dc.l 0
fs2_battle_mus_len: dc.l 0

fs2_load_disk_mission:
        movem.l d0-d2/a0-a1,-(sp)
        and.l   #$ff,d0
        divu.w  #10,d0
        add.b   #'0',d0
        lea     fs2_mis_fname(pc),a0
        move.b  d0,6(a0)
        swap    d0
        add.b   #'0',d0
        move.b  d0,7(a0)
        lea     fs2_disk_mis_buf,a1
        move.l  #4096,d0
        bsr.w   fs2_load_file_dos
        movem.l (sp)+,d0-d2/a0-a1
        rts

fs2_load_file_dos:
        movem.l d1-d7/a0-a6,-(sp)
        move.l  a0,d5
        move.l  a1,d6
        move.l  d0,d7
        moveq   #0,d4
        move.w  #$8008,$dff09a          ; Wlacz PORTS IRQ dla sterownika dysku Amigi (IDE/FDD/WHDLoad)
        move.l  4.w,a6
        jsr     -138(a6)                ; Permit() na czas odczytu AmigaDOS
        lea     fs2_dos_name(pc),a1
        moveq   #0,d0
        jsr     -552(a6)
        tst.l   d0
        beq.s   .lf_dn
        move.l  d0,a6
        move.l  d5,d1
        move.l  #1005,d2
        jsr     -30(a6)
        move.l  d0,d5
        beq.s   .lf_clb
        move.l  d5,d1
        move.l  d6,d2
        move.l  d7,d3
        jsr     -42(a6)
        tst.l   d0
        ble.s   .lf_clf
        move.l  d0,d4
.lf_clf:move.l  d5,d1
        jsr     -36(a6)
.lf_clb:move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)
.lf_dn: move.l  4.w,a6
        jsr     -132(a6)                ; Forbid() po zakonczeniu odczytu z dysku
        move.w  #$0008,$dff09a          ; Ponownie zablokuj PORTS IRQ dla Intuition
        move.l  d4,d0
        movem.l (sp)+,d1-d7/a0-a6
        rts


fs2_load_disk_meshes:
        movem.l d0/a0-a1,-(sp)
        lea     fs2_msh6_fn(pc),a0
        lea     fs2_disk_msh6_buf,a1
        move.l  #32768,d0
        bsr.w   fs2_load_file_dos
        lea     fs2_msh7_fn(pc),a0
        lea     fs2_disk_msh7_buf,a1
        move.l  #32768,d0
        bsr.w   fs2_load_file_dos
        movem.l (sp)+,d0/a0-a1
        rts

fs2_msh6_fn:    dc.b "data/shp_6.msh",0
fs2_msh7_fn:    dc.b "data/shp_7.msh",0
        even

fs2_mis_fname:      dc.b "data/m00.pak",0
fs2_mus_intro_fn:   dc.b "data/mus_intro.adp",0
fs2_mus_battle_fn:  dc.b "data/mus_battle.adp",0
fs2_hp_st_fn:       dc.b "data/hp_station.bin",0
fs2_hp_ar_fn:       dc.b "data/hp_artemis.bin",0
fs2_hp_vp_fn:       dc.b "data/hp_viper.bin",0
        even

fs2_dos_name:   dc.b "dos.library",0
fs2_save_name:  dc.b "fs2_save.dat",0
        even
fs2_save_buf:   ds.b 16

        include "fs2_intro.i"
    include "fs2_prologue.i"
    include "fs2_story_data.i"

shutdown:
    jsr     sys_restore
    bsr.w   fs2_write_savegame
exit_program:
    movem.l (sp)+,d0-a6
    moveq   #0,d0
    rts

fs2_in_a3_1:      dc.b "SOLARIS AKT III  ALBION",0
fs2_in_a3_2:      dc.b "OSTATNIA BITWA FLOTY FEDERACJI",0
        even
    include "../engine/vector_engine_unified.i" 

fs2_update_camera_matrix:
    movem.l d0-d7/a0-a1,-(sp)
    move.b  #1,cam_3d_active
    lea     sin_tab_1024,a0

    move.w  cam_yaw_10,d0
    and.w   #$3ff,d0
    move.w  (a0,d0.w*2),d3          ; sy = sin(yaw)
    add.w   #256,d0
    and.w   #$3ff,d0
    move.w  (a0,d0.w*2),d4          ; cy = cos(yaw)

    move.w  cam_pitch_10,d1
    and.w   #$3ff,d1
    move.w  (a0,d1.w*2),d5          ; sp = sin(pitch)
    add.w   #256,d1
    and.w   #$3ff,d1
    move.w  (a0,d1.w*2),d6          ; cp = cos(pitch)

    move.w  ship_bank,d2
    and.w   #$3ff,d2
    move.w  (a0,d2.w*2),d7          ; sb = sin(bank)
    add.w   #256,d2
    and.w   #$3ff,d2
    move.w  (a0,d2.w*2),d2          ; cb = cos(bank)

    lea     cam_m00(pc),a1

    ; Wiersz 0: rvec (RIGHT: +X)
    ; m00 = cy*cb + sy*sp*sb
    move.w  d4,d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d3,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d7,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,(a1)

    ; m01 = -cp*sb
    move.w  d6,d0
    neg.w   d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d0,2(a1)

    ; m02 = -sy*cb + cy*sp*sb
    move.w  d3,d0
    neg.w   d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d4,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d7,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,4(a1)

    ; Wiersz 1: uvec (UP: +Y)
    ; m10 = cy*sb - sy*sp*cb
    move.w  d4,d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d3,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d2,d1
    asr.l   #8,d1
    sub.w   d1,d0
    move.w  d0,6(a1)

    ; m11 = cp*cb
    move.w  d6,d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d0,8(a1)

    ; m12 = -sy*sb - cy*sp*cb
    move.w  d3,d0
    neg.w   d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d4,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d2,d1
    asr.l   #8,d1
    sub.w   d1,d0
    move.w  d0,10(a1)

    ; Wiersz 2: fvec (FORWARD: +Z, kierunek nosa i strzalow)
    ; m20 = sy*cp
    move.w  d3,d0
    muls.w  d6,d0
    asr.l   #8,d0
    move.w  d0,12(a1)

    ; m21 = sp (+Y w gore przy dodatnim pitch!)
    move.w  d5,14(a1)

    ; m22 = cy*cp
    move.w  d4,d0
    muls.w  d6,d0
    asr.l   #8,d0
    move.w  d0,16(a1)

    movem.l (sp)+,d0-d7/a0-a1
    rts

    include "gfx_engine.i"
    include "paula14_dsp.i"
    include "engine3d_core.i"
    include "c2p_chunky.i"
    include "aura3d_v2.i"
    include "particle_trail.i"
    include "copper_sky.i"
    include "fs2_input.i"
    include "thea1200_hw.i"
    include "hud_fps.i"
    include "fs2_defs.i"
    include "fs2_tables.i"
    include "fs2_flight.i"
    include "fs2_math_fso.i"
    include "fs2_ai.i"
    include "fs2_weapons.i"
    include "fs2_fx_beams.i"
    include "fs2_world.i"
    include "fs2_hud.i"
    include "fs2_cockpit_mesh.i"
    include "engine_ipc.i"

    even
draw_bpl1:      dc.l 0
draw_bpl2:      dc.l 0
draw_bpl3:      dc.l 0
draw_bpl4:      dc.l 0
draw_bpl5:      dc.l 0
draw_bpl6:      dc.l 0
draw_bpl7:      dc.l 0
draw_bpl8:      dc.l 0
disp_bpl1:      dc.l 0
disp_bpl2:      dc.l 0
disp_bpl3:      dc.l 0
disp_bpl4:      dc.l 0
disp_bpl5:      dc.l 0
disp_bpl6:      dc.l 0
disp_bpl7:      dc.l 0
disp_bpl8:      dc.l 0
cop_bpl1_ptr:   dc.l 0
cop_bpl2_ptr:   dc.l 0
cop_bpl3_ptr:   dc.l 0
cop_bpl4_ptr:   dc.l 0
cop_bpl5_ptr:   dc.l 0
cop_bpl6_ptr:   dc.l 0
cop_bpl7_ptr:   dc.l 0
cop_bpl8_ptr:   dc.l 0
copper_ptr:     dc.l 0

    section rom_p,data_p
    even
    cnop    0,4
uv_tex_bank:    incbin "fs2_texbank.bin"
    even
aga_pal256:     incbin "fs2_pal256_rgb24.bin"
    even
    include "fs2_models.i"
    include "fs2_campaign_vp.i"
    include "fs2_sintab10.i"
    include "fs2_audio.i"
    include "fs2_texgen.i"

    section sintab_p,data_p
    even
sin_tab:
    dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
    dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
    dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
    dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256
    dc.w 256,256,256,255,255,254,253,252,251,250,248,247,245,243,241,239
    dc.w 237,234,231,229,226,223,220,216,213,209,206,202,198,194,190,185
    dc.w 181,177,172,167,162,157,152,147,142,137,132,126,121,115,109,104
    dc.w 98,92,86,80,74,68,62,56,50,44,38,31,25,19,13,6
    dc.w 0,-6,-13,-19,-25,-31,-38,-44,-50,-56,-62,-68,-74,-80,-86,-92
    dc.w -98,-104,-109,-115,-121,-126,-132,-137,-142,-147,-152,-157,-162,-167,-172,-177
    dc.w -181,-185,-190,-194,-198,-202,-206,-209,-213,-216,-220,-223,-226,-229,-231,-234
    dc.w -237,-239,-241,-243,-245,-247,-248,-250,-251,-252,-253,-254,-255,-255,-256,-256
    dc.w -256,-256,-256,-255,-255,-254,-253,-252,-251,-250,-248,-247,-245,-243,-241,-239
    dc.w -237,-234,-231,-229,-226,-223,-220,-216,-213,-209,-206,-202,-198,-194,-190,-185
    dc.w -181,-177,-172,-167,-162,-157,-152,-147,-142,-137,-132,-126,-121,-115,-109,-104
    dc.w -98,-92,-86,-80,-74,-68,-62,-56,-50,-44,-38,-31,-25,-19,-13,-6
    dc.w 0,6,13,19,25,31,38,44,50,56,62,68,74,80,86,92
    dc.w 98,104,109,115,121,126,132,137,142,147,152,157,162,167,172,177
    dc.w 181,185,190,194,198,202,206,209,213,216,220,223,226,229,231,234
    dc.w 237,239,241,243,245,247,248,250,251,252,253,254,255,255,256,256

    section ipc_p,data_p
    even
fs2_briefing_ipc:
    dc.l    IPC_MAGIC_ID
    dc.w    IPC_MODE_COLOR
    dc.w    3
    dc.l    fluke_frame_table
    dc.w    150
    dc.l    fluke_pal256
    dc.l    0
    dc.w    1
    dc.l    cue_table
    dc.l    cue_texts
    dc.l    1200
    dc.l    0
    ds.b    24
    include "cutscene_export.i"

    section chip_mod,data_c
    even
fs2_music_mute: dc.b 0,0
        even
; mod_data zastapione 14-bitowym streamerem ADPCM

    section fastram_bss,data_p
    even
chunky_buf:     ds.b 640*480
edge_buf:       ds.b 256*8
scroll_font:    ds.b 1024
ptrail_pool:        ds.b 1024
fs2_disk_mis_buf:   ds.b 4096
fs2_disk_msh6_buf:  ds.b 32768
fs2_disk_msh7_buf:  ds.b 32768
fs2_hp_station_buf: ds.b 16384
fs2_hp_artemis_buf: ds.b 20480
fs2_hp_viper_buf:   ds.b 12288
fs2_disk_mus_buf:   ds.b 1250000
