        section code,code
; ============================================================================
; solaris_ai.i - Nowy system AI wzorowany na FreeSpace 2 Open / Solaris
;
; Cechy:
;   - Zero skokowego boids (kolizje i separacje obsluguje solaris_physics.i!)
;   - Jeden uklad wspolrzednych: a3d_atan2_256(-dx, dz) + SLRS_FWD_*
;   - Martwe strefy katowe, limity SLRS_TURN_RATE, LERP roll (/4)
;   - Fizyczna bezwladnosc predkosci: vel += (fwd * max_spd - vel) / 8
;   - Limit TBL_SLRS_MAX_PLAYER_ATK (= 3) jednoczesnych atakujacych gracza
;   - Ogien scisle w przednim stozku (a3d_vec3_dot(to_target, fwd) > 0)
; ============================================================================

solaris_ai_step:
        movem.l d0-d7/a0-a4,-(sp)
        clr.w   solaris_atk_cnt

        lea     solaris_objs,a4
        lea     fs2_ships,a3            ; lustro legacy tylko do spawnu laserow
        moveq   #SLRS_MAX_OBJS-1,d7
.sai_lp:
        tst.w   SLRS_HULL(a4)
        ble.w   .sai_nx

        addq.b  #1,SLRS_PHASE(a4)

        ; 0. Okrety liniowe: staly kurs + wiezyczki celuja w najblizszego zyw. wroga!
        cmp.b   #2,SLRS_AI_MODE(a4)
        bne.w   .sai_fgt
        clr.w   SLRS_PITCH(a4)
        clr.w   SLRS_ROLL(a4)
        bsr.w   .sai_apply_vel
        ; Wiezyczka strzela regularnie w prawdziwy cel (TM-079: fix fs2_ai_tx/ty/tz!)
        moveq   #0,d0
        move.b  SLRS_PHASE(a4),d0
        and.w   #31,d0
        cmp.w   #12,d0
        bne.w   .sai_nx
        ; Znajdz najblizszy cel przeciwnej druzyny
        movem.l d5-d6/a0,-(sp)
        move.l  cam_x,fs2_ai_tx
        move.l  cam_y,fs2_ai_ty
        move.l  cam_z,fs2_ai_tz
        move.l  #$7fffffff,d5
        lea     solaris_objs,a0
        moveq   #SLRS_MAX_OBJS-1,d6
