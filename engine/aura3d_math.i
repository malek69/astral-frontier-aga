        section code,code
; ============================================================================
; aura3d_math.i - Modul Matematyki 3D i Rzutowania Perspektywicznego (640x480)
; ============================================================================
build_rot_matrix_3d:
    movem.l d0-d7/a0,-(sp)
    add.w   user_yaw,d0
    add.w   user_pitch,d1
    lea     sin_tab,a0

    and.w   #$ff,d0
    move.w  (a0,d0.w*2),d3          ; sy = sin(yaw)
    add.w   #64,d0
    and.w   #$ff,d0
    move.w  (a0,d0.w*2),d4          ; cy = cos(yaw)

    and.w   #$ff,d1
    move.w  (a0,d1.w*2),d5          ; sx = sin(pitch)
    add.w   #64,d1
    and.w   #$ff,d1
    move.w  (a0,d1.w*2),d6          ; cx = cos(pitch)

    and.w   #$ff,d2
    move.w  (a0,d2.w*2),d7          ; sz = sin(roll)
    add.w   #64,d2
    and.w   #$ff,d2
    move.w  (a0,d2.w*2),d2          ; cz = cos(roll)

    ; m00 = cy*cz + sy*sx*sz
    move.w  d4,d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d3,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d7,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,rot_m00

    ; m01 = cx*sz
    move.w  d6,d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d0,rot_m01

    ; m02 = -sy*cz + cy*sx*sz
    move.w  d3,d0
    neg.w   d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d4,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d7,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,rot_m02

    ; m10 = -cy*sz + sy*sx*cz
    move.w  d4,d0
    neg.w   d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d3,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d2,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,rot_m10

    ; m11 = cx*cz
    move.w  d6,d0
    muls.w  d2,d0
    asr.l   #8,d0
    move.w  d0,rot_m11

    ; m12 = sy*sz + cy*sx*cz
    move.w  d3,d0
    muls.w  d7,d0
    asr.l   #8,d0
    move.w  d4,d1
    muls.w  d5,d1
    asr.l   #8,d1
    muls.w  d2,d1
    asr.l   #8,d1
    add.w   d1,d0
    move.w  d0,rot_m12

    ; m20 = sy*cx
    move.w  d3,d0
    muls.w  d6,d0
    asr.l   #8,d0
    move.w  d0,rot_m20

    ; m21 = -sx
    move.w  d5,d0
    neg.w   d0
    move.w  d0,rot_m21

    ; m22 = cy*cx
    move.w  d4,d0
    muls.w  d6,d0
    asr.l   #8,d0
    move.w  d0,rot_m22

    movem.l (sp)+,d0-d7/a0
    rts

; ============================================================================
; aura3d_set_camera_angles - wolna kamera 3D (macierz widoku M_cam = R_cam^T)
; Input:  d0.w = yaw (0..255), d1.w = pitch (0..255), d2.w = roll (0..255)
; Output: cam_m00..cam_m22 (wiersze = Right, Up, Forward w przestrzeni swiata)
; ============================================================================
aura3d_set_camera_angles:
    movem.l d0-d2/a0-a1,-(sp)
    move.w  user_yaw,-(sp)
    move.w  user_pitch,-(sp)
    clr.w   user_yaw
    clr.w   user_pitch
    bsr.w   build_rot_matrix_3d
    move.w  (sp)+,user_pitch
    move.w  (sp)+,user_yaw
    lea     rot_m00,a0
    lea     cam_m00,a1
    ; Transpozycja 3x3: cam_m[row][col] = rot_m[col][row]
    move.w  (a0),(a1)               ; m00 = r00
    move.w  6(a0),2(a1)             ; m01 = r10
    move.w  12(a0),4(a1)            ; m02 = r20
    move.w  2(a0),6(a1)             ; m10 = r01
    move.w  8(a0),8(a1)             ; m11 = r11
    move.w  14(a0),10(a1)           ; m12 = r21
    move.w  4(a0),12(a1)            ; m20 = r02 (Fx)
    move.w  10(a0),14(a1)           ; m21 = r12 (Fy)
    move.w  16(a0),16(a1)           ; m22 = r22 (Fz)
    move.b  #1,cam_3d_active
    movem.l (sp)+,d0-d2/a0-a1
    rts

; ============================================================================
; aura3d_isqrt32 - dokladny calkowity pierwiastek sqrt(d0.l) -> d0.l (unsigned)
; ============================================================================
aura3d_isqrt32:
    movem.l d1-d3,-(sp)
    move.l  d0,d1                   ; reszta (op)
    moveq   #0,d0                   ; wynik (res)
    move.l  #$40000000,d2           ; one = 1 << 30
