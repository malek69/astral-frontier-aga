        section code,code
; ============================================================================
; aura3d_scene.i - Generyczny rejestr bytow 3D swiata (Aura3D Engine)
;
; ZASADA ARCHITEKTURY:
;   - 0% zaleznosci od gry (zadnych fs2_*, zadnych solaris_*)
;   - 0% zaleznosci od kamery (zadnych cam_x/y/z!)
;   - Gracz jest zwyklym bytem (flaga A3D_ENT_F_PLAYER), a nie srodkiem swiata!
;
; Struktura bytu (A3D_ENT_SIZE = 64 bajty, przesuniecie lsl #6):
;   +0..+11  A3D_E_POS_X/Y/Z   (.l) pozycja 3D w swiecie (skala << 14)
;   +12..+23 A3D_E_VEL_X/Y/Z   (.l) predkosc 3D (skala << 14 / klatke)
;   +24..+29 A3D_E_YAW/PITCH/ROLL (.w) orientacja 0..255
;   +30..+35 A3D_E_FWD_X/Y/Z   (.w) wektor nosa (-256..+256)
;   +36      A3D_E_HULL        (.w) wytrzymalosc (<=0 = zniszczony)
;   +38      A3D_E_RADIUS      (.w) promien kolizji (jedn. swiata)
;   +40      A3D_E_MASS        (.w) masa (1=mysliwiec, 100=okret liniowy)
;   +42      A3D_E_TYPE        (.b) typ modelu
;   +43      A3D_E_TEAM        (.b) druzyna / frakcja
;   +44      A3D_E_FLAGS       (.b) flagi bitowe (ALIVE/CAPITAL/PLAYER)
;   +45      A3D_E_AI_MODE     (.b) stan AI
;   +46      A3D_E_AI_TIMER    (.w) licznik stanu
;   +48      A3D_E_MAX_SPD     (.w) docelowa predkosc (skala << 14 / 256)
;   +50      A3D_E_TURN_RATE   (.w) max zwrot na klatke
;   +52      A3D_E_TGT_IDX     (.w) indeks celu (-1 = brak)
;   +54      A3D_E_SHIELD      (.w) tarcza
;   +56      A3D_E_PHASE       (.b) faza / RNG
;   +57      A3D_E_FIRE_CD     (.b) cooldown broni
;   +58..63  pad
; ============================================================================

A3D_MAX_ENTS    equ 16
A3D_ENT_SIZE    equ 64

A3D_E_POS_X     equ 0
A3D_E_POS_Y     equ 4
A3D_E_POS_Z     equ 8
A3D_E_VEL_X     equ 12
A3D_E_VEL_Y     equ 16
A3D_E_VEL_Z     equ 20
A3D_E_YAW       equ 24
A3D_E_PITCH     equ 26
A3D_E_ROLL      equ 28
A3D_E_FWD_X     equ 30
A3D_E_FWD_Y     equ 32
A3D_E_FWD_Z     equ 34
A3D_E_HULL      equ 36
A3D_E_RADIUS    equ 38
A3D_E_MASS      equ 40
A3D_E_TYPE      equ 42
A3D_E_TEAM      equ 43
A3D_E_FLAGS     equ 44
A3D_E_AI_MODE   equ 45
A3D_E_AI_TIMER  equ 46
A3D_E_MAX_SPD   equ 48
A3D_E_TURN_RATE equ 50
A3D_E_TGT_IDX   equ 52
A3D_E_SHIELD    equ 54
A3D_E_PHASE     equ 56
A3D_E_FIRE_CD   equ 57

A3D_ENT_F_ALIVE   equ 1
A3D_ENT_F_CAPITAL equ 2
A3D_ENT_F_PLAYER  equ 4

; ----------------------------------------------------------------------------
; a3d_scene_reset: czysci caly swiat 3D (wszystkie 16 slotow bytow)
; ----------------------------------------------------------------------------
a3d_scene_reset:
        movem.l d0/a0,-(sp)
        lea     a3d_ents,a0
        move.w  #(A3D_MAX_ENTS*A3D_ENT_SIZE/4)-1,d0
.asr_c: clr.l   (a0)+
        dbf     d0,.asr_c
        clr.w   a3d_ent_count
        movem.l (sp)+,d0/a0
        rts

; ----------------------------------------------------------------------------
; a3d_scene_local_to_world:
;   Przekształca lokalny punkt modelu (np. lufa gun_x/y/z, szyba eye_x/y/z,
;   wylot silnika) PELNA macierza 3x3 obiektu do wspolrzednych swiata!
; Input:
;   a0 = wskaznik na byt w a3d_ents
;   d0.w = local_x, d1.w = local_y, d2.w = local_z
; Output:
;   d0.l = world_x (<< 14), d1.l = world_y (<< 14), d2.l = world_z (<< 14)
; ----------------------------------------------------------------------------
a3d_scene_local_to_world:
        movem.l d3-d6/a1,-(sp)
        move.w  d0,d4                   ; lx
        move.w  d1,d5                   ; ly
        move.w  d2,d6                   ; lz

        ; Zbuduj pelna macierz rotacji obiektu bez wplywu kamery!
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  A3D_E_YAW(a0),d0
        move.w  A3D_E_PITCH(a0),d1
        move.w  A3D_E_ROLL(a0),d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        lea     rot_m00,a1
        ; wx = (lx*r00 + ly*r01 + lz*r02) >> 8
        move.w  d4,d0
        muls.w  (a1),d0
        move.w  d5,d3
        muls.w  2(a1),d3
        add.l   d3,d0
        move.w  d6,d3
        muls.w  4(a1),d3
        add.l   d3,d0
        asr.l   #8,d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   A3D_E_POS_X(a0),d0

        ; wy = (lx*r10 + ly*r11 + lz*r12) >> 8
        move.w  d4,d1
        muls.w  6(a1),d1
        move.w  d5,d3
        muls.w  8(a1),d3
        add.l   d3,d1
        move.w  d6,d3
        muls.w  10(a1),d3
        add.l   d3,d1
        asr.l   #8,d1
        asl.l   #8,d1
        asl.l   #6,d1
        add.l   A3D_E_POS_Y(a0),d1

        ; wz = (lx*r20 + ly*r21 + lz*r22) >> 8
        move.w  d4,d2
        muls.w  12(a1),d2
        move.w  d5,d3
        muls.w  14(a1),d3
        add.l   d3,d2
        move.w  d6,d3
        muls.w  16(a1),d3
        add.l   d3,d2
        asr.l   #8,d2
        asl.l   #8,d2
        asl.l   #6,d2
        add.l   A3D_E_POS_Z(a0),d2

        movem.l (sp)+,d3-d6/a1
        rts

A3D_VIEW_FULL       equ 0               ; pelne okno 640x480 (Y = 0..479)
A3D_VIEW_LETTERBOX  equ 1               ; kino 2.35:1 (Y = 44..395)
A3D_VIEW_HUD        equ 2               ; widescreen 16:9 lot / techdemo (Y = 56..415)
A3D_VIEW_BRIEF      equ 3               ; podglad 3D w odprawie (Y = 70..265)

; ----------------------------------------------------------------------------
; a3d_scene_set_viewport: jedno miejsce zarzadzania oknem sceny dla WSZYSTKICH
;   warstw (3D, Z-Buffer, tlo, gwiazdy, lasery, czasteczki i wektory N-gon!)
; Wejscie: d0.w = A3D_VIEW_*
; ----------------------------------------------------------------------------
a3d_scene_set_viewport:
        move.w  d0,a3d_view_mode
        cmp.w   #A3D_VIEW_HUD,d0
        beq.s   .sv_hud
        cmp.w   #A3D_VIEW_LETTERBOX,d0
        beq.s   .sv_lb
        cmp.w   #A3D_VIEW_BRIEF,d0
        beq.s   .sv_br
        clr.w   a3d_clip_xmin
        move.w  #639,a3d_clip_xmax
        clr.w   a3d_clip_ymin
        move.w  #479,a3d_clip_ymax
        rts
.sv_hud:move.w  a3d_win_scale,d0
        and.w   #3,d0
        move.w  d0,d1
        mulu.w  #48,d1                  ; X: 0, 48, 96, 144 (szer: 640, 544, 448, 352)
        move.w  d1,a3d_clip_xmin
        move.w  #639,d2
        sub.w   d1,d2
        move.w  d2,a3d_clip_xmax
        mulu.w  #28,d0                  ; Y: 0=56..415, 1=84..387, 2=112..359, 3=140..331
        moveq   #56,d1
        add.w   d0,d1
        move.w  d1,a3d_clip_ymin
        move.w  #415,d1
        sub.w   d0,d1
        move.w  d1,a3d_clip_ymax
        rts
.sv_lb: clr.w   a3d_clip_xmin
        move.w  #639,a3d_clip_xmax
        move.w  #44,a3d_clip_ymin
        move.w  #395,a3d_clip_ymax
        rts
.sv_br: clr.w   a3d_clip_xmin
        move.w  #639,a3d_clip_xmax
        move.w  #70,a3d_clip_ymin
        move.w  #265,a3d_clip_ymax
        rts

        section aura_bss,data_p
        even
a3d_ents:       ds.b A3D_MAX_ENTS*A3D_ENT_SIZE
a3d_ent_count:  ds.w 1
a3d_view_mode:  ds.w 1
a3d_win_scale:  ds.w 1                  ; 0..3: Doom/Wolfenstein rozmiar okna 3D (+/-)
a3d_clip_xmin:  ds.w 1
a3d_clip_xmax:  ds.w 1
        section code,code
