        section code,code
; ============================================================================
; solaris_obj.i - Nowy rejestr obiektow 3D (wzorowany na FreeSpace 2 Open)
;
; Kazdy obiekt ma 64 bajty (SLRS_OBJ_SIZE = 64, przesuniecie lsl #6 zamiast mul):
;   +0..+11  SLRS_POS_X/Y/Z   (.l) pozycja 3D w jednostkach swiata (>>14)
;   +12..+23 SLRS_VEL_X/Y/Z   (.l) predkosc 3D w jednostkach swiata (>>14/kl.)
;   +24..+29 SLRS_YAW/PITCH/ROLL (.w) orientacja 0..255
;   +30..+35 SLRS_FWD_X/Y/Z   (.w) wektor dziobu z a3d_rot_forward (-256..+256)
;   +36      SLRS_HULL        (.w) wytrzymalosc kadluba (<=0 = zniszczony)
;   +38      SLRS_RADIUS      (.w) promien kolizji sferycznej (jednostki swiata)
;   +40      SLRS_TYPE        (.b) typ statku (0..7)
;   +41      SLRS_TEAM        (.b) 0 = sojusznik, 1 = wrog
;   +42      SLRS_AI_MODE     (.b) 0=ATTACK, 1=EVADE, 2=CAPITAL
;   +43      SLRS_AI_TIMER    (.b) licznik czasu stanu AI
;   +44      SLRS_FIRE_CD     (.b) cooldown laserow
;   +45      SLRS_HIT_FLASH   (.b) blysk trafienia
;   +46      SLRS_TGT_IDX     (.w) indeks celu (0..13) lub -1 = gracz
;   +48      SLRS_MAX_SPD     (.w) docelowa predkosc (skala >>14 na kl. * 256)
;   +50      SLRS_TURN_RATE   (.w) maksymalny kat skretu na klatke (1..4)
;   +52      SLRS_TGT_ROLL    (.w) docelowy przechył skrzydel (LERP)
;   +54      SLRS_SHIELD      (.w) tarcza energetyczna
;   +56      SLRS_PHASE       (.b) unikalna faza / RNG statku
;   +57..63  pad
; ============================================================================

SLRS_MAX_OBJS   equ 14
SLRS_OBJ_SIZE   equ 64

SLRS_POS_X      equ 0
SLRS_POS_Y      equ 4
SLRS_POS_Z      equ 8
SLRS_VEL_X      equ 12
SLRS_VEL_Y      equ 16
SLRS_VEL_Z      equ 20
SLRS_YAW        equ 24
SLRS_PITCH      equ 26
SLRS_ROLL       equ 28
SLRS_FWD_X      equ 30
SLRS_FWD_Y      equ 32
SLRS_FWD_Z      equ 34
SLRS_HULL       equ 36
SLRS_RADIUS     equ 38
SLRS_TYPE       equ 40
SLRS_TEAM       equ 41
SLRS_AI_MODE    equ 42
SLRS_AI_TIMER   equ 43
SLRS_FIRE_CD    equ 44
SLRS_HIT_FLASH  equ 45
SLRS_TGT_IDX    equ 46
SLRS_MAX_SPD    equ 48
SLRS_TURN_RATE  equ 50
SLRS_TGT_ROLL   equ 52
SLRS_SHIELD     equ 54
SLRS_PHASE      equ 56

; ----------------------------------------------------------------------------
; solaris_sync_from_legacy:
;   Buduje czysty stan solaris_objs z fs2_ships (wywolywane po starcie misji).
; ----------------------------------------------------------------------------
solaris_sync_from_legacy:
        movem.l d0-d7/a0-a1,-(sp)
        lea     fs2_ships,a0
        lea     solaris_objs,a1
        moveq   #SLRS_MAX_OBJS-1,d7
.sfl_lp:
        move.w  24(a0),d0               ; hull
        move.w  d0,SLRS_HULL(a1)
        ble.w   .sfl_dead

        move.l  (a0),SLRS_POS_X(a1)
        move.l  4(a0),SLRS_POS_Y(a1)
        move.l  8(a0),SLRS_POS_Z(a1)
        clr.l   SLRS_VEL_X(a1)
        clr.l   SLRS_VEL_Y(a1)
        clr.l   SLRS_VEL_Z(a1)

        move.w  18(a0),SLRS_YAW(a1)
        move.w  20(a0),SLRS_PITCH(a1)
        move.w  22(a0),SLRS_ROLL(a1)
        clr.w   SLRS_TGT_ROLL(a1)

        move.b  28(a0),d1               ; type
        move.b  d1,SLRS_TYPE(a1)
        move.b  29(a0),SLRS_TEAM(a1)
        move.b  31(a0),SLRS_PHASE(a1)
        clr.b   SLRS_AI_TIMER(a1)
        clr.b   SLRS_FIRE_CD(a1)
        clr.b   SLRS_HIT_FLASH(a1)
        move.w  #-1,SLRS_TGT_IDX(a1)
        move.w  #100,SLRS_SHIELD(a1)

        ; Ustal promien kolizji, max predkosc i zwrotnosc jak w Solaris .tbl
        cmp.b   #2,d1
        beq.s   .sfl_cap
        cmp.b   #3,d1
        beq.s   .sfl_cap
        cmp.b   #5,d1
        beq.s   .sfl_cap
        cmp.b   #6,d1
        beq.s   .sfl_cap
        ; Mysliwiec / bombowiec (skala TM-067: rad=260..310)
        move.b  #0,SLRS_AI_MODE(a1)     ; ATTACK_RUN
        move.w  #240,SLRS_RADIUS(a1)    ; zwrotna sfera mysliwca
        move.w  #16384*8/256,SLRS_MAX_SPD(a1) ; 8.0 jedn./kl.
        move.w  #2,SLRS_TURN_RATE(a1)   ; plynny max 2 kroki/kl.
        bra.s   .sfl_fwd
.sfl_cap:
        ; Okret liniowy (skala TM-067: fregata/korweta/lotniskowiec 1550..2400!)
        move.b  #2,SLRS_AI_MODE(a1)     ; CAPITAL
        move.w  #1550,SLRS_RADIUS(a1)   ; potezna sfera okretu liniowego
        move.w  #16384*1/256,SLRS_MAX_SPD(a1) ; 1.0 jedn./kl.
        move.w  #0,SLRS_TURN_RATE(a1)
.sfl_fwd:
        move.w  SLRS_YAW(a1),d0
        move.w  SLRS_PITCH(a1),d1
        movem.l a0/a1,-(sp)
        jsr     a3d_rot_forward
        movem.l (sp)+,a0/a1
        move.w  d1,SLRS_FWD_X(a1)
        move.w  d2,SLRS_FWD_Y(a1)
        move.w  d3,SLRS_FWD_Z(a1)
        bra.s   .sfl_nx
.sfl_dead:
        clr.l   SLRS_VEL_X(a1)
        clr.l   SLRS_VEL_Y(a1)
        clr.l   SLRS_VEL_Z(a1)
.sfl_nx:
        lea     FS2_SHIP_SIZE(a0),a0
        lea     SLRS_OBJ_SIZE(a1),a1
        dbf     d7,.sfl_lp
        move.b  #1,solaris_inited
        movem.l (sp)+,d0-d7/a0-a1
        rts

; ----------------------------------------------------------------------------
; solaris_sync_to_legacy:
;   Lustrzane przepisanie stanu solaris_objs -> fs2_ships (dla HUD/radaru/broni)
;   oraz odczyt ewentualnych obrazen zadanych przez bron gracza.
; ----------------------------------------------------------------------------
solaris_sync_to_legacy:
        movem.l d0-d1/d7/a0-a1,-(sp)
        lea     solaris_objs,a1
        lea     fs2_ships,a0
        moveq   #SLRS_MAX_OBJS-1,d7
.stl_lp:
        move.w  24(a0),d0               ; aktualny hull (mogl spasc po strzale!)
        move.w  d0,SLRS_HULL(a1)
        ble.s   .stl_nx

        move.l  SLRS_POS_X(a1),(a0)
        move.l  SLRS_POS_Y(a1),4(a0)
        move.l  SLRS_POS_Z(a1),8(a0)

        ; Przelicz vel (16.16) na legacy >>12
        move.l  SLRS_VEL_X(a1),d0
        asr.l   #8,d0
        asr.l   #4,d0
        move.w  d0,12(a0)
        move.l  SLRS_VEL_Y(a1),d0
        asr.l   #8,d0
        asr.l   #4,d0
        move.w  d0,14(a0)
        move.l  SLRS_VEL_Z(a1),d0
        asr.l   #8,d0
        asr.l   #4,d0
        move.w  d0,16(a0)

        move.w  SLRS_YAW(a1),18(a0)
        move.w  SLRS_PITCH(a1),20(a0)
        move.w  SLRS_ROLL(a1),22(a0)
.stl_nx:
        lea     FS2_SHIP_SIZE(a0),a0
        lea     SLRS_OBJ_SIZE(a1),a1
        dbf     d7,.stl_lp
        movem.l (sp)+,d0-d1/d7/a0-a1
        rts

        section fs2_bss,bss_p
        even
solaris_objs:       ds.b SLRS_MAX_OBJS*SLRS_OBJ_SIZE
solaris_inited:     ds.b 1
solaris_atk_cnt:    ds.w 1
        even
        section code,code
