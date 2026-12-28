        section code,code
; ============================================================================
; solaris_tpp.i - Sprezynowa kamera trzeciej osoby TPP (TM-057)
;   - Kamera ma fizyczne opoznienie (spring lag LERP /4) wzgledem statku
;   - Podczas skretu statek przesuwa sie po ekranie (d4/d5) i przechyla (roll)
;   - Dopalacz wypycha statek do przodu i oddala kamere (boost_held)
;   - Wywolywana PO solaris_physics_step -> kolizje sa zawsze w miejscu statku!
; ============================================================================

solaris_tpp_enter:
        ; Plynne przejscie kamery FPP <-> TPP (kamera fizycznie odlatuje/wraca!)
        move.w  #0,d1                   ; cel dla FPP: 0 (fotel pilota)
        tst.b   fs2_chase_cam
        beq.s   .tpp_tgt_ok
        move.w  #1700,d1                ; cel dla TPP: 1700 za rufa (ciut blizej, czysty celownik!)
        tst.b   boost_held
        beq.s   .tpp_tgt_ok
        add.w   #260,d1                 ; dopalacz oddala kamere jeszcze bardziej
.tpp_tgt_ok:
        move.w  tpp_cam_dist,d0
        cmp.w   d1,d0
        beq.s   .tpp_d_ok
        blt.s   .tpp_d_inc
        sub.w   #200,d0
        cmp.w   d1,d0
        bge.s   .tpp_d_set
        move.w  d1,d0
        bra.s   .tpp_d_set
.tpp_d_inc:
        add.w   #200,d0
        cmp.w   d1,d0
        ble.s   .tpp_d_set
        move.w  d1,d0
.tpp_d_set:
        move.w  d0,tpp_cam_dist
.tpp_d_ok:
        ; Jesli kamera juz na fotelu pilota (dist <= 220 i FPP), zakoncz bez rysowania modelu
        tst.w   tpp_cam_dist
        beq.w   .tpp_ret
        tst.b   fs2_chase_cam
        bne.s   .tpp_active
        cmp.w   #220,tpp_cam_dist
        ble.w   .tpp_ret_clr
.tpp_active:

        ; Zapamietaj prawdziwa pozycje statku gracza (dla przywrocenia na koncu klatki!)
        move.l  cam_x,fs2_cc_sx
        move.l  cam_y,fs2_cc_sy
        move.l  cam_z,fs2_cc_sz

        movem.l d0-d7/a0-a4,-(sp)

        ; --- Aktualizuj sprezynowe opoznienie kamery (LERP /4) ---
        move.w  mouse_dx,d0
        cmp.w   #24,d0
        ble.s   .lx1
        moveq   #24,d0
.lx1:   cmp.w   #-24,d0
        bge.s   .lx2
        moveq   #-24,d0
.lx2:   asl.w   #1,d0                   ; docelowe wychylenie yaw (-48..+48)
        move.w  tpp_lag_yaw,d4
        sub.w   d4,d0
        asr.w   #2,d0
        add.w   d0,d4
        move.w  d4,tpp_lag_yaw

        move.w  mouse_dy,d0
        cmp.w   #20,d0
        ble.s   .ly1
        moveq   #20,d0
.ly1:   cmp.w   #-20,d0
        bge.s   .ly2
        moveq   #-20,d0
