        section code,code
; ============================================================================
; solaris_techdemo.i - Kinowy SAMOGRAJ 3D silnika Aura3D (TM-071)
;   Uruchamia sie automatycznie po 10 s bezczynnosci w hangarze ORAZ pod '4'!
;   6 wielookretowych scen kinowych (automatyczna zmiana co 4.5 s = 225 kl.):
;     0: LOTNISKOWIEC FNS ARTEMIS + eskadra 2 Viperow w locie
;     1: FREGATA COMMONWEALTH + pojedynek Viper vs Raider
;     2: KORWETA QAHTADNAN + bombowiec Nephilim
;     3: VIPER DEFENDER w zblizeniu + dysze silnikow
;     4: BOMBOWIEC NEPHILIM + eskorta Raidera
;     5: PANORAMA FLOTY (Artemis + Fregata + Korweta!)
;   Sterowanie:
;     SPACJA / LPM -> natychmiast nastepna scena
;     ESC / PPM    -> powrot do hangaru
; ============================================================================

solaris_run_techdemo:
        movem.l d0-d7/a0-a5,-(sp)
        clr.w   td_ship_idx
        clr.w   td_yaw
        clr.w   td_timer
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        jsr     fs2_play_radio_sfx

.td_lp:
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        ; Wyjscie: ESC ($45) lub PPM (bit 2 $dff016)
        cmp.b   #$45,kbd_latched_raw
        beq.w   .td_exit
        cmp.b   #$45,kbd_held_raw
        beq.w   .td_exit
        btst    #2,$dff016
        beq.w   .td_exit

        ; Automatyczny samograj: zmiana sceny co 225 klatek (~4.5 s)
        addq.w  #1,td_timer
        cmp.w   #225,td_timer
        bge.s   .td_next

        ; Reczne przeskoczenie sceny: SPACJA ($40), ENTER ($44) lub LPM
        tst.b   lmb_latched
        bne.s   .td_next
        cmp.b   #$40,kbd_latched_raw
        beq.s   .td_next
        cmp.b   #$44,kbd_latched_raw
        beq.s   .td_next
        bra.s   .td_draw
.td_next:
        clr.w   td_timer
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        addq.w  #1,td_ship_idx
        cmp.w   #6,td_ship_idx
        blt.s   .td_nx_ok
        clr.w   td_ship_idx
.td_nx_ok:
        jsr     fs2_play_radio_sfx

.td_draw:
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_v2
        lea     fs2_starfield_3d,a0
        move.w  #128,d7
        jsr     aura3d_draw_starfield

        ; Macierz kamery: czysta Identity
        lea     cam_m00,a0
        move.w  #256,(a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        move.w  #256,(a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        move.w  #256,(a0)+
        move.b  #1,cam_3d_active
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   user_zoom
        clr.w   user_yaw
        clr.w   user_pitch

        addq.w  #1,td_yaw
        and.w   #$ff,td_yaw

        move.w  td_ship_idx,d0
        cmp.w   #1,d0
        beq.w   .sc_1
        cmp.w   #2,d0
        beq.w   .sc_2
        cmp.w   #3,d0
        beq.w   .sc_3
        cmp.w   #4,d0
        beq.w   .sc_4
        cmp.w   #5,d0
        beq.w   .sc_5

        ; --- SCENA 0: FNS ARTEMIS + 2 eskordujace Vipery ---
.sc_0:  move.w  td_yaw,d0
        move.w  #16,d1
        moveq   #0,d2
        moveq   #0,d4
        moveq   #-10,d5
        move.w  #6200,d6
        bsr.w   .draw_cap
        ; Eskorta lewa (Viper przelatuje z przodu na ukos)
        move.w  td_yaw,d0
        add.w   #40,d0
        moveq   #6,d1
        moveq   #-18,d2
        move.w  #-820,d4
        move.w  #240,d5
        move.w  #2600,d6
        bsr.w   .draw_herc
        ; Eskorta prawa (Viper nizej po prawej)
        move.w  td_yaw,d0
        add.w   #220,d0
        moveq   #-4,d1
        moveq   #16,d2
        move.w  #780,d4
        move.w  #-160,d5
        move.w  #2300,d6
        bsr.w   .draw_herc
        lea     td_name_0(pc),a2
        bra.w   .td_hud

        ; --- SCENA 1: FREGATA COMMONWEALTH + pojedynek Viper vs Raider ---
.sc_1:  move.w  td_yaw,d0
        move.w  #14,d1
        moveq   #0,d2
        move.w  #-350,d4
        moveq   #-40,d5
        move.w  #4900,d6
        bsr.w   .draw_fen
        move.w  td_yaw,d0
        neg.w   d0
        moveq   #8,d1
        moveq   #22,d2
        move.w  #580,d4
        move.w  #220,d5
        move.w  #1750,d6
        bsr.w   .draw_herc
        move.w  td_yaw,d0
        add.w   #128,d0
        moveq   #-6,d1
        moveq   #-20,d2
        move.w  #-560,d4
        move.w  #190,d5
        move.w  #1900,d6
        bsr.w   .draw_mara
        lea     td_name_1(pc),a2
        bra.w   .td_hud

        ; --- SCENA 2: KORWETA QAHTADNAN + bombowiec Nephilim ---