.sq_skip:
    cmp.l   d1,d2
    ble.s   .sq_lp
    lsr.l   #2,d2
    bne.s   .sq_skip
    bra.s   .sq_done
.sq_lp:
    move.l  d0,d3
    add.l   d2,d3                   ; res + one
    cmp.l   d3,d1
    blt.s   .sq_no
    sub.l   d3,d1
    lsr.l   #1,d0
    add.l   d2,d0
    bra.s   .sq_nx
.sq_no:
    lsr.l   #1,d0
.sq_nx:
    lsr.l   #2,d2
    bne.s   .sq_lp
.sq_done:
    movem.l (sp)+,d1-d3
    rts

; ============================================================================
; aura3d_camera_lookat - ortonormalna filmowa kamera 3D (plaski horyzont!)
; Input:  d0.w = dx = tx - ex, d1.w = dy = ty - ey, d2.w = dz = tz - ez
; Output: cam_m00..cam_m22 (Row 0 = Right z Ry=0, Row 1 = Up, Row 2 = Forward)
; ============================================================================
aura3d_camera_lookat:
    movem.l d0-d7/a0,-(sp)
    ; Zabezpieczenie przed przepelnieniem przy mnozeniu d0*d0
    asr.w   #1,d0
    asr.w   #1,d1
    asr.w   #1,d2
    move.w  d0,d4                   ; dx
    move.w  d1,d5                   ; dy
    move.w  d2,d6                   ; dz

    ; len = isqrt(dx^2 + dy^2 + dz^2)
    move.w  d4,d0
    muls.w  d0,d0
    move.w  d5,d1
    muls.w  d1,d1
    add.l   d1,d0
    move.w  d6,d1
    muls.w  d1,d1
    add.l   d1,d0
    bsr.s   aura3d_isqrt32
    tst.l   d0
    bne.s   .la_len_ok
    ; Degeneracja -> czysta macierz Identity
    lea     cam_m00,a0
    move.w  #256,(a0)+
    clr.w   (a0)+
    clr.w   (a0)+
    clr.w   (a0)+
    move.w  #256,(a0)+
    clr.w   (a0)+
    clr.w   (a0)+
    clr.w   (a0)+
    move.w  #256,(a0)+
    move.b  #1,cam_3d_active
    movem.l (sp)+,d0-d7/a0
    rts

.la_len_ok:
    move.l  d0,d7                   ; d7 = len (>0)
    ; F = (d4, d5, d6) * 256 / len
    move.w  d4,d0
    ext.l   d0
    asl.l   #8,d0
    divs.l  d7,d0
    move.w  d0,d4                   ; Fx (-256..+256)

    move.w  d5,d0
    ext.l   d0
    asl.l   #8,d0
    divs.l  d7,d0
    move.w  d0,d5                   ; Fy (-256..+256)

    move.w  d6,d0
    ext.l   d0
    asl.l   #8,d0
    divs.l  d7,d0
    move.w  d0,d6                   ; Fz (-256..+256)

    ; len_xz = isqrt(Fx^2 + Fz^2)
    move.w  d4,d0
    muls.w  d0,d0
    move.w  d6,d1
    muls.w  d1,d1
    add.l   d1,d0
    bsr.w   aura3d_isqrt32
    tst.l   d0
    bne.s   .la_xz_ok
    move.w  #256,d1                 ; Rx = 256
    moveq   #0,d3                   ; Rz = 0
    bra.s   .la_up
.la_xz_ok:
    move.l  d0,d7                   ; d7 = len_xz
    ; Rx = (Fz << 8) / len_xz, Ry = 0, Rz = (-Fx << 8) / len_xz
    move.w  d6,d0
    ext.l   d0
    asl.l   #8,d0
    divs.l  d7,d0
    move.w  d0,d1                   ; d1 = Rx

    move.w  d4,d0
    neg.w   d0
    ext.l   d0
    asl.l   #8,d0
    divs.l  d7,d0
    move.w  d0,d3                   ; d3 = Rz

