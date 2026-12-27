        section code,code
; ============================================================================
; solaris_tpp.i - Sprezynowa kamera trzeciej osoby TPP (TM-057)
;   - Kamera ma fizyczne opoznienie (spring lag LERP /4) wzgledem statku
;   - Podczas skretu statek przesuwa sie po ekranie (d4/d5) i przechyla (roll)
;   - Dopalacz wypycha statek do przodu i oddala kamere (boost_held)
;   - Wywolywana PO solaris_physics_step -> kolizje sa zawsze w miejscu statku!
; ============================================================================

solaris_tpp_enter:
        tst.b   fs2_chase_cam
        beq.w   .tpp_ret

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

        ; --- Cofnij kamere za rufe o 1380 jedn. (+260 na dopalaczu) ---
        lea     cam_m00,a0
        move.w  #1380,d1
        tst.b   boost_held
        beq.s   .tpp_no_ab
        add.w   #260,d1
.tpp_no_ab:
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

        ; Unies kamere nad skrzydlami o 310 jedn.
        move.w  6(a0),d0
        muls.w  #310,d0
        asl.l   #6,d0
        add.l   d0,cam_x
        move.w  8(a0),d0
        muls.w  #310,d0
        asl.l   #6,d0
        add.l   d0,cam_y
        move.w  10(a0),d0
        muls.w  #310,d0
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
        neg.w   d0                      ; dziob ucieka w strone skretu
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

        ; Pozycja statku na ekranie (DYNAMICZNE przesuniecie zamiast sztywnego hologramu!)
        move.w  tpp_lag_yaw,d4
        asl.w   #1,d4                   ; X: plywa w bok podczas skretu!
        move.w  tpp_lag_pitch,d5
        asl.w   #1,d5
        sub.w   #210,d5                 ; Y: unosi sie i opada przy wznoszeniu/nurkowaniu
        move.w  #1380,d6
        tst.b   boost_held
        beq.s   .tpp_z_ok
        add.w   #200,d6                 ; dopalacz wypycha statek do przodu!
.tpp_z_ok:
        ; Zapisz pozycje ekranowa statku gracza w TPP dla laserow!
        movem.l d4-d6,-(sp)
        ext.l   d4
        asl.l   #8,d4
        asl.l   #1,d4
        divs.w  d6,d4
        add.w   #320,d4
        move.w  d4,tpp_ship_sx
        ext.l   d5
        asl.l   #8,d5
        asl.l   #1,d5
        divs.w  d6,d5
        neg.w   d5
        add.w   #240,d5
        move.w  d5,tpp_ship_sy
        movem.l (sp)+,d4-d6
        lea     fs2_hercules_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_hercules_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Przywroc prawdziwa macierz kamery do rysowania swiata 3D
        lea     cam_m00,a0
        movem.l (sp)+,d0-d3
        movem.l d0-d3,(a0)
        move.w  (sp)+,16(a0)
        movem.l (sp)+,d0-d7/a0-a4
.tpp_ret:
        rts

        section fs2_bss,bss_p
        even
tpp_lag_yaw:    ds.w 1
tpp_lag_pitch:  ds.w 1
tpp_lag_roll:   ds.w 1
tpp_ship_sx:    ds.w 1
tpp_ship_sy:    ds.w 1
        section code,code
