        section code,code
; ============================================================================
; solaris_obj.i - Cienki adapter Solaris <-> generyczny swiat Aura3D (TM-092)
;   Prawdziwe dane obiektow zyja w engine/aura3d_scene.i (a3d_ents)!
;   Zachowuje zgodnosc wsteczna z fs2_ships dla renderera/broni/HUD.
; ============================================================================

SLRS_MAX_OBJS   equ 14
SLRS_OBJ_SIZE   equ A3D_ENT_SIZE

SLRS_POS_X      equ A3D_E_POS_X
SLRS_POS_Y      equ A3D_E_POS_Y
SLRS_POS_Z      equ A3D_E_POS_Z
SLRS_VEL_X      equ A3D_E_VEL_X
SLRS_VEL_Y      equ A3D_E_VEL_Y
SLRS_VEL_Z      equ A3D_E_VEL_Z
SLRS_YAW        equ A3D_E_YAW
SLRS_PITCH      equ A3D_E_PITCH
SLRS_ROLL       equ A3D_E_ROLL
SLRS_FWD_X      equ A3D_E_FWD_X
SLRS_FWD_Y      equ A3D_E_FWD_Y
SLRS_FWD_Z      equ A3D_E_FWD_Z
SLRS_HULL       equ A3D_E_HULL
SLRS_RADIUS     equ A3D_E_RADIUS
SLRS_TYPE       equ A3D_E_TYPE
SLRS_TEAM       equ A3D_E_TEAM
SLRS_AI_MODE    equ A3D_E_AI_MODE
SLRS_AI_TIMER   equ A3D_E_AI_TIMER
SLRS_FIRE_CD    equ A3D_E_FIRE_CD
SLRS_TGT_IDX    equ A3D_E_TGT_IDX
SLRS_MAX_SPD    equ A3D_E_MAX_SPD
SLRS_TURN_RATE  equ A3D_E_TURN_RATE
SLRS_SHIELD     equ A3D_E_SHIELD
SLRS_PHASE      equ A3D_E_PHASE

solaris_objs    equ a3d_ents

; ----------------------------------------------------------------------------
; solaris_sync_from_legacy: laduje fs2_ships -> engine/aura3d_scene.i (a3d_ents)
; ----------------------------------------------------------------------------
solaris_sync_from_legacy:
        movem.l d0-d7/a0-a1,-(sp)
        jsr     a3d_scene_reset
        lea     fs2_ships,a0
        lea     a3d_ents,a1
        moveq   #SLRS_MAX_OBJS-1,d7
.sfl_lp:
        move.w  24(a0),d0               ; hull
        move.w  d0,A3D_E_HULL(a1)
        ble.w   .sfl_dead

        move.l  (a0),A3D_E_POS_X(a1)
        move.l  4(a0),A3D_E_POS_Y(a1)
        move.l  8(a0),A3D_E_POS_Z(a1)
        clr.l   A3D_E_VEL_X(a1)
        clr.l   A3D_E_VEL_Y(a1)
        clr.l   A3D_E_VEL_Z(a1)

        move.w  18(a0),A3D_E_YAW(a1)
        move.w  20(a0),A3D_E_PITCH(a1)
        move.w  22(a0),A3D_E_ROLL(a1)

        move.b  28(a0),d1               ; type
        move.b  d1,A3D_E_TYPE(a1)
        move.b  29(a0),A3D_E_TEAM(a1)
        move.b  31(a0),A3D_E_PHASE(a1)
        clr.w   A3D_E_AI_TIMER(a1)
        clr.b   A3D_E_FIRE_CD(a1)
        move.w  #-1,A3D_E_TGT_IDX(a1)
        move.w  #100,A3D_E_SHIELD(a1)

        cmp.b   #2,d1
        beq.s   .sfl_cap
        cmp.b   #3,d1
        beq.s   .sfl_cap
        cmp.b   #5,d1
        beq.s   .sfl_cap
        cmp.b   #6,d1
        beq.s   .sfl_cap
        ; Mysliwiec / bombowiec
        move.b  #A3D_ENT_F_ALIVE,A3D_E_FLAGS(a1)
        move.b  #0,A3D_E_AI_MODE(a1)
        move.w  #240,A3D_E_RADIUS(a1)
        move.w  #1,A3D_E_MASS(a1)
        move.w  #16384*14/256,A3D_E_MAX_SPD(a1)
        move.w  #3,A3D_E_TURN_RATE(a1)  ; proporcjonalny plynny skret 1..3 (nie sztywne 1!)
        bra.s   .sfl_fwd