.la_up:
    lea     cam_m00,a0
    ; Row 0: Right = (Rx, 0, Rz)  -> horyzont ZAWSZE poziomy!
    move.w  d1,(a0)+
    clr.w   (a0)+
    move.w  d3,(a0)+

    ; Row 1: Up = F x R = (Fy*Rz, Fz*Rx - Fx*Rz, -Fy*Rx) >> 8
    move.w  d5,d0
    muls.w  d3,d0
    asr.l   #8,d0
    move.w  d0,(a0)+                ; Ux

    move.w  d6,d0
    muls.w  d1,d0
    move.w  d4,d2
    muls.w  d3,d2
    sub.l   d2,d0
    asr.l   #8,d0
    move.w  d0,(a0)+                ; Uy

    move.w  d5,d0
    neg.w   d0
    muls.w  d1,d0
    asr.l   #8,d0
    move.w  d0,(a0)+                ; Uz

    ; Row 2: Forward = (Fx, Fy, Fz)
    move.w  d4,(a0)+
    move.w  d5,(a0)+
    move.w  d6,(a0)+

    ; TM-084: aktualizuj cam_yaw i cam_pitch dla mglawicy 360 st. (a3d_atan2_256: d1=dx, d3=dz!)
    move.w  d4,d1                   ; Fx
    move.w  d6,d3                   ; Fz
    jsr     a3d_atan2_256
    move.w  d0,cam_yaw
    move.w  d5,d0                   ; Fy (-256..+256)
    asr.w   #2,d0
    move.w  d0,cam_pitch

    move.b  #1,cam_3d_active
    movem.l (sp)+,d0-d7/a0
    rts

; ============================================================================
; transform_and_project_verts (algorytm g3_start_instance_matrix z fs2_open)
; ============================================================================
transform_and_project_verts:
    movem.l d0-d7/a0-a6,-(sp)
    subq.w  #1,d7
    bmi.w   .tp_done

    sub.w   cam_ox,d4
    sub.w   cam_oy,d5
    sub.w   cam_oz,d6
    add.w   user_zoom,d6

    tst.b   cam_3d_active
    beq.w   .inst_y_only

    ; Transformuj srodek obiektu (d4,d5,d6) do ukladu kamery
    lea     cam_m00,a2
    move.w  d4,d0
    muls.w  (a2),d0
    move.w  d5,d1
    muls.w  2(a2),d1
    add.l   d1,d0
    move.w  d6,d1
    muls.w  4(a2),d1
    add.l   d1,d0
    asr.l   #8,d0
    move.w  d0,inst_cx

    move.w  d4,d0
    muls.w  6(a2),d0
    move.w  d5,d1
    muls.w  8(a2),d1
    add.l   d1,d0
    move.w  d6,d1
    muls.w  10(a2),d1
    add.l   d1,d0
    asr.l   #8,d0
    move.w  d0,inst_cy

    move.w  d4,d0
    muls.w  12(a2),d0
    move.w  d5,d1
    muls.w  14(a2),d1
    add.l   d1,d0
    move.w  d6,d1
    muls.w  16(a2),d1
    add.l   d1,d0
    asr.l   #8,d0
    move.w  d0,inst_cz

    ; M_inst = M_cam * rot_m (27 mnozen raz na caly statek)
    lea     rot_m00,a3
    lea     inst_m00,a2
    lea     cam_m00,a4
    moveq   #2,d6
.mm_row:
    moveq   #2,d5
.mm_col:
    move.w  (a4),d0
    muls.w  (a3),d0
    move.w  2(a4),d1
    muls.w  6(a3),d1
    add.l   d1,d0
    move.w  4(a4),d1
    muls.w  12(a3),d1
    add.l   d1,d0
    asr.l   #8,d0
    move.w  d0,(a2)+
    addq.l  #2,a3
    dbf     d5,.mm_col
    subq.l  #6,a3
    addq.l  #6,a4
    dbf     d6,.mm_row
    bra.w   .inst_ready

.inst_y_only:
    ; Szybka sciezka Y-yaw dla hangaru (cam_3d_active = 0)
    move.w  d4,d0
    muls.w  cam_cos,d0
    move.w  d6,d1
    muls.w  cam_sin,d1
    sub.l   d1,d0
    asr.l   #8,d0
    move.w  d0,inst_cx
    move.w  d5,inst_cy
    move.w  d4,d0
    muls.w  cam_sin,d0
    move.w  d6,d1
    muls.w  cam_cos,d1
    add.l   d1,d0
    asr.l   #8,d0
    move.w  d0,inst_cz

    lea     rot_m00,a3
    lea     inst_m00,a2
    moveq   #2,d5
.my_col:
    move.w  (a3),d0
    muls.w  cam_cos,d0
    move.w  12(a3),d1
    muls.w  cam_sin,d1
    sub.l   d1,d0
    asr.l   #8,d0
    move.w  d0,(a2)

    move.w  6(a3),6(a2)

    move.w  (a3),d0
    muls.w  cam_sin,d0
    move.w  12(a3),d1
    muls.w  cam_cos,d1
    add.l   d1,d0
    asr.l   #8,d0
    move.w  d0,12(a2)

    addq.l  #2,a3
    addq.l  #2,a2
    dbf     d5,.my_col

.inst_ready:
    lea     inst_m00,a2
    lea     recip_table_32,a3       ; raz przed petla (zero lea i zero divs.w w .tp_lp!)
    move.w  inst_cx,d4
    move.w  inst_cy,d5
    move.w  inst_cz,d6

