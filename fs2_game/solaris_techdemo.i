        section code,code
; ============================================================================
; solaris_techdemo.i - FILMOWE INTRO / SHOWREEL NA SILNIKU AURA3D (TM-077)
;   Uruchamia sie automatycznie po 10 s w hangarze ORAZ pod klawiszem '4'.
;   4 rezyserowane akty filmowe (bez kolizji i bez chaosu AI):
;     - Akt I  : FNS Artemis + eskorta 2x Viper Defender (formacja V)
;     - Akt II : Fregata Commonwealth + przelot bombowca Nephilim
;     - Akt III: Poscig Viper vs Raider przed korweta Qahtadnan
;     - Akt IV : Majestatyczne oddalenie od dziobu FNS Artemis + tytul
;   Technologia:
;     - Prawdziwa kamera filmowa aura3d_camera_lookat (plaski horyzont Ry=0)
;     - Kinowe pasy letterbox (36 px gora / 56 px dol) + polska narracja
;     - Muzyka pt_music + pelne glosy skrzydlowych i SFX Paula 28 kHz
;     - Zero modyfikacji fs2_ships (nie psuje stanu misji gracza)
;   Sterowanie:
;     SPACJA / LPM -> nastepny akt
;     ESC / PPM    -> powrot do hangaru
; ============================================================================

solaris_run_techdemo:
        movem.l d0-d7/a0-a5,-(sp)
        clr.w   td_ship_idx
        clr.w   td_timer
        clr.w   td_yaw
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        jsr     fs2_play_voice_engage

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

        ; Automatyczny postep scenariusza co 240 klatek (4.8 s na akt)
        addq.w  #1,td_timer
        cmp.w   #240,td_timer
        bge.s   .td_next
        tst.b   lmb_latched
        bne.s   .td_next
        cmp.b   #$40,kbd_latched_raw
        beq.s   .td_next
        cmp.b   #$44,kbd_latched_raw
        beq.s   .td_next
        bra.s   .td_render
.td_next:
        clr.w   td_timer
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        addq.w  #1,td_ship_idx
        cmp.w   #4,td_ship_idx
        blt.s   .td_act_snd
        clr.w   td_ship_idx
.td_act_snd:
        move.w  td_ship_idx,d0
        cmp.w   #1,d0
        beq.s   .snd_1
        cmp.w   #2,d0
        beq.s   .snd_2
        cmp.w   #3,d0
        beq.s   .snd_3
        jsr     fs2_play_voice_engage
        bra.s   .td_render
.snd_1: jsr     fs2_play_radio_sfx
        bra.s   .td_render
.snd_2: jsr     fs2_play_voice_alert
        bra.s   .td_render
.snd_3: jsr     fs2_play_voice_victory

.td_render:
        addq.w  #1,td_yaw
        and.w   #$ff,td_yaw

        ; 1. Tlo kosmiczne i z-buffer
        jsr     fs2_render_space_skybox
        jsr     clear_zbuffer_v2
        lea     fs2_starfield_3d,a0
        move.w  #128,d7
        jsr     aura3d_draw_starfield

        ; 2. Wybierz i wyrezyseruj akt filmowy
        move.w  td_ship_idx,d0
        cmp.w   #1,d0
        beq.w   .act_2
        cmp.w   #2,d0
        beq.w   .act_3
        cmp.w   #3,d0
        beq.w   .act_4

        ; ====================================================================
        ; AKT I: FNS ARTEMIS + ESKORTA 2x VIPER DEFENDER (SZEROKI PRZELOT!)
        ; ====================================================================
.act_1:
        ; Kamera: wyrazny, szeroki przejazd przed dziobem FNS Artemis (-2800 -> +2960!)
        move.w  td_timer,d0
        muls.w  #24,d0
        add.w   #-2800,d0               ; ex: -2800 -> +2936
        move.w  #480,d1                 ; ey
        move.w  #-4200,d2               ; ez (bezpiecznie przed dziobem -2433!)
        moveq   #0,d3                   ; tx
        moveq   #0,d4                   ; ty
        moveq   #0,d5                   ; tz
        bsr.w   .td_lookat

        ; FNS Artemis w centrum swiata (0, 0, 0), lekko zwrocony dziobem w lewo-przod
        move.w  #16,d0
        moveq   #0,d1
        moveq   #0,d2
        moveq   #0,d4
        moveq   #0,d5
        moveq   #0,d6
        bsr.w   .draw_cap

        ; Viper #1 (lewe skrzydlo formacji)
        move.w  #16,d0
        moveq   #0,d1
        moveq   #-6,d2
        move.w  #-1150,d4
        move.w  #240,d5
        move.w  #-420,d6
        add.w   td_timer,d6
        bsr.w   .draw_herc

        ; Viper #2 (prawe skrzydlo formacji)
        move.w  #16,d0
        moveq   #0,d1
        moveq   #6,d2
        move.w  #1150,d4
        move.w  #190,d5
        move.w  #-620,d6
        add.w   td_timer,d6
        bsr.w   .draw_herc

        lea     td_a1_l1(pc),a2
        lea     td_a1_l2(pc),a4
        bra.w   .td_fx

        ; ====================================================================
        ; AKT II: FREGATA COMMONWEALTH + PRZELOT BOMBOWCA NEPHILIM
        ; ====================================================================
