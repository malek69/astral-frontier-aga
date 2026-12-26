        section code,code
; ============================================================================
; aura3d_ai.i - Generyczny modul AI steering/dogfight 3D (Aura3D Engine)
;
; ZASADA ARCHITEKTURY:
;   - 0% zaleznosci od gry (zadnych fs2_*, zadnych solaris_*)
;   - 0% zaleznosci od kamery (zadnych cam_x/y/z!)
;   - Kazdy byt szuka najblizszego wrogiego bytu W SWIECIE a3d_ents.
;   - Sterowanie: a3d_atan2_256(-dx, dz), plynny LERP roll, martwe strefy,
;     inercja predkosci 32-bit, plynne ATTACK_RUN <-> EVADE.
; ============================================================================

a3d_ai_step:
        movem.l d0-d7/a0-a4,-(sp)
        lea     a3d_ents,a4
        moveq   #A3D_MAX_ENTS-1,d7
.aa_lp:
        tst.w   A3D_E_HULL(a4)
        ble.w   .aa_nx
        addq.b  #1,A3D_E_PHASE(a4)

        ; Okret liniowy (CAPITAL): spokojne, dostojne krazenie po duzej orbicie
        btst    #1,A3D_E_FLAGS(a4)
        beq.s   .aa_fgt
        clr.w   A3D_E_PITCH(a4)
        clr.w   A3D_E_ROLL(a4)
        move.b  A3D_E_PHASE(a4),d0
        and.b   #15,d0
        bne.s   .aa_cap_mv
        addq.w  #1,A3D_E_YAW(a4)
        and.w   #255,A3D_E_YAW(a4)
.aa_cap_mv:
        bsr.w   .aa_apply_vel
        bra.w   .aa_nx

.aa_fgt:
        ; Znajdz najblizszy zywy byt przeciwnej druzyny w calym swiecie a3d_ents
        move.l  #$7fffffff,d5           ; min dist
        moveq   #-1,d4                  ; best idx
        lea     a3d_ents,a0
        moveq   #A3D_MAX_ENTS-1,d6
