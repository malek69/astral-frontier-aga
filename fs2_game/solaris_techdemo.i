        section code,code
; ============================================================================
; solaris_techdemo.i - PRAWDZIWY FILMOWY TRAILER 3D (TM-073)
;   Uruchamia sie automatycznie po 10 s w hangarze ORAZ pod klawiszem '4'.
;   Zero statycznych slajdow - 6 dynamicznych ujec filmowych:
;     - Plynny ruch kamery orbitalnej (sin/cos) i przeloty blisko kadlubow
;     - Zywe wiazki laserowe, blyski wylotowe i eksplozje czasteczkowe 3D
;     - Pelne dzwieki Paula 28 kHz (lasery, wybuchy, glosy skrzydlowych!)
;     - Dyskretny kinowy podpis u dolu ekranu (pelne pole widzenia!)
;   Sterowanie:
;     SPACJA / LPM -> nastepne ujecie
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
        jsr     fs2_play_voice_engage   ; otwierajacy glos skrzydlowego Solarisa!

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

        ; Automatyczna zmiana ujecia filmowego co 200 klatek (~4.0 s)
        addq.w  #1,td_timer
        cmp.w   #200,td_timer
        bge.s   .td_next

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
        ; Filmowy dzwiek przy cieciu kamery (radio / rozkaz / alert!)
        move.w  td_ship_idx,d0
        btst    #0,d0
        beq.s   .td_snd_r
        jsr     fs2_play_voice_kill
        bra.s   .td_draw
.td_snd_r:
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

        ; Okresowe efekty strzalow i eksplozji 3D + dzwiek!
        move.w  td_timer,d0
        and.w   #31,d0
        cmp.w   #12,d0
        bne.s   .no_fx1
        jsr     fs2_play_laser_sfx
        move.w  #-180,d0
        moveq   #20,d1
        move.w  #2200,d2
        moveq   #6,d3
        jsr     aura3d_spawn_particles
.no_fx1:
        move.w  td_timer,d0
        and.w   #63,d0
        cmp.w   #44,d0
        bne.s   .no_fx2
        jsr     fs2_play_boom_sfx
        move.w  #220,d0
        moveq   #-40,d1
        move.w  #2600,d2
        moveq   #12,d3
        jsr     aura3d_spawn_particles
.no_fx2:

        ; Dynamiczne obliczenie paralaksy sin/cos dla ruchu przelotowego
        lea     sin_tab,a0
        move.w  td_yaw,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d3            ; d3 = sin (-256..+256)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d2            ; d2 = cos (-256..+256)
        move.w  d3,td_sin
        move.w  d2,td_cos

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

        ; --- UJECIE 0: PRZELOT ORBITALNY WOKOL LOTNISKOWCA FNS ARTEMIS ---
.sc_0:  move.w  td_yaw,d0
        move.w  #14,d1
        moveq   #0,d2
        move.w  td_sin,d4
        asl.w   #1,d4
        moveq   #-20,d5
        move.w  #5600,d6
        sub.w   td_timer,d6
        bsr.w   .draw_cap
        ; Eskorta Viperow przelatujaca wzdluz kadluba
        move.w  #64,d0
        moveq   #4,d1
        moveq   #-16,d2
        move.w  td_timer,d4
        asl.w   #3,d4
        sub.w   #900,d4
        move.w  #220,d5
        move.w  #2200,d6
        bsr.w   .draw_herc
        lea     td_name_0(pc),a2
        bra.w   .td_fx

        ; --- UJECIE 1: BITWA PRZY FREGACIE COMMONWEALTH ---
.sc_1:  move.w  td_yaw,d0
        move.w  #10,d1
        moveq   #0,d2
        move.w  #-500,d4
        moveq   #-30,d5
        move.w  #4700,d6
        bsr.w   .draw_fen
        ; Posicig Viper vs Raider
        move.w  #192,d0
        moveq   #6,d1
        moveq   #22,d2
        move.w  #700,d4
        move.w  td_timer,d3
        asl.w   #2,d3
        sub.w   d3,d4
        move.w  #200,d5
        move.w  #1800,d6
        bsr.w   .draw_herc
        move.w  #192,d0
        moveq   #-6,d1
        moveq   #-18,d2
        move.w  #200,d4
        sub.w   d3,d4
        move.w  #160,d5
        move.w  #1900,d6
        bsr.w   .draw_mara
        lea     td_name_1(pc),a2
        bra.w   .td_fx

        ; --- UJECIE 2: NATARCIE BOMBOWCA NA KORWETE QAHTADNAN ---
.sc_2:  move.w  td_yaw,d0
        move.w  #16,d1
        moveq   #0,d2
        move.w  #300,d4
        moveq   #0,d5
        move.w  #4300,d6
        bsr.w   .draw_dei
        move.w  #210,d0
        moveq   #12,d1
        moveq   #18,d2
        move.w  #-800,d4
        move.w  td_timer,d3
        asl.w   #2,d3
        add.w   d3,d4
        move.w  #-140,d5
        move.w  #2000,d6
        bsr.w   .draw_nep
        lea     td_name_2(pc),a2
        bra.w   .td_fx

        ; --- UJECIE 3: POJEDYNEK MYSLIWCOW NA BLISKIM DYSTANSIE ---
.sc_3:  move.w  td_yaw,d0
        add.w   #20,d0
        moveq   #12,d1
        moveq   #-18,d2
        move.w  td_sin,d4
        asl.w   #1,d4
        move.w  td_cos,d5
        asr.w   #1,d5
        move.w  #1250,d6
        bsr.w   .draw_herc
        move.w  td_yaw,d0
        add.w   #148,d0
        moveq   #-10,d1
        moveq   #16,d2
        move.w  td_sin,d4
        neg.w   d4
        asl.w   #1,d4
        moveq   #120,d5
        move.w  #1650,d6
        bsr.w   .draw_mara
        lea     td_name_3(pc),a2
        bra.w   .td_fx

        ; --- UJECIE 4: PANORAMA CALYCH TRZECH OKRETOW LINIOWYCH (LOD1 = 87% szybciej) ---
