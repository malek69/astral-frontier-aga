        section code,code
; ============================================================================
; solaris_techdemo.i - Nowy, samodzielny Showcase 3D silnika Aura3D (TM-069)
;   Uruchamiany z hangaru klawiszem 4 (.mh_act4).
;   Zero zaleznosci od AI / fizyki / autopilota!
;   6 pelnych scen 3D (640x480, 256 kol. AGA, 50 FPS):
;     0: LOTNISKOWIEC FNS ARTEMIS   (fs2_capital,  Z=4759)
;     1: FREGATA COMMONWEALTH       (fs2_fenris,   Z=3358)
;     2: KORWETA QAHTADNAN          (fs2_deimos,   Z=2679)
;     3: MYSLIWIEC VIPER DEFENDER   (fs2_hercules, Z=436)
;     4: MYSLIWIEC QAHTADNAN RAIDER (fs2_mara,     Z=516)
;     5: BOMBOWIEC NEPHILIM         (fs2_nephilim, Z=777)
;   Sterowanie:
;     SPACJA / LPM -> nastepny statek
;     ESC / PPM    -> powrot do hangaru
; ============================================================================

solaris_run_techdemo:
        movem.l d0-d7/a0-a5,-(sp)
        clr.w   td_ship_idx
        clr.w   td_yaw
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

        ; Nastepny statek: SPACJA ($40), ENTER ($44) lub LPM
        tst.b   lmb_latched
        bne.s   .td_next
        cmp.b   #$40,kbd_latched_raw
        beq.s   .td_next
        cmp.b   #$44,kbd_latched_raw
        beq.s   .td_next
        bra.s   .td_draw
.td_next:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        addq.w  #1,td_ship_idx
        cmp.w   #6,td_ship_idx
        blt.s   .td_nx_ok
        clr.w   td_ship_idx
.td_nx_ok:
        jsr     fs2_play_radio_sfx

.td_draw:
        ; Tlo kosmosu (mgławica + Z-buffer + gwiazdy 3D)
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_v2
        lea     fs2_starfield_3d,a0
        move.w  #128,d7
        jsr     aura3d_draw_starfield

        ; Macierz kamery: czysta Identity (zero przeklamania!)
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

        ; Plynny obrót 3D statku na scenie
        addq.w  #1,td_yaw
        and.w   #$ff,td_yaw
        move.w  td_yaw,d0
        move.w  #18,d1                  ; elegancki kat z gory (jak w salonie 3D)
        moveq   #0,d2
        jsr     build_rot_matrix_3d

        ; Wybierz aktualny model z tablicy 6 statkow
        move.w  td_ship_idx,d0
        cmp.w   #1,d0
        beq.s   .m_fen
        cmp.w   #2,d0
        beq.s   .m_dei
        cmp.w   #3,d0
        beq.s   .m_her
        cmp.w   #4,d0
        beq.s   .m_mar
        cmp.w   #5,d0
        beq.w   .m_nep
.m_cap: lea     fs2_capital_verts,a0
        move.w  #fs2_capital_vert_count,d7
        lea     fs2_capital_mesh,a3
        move.w  #6200,d6                ; pelny kadr lotniskowca Z=4759!
        lea     td_name_0(pc),a2
        bra.w   .m_ren
.m_fen: lea     fs2_fenris_verts,a0
        move.w  #fs2_fenris_vert_count,d7
        lea     fs2_fenris_mesh,a3
        move.w  #4600,d6
        lea     td_name_1(pc),a2
        bra.s   .m_ren
.m_dei: lea     fs2_deimos_verts,a0
        move.w  #fs2_deimos_vert_count,d7
        lea     fs2_deimos_mesh,a3
        move.w  #4200,d6
        lea     td_name_2(pc),a2
        bra.s   .m_ren
.m_her: lea     fs2_hercules_verts,a0
        move.w  #fs2_hercules_vert_count,d7
        lea     fs2_hercules_mesh,a3
        move.w  #980,d6
        lea     td_name_3(pc),a2
        bra.s   .m_ren
.m_mar: lea     fs2_mara_verts,a0
        move.w  #fs2_mara_vert_count,d7
        lea     fs2_mara_mesh,a3
        move.w  #1080,d6
        lea     td_name_4(pc),a2
        bra.s   .m_ren
.m_nep: lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d7
        lea     fs2_nephilim_mesh,a3
        move.w  #1350,d6
        lea     td_name_5(pc),a2

.m_ren: move.l  a2,-(sp)
        moveq   #0,d4
        moveq   #-20,d5
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        move.l  a3,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Czytelny panel informacyjny na dole ekranu (640x480)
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

td_hdr:     dc.b "AURA3D SHOWCASE  640X480  256 KOLOROW AGA  50 FPS",0
td_ctrl:    dc.b "SPACJA LPM  NASTEPNY STATEK     ESC PPM  POWROT DO HANGARU",0
td_name_0:  dc.b "1 6  LOTNISKOWIEC FNS ARTEMIS   1632 TRIS   21 LUF TGUN",0
td_name_1:  dc.b "2 6  FREGATA COMMONWEALTH       1616 TRIS   18 LUF TGUN",0
td_name_2:  dc.b "3 6  KORWETA QAHTADNAN          1632 TRIS   26 LUF TGUN",0
td_name_3:  dc.b "4 6  MYSLIWIEC VIPER DEFENDER   1022 TRIS    2 LUFY GPNT",0
td_name_4:  dc.b "5 6  MYSLIWIEC QAHTADNAN RAIDER  860 TRIS    2 LUFY GPNT",0
td_name_5:  dc.b "6 6  BOMBOWIEC NEPHILIM         1297 TRIS    4 LUFY GPNT",0
        even

        section fs2_bss,bss_p
        even
td_ship_idx:    ds.w 1
td_yaw:         ds.w 1
        section code,code
