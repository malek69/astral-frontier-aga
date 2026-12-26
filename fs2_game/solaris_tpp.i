        section code,code
; ============================================================================
; solaris_tpp.i - Nowy modul kamery trzeciej osoby TPP (Chase Cam F2 / F3)
; Wzorowany na FreeSpace 2 Open (view from behind & above player fighter):
;   - Kamera cofnieta o 1450 jedn. za rufa i uniesiona o 340 jedn. nad kadlub
;   - Dynamiczny pochyl i przechył statku gracza w zakrecie (mouse_dx/dy, bank)
;   - Efekt przyspieszenia przy dopalaczu (boost_held odsuwa statek do przodu)
; ============================================================================

solaris_tpp_enter:
        tst.b   fs2_chase_cam
        beq.w   .tpp_ret

        ; Zapamietaj oryginalna pozycje gracza (dla przywrocenia na koncu klatki!)
        move.l  cam_x,fs2_cc_sx
        move.l  cam_y,fs2_cc_sy
        move.l  cam_z,fs2_cc_sz

        movem.l d0-d7/a0-a4,-(sp)
        lea     cam_m00,a0

        ; Cofnij kamere wzdluz -forward o 1450 jedn. (+260 przy dopalaczu!)
        move.w  #1450,d1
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

        ; Unies kamere wzdluz +up o 340 jedn. (czytelny widok ponad skrzydlami!)
        move.w  6(a0),d0
        muls.w  #340,d0
        asl.l   #6,d0
        add.l   d0,cam_x
        move.w  8(a0),d0
        muls.w  #340,d0
        asl.l   #6,d0
        add.l   d0,cam_y
        move.w  10(a0),d0
        muls.w  #340,d0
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

        ; Dynamiczna orientacja modelu gracza w zakrecie (yaw/pitch/roll)
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch

        move.w  mouse_dx,d0
        asr.w   #1,d0
        neg.w   d0                      ; delikatne wychylenie dziobu w zakrecie
        cmp.w   #16,d0
        ble.s   .ty1
        moveq   #16,d0
.ty1:   cmp.w   #-16,d0
        bge.s   .ty2
        moveq   #-16,d0
.ty2:   move.w  mouse_dy,d1
        asr.w   #1,d1
        cmp.w   #14,d1
        ble.s   .tp1
        moveq   #14,d1
.tp1:   cmp.w   #-14,d1
        bge.s   .tp2
        moveq   #-14,d1
.tp2:   move.w  ship_bank,d2
        neg.w   d2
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

        ; Pozycja statku gracza przed kamera (wyraznie widoczny w centrum/dole!)
        moveq   #0,d4
        move.w  #-210,d5
        move.w  #1320,d6
        tst.b   boost_held
        beq.s   .tpp_z_ok
        add.w   #180,d6                 ; dopalacz wypycha statek do przodu!
.tpp_z_ok:
        lea     fs2_hercules_verts,a0
        lea     fs2_proj_verts,a1
        move.w  #fs2_hercules_vert_count,d7
        jsr     transform_and_project_verts
        lea     fs2_hercules_mesh,a0
        lea     fs2_proj_verts,a1
        lea     uv_tex_bank,a2
        jsr     draw_mesh_v2

        ; Przywroc prawdziwa macierz kamery do rysowania calego swiata 3D
        lea     cam_m00,a0
        movem.l (sp)+,d0-d3
        movem.l d0-d3,(a0)
        move.w  (sp)+,16(a0)
        movem.l (sp)+,d0-d7/a0-a4
.tpp_ret:
        rts