.ly2:   asl.w   #1,d0
        move.w  tpp_lag_pitch,d4
        sub.w   d4,d0
        asr.w   #2,d0
        add.w   d0,d4
        move.w  d4,tpp_lag_pitch

        move.w  ship_bank,d0
        neg.w   d0
        move.w  tpp_lag_roll,d4
        sub.w   d4,d0
        asr.w   #2,d0
        add.w   d0,d4
        move.w  d4,tpp_lag_roll

        ; --- Cofnij kamere za rufe o tpp_cam_dist (plynny odlot FPP <-> TPP!) ---
        lea     cam_m00,a0
        move.w  tpp_cam_dist,d1
        move.w  12(a0),d0
        muls.w  d1,d0
        asl.l   #6,d0
        sub.l   d0,cam_x
        move.w  14(a0),d0
        muls.w  d1,d0
        asl.l   #6,d0
        sub.l   d0,cam_y
        move.w  16(a0),d0
        muls.w  d1,d0
        asl.l   #6,d0
        sub.l   d0,cam_z

        ; Unies kamere wyzej nad skrzydlami proporcjonalnie do tpp_cam_dist (max 420 jedn.)
        move.w  tpp_cam_dist,d1
        muls.w  #420,d1
        divs.w  #1700,d1
        move.w  d1,tpp_cam_up
        move.w  6(a0),d0
        muls.w  d1,d0
        asl.l   #6,d0
        add.l   d0,cam_x
        move.w  8(a0),d0
        muls.w  d1,d0
        asl.l   #6,d0
        add.l   d0,cam_y
        move.w  10(a0),d0
        muls.w  d1,d0
        asl.l   #6,d0
        add.l   d0,cam_z

        ; Tymczasowo ustaw macierz kamery na Identity do rysowania modelu gracza
        movem.l (a0),d0-d3
        move.w  16(a0),-(sp)
        movem.l d0-d3,-(sp)
        move.w  #256,(a0)
        clr.w   2(a0)
        clr.w   4(a0)
        clr.w   6(a0)
        move.w  #256,8(a0)
        clr.w   10(a0)
        clr.w   12(a0)
        clr.w   14(a0)
        move.w  #256,16(a0)

        ; Dynamiczna orientacja modelu gracza ze sprezynowym ruchem
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch

        move.w  tpp_lag_yaw,d0
        asr.w   #2,d0
        neg.w   d0                      ; dziob ucieka w strone skretu (bez +128: rufa do kamery!)
        and.w   #$ff,d0
        move.w  tpp_lag_pitch,d1
        asr.w   #2,d1
        move.w  tpp_lag_roll,d2
        asr.w   #1,d2

        tst.b   fs2_tech_demo
        beq.s   .tpp_nr
        cmp.b   #1,fs2_td_stage
        bne.s   .tpp_nr
        addq.w  #8,fs2_chase_roll
        and.w   #$ff,fs2_chase_roll
        move.w  fs2_chase_roll,d2
.tpp_nr:
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        ; Pozycja statku na ekranie (proporcjonalnie do tpp_cam_dist — plynny odlot!)
        move.w  tpp_lag_yaw,d4
        asl.w   #1,d4                   ; X: plywa w bok podczas skretu!
        move.w  tpp_lag_pitch,d5
        asl.w   #1,d5
        move.w  tpp_cam_up,d6
        muls.w  #280,d6
        divs.w  #420,d6
        sub.w   d6,d5                   ; Y: statek nizej nad konsola, czysty celownik przed soba!
        move.w  tpp_cam_dist,d6
        cmp.w   #320,d6
        bge.s   .tpp_z_ok
        move.w  #320,d6                 ; nie wchodz w Z_NEAR przy odlocie z kokpitu
.tpp_z_ok:
        ; Zapisz fizyczna pozycje 3D statku gracza wzgledem kamery TPP (rx, ry, rz)
        move.w  d4,tpp_ship_rx
        move.w  d5,tpp_ship_ry
        move.w  d6,tpp_ship_rz
        ; Uzyj lekkiej siatki fs2_hercules_lod1 (136 tris zamiast 1022 -> 7.5x szybciej w TPP!)
        lea     fs2_hercules_lod1_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_hercules_lod1_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_hercules_lod1_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Przywroc prawdziwa macierz kamery do rysowania swiata 3D
        lea     cam_m00,a0
        movem.l (sp)+,d0-d3
        movem.l d0-d3,(a0)
        move.w  (sp)+,16(a0)
        movem.l (sp)+,d0-d7/a0-a4
        bra.s   .tpp_ret
.tpp_ret_clr:
        clr.w   tpp_cam_dist
        clr.w   tpp_cam_up
.tpp_ret:
        rts

        section fs2_bss,bss_p
        even
tpp_lag_yaw:    ds.w 1
tpp_lag_pitch:  ds.w 1
tpp_lag_roll:   ds.w 1
tpp_ship_rx:    ds.w 1
tpp_ship_ry:    ds.w 1
tpp_ship_rz:    ds.w 1
tpp_cam_dist:   ds.w 1
tpp_cam_up:     ds.w 1
        section code,code