.sc_2:  move.w  td_yaw,d0
        move.w  #18,d1
        moveq   #0,d2
        move.w  #200,d4
        moveq   #0,d5
        move.w  #4500,d6
        bsr.w   .draw_dei
        move.w  td_yaw,d0
        neg.w   d0
        moveq   #10,d1
        moveq   #14,d2
        move.w  #-720,d4
        move.w  #-180,d5
        move.w  #2100,d6
        bsr.w   .draw_nep
        lea     td_name_2(pc),a2
        bra.w   .td_hud

        ; --- SCENA 3: BLISKIE ZBLIZENIE MYSLIWCA VIPER DEFENDER ---
.sc_3:  move.w  td_yaw,d0
        move.w  #14,d1
        moveq   #10,d2
        moveq   #0,d4
        moveq   #-20,d5
        move.w  #980,d6
        bsr.w   .draw_herc
        lea     td_name_3(pc),a2
        bra.w   .td_hud

        ; --- SCENA 4: BOMBOWIEC NEPHILIM + ESKORTA RAIDER ---
.sc_4:  move.w  td_yaw,d0
        move.w  #16,d1
        moveq   #0,d2
        moveq   #0,d4
        moveq   #-10,d5
        move.w  #1350,d6
        bsr.w   .draw_nep
        move.w  td_yaw,d0
        add.w   #96,d0
        moveq   #6,d1
        moveq   #-18,d2
        move.w  #620,d4
        move.w  #180,d5
        move.w  #1650,d6
        bsr.w   .draw_mara
        lea     td_name_4(pc),a2
        bra.w   .td_hud

        ; --- SCENA 5: PANORAMA CALYCH TRZECH OKRETOW LINIOWYCH (bez przenikania!) ---
.sc_5:  move.w  td_yaw,d0
        move.w  #14,d1
        moveq   #0,d2
        moveq   #0,d4
        move.w  #260,d5
        move.w  #8800,d6
        bsr.w   .draw_cap
        move.w  td_yaw,d0
        add.w   #32,d0
        move.w  #10,d1
        moveq   #0,d2
        move.w  #-3200,d4
        move.w  #-260,d5
        move.w  #7600,d6
        bsr.w   .draw_fen
        move.w  td_yaw,d0
        add.w   #200,d0
        move.w  #10,d1
        moveq   #0,d2
        move.w  #3200,d4
        move.w  #-240,d5
        move.w  #7600,d6
        bsr.w   .draw_dei
        lea     td_name_5(pc),a2

.td_hud:
        move.l  a2,-(sp)
        moveq   #48,d0
        move.w  #396,d1
        move.w  #544,d2
        moveq   #68,d3
        jsr     ui_draw_panel

        lea     td_hdr(pc),a2
        lea     chunky_buf+406*640+72,a3
        jsr     fs2_draw_mini_text

        move.l  (sp)+,a2
        lea     chunky_buf+426*640+72,a3
        jsr     fs2_draw_mini_text

        lea     td_ctrl(pc),a2
        lea     chunky_buf+446*640+72,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        bra.w   .td_lp

.td_exit:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        movem.l (sp)+,d0-d7/a0-a5
        rts

; --- Pomocnicze procedury rysowania modeli (TM-071) ---
.draw_cap:
        jsr     build_rot_matrix_3d
        lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_capital_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

.draw_fen:
        jsr     build_rot_matrix_3d
        lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_fenris_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

.draw_dei:
        jsr     build_rot_matrix_3d
        lea     fs2_deimos_verts,a0
        move.w  #fs2_deimos_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_deimos_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

.draw_herc:
        jsr     build_rot_matrix_3d
        lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

.draw_mara:
        jsr     build_rot_matrix_3d
        lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_mara_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

.draw_nep:
        jsr     build_rot_matrix_3d
        lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_nephilim_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

td_hdr:     dc.b "AURA3D KINOWY SAMOGRAJ   640X480  256 KOLOROW  50 FPS",0
td_ctrl:    dc.b "AUTO 4 5S   SPACJA LPM NASTEPNA SCENA   ESC PPM HANGAR",0
td_name_0:  dc.b "1 6  FNS ARTEMIS   ESKADRA VIPER DEFENDER NA PATROLU",0
td_name_1:  dc.b "2 6  FREGATA COMMONWEALTH   POJEDYNEK VIPER VS RAIDER",0
td_name_2:  dc.b "3 6  KORWETA QAHTADNAN   BOMBOWIEC NEPHILIM W NATARCIU",0
td_name_3:  dc.b "4 6  MYSLIWIEC VIPER DEFENDER   ZBLIZENIE 3D I SILNIKI",0
td_name_4:  dc.b "5 6  BOMBOWIEC NEPHILIM   ESKORTA QAHTADNAN RAIDER",0
td_name_5:  dc.b "6 6  PANORAMA FLOTY   ARTEMIS   FREGATA   KORWETA",0
        even

        section fs2_bss,bss_p
        even
td_ship_idx:    ds.w 1
td_yaw:         ds.w 1
td_timer:       ds.w 1
        section code,code
