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
    move.b  #1,fs2_hud_split
    moveq   #A3D_VIEW_HUD,d0
    jsr     a3d_scene_set_viewport  ; wspolny viewport Y=28..383 dla wszystkich warstw!
    move.b  #3,c2p_hud_cnt          ; pierwsze 2 klatki odswieza oba bufory pasa HUD-a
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
    beq.s   .set_fire
    move.l  cd32_pad_buttons,d0
    btst    #CD32B_RED,d0
    beq.s   .no_lmb
.set_fire:
    st      fire_held
.no_lmb:

    lea     fs2_flight_pipeline,a0
    jsr     a3d_pipeline_run        ; modularna budowa sceny ("robaczki" warstw!)
    bsr.w   fs2_check_victory
    bsr.w   fs2_check_defeat

    jsr     c2p_hud_split_to_aga
    jsr     hud_fps_tick
    ;jsr     hud_draw_overlay

    move.b  kbd_held_raw,d0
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
    include "fs2_title.i"
    include "fs2_rules.i"
    include "fs2_boot.i"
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

    lea     cam_m00,a1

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
    include "aura3d_pipeline.i"
    include "particle_trail.i"
    include "copper_sky.i"
    include "fs2_input.i"
    include "thea1200_hw.i"
    include "hud_fps.i"
    include "fs2_defs.i"
    include "fs2_tables.i"
    include "fs2_flight.i"
    include "fs2_math_fso.i"
    include "solaris_obj.i"
    include "solaris_physics.i"
    include "solaris_ai.i"
    include "solaris_tpp.i"
    include "solaris_events.i"
    include "solaris_vec_cutscene.i"
    include "solaris_techdemo.i"
    include "fs2_weapons.i"
    include "fs2_fx_beams.i"
    include "fs2_world.i"
    include "fs2_hud.i"
    include "fs2_cockpit_mesh.i"
    include "engine_ipc.i"

    section fs2_bpl_data,data_p
    even
; Modularna tabela warstw sceny lotu (A3D_PASS: func.l, mask.w, param.w)
fs2_flight_pipeline:
    dc.l a3d_dlss_update
    dc.w A3D_PM_ALL,0
    dc.l fs2_flight_update_360
    dc.w A3D_PM_VIEW,0
    dc.l fs2_render_space_skybox
    dc.w A3D_PM_SKY,0
    dc.l fs2_update_and_draw_world
    dc.w A3D_PM_WORLD3D,0
    dc.l solaris_events_step
    dc.w A3D_PM_FX,0
    dc.l fs2_draw_cockpit_hud
    dc.w A3D_PM_HUD,0
    dc.l fs2_audio_tick
    dc.w A3D_PM_ALL,0
    dc.l 0
draw_bpl1:      dc.l 0
    include "fs2_assets.i"