.sc_4:  move.w  td_yaw,d0
        move.w  #14,d1
        moveq   #0,d2
        moveq   #0,d4
        move.w  #260,d5
        move.w  #8800,d6
        bsr.w   .draw_cap_lod1
        move.w  td_yaw,d0
        add.w   #32,d0
        move.w  #10,d1
        moveq   #0,d2
        move.w  #-3200,d4
        move.w  #-260,d5
        move.w  #7600,d6
        bsr.w   .draw_fen_lod1
        move.w  td_yaw,d0
        add.w   #200,d0
        move.w  #10,d1
        moveq   #0,d2
        move.w  #3200,d4
        move.w  #-240,d5
        move.w  #7600,d6
        bsr.w   .draw_dei_lod1
        lea     td_name_4(pc),a2
        bra.w   .td_fx

        ; --- UJECIE 5: FINALNY NAJAZD NA DZIOB FNS ARTEMIS ---
.sc_5:  move.w  td_yaw,d0
        move.w  #8,d1
        moveq   #0,d2
        moveq   #0,d4
        moveq   #-60,d5
        move.w  #6600,d6
        move.w  td_timer,d3
        asl.w   #3,d3
        sub.w   d3,d6
        cmp.w   #4600,d6
        bge.s   .sc5_ok
        move.w  #4600,d6
.sc5_ok:bsr.w   .draw_cap
        lea     td_name_5(pc),a2

.td_fx:
        move.l  a2,-(sp)
        ; Narysuj kinowe krzyzujace sie wiazki laserowe przez pole bitwy!
        bsr.w   .draw_cine_lasers
        jsr     aura3d_update_draw_particles

        ; Dyskretny kinowy podpis u dolu ekranu (nie zaslania akcji!)
        lea     chunky_buf+432*640+56,a3
        lea     td_hdr(pc),a2
        jsr     fs2_draw_mini_text

        move.l  (sp)+,a2
        lea     chunky_buf+450*640+56,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        bra.w   .td_lp

.td_exit:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        movem.l (sp)+,d0-d7/a0-a5
        rts

; Rysuje kinowe smugi laserowe (cyjan sojusznik / czerwien wrog) z ruchem
.draw_cine_lasers:
        movem.l d0-d5/a0,-(sp)
        move.w  td_timer,d0
        and.w   #15,d0
        cmp.w   #10,d0
        bgt.s   .cl_dn
        mulu.w  #26,d0
        lea     chunky_buf,a0
        ; Cyjanowy laser z lewej -> do srodka (d0 zachowany przez .draw_beam_seg!)
        move.w  #180,d1
        add.w   d0,d1
        move.w  #240,d2
        move.b  #154,d4
        bsr.s   .draw_beam_seg
        ; Czerwony laser z prawej -> do srodka
        move.w  #460,d1
        sub.w   d0,d1
        move.w  #220,d2
        move.b  #190,d4
        bsr.s   .draw_beam_seg
.cl_dn: movem.l (sp)+,d0-d5/a0
        rts

.draw_beam_seg:
        cmp.w   #40,d1
        blt.s   .bs_dn
        cmp.w   #560,d1
        bgt.s   .bs_dn
        move.w  d2,d3
        muls.w  #640,d3
        ext.l   d1
        add.l   d1,d3
        moveq   #28,d5
.bs_lp: move.b  d4,(a0,d3.l)
        move.b  d4,640(a0,d3.l)
        addq.l  #1,d3
        dbf     d5,.bs_lp
.bs_dn: rts

; --- Pomocnicze procedury rysowania modeli ---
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

.draw_cap_lod1:
        jsr     build_rot_matrix_3d
        lea     fs2_capital_lod1_verts,a0
        move.w  #fs2_capital_lod1_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_capital_lod1_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

.draw_fen_lod1:
        jsr     build_rot_matrix_3d
        lea     fs2_fenris_lod1_verts,a0
        move.w  #fs2_fenris_lod1_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_fenris_lod1_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

.draw_dei_lod1:
        jsr     build_rot_matrix_3d
        lea     fs2_deimos_lod1_verts,a0
        move.w  #fs2_deimos_lod1_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_deimos_lod1_mesh,a0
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

td_hdr:     dc.b "ASTRAL FRONTIER SOLARIS   AURA3D 640X480 256 KOLOROW   ESC HANGAR",0
td_name_0:  dc.b "PRZELOT ORBITALNY   FNS ARTEMIS I ESKADRA VIPER DEFENDER",0
td_name_1:  dc.b "STARCIE PRZY FREGACIE COMMONWEALTH   OGIEN LASEROW I RAKIET",0
td_name_2:  dc.b "NATARCIE BOMBOWCA NEPHILIM NA KORWETE QAHTADNAN",0
td_name_3:  dc.b "POJEDYNEK MYSLIWCOW   VIPER DEFENDER VS QAHTADNAN RAIDER",0
td_name_4:  dc.b "PANORAMA FLOTY   ARTEMIS   FREGATA   KORWETA",0
td_name_5:  dc.b "FINAL   NAJAZD NA DZIOB FNS ARTEMIS",0
        even

        section fs2_bss,bss_p
        even
td_ship_idx:    ds.w 1
td_yaw:         ds.w 1
td_timer:       ds.w 1
td_sin:         ds.w 1
td_cos:         ds.w 1
        section code,code
