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

        ; Okret liniowy (CAPITAL): ciezki, niewzruszony kurs (zero krecenia sie jak karuzela!)
        btst    #1,A3D_E_FLAGS(a4)
        beq.s   .aa_fgt
        clr.w   A3D_E_PITCH(a4)
        clr.w   A3D_E_ROLL(a4)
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
        ; Wagi priorytetow celow (0% narzutu na FPS, realizm rol bitewnych!):
        ;   * Bombowiec (type=4): CAPITAL ma 4x wyzszy priorytet (lsr #2)
        ;   * Mysliwiec (inne):   wrogi bombowiec 4x (lsr #2), mysliwiec 2x (lsr #1),
        ;                         CAPITAL cel ostateczny (ochrona krazownikow + dogfight!)
        cmp.b   #4,A3D_E_TYPE(a4)
        bne.s   .aa_p_fgt
        btst    #1,A3D_E_FLAGS(a0)      ; kandydat CAPITAL?
        beq.s   .aa_p_ok
        lsr.l   #2,d0
        bra.s   .aa_p_ok
.aa_p_fgt:
        cmp.b   #4,A3D_E_TYPE(a0)       ; kandydat bombowiec?
        bne.s   .aa_p_nf
        lsr.l   #2,d0
        bra.s   .aa_p_ok
.aa_p_nf:
        btst    #1,A3D_E_FLAGS(a0)      ; kandydat mysliwiec (nie CAPITAL)?
        bne.s   .aa_p_ok
        lsr.l   #1,d0
.aa_p_ok:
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
        ; Mniejszy prog (1300) i krotszy luk (65 kl.) -> dluzszy nalot z ogniem!
        tst.b   A3D_E_AI_MODE(a4)
        bne.s   .aa_evade
        cmp.l   #1300,d5
        bge.s   .aa_spread
        move.b  #1,A3D_E_AI_MODE(a4)
        move.w  #65,A3D_E_AI_TIMER(a4)
        bra.s   .aa_evade
.aa_spread:
        ; Rozproszenie formacji TYLKO na dystansie >= 1300 (na podejsciu celuje czysto w cel!)
        btst    #0,d7
        beq.s   .aa_sp_a
        add.w   #280,d2
        bra.s   .aa_sp_b
.aa_sp_a:
        sub.w   #280,d2
.aa_sp_b:
        btst    #1,d7
        beq.s   .aa_sp_c
        add.w   #260,d1
        bra.s   .aa_steer
.aa_sp_c:
        sub.w   #260,d1
        bra.s   .aa_steer

.aa_evade:
        tst.w   A3D_E_AI_TIMER(a4)
        beq.s   .aa_ev_end
        subq.w  #1,A3D_E_AI_TIMER(a4)
        ; Lagodne odejscie lukiem w bok (45 st. zamiast nagłego skoku o 90 st.!)
        move.w  d1,d0
        asr.w   #1,d0
        move.w  d3,d4
        asr.w   #1,d4
        btst    #0,d7
        beq.s   .aa_ev_l
        sub.w   d4,d1
        add.w   d0,d3
        add.w   #320,d2
        bra.s   .aa_steer
.aa_ev_l:
        add.w   d4,d1
        sub.w   d0,d3
        sub.w   #320,d2
        bra.s   .aa_steer
.aa_ev_end:
        clr.b   A3D_E_AI_MODE(a4)

.aa_steer:
        ; Prawdziwe odpychanie od bliskich mysliwcow/bombowcow (boids separation -> ZERO kupy!)
        movem.l d4-d6/a0,-(sp)
        lea     a3d_ents,a0
        moveq   #A3D_MAX_ENTS-1,d6
.aa_sep_lp:
        cmpa.l  a0,a4
        beq.s   .aa_sep_nx
        tst.w   A3D_E_HULL(a0)
        ble.s   .aa_sep_nx
        btst    #1,A3D_E_FLAGS(a0)      ; ignoruj CAPITAL (maja wlasne kolizje)
        bne.s   .aa_sep_nx
        move.l  A3D_E_POS_X(a4),d4
        sub.l   A3D_E_POS_X(a0),d4
        asr.l   #8,d4
        asr.l   #6,d4                   ; dx = ja - sasiad
        move.w  d4,d0
        bpl.s   .asx_p
        neg.w   d0
.asx_p: cmp.w   #950,d0
        bge.s   .aa_sep_nx
        move.l  A3D_E_POS_Z(a4),d5
        sub.l   A3D_E_POS_Z(a0),d5
        asr.l   #8,d5
        asr.l   #6,d5                   ; dz = ja - sasiad
        move.w  d5,d0
        bpl.s   .asz_p
        neg.w   d0
.asz_p: cmp.w   #950,d0
        bge.s   .aa_sep_nx
        ; Za blisko! Odegnij wektor lotu w bok od sasiada (dx/dz * 2)
        add.w   d4,d4
        add.w   d4,d1
        add.w   d5,d5
        add.w   d5,d3
        move.l  A3D_E_POS_Y(a4),d4
        sub.l   A3D_E_POS_Y(a0),d4
        asr.l   #8,d4
        asr.l   #6,d4
        add.w   d4,d2
.aa_sep_nx:
        lea     A3D_ENT_SIZE(a0),a0
        dbf     d6,.aa_sep_lp
        movem.l (sp)+,d4-d6/a0

        ; target yaw = a3d_atan2_256(d1=dx, d3=dz) - bez nadpisywania d1!
        movem.w d1-d3,-(sp)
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
        ; Plynne filmowe luki: zachowaj ciagly blad kursu d6 = yaw_err dla analogowego bank-to-turn!
        move.w  d0,d6                   ; d6 = ciagly blad kursu (-128..+128)
        move.w  A3D_E_TURN_RATE(a4),d5
        cmp.w   #4,d0
        ble.s   .aa_ym
        asr.w   #5,d0
        cmp.w   #1,d0
        bge.s   .aa_y1c
        moveq   #1,d0
.aa_y1c:cmp.w   d5,d0
        ble.s   .aa_yok
        move.w  d5,d0
        bra.s   .aa_yok
.aa_ym: cmp.w   #-4,d0
        bge.s   .aa_yz
        asr.w   #5,d0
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

        ; Ciagly, analogowy przechył bank-to-turn prosto z yaw_err (zero schodkow +-17!)
        move.w  d6,d4
        neg.w   d4
        cmp.w   #48,d4
        ble.s   .aa_r1
        moveq   #48,d4
.aa_r1: cmp.w   #-48,d4
        bge.s   .aa_r2
        moveq   #-48,d4
.aa_r2: move.w  A3D_E_ROLL(a4),d5
        cmp.w   #128,d5
        ble.s   .aa_rw
        sub.w   #256,d5
.aa_rw: sub.w   d5,d4
        beq.s   .aa_r_st
        asr.w   #3,d4
        bne.s   .aa_r_add
        move.w  d6,d4
        neg.w   d4
        cmp.w   d5,d4
        bgt.s   .aa_r_p1
        moveq   #-1,d4
        bra.s   .aa_r_add
.aa_r_p1:moveq  #1,d4
.aa_r_add:
        add.w   d4,d5
.aa_r_st:
        and.w   #255,d5
        move.w  d5,A3D_E_ROLL(a4)
        movem.w (sp)+,d1-d3

        ; Pitch w kierunku celu (szersza martwa strefa +-4 -> zero podskakiwania gora/dol!)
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
        cmp.w   #4,d0
        ble.s   .aa_pm
        moveq   #1,d0
        bra.s   .aa_pok
.aa_pm: cmp.w   #-4,d0
        bge.s   .aa_pz
        moveq   #-1,d0
        bra.s   .aa_pok
.aa_pz: moveq   #0,d0
.aa_pok:add.w   d0,d4
        and.w   #255,d4
        move.w  d4,A3D_E_PITCH(a4)

.aa_cruising:
        ; Bezpiecznik areny: jesli mysliwiec wyleci poza +-9500, zawroc go w strone centrum bitwy!
        move.l  A3D_E_POS_X(a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        cmp.w   #9500,d0
        bgt.s   .aa_leash
        cmp.w   #-9500,d0
        blt.s   .aa_leash
        move.l  A3D_E_POS_Z(a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        cmp.w   #14500,d0
        bgt.s   .aa_leash
        cmp.w   #-3500,d0
        bge.s   .aa_vel_go
.aa_leash:
        clr.b   A3D_E_AI_MODE(a4)
        move.w  #10,A3D_E_AI_TIMER(a4)
        move.l  A3D_E_VEL_X(a4),d0
        asr.l   #1,d0
        neg.l   d0
        move.l  d0,A3D_E_VEL_X(a4)
        move.l  A3D_E_VEL_Z(a4),d0
        asr.l   #1,d0
        neg.l   d0
        move.l  d0,A3D_E_VEL_Z(a4)
.aa_vel_go:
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
