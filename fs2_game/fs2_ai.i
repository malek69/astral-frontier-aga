        section code,code
; ============================================================================
; fs2_ai.i - Nowy system AI dla Astral Frontier: Solaris (v3.0)
; Architektura wzorowana na FreeSpace 2 Open / Solaris ai_profiles.tbl:
;   - Stany: 0 = ATTACK_RUN, 1 = EVADE (BREAK_OFF), 2 = ORBIT_FLANK, 3 = CAPITAL
;   - Limit jednoczesnych atakujacych gracza: TBL_SLRS_MAX_PLAYER_ATK (= 3)
;   - Separacja boids miedzy wszystkimi zywymi statkami (koniec sklejania!)
;   - Bezpieczna arytmetyka 32-bit (divs.l, brak przepelnien V=1)
; ============================================================================

; Licznik ile statkow wroga aktualnie atakuje bezposrednio gracza w tej klatce
        section fs2_bss,bss_p
        even
fs2_ai_atk_cnt:     ds.w 1
fs2_ai_sep_x:       ds.w 1
fs2_ai_sep_y:       ds.w 1
fs2_ai_sep_z:       ds.w 1
        section code,code

; Wywolywane przed petla statkow (albo automatycznie gdy d7 == FS2_MAX_SHIPS-1)
fs2_update_shivan_ai:
        cmp.w   #FS2_MAX_SHIPS-1,d7
        bne.s   .ai_cnt_ok
        clr.w   fs2_ai_atk_cnt
.ai_cnt_ok:

        ; 0. Okrety liniowe (type 2, 3, 5, 6) maja osobna, stabilna logike kursu i wiezyczek
        move.b  28(a4),d0
        cmp.b   #2,d0
        beq.w   .ai_capital
        cmp.b   #3,d0
        beq.w   .ai_capital
        cmp.b   #5,d0
        beq.w   .ai_capital
        cmp.b   #6,d0
        beq.w   .ai_capital

        ; --------------------------------------------------------------------
        ; 1. WYBOR CELU (zgodnie z ai_profiles.tbl: max 3 wrogow naraz na graczu!)
        ; --------------------------------------------------------------------
        move.l  #$7fffffff,d5
        move.l  cam_x,d1
        move.l  cam_y,d2
        move.l  cam_z,d3

        ; Sojusznik (FAC == 0) z rozkazem V == 0 atakuje cel gracza
        tst.b   29(a4)
        bne.s   .ai_pick_enemy
        tst.b   fs2_wing_order
        bne.s   .ai_scan_ships
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        adda.w  d0,a0
        tst.w   24(a0)
        ble.s   .ai_scan_ships
        tst.b   29(a0)
        beq.s   .ai_scan_ships
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
        bra.w   .ai_tgt_ready

.ai_pick_enemy:
        ; Wrog (FAC == 1): dopusc bezposredni atak na gracza tylko dla max 3 statkow!
        cmp.w   #TBL_SLRS_MAX_PLAYER_ATK,fs2_ai_atk_cnt
        bge.s   .ai_scan_ships
        move.l  cam_x,d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .pgx
        neg.w   d0
