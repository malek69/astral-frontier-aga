; ===========================================================================
; MODULE: vec_cutscene_module.i | Integracja Silnika Wektorowego z AURA-3D
; Wywolanie z gry 3D: lea my_ipc_block,a0 -> bsr.w vec_play_ipc_cutscene
; Wspoldzieli chunky_buf, vbl_tick oraz pt_music bez przerywania dzwieku!
; ===========================================================================

    include "engine_ipc.i"
    include "eon_poly_player.i"
    include "narrator_fx.i"

; ---------------------------------------------------------------------------
; vec_play_ipc_cutscene — Odtwarza przerywnik wektorowy wewnatrz silnika 3D
; Wejscie: a0 = wskaznik na EngineIPCBlock (64 B w Fast RAM)
; Wyjscie: d0.l = IPC_STATUS_OUT (0=koniec, 1=skip, 2=wybor opcji 1/2)
; ---------------------------------------------------------------------------
vec_play_ipc_cutscene:
    movem.l d1-d7/a1-a6,-(sp)
    bsr.w   vec_ipc_validate
    tst.l   d0
    bmi.w   .ipc_exit

    move.l  vec_ipc_active_ptr(pc),a0
    clr.w   vec_cs_frame
    move.w  #1,cine_type_chars
    move.b  #1,cine_active

    ; Jesli podano wlasny skrypt dialogowy -> ustaw pierwsza kwestie
    move.l  IPC_TEXTS_PTR(a0),d0
    beq.s   .cs_loop
    move.l  d0,a1
    move.l  (a1),cine_line1_ptr
    move.l  4(a1),cine_line2_ptr
    move.l  8(a1),cine_line3_ptr

.cs_loop:
    move.l  vec_ipc_active_ptr(pc),a0
    move.w  vec_cs_frame(pc),d0
    cmp.w   IPC_FRAME_CNT(a0),d0
    bhs.w   .cs_finish_ok

    ; Czyszczenie chunky_buf jesli nie nalozono na tlo 3D (IPC_F_EMBEDDED == 0)
    move.w  IPC_FLAGS(a0),d1
    btst    #0,d1
    bne.s   .skip_clr
    lea     chunky_buf,a1
    move.w  #(320*256/16)-1,d2
    moveq   #0,d3
.cl_lp:
    move.l  d3,(a1)+
    move.l  d3,(a1)+
    move.l  d3,(a1)+
    move.l  d3,(a1)+
    dbf     d2,.cl_lp
.skip_clr:

    ; Render biezacej klatki wektorowej do chunky_buf
    move.l  IPC_SCENE_PTR(a0),d1
    beq.s   .no_vec
    move.l  d1,a1
    moveq   #0,d0
    move.w  vec_cs_frame(pc),d0
    lsl.l   #2,d0
    move.l  (a1,d0.l),a2
    moveq   #0,d4
    moveq   #0,d5
    bsr.w   af_play_eon_scene
.no_vec:

    ; Odczyt nowej obslugi klawiatury i myszy z silnika 3D
    jsr     input_update_controls
    ; Plynny wjazd Letterbox (0 -> 16 px) + panel narratora
    bsr.w   cine_update_and_draw

    jsr     c2p_160x128_to_aga
    move.b  #1,swap_ready
.wv:tst.b   swap_ready
    bne.s   .wv

    addq.w  #1,vec_cs_frame

    ; Obsluga wyboru gracza [1] / [2] oraz pominiecia (Fire / LMB / ESC)
    move.b  kbd_held_raw(pc),d0
    cmp.b   #$01,d0                 ; klawisz [1] -> Opcja 1
    beq.s   .cs_opt1
    cmp.b   #$02,d0                 ; klawisz [2] -> Opcja 2
    beq.s   .cs_opt2
    cmp.b   #$45,d0                 ; ESC -> pominiecie
    beq.s   .cs_skip
    btst    #6,$bfe001
    beq.s   .cs_skip
    btst    #7,$bfe001              ; Fire (Port 2 / THEA1200)
    beq.s   .cs_skip
    bra.w   .cs_loop

.cs_opt1:
    moveq   #IPC_ST_CHOICE,d0
    moveq   #1,d1
    bra.s   .cs_done
.cs_opt2:
    moveq   #IPC_ST_CHOICE,d0
    moveq   #2,d1
    bra.s   .cs_done
.cs_skip:
    moveq   #IPC_ST_SKIPPED,d0
    moveq   #0,d1
    bra.s   .cs_done
.cs_finish_ok:
    moveq   #IPC_ST_OK,d0
    moveq   #0,d1

.cs_done:
    clr.b   cine_active
    move.w  vec_cs_frame(pc),d2
    bsr.w   vec_ipc_commit_out
.ipc_exit:
    movem.l (sp)+,d1-d7/a1-a6
    rts

    even
vec_cs_frame: dc.w 0

    even
af_fill_lut_ptr: dc.l 0
cam_yaw:         dc.w 0
exo_tex_solid:   dc.w 0
af_dyn_poly:     ds.w 128

; ---------------------------------------------------------------------------
; vec_launch_external_v130 — Pomost IPC "VECT" do zewnetrznego VectorCutscene3D
; Oddzielny silnik przerywnikow 3D (50 FPS PAL, Paula SFX, AmigaDOS .vec)
; ---------------------------------------------------------------------------
vec_launch_external_v130:
    movem.l d1-d7/a1-a6,-(sp)
    bsr.w   vec_ipc_validate
    tst.l   d0
    bmi.s   .vle_done
    ; Uruchomienie przez AmigaDOS LoadSeg("cutscenes_vec3d/VectorCutscene3D")
    move.l  4.w,a6
    lea     .dos_lib(pc),a1
    moveq   #0,d0
    jsr     -552(a6)                ; OpenLibrary("dos.library",0)
    tst.l   d0
    beq.s   .vle_done
    move.l  d0,a6
    lea     .bin_path(pc),a1
    move.l  a1,d1
    jsr     -150(a6)                ; LoadSeg()
    move.l  d0,d7
    beq.s   .vle_cls
    lsl.l   #2,d0
    addq.l  #4,d0
    move.l  d0,a1
    move.l  vec_ipc_active_ptr(pc),a0 ; przekaz 64B EngineIPCBlock "VECT"
    jsr     (a1)
    move.l  d7,d1
    jsr     -156(a6)                ; UnLoadSeg()
.vle_cls:
    move.l  a6,a1
    move.l  4.w,a6
    jsr     -414(a6)                ; CloseLibrary()
.vle_done:
    move.l  vec_ipc_active_ptr(pc),a0
    moveq   #0,d0
    move.w  IPC_STATUS_OUT(a0),d0
    movem.l (sp)+,d1-d7/a1-a6
    rts

.dos_lib:   dc.b "dos.library",0
.bin_path:  dc.b "cutscenes_vec3d/VectorCutscene3D",0
    even