.cap_sc:
        tst.w   SLRS_HULL(a0)
        ble.s   .cap_nx
        move.b  SLRS_TEAM(a4),d0
        cmp.b   SLRS_TEAM(a0),d0
        beq.s   .cap_nx
        move.l  SLRS_POS_X(a0),d0
        sub.l   SLRS_POS_X(a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  SLRS_POS_Y(a0),d1
        sub.l   SLRS_POS_Y(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  SLRS_POS_Z(a0),d2
        sub.l   SLRS_POS_Z(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        jsr     a3d_approx_dist3
        ext.l   d0
        cmp.l   d5,d0
        bge.s   .cap_nx
        move.l  d0,d5
        move.l  SLRS_POS_X(a0),fs2_ai_tx
        move.l  SLRS_POS_Y(a0),fs2_ai_ty
        move.l  SLRS_POS_Z(a0),fs2_ai_tz
.cap_nx:lea     SLRS_OBJ_SIZE(a0),a0
        dbf     d6,.cap_sc
        movem.l (sp)+,d5-d6/a0
        movem.l d7/a3-a4,-(sp)
        move.l  a3,a4
        bsr.w   fs2_spawn_enemy_bolt
        ; TM-088: ogranicz SFX lasera AI (brak terkotu karabinu maszynowego!)
        move.w  vbl_tick+2,d0
        and.w   #31,d0
        bne.s   .no_al_sfx
        jsr     fs2_play_laser_sfx
.no_al_sfx:
        movem.l (sp)+,d7/a3-a4
        bra.w   .sai_nx

.sai_fgt:
        ; --------------------------------------------------------------------
        ; 1. WYBOR CELU (sojusznik wspiera cel gracza, max 3 wrogow na gracza)
        ; --------------------------------------------------------------------
        move.l  cam_x,d1
        move.l  cam_y,d2
        move.l  cam_z,d3
        move.l  #$7fffffff,d5

        tst.b   SLRS_TEAM(a4)
        bne.s   .sai_enemy_tgt
        ; Sojusznik: sprawdz czy gracz ma cel wroga
        tst.b   fs2_wing_order
        bne.s   .sai_scan
        move.w  #SLRS_MAX_OBJS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #6,d0                   ; * SLRS_OBJ_SIZE (64)
        lea     solaris_objs,a0
        adda.w  d0,a0
        tst.w   SLRS_HULL(a0)
        ble.s   .sai_scan
        tst.b   SLRS_TEAM(a0)
        beq.s   .sai_scan
        move.l  SLRS_POS_X(a0),d1
        move.l  SLRS_POS_Y(a0),d2
        move.l  SLRS_POS_Z(a0),d3
        bra.w   .sai_tgt_ok

.sai_enemy_tgt:
        cmp.w   #TBL_SLRS_MAX_PLAYER_ATK,solaris_atk_cnt
        bge.s   .sai_scan
        move.l  cam_x,d0
        sub.l   SLRS_POS_X(a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  cam_y,d4
        sub.l   SLRS_POS_Y(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        move.l  cam_z,d6
        sub.l   SLRS_POS_Z(a4),d6
        asr.l   #8,d6
        asr.l   #6,d6
        movem.l d1-d3,-(sp)
        move.w  d6,d2
        move.w  d4,d1
        jsr     a3d_approx_dist3
        move.w  d0,d5
        ext.l   d5
        movem.l (sp)+,d1-d3
        addq.w  #1,solaris_atk_cnt

.sai_scan:
        lea     solaris_objs,a0
        moveq   #SLRS_MAX_OBJS-1,d6
.sc_lp:
        cmpa.l  a0,a4
        beq.s   .sc_nx
        tst.w   SLRS_HULL(a0)
        ble.s   .sc_nx
        move.b  SLRS_TEAM(a4),d0
        cmp.b   SLRS_TEAM(a0),d0
        beq.s   .sc_nx

        movem.l d1-d3,-(sp)
        move.l  SLRS_POS_X(a0),d0
        sub.l   SLRS_POS_X(a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  SLRS_POS_Y(a0),d1
        sub.l   SLRS_POS_Y(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  SLRS_POS_Z(a0),d2
        sub.l   SLRS_POS_Z(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        jsr     a3d_approx_dist3
        ext.l   d0
        cmp.l   d5,d0
        bge.s   .sc_keep
        move.l  d0,d5
        addq.l  #8,sp
        addq.l  #4,sp
        move.l  SLRS_POS_X(a0),d1
        move.l  SLRS_POS_Y(a0),d2
        move.l  SLRS_POS_Z(a0),d3
        bra.s   .sc_nx
.sc_keep:
        movem.l (sp)+,d1-d3
.sc_nx: lea     SLRS_OBJ_SIZE(a0),a0
        dbf     d6,.sc_lp

.sai_tgt_ok:
        ; TM-079: zapisz prawdziwa pozycje celu do fs2_ai_tx/ty/tz przed strzalem!
        move.l  d1,fs2_ai_tx
        move.l  d2,fs2_ai_ty
        move.l  d3,fs2_ai_tz

        ; Wektor do celu w >>14 (d1=dx, d2=dy, d3=dz)
        sub.l   SLRS_POS_X(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.l   SLRS_POS_Y(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.l   SLRS_POS_Z(a4),d3
        asr.l   #8,d3
        asr.l   #6,d3

        ; Dystans 3D do celu
        movem.w d1-d3,-(sp)
        move.w  d1,d0
        move.w  d2,d1
        move.w  d3,d2
        jsr     a3d_approx_dist3
        move.w  d0,d6                   ; d6 = dist 3D
        movem.w (sp)+,d1-d3

        ; --------------------------------------------------------------------
        ; 2. STANY AI: 0 = ATTACK_RUN, 1 = EVADE (plynne przejscia!)
        ; --------------------------------------------------------------------
        tst.b   SLRS_AI_MODE(a4)
        bne.s   .st_evade

        cmp.w   #2400,d6
        bge.s   .st_attack
        move.b  #1,SLRS_AI_MODE(a4)
        move.b  #90,SLRS_AI_TIMER(a4)   ; 1.8 s szerokiego odejscia po nalocie
        bra.s   .st_evade

.st_attack:
        ; Szeroki korytarz dolotu (kazdy mysliwiec atakuje z wlasnego kierunku)
        move.w  d7,d0
        and.w   #3,d0
        subq.w  #1,d0
        muls.w  #1100,d0
        add.w   d0,d1
        move.w  d7,d0
        and.w   #1,d0
        muls.w  #680,d0
        sub.w   #340,d0
        add.w   d0,d2
        bra.s   .sai_steer

.st_evade:
        tst.b   SLRS_AI_TIMER(a4)
        beq.s   .ev_end
        subq.b  #1,SLRS_AI_TIMER(a4)
        ; TM-088: plynne odejscie od celu w przeciwna strone (bez sztywnych #2400!)
        neg.w   d1
        neg.w   d3
        btst    #0,d7
        beq.s   .ev_l
        add.w   #400,d2
        bra.s   .sai_steer
.ev_l:  sub.w   #400,d2
        bra.s   .sai_steer
.ev_end:
        clr.b   SLRS_AI_MODE(a4)

        ; --------------------------------------------------------------------
        ; 3. PLYNNE STEROWANIE ORIENTACJA 3D (martwe strefy + LERP roll)
        ; --------------------------------------------------------------------
.sai_steer:
        movem.w d1-d3,-(sp)
        ; TM-087: KRYTYCZNY FIX! a3d_atan2_256 wymaga d0 = -dx, d1 = dz!
        move.w  d1,d0
        neg.w   d0                      ; d0 = -dx
        move.w  d3,d1                   ; d1 = dz
        jsr     a3d_atan2_256           ; d0 = target yaw (0..255)
        move.w  SLRS_YAW(a4),d4
        sub.w   d4,d0
        ext.w   d0
        cmp.w   #128,d0
        ble.s   .yw1
        sub.w   #256,d0
.yw1:   cmp.w   #-128,d0
        bge.s   .yw2
        add.w   #256,d0
.yw2:   move.w  SLRS_TURN_RATE(a4),d5
        cmp.w   #2,d0
        ble.s   .yd1
        asr.w   #3,d0
        tst.w   d0
        bne.s   .yc1
        moveq   #1,d0
.yc1:   cmp.w   d5,d0
        ble.s   .yd_ok
        move.w  d5,d0
        bra.s   .yd_ok
.yd1:   cmp.w   #-2,d0
        bge.s   .yd_z
        asr.w   #3,d0
        tst.w   d0
        bne.s   .yc2
        moveq   #-1,d0
.yc2:   neg.w   d5
        cmp.w   d5,d0
        bge.s   .yd_ok
        move.w  d5,d0
        bra.s   .yd_ok
.yd_z:  moveq   #0,d0
.yd_ok: add.w   d0,d4
        and.w   #255,d4
        move.w  d4,SLRS_YAW(a4)

        ; Plynny przechył skrzydel (LERP: roll += (target - roll) / 4)
        asl.w   #3,d0
        move.w  d0,SLRS_TGT_ROLL(a4)
        move.w  SLRS_ROLL(a4),d4
        sub.w   d4,d0
        asr.w   #2,d0
        add.w   d0,d4
        move.w  d4,SLRS_ROLL(a4)
        movem.w (sp)+,d1-d3

        ; Pitch w kierunku celu (martwa strefa +-2, max krok +-2)
        move.w  d2,d0
        asr.w   #5,d0
        cmp.w   #36,d0
        ble.s   .pt1
        moveq   #36,d0
.pt1:   cmp.w   #-36,d0
        bge.s   .pt2
        moveq   #-36,d0
.pt2:   move.w  SLRS_PITCH(a4),d4
        cmp.w   #128,d4
        ble.s   .pw_ok
        sub.w   #256,d4
.pw_ok: sub.w   d4,d0
        cmp.w   #2,d0
        ble.s   .pd1
        asr.w   #3,d0
        cmp.w   #2,d0
        ble.s   .pd_ok
        moveq   #2,d0
        bra.s   .pd_ok
.pd1:   cmp.w   #-2,d0
        bge.s   .pd_z
        asr.w   #3,d0
        cmp.w   #-2,d0
        bge.s   .pd_ok
        moveq   #-2,d0
        bra.s   .pd_ok
.pd_z:  moveq   #0,d0
.pd_ok: add.w   d0,d4
        and.w   #255,d4
        move.w  d4,SLRS_PITCH(a4)

        ; 4. Inercja predkosci liniowej wzdluz SLRS_FWD_*
        bsr.w   .sai_apply_vel

        ; 5. Ogien w fazie ATTACK_RUN scisle w przednim stozku!
        tst.b   SLRS_AI_MODE(a4)
        bne.s   .sai_nx
        moveq   #0,d0
        move.b  SLRS_PHASE(a4),d0
        and.w   #31,d0
        cmp.w   #6,d0
        bne.s   .sai_nx

        move.w  d1,d0
        move.w  d2,d1
        move.w  d3,d2
        move.w  SLRS_FWD_X(a4),d3
        move.w  SLRS_FWD_Y(a4),d4
        move.w  SLRS_FWD_Z(a4),d5
        jsr     a3d_vec3_dot
        tst.l   d0
        ble.s   .sai_nx

        movem.l d7/a3-a4,-(sp)
        move.l  a3,a4
        bsr.w   fs2_spawn_enemy_bolt
        ; TM-088: ogranicz SFX lasera AI (brak terkotu karabinu maszynowego!)
        move.w  vbl_tick+2,d0
        and.w   #31,d0
        bne.s   .no_al_sfx2
        jsr     fs2_play_laser_sfx
.no_al_sfx2:
        movem.l (sp)+,d7/a3-a4

.sai_nx:
        lea     SLRS_OBJ_SIZE(a4),a4
        lea     FS2_SHIP_SIZE(a3),a3
        dbf     d7,.sai_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts

; Pomocnicza: vel += (fwd * max_spd - vel) / 8 (bezpieczna inercja 32-bit)
.sai_apply_vel:
        move.w  SLRS_MAX_SPD(a4),d4

        move.w  SLRS_FWD_X(a4),d0
        muls.w  d4,d0                   ; docelowe vx (16.16)
        move.l  SLRS_VEL_X(a4),d1
        sub.l   d1,d0
        asr.l   #3,d0
        add.l   d0,d1
        move.l  d1,SLRS_VEL_X(a4)

        move.w  SLRS_FWD_Y(a4),d0
        muls.w  d4,d0
        move.l  SLRS_VEL_Y(a4),d1
        sub.l   d1,d0
        asr.l   #3,d0
        add.l   d0,d1
        move.l  d1,SLRS_VEL_Y(a4)

        move.w  SLRS_FWD_Z(a4),d0
        muls.w  d4,d0
        move.l  SLRS_VEL_Z(a4),d1
        sub.l   d1,d0
        asr.l   #3,d0
        add.l   d0,d1
        move.l  d1,SLRS_VEL_Z(a4)
        rts