.pgx:   move.l  cam_y,d4
        sub.l   4(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .pgy
        neg.w   d4
.pgy:   add.w   d4,d0
        move.l  cam_z,d4
        sub.l   8(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .pgz
        neg.w   d4
.pgz:   add.w   d4,d0
        ext.l   d0
        move.l  d0,d5
        addq.w  #1,fs2_ai_atk_cnt

.ai_scan_ships:
        ; Jednoczesnie policz najblizszy wrogi statek ORAZ wektor separacji boids!
        clr.w   fs2_ai_sep_x
        clr.w   fs2_ai_sep_y
        clr.w   fs2_ai_sep_z
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d6

.sn_lp: cmpa.l  a0,a4
        beq.w   .sn_nx
        tst.w   24(a0)
        ble.w   .sn_nx

        ; Wektor wzgledny (other -> self) w >>14 do separacji boids
        move.l  (a4),d0
        sub.l   (a0),d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx
        move.l  4(a4),d4
        sub.l   4(a0),d4
        asr.l   #8,d4
        asr.l   #6,d4                   ; dy
        move.w  d0,-(sp)
        move.w  d4,-(sp)
        move.l  8(a4),d4
        sub.l   8(a0),d4
        asr.l   #8,d4
        asr.l   #6,d4                   ; dz -> d4
        move.w  (sp)+,a2                ; dy -> a2
        move.w  (sp)+,a3                ; dx -> a3

        ; Dystans Manhattan |dx|+|dy|+|dz|
        move.w  a3,d0
        bpl.s   .bx
        neg.w   d0
.bx:    move.w  a2,d4
        bpl.s   .by
        neg.w   d4
.by:    add.w   d4,d0
        move.l  8(a4),d4
        sub.l   8(a0),d4
        asr.l   #8,d4
        asr.l   #6,d4
        move.w  d4,-(sp)                ; zachowaj podpisane dz
        bpl.s   .bz
        neg.w   d4
.bz:    add.w   d4,d0
        move.w  (sp)+,d4                ; d4 = podpisane dz

        ; Jesli inny statek jest blizej niz 1200 -> dodaj lagodna sile odpychania (boids!)
        cmp.w   #1200,d0
        bge.s   .sn_tgt
        move.w  a3,d0
        asr.w   #1,d0
        add.w   d0,fs2_ai_sep_x
        move.w  a2,d0
        asr.w   #1,d0
        add.w   d0,fs2_ai_sep_y
        asr.w   #1,d4
        add.w   d4,fs2_ai_sep_z

.sn_tgt:
        ; Jesli to wrog (inna frakcja), sprawdz czy jest blizej od obecnego celu
        move.b  29(a4),d0
        cmp.b   29(a0),d0
        beq.s   .sn_nx
        move.w  a3,d0
        bpl.s   .tx
        neg.w   d0
.tx:    move.w  a2,d4
        bpl.s   .ty
        neg.w   d4
.ty:    add.w   d4,d0
        move.l  8(a4),d4
        sub.l   8(a0),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .tz
        neg.w   d4
.tz:    add.w   d4,d0
        ext.l   d0
        cmp.l   d5,d0
        bge.s   .sn_nx
        move.l  d0,d5
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3

.sn_nx: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d6,.sn_lp

.ai_tgt_ready:
        move.l  d1,fs2_ai_tx
        move.l  d2,fs2_ai_ty
        move.l  d3,fs2_ai_tz

        ; Wektor do celu w >>14 (d1=dx, d2=dy, d3=dz)
        sub.l   (a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.l   4(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.l   8(a4),d3
        asr.l   #8,d3
        asr.l   #6,d3

        ; Dystans przyblizony do celu d6 = |dx| + |dy| + |dz|
        move.w  d1,d6
        bpl.s   .ax
        neg.w   d6
.ax:    move.w  d2,d0
        bpl.s   .ay
        neg.w   d0
.ay:    add.w   d0,d6
        move.w  d3,d0
        bpl.s   .az
        neg.w   d0
.az:    add.w   d0,d6

        ; --------------------------------------------------------------------
        ; 2. MASZYNA STANOW AI (30(a4): bit 7 = hit_flash, bit 6 = EVADE, bity 5..0 = timer)
        ; --------------------------------------------------------------------
        btst    #6,30(a4)
        bne.s   .st_evade

        ; STAN 0: ATTACK_RUN - gdy dystans < 1600, przejdz w szeroki unik EVADE!
        cmp.w   #1600,d6
        bge.s   .st0_fly
        move.b  30(a4),d0
        and.b   #$80,d0
        move.b  31(a4),d4
        and.b   #15,d4
        add.b   #36,d4                  ; 36..51 klatek uniku (0.7-1.0 s)
        or.b    #$40,d4
        or.b    d4,d0
        move.b  d0,30(a4)
        bra.s   .st_evade

.st0_fly:
        ; Szeroki offset szyku (kazdy statek atakuje z innego korytarza!)
        move.w  d7,d0
        and.w   #3,d0
        subq.w  #1,d0
        muls.w  #1050,d0
        add.w   d0,d1
        move.w  d7,d0
        and.w   #1,d0
        muls.w  #700,d0
        sub.w   #350,d0
        add.w   d0,d2
        moveq   #3,d4                   ; plynne luki lotnicze (asr #3)
        bra.s   .ai_apply_boids

.st_evade:
        ; STAN 1: EVADE (BREAK_OFF) - ciasny luk boczny i szybki powrot do walki kolowej
        move.b  30(a4),d0
        move.b  d0,d4
        and.b   #$3f,d4
        beq.s   .bo_done
        subq.b  #1,d4
        and.b   #$c0,d0
        or.b    d4,d0
        move.b  d0,30(a4)

        neg.w   d3
        move.b  31(a4),d0
        eor.b   d7,d0
        btst    #0,d0
        beq.s   .bo_left
        move.w  #2200,d1
        move.w  #850,d2
        bra.s   .bo_go
.bo_left:
        move.w  #-2200,d1
        move.w  #-850,d2
.bo_go: moveq   #3,d4
        bra.s   .ai_apply_boids

.bo_done:
        move.b  30(a4),d0
        and.b   #$80,d0
        move.b  d0,30(a4)
        moveq   #3,d4

.ai_apply_boids:
        ; TM-049: klamra wektora separacji boids [-900..+900] (koniec skokow 180 deg!)
        move.w  fs2_ai_sep_x,d0
        cmp.w   #900,d0
        ble.s   .spx1
        move.w  #900,d0
.spx1:  cmp.w   #-900,d0
        bge.s   .spx2
        move.w  #-900,d0
.spx2:  add.w   d0,d1

        move.w  fs2_ai_sep_y,d0
        cmp.w   #900,d0
        ble.s   .spy1
        move.w  #900,d0
.spy1:  cmp.w   #-900,d0
        bge.s   .spy2
        move.w  #-900,d0
.spy2:  add.w   d0,d2

        move.w  fs2_ai_sep_z,d0
        cmp.w   #900,d0
        ble.s   .spz1
        move.w  #900,d0
.spz1:  cmp.w   #-900,d0
        bge.s   .spz2
        move.w  #-900,d0
.spz2:  add.w   d0,d3

        ; --------------------------------------------------------------------
        ; 3. STEROWANIE ORIENTACJA 3D (TM-048: 100% zgodnosc z build_rot_matrix_3d!)
        ;    m02 = -sin(yaw)*cos(pitch), m12 = +sin(pitch), m22 = +cos(yaw)*cos(pitch)
        ;    Dokladny atan2_256(-dx, dz) z 8 oktantami (max blad 4.7 deg na 360 deg!)
        ; --------------------------------------------------------------------
        move.w  d4,-(sp)                ; zachowaj turn_shift
        move.w  d1,d0
        neg.w   d0                      ; x = -dx (bo m02 = -sin(yaw))
        move.w  d3,d4                   ; z = +dz (bo m22 = +cos(yaw))
        move.w  d0,-(sp)                ; zachowaj podpisane x
        move.w  d4,-(sp)                ; zachowaj podpisane z
        tst.w   d0
        bpl.s   .ax_p
        neg.w   d0
.ax_p:  tst.w   d4
        bpl.s   .az_p
        neg.w   d4
.az_p:  ; Jesli oba ~0, zostaw obecny yaw
        move.w  d0,d5
        or.w    d4,d5
        bne.s   .at_nz
        addq.l  #4,sp
        move.w  18(a4),d0
        bra.s   .at_done
.at_nz: cmp.w   d4,d0
        bgt.s   .at_gt
        ; |x| <= |z|: ang = (|x| * 32) / |z|
        ext.l   d0
        asl.l   #5,d0
        ext.l   d4
        divs.l  d4,d0                   ; d0 = 0..32
        bra.s   .at_quad
.at_gt: ; |x| > |z|: ang = 64 - (|z| * 32) / |x|
        ext.l   d4
        asl.l   #5,d4
        ext.l   d0
        divs.l  d0,d4                   ; d4 = 0..32
        moveq   #64,d0
        sub.w   d4,d0                   ; d0 = 32..64
.at_quad:
        move.w  (sp)+,d4                ; podpisane z
        move.w  (sp)+,d5                ; podpisane x
        tst.w   d4
        blt.s   .at_negz
        tst.w   d5
        bge.s   .at_done                ; z>=0, x>=0 -> +ang
        neg.w   d0                      ; z>=0, x<0  -> -ang
        bra.s   .at_done
.at_negz:
        tst.w   d5
        blt.s   .at_q3
        move.w  d0,d4                   ; z<0, x>=0  -> 128 - ang
        move.w  #128,d0
        sub.w   d4,d0
        bra.s   .at_done
.at_q3: add.w   #128,d0                 ; z<0, x<0   -> 128 + ang
.at_done:
        and.w   #255,d0

        move.w  (sp)+,d5                ; turn_shift
        move.w  18(a4),d4
        sub.w   d4,d0
        ext.w   d0
        cmp.w   #128,d0
        ble.s   .yw1
        sub.w   #256,d0
.yw1:   cmp.w   #-128,d0
        bge.s   .yw2
        add.w   #256,d0
.yw2:   ; TM-049: martwa strefa +-1 i limit skretu +-3 na klatke (zero drgan!)
        cmp.w   #1,d0
        ble.s   .yd1
        asr.w   d5,d0
        tst.w   d0
        bne.s   .yc1
        moveq   #1,d0
.yc1:   cmp.w   #3,d0
        ble.s   .yd_ok
        moveq   #3,d0
        bra.s   .yd_ok
.yd1:   cmp.w   #-1,d0
        bge.s   .yd_z
        asr.w   d5,d0
        tst.w   d0
        bne.s   .yc2
        moveq   #-1,d0
.yc2:   cmp.w   #-3,d0
        bge.s   .yd_ok
        moveq   #-3,d0
        bra.s   .yd_ok
.yd_z:  moveq   #0,d0
.yd_ok: add.w   d0,18(a4)
        and.w   #255,18(a4)
        ; TM-049: plynne tlumienie przechyłu skrzydel (LERP: bank += (tgt - bank) / 4)
        asl.w   #3,d0
        move.w  22(a4),d4
        sub.w   d4,d0
        asr.w   #2,d0
        add.w   d0,d4
        move.w  d4,22(a4)

        ; Pitch w kierunku celu/uniku (TM-048/049: m12 = +sin(pitch), limit +-2 na klatke!)
        move.w  d2,d0
        asr.w   #5,d0
        cmp.w   #36,d0
        ble.s   .pt1
        moveq   #36,d0
.pt1:   cmp.w   #-36,d0
        bge.s   .pt2
        moveq   #-36,d0
.pt2:   move.w  20(a4),d4
        ext.w   d4
        cmp.w   #128,d4
        ble.s   .pw_ok
        sub.w   #256,d4
.pw_ok: sub.w   d4,d0
        cmp.w   #1,d0
        ble.s   .pd1
        asr.w   #3,d0
        cmp.w   #2,d0
        ble.s   .pd_ok
        moveq   #2,d0
        bra.s   .pd_ok
.pd1:   cmp.w   #-1,d0
        bge.s   .pd_z
        asr.w   #3,d0
        cmp.w   #-2,d0
        bge.s   .pd_ok
        moveq   #-2,d0
        bra.s   .pd_ok
.pd_z:  moveq   #0,d0
.pd_ok: add.w   d0,d4
        and.w   #255,d4
        move.w  d4,20(a4)

        ; Wektor predkosci 3D ZGODNY z build_rot_matrix_3d (m02, m12, m22):
        ;   vx = -sin(yaw) * cos(pitch)
        ;   vy = +sin(pitch)
        ;   vz = +cos(yaw) * cos(pitch)
        lea     sin_tab,a0
        move.w  20(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d2            ; vy = +sin(pitch)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d4            ; cp = cos(pitch)

        move.w  18(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        neg.w   d1                      ; -sin(yaw)
        muls.w  d4,d1
        asr.l   #8,d1
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3            ; +cos(yaw)
        muls.w  d4,d3
        asr.l   #8,d3

        asr.w   #3,d1
        asr.w   #3,d2
        asr.w   #3,d3

        ; TM-049: fizyczna bezwladnosc (inercja) predkosci statkow AI:
        ;   vel_cur += (vel_desired - vel_cur) / 4
        move.w  12(a4),d0
        sub.w   d0,d1
        asr.w   #2,d1
        add.w   d1,d0
        move.w  d0,12(a4)

        move.w  14(a4),d0
        sub.w   d0,d2
        asr.w   #2,d2
        add.w   d2,d0
        move.w  d0,14(a4)

        move.w  16(a4),d0
        sub.w   d0,d3
        asr.w   #2,d3
        add.w   d3,d0
        move.w  d0,16(a4)

        ; --------------------------------------------------------------------
        ; 4. OGIEN W FAZIE ATTACK_RUN (intensywne serie laserowe!)
        ; --------------------------------------------------------------------
        btst    #6,30(a4)
        bne.s   .ai_dn
        moveq   #0,d0
        move.b  31(a4),d0
        tst.b   29(a4)
        beq.s   .fr_f
        and.w   #15,d0
        cmp.w   #4,d0
        bne.s   .ai_dn
        bsr.w   fso_ai_check_firing_cone
        tst.l   d0
        beq.s   .ai_dn
        bsr.w   fs2_spawn_enemy_bolt
        bra.s   .ai_dn
.fr_f:  and.w   #15,d0
        cmp.w   #10,d0
        bne.s   .ai_dn
        bsr.w   fso_ai_check_firing_cone
        tst.l   d0
        beq.s   .ai_dn
        bsr.w   fs2_spawn_enemy_bolt
.ai_dn: rts

; ----------------------------------------------------------------------------
; OKRETY LINIOWE (stabilny kurs + wiezyczki obronne)
; ----------------------------------------------------------------------------
.ai_capital:
        clr.w   20(a4)
        clr.w   22(a4)
        lea     sin_tab,a0
        move.w  18(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        neg.w   d1                      ; TM-048: m02 = -sin(yaw)
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3
        asr.w   #6,d1
        asr.w   #6,d3
        move.w  d1,12(a4)
        clr.w   14(a4)
        move.w  d3,16(a4)
        moveq   #0,d0
        move.b  31(a4),d0
        and.w   #31,d0
        cmp.w   #8,d0
        bne.s   .cap_dn
        bsr.w   fs2_spawn_enemy_bolt
.cap_dn:rts