.aa_sc:
        cmpa.l  a0,a4
        beq.s   .aa_snx
        tst.w   A3D_E_HULL(a0)
        ble.s   .aa_snx
        move.b  A3D_E_TEAM(a4),d0
        cmp.b   A3D_E_TEAM(a0),d0
        beq.s   .aa_snx

        move.l  A3D_E_POS_X(a0),d0
        sub.l   A3D_E_POS_X(a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  A3D_E_POS_Y(a0),d1
        sub.l   A3D_E_POS_Y(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  A3D_E_POS_Z(a0),d2
        sub.l   A3D_E_POS_Z(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        jsr     a3d_approx_dist3
        ext.l   d0
        cmp.l   d5,d0
        bge.s   .aa_snx
        move.l  d0,d5
        move.w  #A3D_MAX_ENTS-1,d4
        sub.w   d6,d4
.aa_snx:
        lea     A3D_ENT_SIZE(a0),a0
        dbf     d6,.aa_sc

        move.w  d4,A3D_E_TGT_IDX(a4)
        bmi.w   .aa_cruising            ; brak wrogow -> spokojny lot prosto

        ; Pobierz wektor do wybranego celu
        lsl.w   #6,d4
        lea     a3d_ents,a0
        adda.w  d4,a0
        move.l  A3D_E_POS_X(a0),d1
        sub.l   A3D_E_POS_X(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  A3D_E_POS_Y(a0),d2
        sub.l   A3D_E_POS_Y(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        move.l  A3D_E_POS_Z(a0),d3
        sub.l   A3D_E_POS_Z(a4),d3
        asr.l   #8,d3
        asr.l   #6,d3

        ; Przelaczanie stanow: ATTACK_RUN (0) <-> EVADE (1)
        tst.b   A3D_E_AI_MODE(a4)
        bne.s   .aa_evade
        cmp.l   #2200,d5
        bge.s   .aa_steer
        move.b  #1,A3D_E_AI_MODE(a4)
        move.w  #85,A3D_E_AI_TIMER(a4)

.aa_evade:
        tst.w   A3D_E_AI_TIMER(a4)
        beq.s   .aa_ev_end
        subq.w  #1,A3D_E_AI_TIMER(a4)
        ; Szerokie odejscie lukiem w bok (wektor prostopadly, bez baczka w miejscu!)
        move.w  d1,d0
        move.w  d3,d1
        neg.w   d1
        move.w  d0,d3
        btst    #0,d7
        beq.s   .aa_ev_l
        neg.w   d1
        neg.w   d3
        add.w   #480,d2
        bra.s   .aa_steer
.aa_ev_l:
        sub.w   #480,d2
        bra.s   .aa_steer
.aa_ev_end:
        clr.b   A3D_E_AI_MODE(a4)

.aa_steer:
        ; target yaw = a3d_atan2_256(-dx, dz)
        movem.w d1-d3,-(sp)
        move.w  d1,d0
        neg.w   d0
        move.w  d3,d1
        jsr     a3d_atan2_256
        move.w  A3D_E_YAW(a4),d4
        sub.w   d4,d0
        ext.w   d0
        cmp.w   #128,d0
        ble.s   .aa_y1
        sub.w   #256,d0
.aa_y1: cmp.w   #-128,d0
        bge.s   .aa_y2
        add.w   #256,d0
.aa_y2:
        ; TM-097: lagodniejsza krzywa skretu (asr #4) -> gladkie filmowe luki mysliwcow!
        move.w  A3D_E_TURN_RATE(a4),d5
        cmp.w   #2,d0
        ble.s   .aa_ym
        asr.w   #4,d0
        cmp.w   #1,d0
        bge.s   .aa_y1c
        moveq   #1,d0
.aa_y1c:cmp.w   d5,d0
        ble.s   .aa_yok
        move.w  d5,d0
        bra.s   .aa_yok
.aa_ym: cmp.w   #-2,d0
        bge.s   .aa_yz
        asr.w   #4,d0
        cmp.w   #-1,d0
        ble.s   .aa_y2c
        moveq   #-1,d0
.aa_y2c:neg.w   d5
        cmp.w   d5,d0
        bge.s   .aa_yok
        move.w  d5,d0
        bra.s   .aa_yok
.aa_yz: moveq   #0,d0
.aa_yok:
        add.w   d0,d4
        and.w   #255,d4
        move.w  d4,A3D_E_YAW(a4)

        ; Naturalny przechył skrzydel (roll) przy skrecie (LERP /4)
        move.w  d0,d4
        asl.w   #3,d4
        neg.w   d4
        move.w  A3D_E_ROLL(a4),d5
        sub.w   d5,d4
        asr.w   #2,d4
        add.w   d4,d5
        move.w  d5,A3D_E_ROLL(a4)
        movem.w (sp)+,d1-d3

        ; Pitch w kierunku celu
        move.w  d2,d0
        asr.w   #5,d0
        cmp.w   #32,d0
        ble.s   .aa_p1
        moveq   #32,d0
.aa_p1: cmp.w   #-32,d0
        bge.s   .aa_p2
        moveq   #-32,d0
.aa_p2: move.w  A3D_E_PITCH(a4),d4
        cmp.w   #128,d4
        ble.s   .aa_pw
        sub.w   #256,d4
.aa_pw: sub.w   d4,d0
        cmp.w   #2,d0
        ble.s   .aa_pm
        moveq   #1,d0
        bra.s   .aa_pok
.aa_pm: cmp.w   #-2,d0
        bge.s   .aa_pz
        moveq   #-1,d0
        bra.s   .aa_pok
.aa_pz: moveq   #0,d0
.aa_pok:add.w   d0,d4
        and.w   #255,d4
        move.w  d4,A3D_E_PITCH(a4)

.aa_cruising:
        bsr.s   .aa_apply_vel
.aa_nx:
        lea     A3D_ENT_SIZE(a4),a4
        dbf     d7,.aa_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts

.aa_apply_vel:
        ; Prawdziwa bezwladnosc silnikow w kosmosie (asr #5 -> plynny drift po luku!)
        move.w  A3D_E_MAX_SPD(a4),d4
        move.w  A3D_E_FWD_X(a4),d0
        muls.w  d4,d0
        move.l  A3D_E_VEL_X(a4),d1
        sub.l   d1,d0
        asr.l   #5,d0
        add.l   d0,d1
        move.l  d1,A3D_E_VEL_X(a4)

        move.w  A3D_E_FWD_Y(a4),d0
        muls.w  d4,d0
        move.l  A3D_E_VEL_Y(a4),d1
        sub.l   d1,d0
        asr.l   #5,d0
        add.l   d0,d1
        move.l  d1,A3D_E_VEL_Y(a4)

        move.w  A3D_E_FWD_Z(a4),d0
        muls.w  d4,d0
        move.l  A3D_E_VEL_Z(a4),d1
        sub.l   d1,d0
        asr.l   #5,d0
        add.l   d0,d1
        move.l  d1,A3D_E_VEL_Z(a4)
        rts