.sfl_cap:
        ; Okret liniowy (CAPITAL -> ciezki, nieodpychalny!)
        move.b  #A3D_ENT_F_ALIVE+A3D_ENT_F_CAPITAL,A3D_E_FLAGS(a1)
        move.b  #2,A3D_E_AI_MODE(a1)
        move.w  #1550,A3D_E_RADIUS(a1)
        move.w  #100,A3D_E_MASS(a1)
        move.w  #16384*2/256,A3D_E_MAX_SPD(a1)
        move.w  #0,A3D_E_TURN_RATE(a1)
.sfl_fwd:
        move.w  A3D_E_YAW(a1),d0
        move.w  A3D_E_PITCH(a1),d1
        movem.l a0/a1,-(sp)
        jsr     a3d_rot_forward
        movem.l (sp)+,a0/a1
        move.w  d1,A3D_E_FWD_X(a1)
        move.w  d2,A3D_E_FWD_Y(a1)
        move.w  d3,A3D_E_FWD_Z(a1)
        ; Pelna predkosc poczatkowa po spawnie (VEL = FWD * MAX_SPD) -> zero stania i krecenia sie w miejscu!
        move.w  A3D_E_MAX_SPD(a1),d4
        move.w  d1,d0
        muls.w  d4,d0
        move.l  d0,A3D_E_VEL_X(a1)
        move.w  d2,d0
        muls.w  d4,d0
        move.l  d0,A3D_E_VEL_Y(a1)
        move.w  d3,d0
        muls.w  d4,d0
        move.l  d0,A3D_E_VEL_Z(a1)
        bra.s   .sfl_nx
.sfl_dead:
        clr.b   A3D_E_FLAGS(a1)
        clr.l   A3D_E_VEL_X(a1)
        clr.l   A3D_E_VEL_Y(a1)
        clr.l   A3D_E_VEL_Z(a1)
.sfl_nx:
        lea     FS2_SHIP_SIZE(a0),a0
        lea     A3D_ENT_SIZE(a1),a1
        dbf     d7,.sfl_lp
        move.b  #1,solaris_inited
        movem.l (sp)+,d0-d7/a0-a1
        rts

; ----------------------------------------------------------------------------
; solaris_sync_to_legacy: dwustronna spojnosc HP (zero statkow-widm!)
; ----------------------------------------------------------------------------
solaris_sync_to_legacy:
        movem.l d0-d2/d7/a0-a1,-(sp)
        lea     a3d_ents,a0
        lea     fs2_ships,a1
        move.l  #24000<<14,d1           ; granica X/Z taka sama jak dla gracza
        move.l  #-24000<<14,d2
        moveq   #SLRS_MAX_OBJS-1,d7
.stl_lp:
        ; Najpierw sprawdz HP w fs2_ships (tam trafia bron gracza!)
        move.w  24(a1),d0
        ble.w   .stl_dead
        tst.w   A3D_E_HULL(a0)
        ble.w   .stl_dead
        ; Utrzymuj aktualne HP rowniez w a3d_ents
        move.w  d0,A3D_E_HULL(a0)
        ; Miekkie zawracanie AI w strone centrum bitwy (|X/Z| > 18000, |Y| > 8000)
        ; oraz twarda granica sektora (X/Z: +-24000, Y: +-10000)
        move.l  #18000<<14,d0
        cmp.l   A3D_E_POS_X(a0),d0
        bge.s   .sx_s1
        sub.l   #4<<14,A3D_E_VEL_X(a0)