.tp_lp:
    move.w  (a0)+,d0                ; vx
    move.w  (a0)+,d1                ; vy
    move.w  (a0)+,d2                ; vz
    ; Zachowaj oryginalne vx,vy,vz w wolnych rejestrach a4,a5,a6 (ZERO stosu!)
    move.w  d0,a4
    move.w  d1,a5
    move.w  d2,a6

    ; rz = (vx*im20 + vy*im21 + vz*im22) >> 8 + inst_cz (najpierw Z_NEAR test -> szybsze odrzucenie!)
    muls.w  12(a2),d0
    muls.w  14(a2),d1
    add.l   d1,d0
    muls.w  16(a2),d2
    add.l   d2,d0
    asr.l   #8,d0
    add.w   d6,d0                   ; d0 = rz
    cmp.w   #220,d0
    bge.s   .z_clip_ok
    move.l  #$7fff7fff,(a1)+        ; odrzucony bez liczenia rx i ry!
    move.w  #$ffff,(a1)+
    dbf     d7,.tp_lp
    bra.w   .tp_done

.z_clip_ok:
    cmp.w   #8190,d0
    ble.s   .z_max_ok
    move.w  #8190,d0
.z_max_ok:
    move.w  d0,-(sp)                ; zachowaj rz

    ; rx = (vx*im00 + vy*im01 + vz*im02) >> 8 + inst_cx
    move.w  a4,d3
    muls.w  (a2),d3
    move.w  a5,d1
    muls.w  2(a2),d1
    add.l   d1,d3
    move.w  a6,d1
    muls.w  4(a2),d1
    add.l   d1,d3
    asr.l   #8,d3
    add.w   d4,d3                   ; d3 = rx

    ; ry = (vx*im10 + vy*im11 + vz*im12) >> 8 + inst_cy
    move.w  a4,d2
    muls.w  6(a2),d2
    move.w  a5,d1
    muls.w  8(a2),d1
    add.l   d1,d2
    move.w  a6,d1
    muls.w  10(a2),d1
    add.l   d1,d2
    asr.l   #8,d2
    add.w   d5,d2
    move.w  d2,d1                   ; d1 = ry

    ; Szybka odwrotnosc recip_table_32 dla CALEGO zakresu rz=220..8190 (ZERO divs.w!)
    ext.l   d3
    ext.l   d1
    cmp.w   #2048,d0
    bgt.s   .pz_far
    move.l  (a3,d0.w*4),d0          ; 65536 / rz
    muls.l  d0,d3
    asr.l   #8,d3
    muls.l  d0,d1
    asr.l   #8,d1
    bra.s   .pz_scr
.pz_far:
    lsr.w   #2,d0                   ; rz/4 mieści sie w [512..2047]
    move.l  (a3,d0.w*4),d0          ; 65536 / (rz/4)
    muls.l  d0,d3
    asr.l   #8,d3
    asr.l   #2,d3                   ; (d3 << 8) / rz
    muls.l  d0,d1
    asr.l   #8,d1
    asr.l   #2,d1
.pz_scr:
    asl.l   #1,d3
    asl.l   #1,d1
    add.w   #320,d3
    neg.w   d1
    add.w   #240,d1
    move.w  d3,(a1)+                ; sx
    move.w  d1,(a1)+                ; sy
    move.w  (sp)+,d0
    lsl.w   #2,d0                   ; 4x precyzja Z-Buffera (zakres 0..32760 bez przepelnienia!)
    move.w  d0,(a1)+                ; sz

    dbf     d7,.tp_lp
.tp_done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

; ----------------------------------------------------------------------------
; clear_zbuffer_v2
; Czysci 16-bitowy Z-Buffer (160*128*2 = 40960 bajtow) wartoscia $7fff
; ----------------------------------------------------------------------------
; clear_zbuffer_v2 -> fast_clear.i (14-reg movem.l)

; ----------------------------------------------------------------------------
; draw_mesh_v2
; Renderuje kompletny obiekt 3D z zrzutowanych wierzcholkow (backface culling,
; automatyczne cieniowanie z normalnej 2D, tekstura UV 64x64, 16-bit Z-Buffer).
; Input: a0 = wskaznik na definicje siatki:
;             [num_tris.w]
;             dla kazdego trojkata (16 bajtow):
;             [i0.w, i1.w, i2.w, u0.b, v0.b, u1.b, v1.b, u2.b, v2.b, tex_id.w, base_shade.w]
;        a1 = bufor zrzutowanych wierzcholkow [sx.w, sy.w, sz.w]
;        a2 = bank tekstur 64x64 (kazda tekstura = 4096 bajtow)
; ----------------------------------------------------------------------------
