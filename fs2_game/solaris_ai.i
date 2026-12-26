        section code,code
; ============================================================================
; solaris_ai.i - Cienki adapter na generyczny silnik engine/aura3d_ai.i (TM-092)
;   1. Caly steering, uniki, przechył skrzydel i inercje liczy engine/aura3d_ai.i
;      (0% zaleznosci od kamery cam_x/y/z!).
;   2. Warstwa gry odpala tylko ogien z prawdziwych luf 3x3 fs2_ship_guns
;      dla kazdego bytu z aktywnym celem (A3D_E_TGT_IDX >= 0).
; ============================================================================

solaris_ai_step:
        movem.l d0-d7/a0-a4,-(sp)
        jsr     a3d_ai_step

        ; Warstwa broni Solaris: kazdy zywy byt z celem strzela z obracanej lufy 3x3
        lea     a3d_ents,a4
        lea     fs2_ships,a3
        moveq   #SLRS_MAX_OBJS-1,d7
.sa_lp:
        tst.w   A3D_E_HULL(a4)
        ble.w   .sa_nx
        move.w  A3D_E_TGT_IDX(a4),d0
        bmi.w   .sa_nx

        ; Czestotliwosc ognia: mysliwce co 32 kl. (w fazie ATTACK_RUN),
        ; okrety liniowe wiezyczki co 32 kl.
        moveq   #0,d1
        move.b  A3D_E_PHASE(a4),d1
        and.w   #31,d1
        btst    #1,A3D_E_FLAGS(a4)      ; CAPITAL?
        bne.s   .sa_cap
        tst.b   A3D_E_AI_MODE(a4)       ; mysliwiec strzela tylko w ATTACK_RUN
        bne.w   .sa_nx
        cmp.w   #6,d1
        bne.w   .sa_nx
        bra.s   .sa_fire
.sa_cap:
        cmp.w   #12,d1
        bne.w   .sa_nx

.sa_fire:
        ; Pobierz pozycje celu bezposrednio ze swiata a3d_ents!
        lsl.w   #6,d0
        lea     a3d_ents,a0
        adda.w  d0,a0
        tst.w   A3D_E_HULL(a0)
        ble.w   .sa_nx
        move.l  A3D_E_POS_X(a0),fs2_ai_tx
        move.l  A3D_E_POS_Y(a0),fs2_ai_ty
        move.l  A3D_E_POS_Z(a0),fs2_ai_tz

        ; TM-098: mysliwiec/bombowiec strzela TYLKO gdy cel jest w przednim stozku dziobu!
        ;   (Zero strzelania w bok i do tylu! Okrety liniowe maja wiezyczki 360 st.)
        btst    #1,A3D_E_FLAGS(a4)
        bne.s   .sa_do_fire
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
        move.w  A3D_E_FWD_X(a4),d3
        move.w  A3D_E_FWD_Y(a4),d4
        move.w  A3D_E_FWD_Z(a4),d5
        jsr     a3d_vec3_dot
        tst.l   d0
        ble.w   .sa_nx                  ; cel z boku lub z tylu -> nie strzelaj!

.sa_do_fire:

        ; Zsynchronizuj aktualna pozycje/rotacje strzelca do lustra a3 przed strzalem
        move.l  A3D_E_POS_X(a4),(a3)
        move.l  A3D_E_POS_Y(a4),4(a3)
        move.l  A3D_E_POS_Z(a4),8(a3)
        move.w  A3D_E_YAW(a4),18(a3)
        move.w  A3D_E_PITCH(a4),20(a3)
        move.w  A3D_E_ROLL(a4),22(a3)
        move.b  A3D_E_PHASE(a4),31(a3)

        movem.l d7/a3-a4,-(sp)
        move.l  a3,a4
        bsr.w   fs2_spawn_enemy_bolt
        move.w  vbl_tick+2,d0
        and.w   #31,d0
        bne.s   .sa_nosfx
        jsr     fs2_play_laser_sfx
.sa_nosfx:
        movem.l (sp)+,d7/a3-a4

.sa_nx:
        lea     A3D_ENT_SIZE(a4),a4
        lea     FS2_SHIP_SIZE(a3),a3
        dbf     d7,.sa_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts
