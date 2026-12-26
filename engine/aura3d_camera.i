        section code,code
; ============================================================================
; aura3d_camera.i - Niezalezny modul wolnej kamery 3D (Aura3D Engine)
;
; ZASADA ARCHITEKTURY:
;   - Kamera jest wylacznie OBSERWATOREM swiata a3d_ents!
;   - NIGDY nie modyfikuje pozycji ani predkosci zadnego bytu.
;   - Wspiera dowolne ujecie:
;       * a3d_cam_look_at_pos  - patrzy na dowolny punkt swiata (Ry=0)
;       * a3d_cam_follow_entity - plynnie sledzi dowolny byt z a3d_ents
; ============================================================================

; ----------------------------------------------------------------------------
; a3d_cam_look_at_pos:
;   Ustawia kamere w (d0.l, d1.l, d2.l) i kieruje na (d3.l, d4.l, d5.l)
;   (wszystkie wspolrzedne w skali swiata << 14).
; ----------------------------------------------------------------------------
a3d_cam_look_at_pos:
        movem.l d0-d5,-(sp)
        move.l  d0,cam_x
        move.l  d1,cam_y
        move.l  d2,cam_z

        sub.l   d0,d3                   ; dx = tx - ex
        asr.l   #8,d3
        asr.l   #6,d3
        sub.l   d1,d4                   ; dy = ty - ey
        asr.l   #8,d4
        asr.l   #6,d4
        sub.l   d2,d5                   ; dz = tz - ez
        asr.l   #8,d5
        asr.l   #6,d5

        move.w  d3,d0
        move.w  d4,d1
        move.w  d5,d2
        jsr     aura3d_camera_lookat
        clr.w   cam_ox
        clr.w   cam_oy
        clr.w   cam_oz
        movem.l (sp)+,d0-d5
        rts

; ----------------------------------------------------------------------------
; a3d_cam_follow_entity:
;   Umieszcza kamere za i nad dowolnym bytem swiata (a0 -> byt w a3d_ents)
; Input:
;   a0   = wskaznik na byt
;   d0.w = dystans za rufa (np. 900)
;   d1.w = wysokosc nad bytem (np. 220)
; ----------------------------------------------------------------------------
a3d_cam_follow_entity:
        movem.l d0-d7,-(sp)
        move.w  d0,d6                   ; d6 = dist
        move.w  d1,d7                   ; d7 = up

        ; Pozycja celu (d3=tx, d4=ty, d5=tz)
        move.l  A3D_E_POS_X(a0),d3
        move.l  A3D_E_POS_Y(a0),d4
        move.l  A3D_E_POS_Z(a0),d5

        ; ex = tx - fwd_x * dist
        move.w  A3D_E_FWD_X(a0),d0
        muls.w  d6,d0
        asl.l   #6,d0                   ; << 14 / 256
        neg.l   d0
        add.l   d3,d0

        ; ey = ty + up
        move.w  d7,d1
        ext.l   d1
        asl.l   #8,d1
        asl.l   #6,d1
        add.l   d4,d1

        ; ez = tz - fwd_z * dist
        move.w  A3D_E_FWD_Z(a0),d2
        muls.w  d6,d2
        asl.l   #6,d2
        neg.l   d2
        add.l   d5,d2

        bsr.w   a3d_cam_look_at_pos
        movem.l (sp)+,d0-d7
        rts