.act_2:
        ; Wolna orbita z lewej burty fregaty
        lea     sin_tab,a0
        move.w  td_timer,d0
        asr.w   #2,d0
        add.w   #40,d0
        and.w   #$ff,d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        muls.w  #3200,d1
        asr.l   #8,d1                   ; ex
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d2
        muls.w  #3200,d2
        asr.l   #8,d2
        neg.w   d2                      ; ez
        move.w  d1,d0                   ; ex
        move.w  #360,d1                 ; ey
        moveq   #0,d3
        moveq   #0,d4
        moveq   #0,d5
        bsr.w   .td_lookat

        ; Fregata Commonwealth (0, -40, 0)
        move.w  #12,d0
        moveq   #0,d1
        moveq   #0,d2
        moveq   #0,d4
        moveq   #-40,d5
        moveq   #0,d6
        bsr.w   .draw_fen

        ; Bombowiec Nephilim przelatujacy ponad nadbudowka (lewo -> prawo)
        move.w  #192,d0
        moveq   #6,d1
        moveq   #12,d2
        move.w  td_timer,d4
        asl.w   #3,d4
        sub.w   #960,d4
        move.w  #420,d5
        move.w  #-350,d6
        bsr.w   .draw_nep

        lea     td_a2_l1(pc),a2
        lea     td_a2_l2(pc),a4
        bra.w   .td_fx

        ; ====================================================================
        ; AKT III: POSCIG VIPER VS RAIDER PRZED KORWETA QAHTADNAN
        ; ====================================================================
.act_3:
        ; Kamera: szeroka plynna orbita wokol starcia przed korweta!
        move.w  td_timer,d0
        muls.w  #18,d0
        add.w   #-2100,d0               ; ex: -2100 -> +2200
        move.w  #320,d1                 ; ey
        move.w  #-3000,d2               ; ez
        moveq   #0,d3
        moveq   #0,d4
        moveq   #0,d5
        bsr.w   .td_lookat

        ; Korweta Qahtadnan w tle (0, -60, 1200)
        move.w  #210,d0
        moveq   #0,d1
        moveq   #0,d2
        moveq   #0,d4
        moveq   #-60,d5
        move.w  #1200,d6
        bsr.w   .draw_dei

        ; Viper Defender goni Raidera (plynna trajektoria bez kolizji!)
        move.w  td_timer,d3
        asl.w   #3,d3
        sub.w   #960,d3                 ; X: -960 -> +960
        move.w  #192,d0
        moveq   #4,d1
        moveq   #18,d2
        move.w  d3,d4
        move.w  #140,d5
        move.w  #-420,d6
        bsr.w   .draw_herc

        move.w  #192,d0
        moveq   #-4,d1
        moveq   #-16,d2
        move.w  d3,d4
        add.w   #620,d4                 ; Raider zawsze 620 jedn. przed Viperem!
        move.w  #220,d5
        move.w  #-560,d6
        bsr.w   .draw_mara

        ; Okresowe SFX laserow i prawdziwe eksplozje czasteczkowe 3D (<<14, d7=ilosc!)
        move.w  td_timer,d0
        and.w   #63,d0
        cmp.w   #16,d0
        bne.s   .a3_nf
        jsr     fs2_play_laser_sfx
        bra.s   .a3_dn
.a3_nf: cmp.w   #48,d0
        bne.s   .a3_dn
        jsr     fs2_play_boom_sfx
        movem.l d0-d2/d6-d7,-(sp)
        move.w  td_eye_x,d0
        neg.w   d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        move.w  #120,d1
        sub.w   td_eye_y,d1
        ext.l   d1
        asl.l   #8,d1
        asl.l   #6,d1
        move.w  #1200,d2
        sub.w   td_eye_z,d2
        ext.l   d2
        asl.l   #8,d2
        asl.l   #6,d2
        moveq   #18,d7
        move.b  #191,d6
        jsr     aura3d_spawn_particles
        movem.l (sp)+,d0-d2/d6-d7
.a3_dn:
        lea     td_a3_l1(pc),a2
        lea     td_a3_l2(pc),a4
        bra.w   .td_fx

        ; ====================================================================
        ; AKT IV: MAJESTATYCZNE ODDALENIE OD DZIOBU FNS ARTEMIS + TYTUL
        ; ====================================================================