.sx_s1: move.l  #-18000<<14,d0
        cmp.l   A3D_E_POS_X(a0),d0
        ble.s   .sx_s2
        add.l   #4<<14,A3D_E_VEL_X(a0)
.sx_s2: move.l  #18000<<14,d0
        cmp.l   A3D_E_POS_Z(a0),d0
        bge.s   .sz_s1
        sub.l   #4<<14,A3D_E_VEL_Z(a0)
.sz_s1: move.l  #-18000<<14,d0
        cmp.l   A3D_E_POS_Z(a0),d0
        ble.s   .sz_s2
        add.l   #4<<14,A3D_E_VEL_Z(a0)
.sz_s2:
        ; Twardy bezpiecznik granicy sektora
        cmp.l   A3D_E_POS_X(a0),d1
        bge.s   .sx_hi
        move.l  d1,A3D_E_POS_X(a0)
        clr.l   A3D_E_VEL_X(a0)
.sx_hi: cmp.l   A3D_E_POS_X(a0),d2
        ble.s   .sx_lo
        move.l  d2,A3D_E_POS_X(a0)
        clr.l   A3D_E_VEL_X(a0)
.sx_lo: cmp.l   A3D_E_POS_Z(a0),d1
        bge.s   .sz_hi
        move.l  d1,A3D_E_POS_Z(a0)
        clr.l   A3D_E_VEL_Z(a0)
.sz_hi: cmp.l   A3D_E_POS_Z(a0),d2
        ble.s   .sz_lo
        move.l  d2,A3D_E_POS_Z(a0)
        clr.l   A3D_E_VEL_Z(a0)
.sz_lo: move.l  #10000<<14,d0
        cmp.l   A3D_E_POS_Y(a0),d0
        bge.s   .sy_hi
        move.l  d0,A3D_E_POS_Y(a0)
        clr.l   A3D_E_VEL_Y(a0)
.sy_hi: move.l  #-10000<<14,d0
        cmp.l   A3D_E_POS_Y(a0),d0
        ble.s   .sy_lo
        move.l  d0,A3D_E_POS_Y(a0)
        clr.l   A3D_E_VEL_Y(a0)
.sy_lo:
        move.l  A3D_E_POS_X(a0),(a1)
        move.l  A3D_E_POS_Y(a0),4(a1)
        move.l  A3D_E_POS_Z(a0),8(a1)
        move.w  A3D_E_FWD_X(a0),12(a1)
        move.w  A3D_E_FWD_Y(a0),14(a1)
        move.w  A3D_E_FWD_Z(a0),16(a1)
        move.w  A3D_E_YAW(a0),18(a1)
        move.w  A3D_E_PITCH(a0),20(a1)
        move.w  A3D_E_ROLL(a0),22(a1)
        move.b  A3D_E_PHASE(a0),31(a1)
        bra.s   .stl_nx
.stl_dead:
        clr.w   24(a1)
        clr.w   A3D_E_HULL(a0)
        clr.b   A3D_E_FLAGS(a0)
        clr.l   A3D_E_VEL_X(a0)
        clr.l   A3D_E_VEL_Y(a0)
        clr.l   A3D_E_VEL_Z(a0)
        move.w  #-1,A3D_E_TGT_IDX(a0)
.stl_nx:
        lea     A3D_ENT_SIZE(a0),a0
        lea     FS2_SHIP_SIZE(a1),a1
        dbf     d7,.stl_lp
        movem.l (sp)+,d0-d2/d7/a0-a1
        rts

        section fs2_bss,bss_p
        even
solaris_inited:   ds.b 1
        even
solaris_atk_cnt:  ds.w 1
        section code,code