.act_4:
        move.w  td_timer,d0
        asl.w   #2,d0
        add.w   #400,d0                 ; lekki odjazd w bok
        move.w  #360,d1
        move.w  td_timer,d2
        asl.w   #3,d2
        neg.w   d2
        sub.w   #3800,d2                ; zawsze przed dziobem -2433: -3800 -> -5720!
        moveq   #0,d3
        moveq   #0,d4
        moveq   #0,d5
        bsr.w   .td_lookat

        move.w  #8,d0
        moveq   #0,d1
        moveq   #0,d2
        moveq   #0,d4
        moveq   #0,d5
        moveq   #0,d6
        bsr.w   .draw_cap

        lea     td_a4_l1(pc),a2
        lea     td_a4_l2(pc),a4

.td_fx:
        movem.l a2/a4,-(sp)
        jsr     aura3d_update_draw_particles
        ; Eleganckie kinowe pasy letterbox (36 px gora, 56 px dol)
        bsr.w   .draw_letterbox
        movem.l (sp)+,a2/a4

        lea     chunky_buf+432*640+44,a3
        jsr     fs2_draw_mini_text
        move.l  a4,a2
        lea     chunky_buf+450*640+44,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_160x128_to_aga
        bra.w   .td_lp

.td_exit:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ----------------------------------------------------------------------------
; .td_lookat: d0,d1,d2 = eye (x,y,z), d3,d4,d5 = target (x,y,z)
;   Ustawia cam_x/y/z = 0 (swiat wzgledny do kamery) -> przesuwa obiekty
;   przez td_eye_x/y/z oraz buduje ortonormalna macierz widoku Ry=0!
; ----------------------------------------------------------------------------
.td_lookat:
        movem.l d0-d5,-(sp)
        move.w  d0,td_eye_x
        move.w  d1,td_eye_y
        move.w  d2,td_eye_z
        clr.l   cam_x
        clr.l   cam_y
        clr.l   cam_z
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        clr.w   user_zoom
        clr.w   user_yaw
        clr.w   user_pitch
        sub.w   d0,d3                   ; dx = tx - ex
        sub.w   d1,d4                   ; dy = ty - ey
        sub.w   d2,d5                   ; dz = tz - ez
        move.w  d3,d0
        move.w  d4,d1
        move.w  d5,d2
        jsr     aura3d_camera_lookat
        movem.l (sp)+,d0-d5
        rts

; ----------------------------------------------------------------------------
; .draw_letterbox: czarne pasy filmowe (36 px gora, 56 px dol)
; ----------------------------------------------------------------------------
.draw_letterbox:
        movem.l d0-d1/a0,-(sp)
        lea     chunky_buf,a0
        move.w  #(36*640/4)-1,d0
        moveq   #0,d1
.lb_t:  move.l  d1,(a0)+
        dbf     d0,.lb_t
        lea     chunky_buf+424*640,a0
        move.w  #(56*640/4)-1,d0
.lb_b:  move.l  d1,(a0)+
        dbf     d0,.lb_b
        movem.l (sp)+,d0-d1/a0
        rts

; --- Pomocnicze rysowanie modeli wzgledem pozycji kamery td_eye_x/y/z ---
.sub_eye:
        sub.w   td_eye_x,d4
        sub.w   td_eye_y,d5
        sub.w   td_eye_z,d6
        rts

.draw_cap:
        bsr.w   .sub_eye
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
        bsr.w   .sub_eye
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
        bsr.w   .sub_eye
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
        bsr.w   .sub_eye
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
        bsr.w   .sub_eye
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
        bsr.w   .sub_eye
        jsr     build_rot_matrix_3d
        lea     fs2_nephilim_verts,a0
        move.w  #fs2_nephilim_vert_count,d7
        lea     fs2_proj_verts,a1
        jsr     transform_and_project_verts
        lea     fs2_nephilim_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jmp     draw_mesh_v2

td_a1_l1: dc.b "FNS ARTEMIS   HYBRYDOWY LOTNISKOWIEC PIATEJ FLOTY FEDERACJI",0
td_a1_l2: dc.b "KPT GILES AHAB CAVILL   WITAJ NA POKLADZIE  PILOCIE",0
td_a2_l1: dc.b "SEKTOR DURIUS   ESKADRA VIPER DEFENDER W STANIE GOTOWOSCI",0
td_a2_l2: dc.b "WYKRYTO NIEZNANE SYGNALY   BOMBOWCE NEPHILIM NA KURSIE",0
td_a3_l1: dc.b "PIERWSZY KONTAKT   KORWETA QAHTADNAN I MYSLIWCE RAIDER",0
td_a3_l2: dc.b "OGNIEM CIAGLYM   OSLANIAC ARTEMIS ZA WSZELKA CENE",0
td_a4_l1: dc.b "ASTRAL FRONTIER   SOLARIS",0
td_a4_l2: dc.b "SILNIK AURA3D 640X480 256 KOLOROW AGA   SPACJA AKT   ESC HANGAR",0
        even

        section fs2_bss,bss_p
        even
td_ship_idx:    ds.w 1
td_yaw:         ds.w 1
td_timer:       ds.w 1
td_eye_x:       ds.w 1
td_eye_y:       ds.w 1
td_eye_z:       ds.w 1
d1_tmp:         ds.w 1
        section code,code
