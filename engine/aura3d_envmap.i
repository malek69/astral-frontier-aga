; ============================================================================
; aura3d_envmap.i - Environment Mapping + Zmienne Stanu Aura 3D (BSS)
; ============================================================================
    section aura_bss,data_p
    even
rot_m00:      ds.w 1
rot_m01:      ds.w 1
rot_m02:      ds.w 1
rot_m10:      ds.w 1
rot_m11:      ds.w 1
rot_m12:      ds.w 1
rot_m20:      ds.w 1
rot_m21:      ds.w 1
rot_m22:      ds.w 1
v2_tex_ptr:   ds.l 1
v2_shade_ptr: ds.l 1
v2_dz:        ds.l 1
v2_du:        ds.l 1
v2_ymin:      ds.w 1
v2_ymax:      ds.w 1
v2_cur_y:     ds.w 1
v2_verts:     ds.w 15
v2_tri_pkt:   ds.w 15
    section code,code

; ----------------------------------------------------------------------------
; transform_normals_envmap
; Input: a0 = zrodlowe normalne wierzcholkow [nx.w, ny.w, nz.w] (skala 256)
;        a1 = bufor wynikowy v2_env_buf [u.b, v.b, shade.b, pad.b]
;        d7.w = liczba wierzcholkow (> 0)
; ----------------------------------------------------------------------------
transform_normals_envmap:
    movem.l d0-d7/a0-a2,-(sp)
    subq.w  #1,d7
    bmi.w   .tne_done
    lea     rot_m00,a2
.tne_lp:
    move.w  (a0)+,d0                ; nx
    move.w  (a0)+,d1                ; ny
    move.w  (a0)+,d2                ; nz

    ; rx = (nx*m00 + ny*m01 + nz*m02) >> 8
    move.w  d0,d3
    muls.w  (a2),d3
    move.w  d1,-(sp)
    muls.w  2(a2),d1
    add.l   d1,d3
    move.w  d2,d1
    muls.w  4(a2),d1
    add.l   d1,d3
    asr.l   #8,d3                   ; d3 = rx
    move.w  (sp)+,d1

    ; ry = (nx*m10 + ny*m11 + nz*m12) >> 8
    move.w  d3,-(sp)                ; zachowaj rx
    move.w  d0,d3
    muls.w  6(a2),d3
    move.w  d1,-(sp)
    muls.w  8(a2),d1
    add.l   d1,d3
    move.w  d2,d1
    muls.w  10(a2),d1
    add.l   d1,d3
    asr.l   #8,d3                   ; d3 = ry
    move.w  (sp)+,d1

    ; rz = (nx*m20 + ny*m21 + nz*m22) >> 8
    muls.w  12(a2),d0
    muls.w  14(a2),d1
    add.l   d1,d0
    muls.w  16(a2),d2
    add.l   d2,d0
    asr.l   #8,d0
    move.w  d0,d2                   ; d2 = rz
    move.w  d3,d1                   ; d1 = ry
    move.w  (sp)+,d0                ; d0 = rx

    ; EnvMap U = clamp((rx >> 3) + 32, 0, 63)
    move.w  d0,d3
    asr.w   #3,d3
    add.w   #32,d3
    bpl.s   .eu_min
    moveq   #0,d3
.eu_min:
    cmp.w   #63,d3
    ble.s   .eu_max
    moveq   #63,d3
.eu_max:
    move.b  d3,(a1)+                ; u.b

    ; EnvMap V = clamp((ry >> 3) + 32, 0, 63)
    move.w  d1,d3
    asr.w   #3,d3
    add.w   #32,d3
    bpl.s   .ev_min
    moveq   #0,d3
.ev_min:
    cmp.w   #63,d3
    ble.s   .ev_max
    moveq   #63,d3
.ev_max:
    move.b  d3,(a1)+                ; v.b

    ; Oswietlenie kierunkowe N . L = (rx*lx + ry*ly + rz*lz) >> 12 + ambient(6)
    muls.w  light_vx,d0
    muls.w  light_vy,d1
    add.l   d1,d0
    muls.w  light_vz,d2
    add.l   d2,d0
    asr.l   #8,d0
    asr.l   #4,d0
    addq.w  #6,d0
    cmp.w   #11,d0
    ble.s   .no_spec
    move.w  d0,d3
    sub.w   #11,d3
    add.w   d3,d3
    add.w   d3,d0
.no_spec:
    cmp.w   #1,d0
    bge.s   .nl_min
    moveq   #1,d0
.nl_min:
    cmp.w   #15,d0
    ble.s   .nl_max
    moveq   #15,d0
.nl_max:
    move.b  d0,(a1)+                ; shade.b
    clr.b   (a1)+                   ; pad.b

    dbf     d7,.tne_lp
.tne_done:
    movem.l (sp)+,d0-d7/a0-a2
    rts

; ----------------------------------------------------------------------------
; draw_env_mesh_v2
; Renderuje siatke 3D z Environment Mappingiem i oswietleniem N . L
; Input: a0 = siatka: [num_tris.w] + [i0.w, i1.w, i2.w, tex_id.w] (8B na trojkat)
;        a1 = v2_proj_buf [sx.w, sy.w, sz.w]
;        a2 = bank tekstur 64x64 (4096B na teksture)
;        a3 = v2_env_buf [u.b, v.b, shade.b, pad.b]
; ----------------------------------------------------------------------------
draw_env_mesh_v2:
    movem.l d0-d7/a0-a6,-(sp)
    move.w  (a0)+,d7
    subq.w  #1,d7
    bmi.w   .dem_done

.dem_lp:
    move.w  (a0)+,d4                ; i0
    move.w  (a0)+,d5                ; i1
    move.w  (a0)+,d6                ; i2

    move.w  d4,d0
    lea     (a1,d0.w*2),a4
    add.w   d0,d0
    add.w   d0,d0
    adda.w  d0,a4                   ; proj v0 (idx * 6 bez mulu.w)
    move.w  d5,d0
    lea     (a1,d0.w*2),a5
    add.w   d0,d0
    add.w   d0,d0
    adda.w  d0,a5                   ; proj v1 (idx * 6 bez mulu.w)
    move.w  d6,d0
    lea     (a1,d0.w*2),a6
    add.w   d0,d0
    add.w   d0,d0
    adda.w  d0,a6                   ; proj v2 (idx * 6 bez mulu.w)

    ; Near-plane guard (sz >= 26 dla wszystkich 3 wierzcholkow)
    cmp.w   #12,4(a4)
    blt.w   .dem_skip
    cmp.w   #12,4(a5)
    blt.w   .dem_skip
    cmp.w   #12,4(a6)
    blt.w   .dem_skip

    ; Guard-band screen cull 640x480 (-480 .. +1120)
    move.w  (a4),d0
    cmp.w   #-480,d0
    blt.w   .dem_skip
    cmp.w   #1120,d0
    bgt.w   .dem_skip
    move.w  (a5),d0
    cmp.w   #-480,d0
    blt.w   .dem_skip
    cmp.w   #1120,d0
    bgt.w   .dem_skip
    move.w  (a6),d0
    cmp.w   #-480,d0
    blt.w   .dem_skip
    cmp.w   #1120,d0
    bgt.w   .dem_skip

    ; Backface culling
    move.w  (a5),d0
    sub.w   (a4),d0
    move.w  2(a6),d1
    sub.w   2(a4),d1
    muls.w  d1,d0
    move.w  2(a5),d2
    sub.w   2(a4),d2
    move.w  (a6),d3
    sub.w   (a4),d3
    muls.w  d3,d2
    sub.l   d2,d0
    ble.w   .dem_skip

    ; Wypelnij v2_tri_pkt pozycjami (sx, sy, sz)
    move.w  (a4),v2_tri_pkt
    move.w  2(a4),v2_tri_pkt+2
    move.w  4(a4),v2_tri_pkt+4
    move.w  (a5),v2_tri_pkt+10
    move.w  2(a5),v2_tri_pkt+12
    move.w  4(a5),v2_tri_pkt+14
    move.w  (a6),v2_tri_pkt+20
    move.w  2(a6),v2_tri_pkt+22
    move.w  4(a6),v2_tri_pkt+24

    ; Pobierz EnvMap (u, v) oraz srednia jasnosc N . L z 3 wierzcholkow
    moveq   #0,d3                   ; suma jasnosci
    moveq   #0,d0
    move.b  (a3,d4.w*4),d0
    move.w  d0,v2_tri_pkt+6
    move.b  1(a3,d4.w*4),d0
    move.w  d0,v2_tri_pkt+8
    move.b  2(a3,d4.w*4),d0
    add.w   d0,d3

    move.b  (a3,d5.w*4),d0
    move.w  d0,v2_tri_pkt+16
    move.b  1(a3,d5.w*4),d0
    move.w  d0,v2_tri_pkt+18
    move.b  2(a3,d5.w*4),d0
    add.w   d0,d3

    move.b  (a3,d6.w*4),d0
    move.w  d0,v2_tri_pkt+26
    move.b  1(a3,d6.w*4),d0
    move.w  d0,v2_tri_pkt+28
    move.b  2(a3,d6.w*4),d0
    add.w   d0,d3

    mulu.w  #21846,d3
    swap    d3                      ; szybkie d3 / 3 bez divs.w!
    tst.b   phong_enabled
    beq.s   .no_phong
    move.w  v2_tri_pkt+6,d0
    add.w   v2_tri_pkt+16,d0
    add.w   v2_tri_pkt+26,d0
    mulu.w  #21846,d0
    swap    d0
    and.w   #63,d0                  ; srednie u normalnej (0..63)

    move.w  v2_tri_pkt+8,d2
    add.w   v2_tri_pkt+18,d2
    add.w   v2_tri_pkt+28,d2
    mulu.w  #21846,d2
    swap    d2
    and.w   #63,d2
    lsl.w   #6,d2
    or.w    d2,d0                   ; indeks 0..4095 w phong_norm_lut
    lea     phong_norm_lut,a6
    move.b  (a6,d0.w),d3            ; jasnosc Phonga + Normal Map (0..15)
    ; Fresnel Rim-Edge Glow: podbicie jasnosci na krawedziach sylwetki 3D
    move.w  d0,d2
    and.w   #63,d2
    sub.w   #32,d2
    muls.w  d2,d2
    lsr.w   #6,d0
    sub.w   #32,d0
    muls.w  d0,d0
    add.w   d0,d2                   ; r^2 od srodka normal mapy (0..2048)
    cmp.w   #820,d2
    ble.s   .no_phong
    addq.b  #1,d3
    cmp.b   #15,d3
    ble.s   .no_phong
    moveq   #15,d3
.no_phong:
    move.w  (a0)+,d1                ; tex_id
    lsl.w   #8,d1
    lsl.w   #4,d1

    movem.l d7/a0/a5,-(sp)
    lea     (a2,d1.w),a5
    lea     v2_tri_pkt,a4
    move.w  d3,d7
    jsr     draw_uv_z_tri
    movem.l (sp)+,d7/a0/a5

    dbf     d7,.dem_lp
    bra.s   .dem_done

.dem_skip:
    dbf     d7,.dem_lp

.dem_done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

    section aura_env_data,data_p
    even
light_vx:     dc.w 110
light_vy:     dc.w -140
light_vz:     dc.w -95


phong_enabled:  dc.b 1,0
v2_uv_anim_u:   dc.w 0
v2_uv_anim_v:   dc.w 0
    section code,code
    even
phong_norm_lut:
    incbin  "phong_norm_lut.bin"

recip_table_32:
    incbin  "recip_table_32.bin"

shade_lut_v2:
    incbin  "shade_lut_v2.bin"
    dcb.b   256,255

    section fastram_zbuf,data_p
    even
zbuf_3d:      ds.w 640*480
v2_edge_buf:  ds.b 480*40
v2_proj_buf:  ds.w 2048*3
v2_env_buf:   ds.l 2048

    section code,code

; ============================================================================
;  MODUL GOURAUD SHADING + ENVIRONMENT MAPPING (Krok 3)
; ============================================================================

; ----------------------------------------------------------------------------
; draw_gouraud_env_mesh_v2
; Renderuje siatke 3D z gladkim cieniowaniem Gourauda po wierzcholkach,
; Environment Mappingiem 64x64 oraz 16-bitowym Z-Bufferem.
; Input: a0 = siatka: [num_tris.w] + [i0.w, i1.w, i2.w, tex_id.w]
;        a1 = v2_proj_buf [sx.w, sy.w, sz.w]
;        a2 = bank tekstur 64x64 (4096B na teksture)
;        a3 = v2_env_buf [u.b, v.b, shade.b, pad.b]
; ----------------------------------------------------------------------------
draw_gouraud_env_mesh_v2:
    movem.l d0-d7/a0-a6,-(sp)
    move.w  (a0)+,d7
    subq.w  #1,d7
    bmi.w   .dgem_done

.dgem_lp:
    move.w  (a0)+,d4                ; i0
    move.w  (a0)+,d5                ; i1
    move.w  (a0)+,d6                ; i2

    move.w  d4,d0
    lea     (a1,d0.w*2),a4
    add.w   d0,d0
    add.w   d0,d0
    adda.w  d0,a4                   ; proj v0 (idx * 6 bez mulu.w)
    move.w  d5,d0
    lea     (a1,d0.w*2),a5
    add.w   d0,d0
    add.w   d0,d0
    adda.w  d0,a5                   ; proj v1 (idx * 6 bez mulu.w)
    move.w  d6,d0
    lea     (a1,d0.w*2),a6
    add.w   d0,d0
    add.w   d0,d0
    adda.w  d0,a6                   ; proj v2 (idx * 6 bez mulu.w)

    ; Near-plane guard (sz >= 26 dla wszystkich 3 wierzcholkow)
    cmp.w   #12,4(a4)
    blt.w   .dgem_skip
    cmp.w   #12,4(a5)
    blt.w   .dgem_skip
    cmp.w   #12,4(a6)
    blt.w   .dgem_skip

    ; Backface culling
    move.w  (a5),d0
    sub.w   (a4),d0
    move.w  2(a6),d1
    sub.w   2(a4),d1
    muls.w  d1,d0
    move.w  2(a5),d2
    sub.w   2(a4),d2
    move.w  (a6),d3
    sub.w   (a4),d3
    muls.w  d3,d2
    sub.l   d2,d0
    ble.w   .dgem_skip

    ; Zbuduj pakiet 3 wierzcholkow po 6 slow: [sx, sy, sz, u, v, shade] + Z-Fog
    lea     v2_g_pkt,a5
    move.w  (a4),(a5)+
    move.w  2(a4),(a5)+
    move.w  4(a4),d1                ; sz0
    move.w  d1,(a5)+
    moveq   #0,d0
    move.b  (a3,d4.w*4),d0
    move.w  d0,(a5)+
    move.b  1(a3,d4.w*4),d0
    move.w  d0,(a5)+
    move.b  2(a3,d4.w*4),d0
    bsr.s   .apply_zfog
    move.w  d0,(a5)+

    move.w  d5,d0
    lea     (a1,d0.w*2),a4
    add.w   d0,d0
    add.w   d0,d0
    adda.w  d0,a4
    move.w  (a4),(a5)+
    move.w  2(a4),(a5)+
    move.w  4(a4),d1                ; sz1
    move.w  d1,(a5)+
    moveq   #0,d0
    move.b  (a3,d5.w*4),d0
    move.w  d0,(a5)+
    move.b  1(a3,d5.w*4),d0
    move.w  d0,(a5)+
    move.b  2(a3,d5.w*4),d0
    bsr.s   .apply_zfog
    move.w  d0,(a5)+

    move.w  (a6),(a5)+
    move.w  2(a6),(a5)+
    move.w  4(a6),d1                ; sz2
    move.w  d1,(a5)+
    moveq   #0,d0
    move.b  (a3,d6.w*4),d0
    move.w  d0,(a5)+
    move.b  1(a3,d6.w*4),d0
    move.w  d0,(a5)+
    move.b  2(a3,d6.w*4),d0
    bsr.s   .apply_zfog
    move.w  d0,(a5)+

    move.w  (a0)+,d1                ; tex_id
    lsl.w   #8,d1
    lsl.w   #4,d1

    movem.l d7/a0,-(sp)
    lea     (a2,d1.w),a5
    lea     v2_g_pkt,a4
    jsr     draw_uv_gouraud_z_tri
    movem.l (sp)+,d7/a0

    dbf     d7,.dgem_lp
    bra.s   .dgem_done

.dgem_skip:
    dbf     d7,.dgem_lp

.dgem_done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

; Z-Fog (Depth Cueing): d0.w = shade (0..15), d1.w = sz
.apply_zfog:
    tst.b   zfog_enabled
    beq.s   .zf_ret
    sub.w   zfog_start,d1
    ble.s   .zf_ret
    move.w  zfog_shift,d2
    asr.w   d2,d1
    sub.w   d1,d0
    cmp.w   #5,d0
    bge.s   .zf_ret
    moveq   #5,d0                   ; zachowaj nasycenie kolorow w glebi
.zf_ret:
    rts

    section aura_env_data,data_p
    even
zfog_start:   dc.w 152
zfog_shift:   dc.w 3
zfog_enabled: dc.b 1,0
    section code,code

; ----------------------------------------------------------------------------
; draw_uv_gouraud_z_tri (natywny bufor 160x128)
; Input: a4 -> 3 wierzcholki po 6 slow: [sx, sy, sz, u, v, shade]
;        a5 -> tekstura 64x64 chunky (4096B)
; ----------------------------------------------------------------------------
draw_uv_gouraud_z_tri:
    movem.l d0-d7/a0-a6,-(sp)
    move.l  a5,g_tex_ptr

    lea     g_verts,a0
    move.w  #17,d0
.gcp_v:
    move.w  (a4)+,(a0)+
    dbf     d0,.gcp_v

    lea     g_verts,a0
    move.w  2(a0),d6
    move.w  d6,d7
    move.w  14(a0),d0
    cmp.w   d0,d6
    ble.s   .gy1a
    move.w  d0,d6
.gy1a:
    cmp.w   d0,d7
    bge.s   .gy1b
    move.w  d0,d7
.gy1b:
    move.w  26(a0),d0
    cmp.w   d0,d6
    ble.s   .gy2a
    move.w  d0,d6
.gy2a:
    cmp.w   d0,d7
    bge.s   .gy2b
    move.w  d0,d7
.gy2b:
    tst.w   d6
    bpl.s   .gyc1
    moveq   #0,d6
.gyc1:
    cmp.w   #479,d7
    ble.s   .uvg_yc2
    move.w  #479,d7
.uvg_yc2:
.gyc2:
    cmp.w   d6,d7
    ble.w   .guvz_done
    move.w  d6,g_ymin
    move.w  d6,g_cur_y
    move.w  d7,g_ymax

    ; Wyzeruj granice w v2_g_edge_buf (40 bajtow na wiersz, bez mulu.w!)
    lea     v2_g_edge_buf,a1
    moveq   #0,d0
    move.w  d6,d0
    lsl.l   #3,d0                   ; *8
    move.l  d0,d1
    lsl.l   #2,d0                   ; *32
    add.l   d1,d0                   ; *40
    adda.l  d0,a1
    move.w  d7,d1
    sub.w   d6,d1
    move.l  #$7fff0000,d2
    move.l  #$80010000,d3
.gie_lp:
    move.l  d2,(a1)
    move.l  d3,20(a1)
    lea     40(a1),a1
    dbf     d1,.gie_lp

    lea     g_verts,a0
    lea     12(a0),a1
    jsr     scan_gouraud_edge
    lea     g_verts+12,a0
    lea     12(a0),a1
    jsr     scan_gouraud_edge
    lea     g_verts+24,a0
    lea     g_verts,a1
    jsr     scan_gouraud_edge

    move.w  g_ymin,d6
    move.w  g_ymax,d7
    lea     v2_g_edge_buf,a0
    moveq   #0,d0
    move.w  d6,d0
    lsl.l   #3,d0                   ; *8
    move.l  d0,d1
    lsl.l   #2,d0                   ; *32
    add.l   d1,d0                   ; *40
    adda.l  d0,a0

    lea     chunky_buf,a1
    lea     zbuf_3d,a2
    moveq   #0,d0
    move.w  d6,d0
    lsl.l   #7,d0                   ; *128
    move.l  d0,d1
    lsl.l   #2,d0                   ; *512
    add.l   d1,d0                   ; *640 (bez mulu.w!)
    adda.l  d0,a1
    add.l   d0,d0
    adda.l  d0,a2

    move.l  g_tex_ptr,a4
    ; Flat-shaded textured: jeden odcien na caly trojkat (s = (s0+s1+s2)/3 bez divs.w!)
    lea     g_verts,a6
    move.w  10(a6),d0
    add.w   22(a6),d0
    add.w   34(a6),d0
    bpl.s   .fs_pos
    moveq   #0,d0
.fs_pos:
    mulu.w  #21846,d0               ; /3 w 16.16 (zero divs.w!)
    swap    d0
    cmp.w   #15,d0
    ble.s   .fs_ok
    moveq   #15,d0
.fs_ok:
    lsl.w   #8,d0
    lea     shade_lut_v2,a5
    adda.w  d0,a5                   ; a5 -> 256B wiersz palety cieniowania

.gspan_y:
    move.w  (a0),d0                 ; xl
    move.w  20(a0),d1               ; xr
    cmp.w   d0,d1
    ble.w   .gnext_y

    move.w  d1,d2
    sub.w   d0,d2                   ; dx > 0
    cmp.w   #2048,d2
    ble.s   .gdx_ok
    move.w  #2048,d2
.gdx_ok:
    lea     recip_table_32,a6
    move.l  (a6,d2.w*4),d2          ; d2 = 1/dx w 16.16 (zero divs.l!)

    move.l  4(a0),d3                ; zl
    move.l  24(a0),d4               ; zr
    sub.l   d3,d4
    muls.l  d2,d6:d4
    move.w  d6,d4
    swap    d4
    move.l  d4,g_dz

    move.l  8(a0),d4                ; ul
    move.l  28(a0),d5               ; ur
    sub.l   d4,d5
    muls.l  d2,d6:d5
    move.w  d6,d5
    swap    d5
    move.l  d5,g_du

    move.l  12(a0),d5               ; vl
    move.l  32(a0),d6               ; vr
    sub.l   d5,d6
    muls.l  d2,d4:d6
    move.w  d4,d6
    swap    d6
    move.l  d6,g_dv

    move.l  8(a0),d4                ; przywroc ul (nadpisane przez muls.l d2,d4:d6!)
    moveq   #0,d2                   ; d2.w = indeks bazowy tekstury (gora zawsze 0!)

    tst.w   d0
    bpl.s   .gxl_ok
    neg.w   d0
    ext.l   d0
    move.l  g_dz,d6
    muls.l  d0,d6
    add.l   d6,d3
    move.l  g_du,d6
    muls.l  d0,d6
    add.l   d6,d4
    move.l  g_dv,d6
    muls.l  d0,d6
    add.l   d6,d5
    moveq   #0,d0
.gxl_ok:
    cmp.w   #639,d1
    ble.s   .gxr_ok
    move.w  #639,d1
.gxr_ok:
    sub.w   d0,d1
    bmi.w   .gnext_y

A3D_FLAT_PX MACRO
    move.l  d3,d0
    swap    d0
    cmp.w   (a6),d0
    bge.s   .skip_\@
    move.w  d0,(a6)
    move.l  d5,d0
    swap    d0
    and.w   #127,d0
    lsl.w   #7,d0
    move.l  d4,d6
    swap    d6
    and.w   #127,d6
    or.w    d6,d0
    move.b  (a4,d0.w),d2
    move.b  (a5,d2.w),(a3)
.skip_\@:
    addq.l  #1,a3
    addq.l  #2,a6
    add.l   d7,d3
    add.l   a0,d4
    add.l   a1,d5
    ENDM

    movem.l a0-a1,-(sp)
    lea     (a1,d0.w),a3
    lea     (a2,d0.w*2),a6
    move.l  g_dz,d7
    move.l  g_du,a0
    move.l  g_dv,a1

    addq.w  #1,d1                   ; liczba pikseli >= 1
    move.w  d1,d6
    lsr.w   #2,d6                   ; liczba blokow po 4 piksele
    beq.w   .gpx_rem_go
    subq.w  #1,d6
    swap    d1                      ; zachowaj reszte (0..3) w gornym slowie d1
    move.w  d6,d1
    cnop    0,4
.gpx_4:
    A3D_FLAT_PX
    A3D_FLAT_PX
    A3D_FLAT_PX
    A3D_FLAT_PX
    dbf     d1,.gpx_4
    swap    d1
.gpx_rem_go:
    and.w   #3,d1
    beq.s   .gpx_done
    subq.w  #1,d1
.gpx_lp:
    move.l  d3,d0
    swap    d0
    cmp.w   (a6),d0
    bge.s   .gpx_skip
    move.w  d0,(a6)

    move.l  d5,d0
    swap    d0
    and.w   #127,d0
    lsl.w   #7,d0
    move.l  d4,d6
    swap    d6
    and.w   #127,d6
    or.w    d6,d0

    move.b  (a4,d0.w),d2            ; d2.l gora zawsze 0 -> szybki lookup shade_lut_v2!
    move.b  (a5,d2.w),(a3)
.gpx_skip:
    addq.l  #1,a3
    addq.l  #2,a6
    add.l   d7,d3
    add.l   a0,d4
    add.l   a1,d5
    dbf     d1,.gpx_lp
.gpx_done:
    movem.l (sp)+,a0-a1

.gnext_y:
    move.w  g_ymax,d7
    move.w  g_cur_y,d6
    addq.w  #1,d6
    move.w  d6,g_cur_y
    lea     40(a0),a0
    lea     640(a1),a1
    lea     1280(a2),a2
    cmp.w   d7,d6
    ble.w   .gspan_y

.guvz_done:
    movem.l (sp)+,d0-d7/a0-a6
    rts

; ----------------------------------------------------------------------------
; scan_gouraud_edge: interpoluje X, Z, U, V, S wzdluz krawedzi a0 -> a1
; ----------------------------------------------------------------------------
scan_gouraud_edge:
    movem.l d0-d7/a0-a3,-(sp)
    move.w  2(a0),d1
    move.w  2(a1),d3
    cmp.w   d1,d3
    beq.w   .gse_done
    bgt.s   .gse_ord
    exg     a0,a1
    exg     d1,d3
.gse_ord:
    move.w  d3,d6
    sub.w   d1,d6                   ; dy > 0
    ble.w   .gse_done
    cmp.w   #2048,d6
    ble.s   .gdy_ok
    move.w  #2048,d6
.gdy_ok:
    lea     recip_table_32,a2
    move.l  (a2,d6.w*4),d6          ; d6 = 1/dy w 16.16 (zero divs.l!)

    move.w  (a1),d0
    sub.w   (a0),d0
    ext.l   d0
    muls.l  d6,d0
    move.l  d0,ge_dx

    move.w  4(a1),d0
    sub.w   4(a0),d0
    ext.l   d0
    muls.l  d6,d0
    move.l  d0,ge_dz

    move.w  6(a1),d0
    sub.w   6(a0),d0
    ext.l   d0
    muls.l  d6,d0
    move.l  d0,ge_du

    move.w  8(a1),d0
    sub.w   8(a0),d0
    ext.l   d0
    muls.l  d6,d0
    move.l  d0,ge_dv

    move.w  (a0),d4
    swap    d4
    move.w  #$8000,d4               ; cur_x
    move.w  4(a0),d5
    swap    d5
    clr.w   d5                      ; cur_z
    move.w  6(a0),d6
    swap    d6
    clr.w   d6                      ; cur_u
    move.w  8(a0),d7
    swap    d7
    clr.w   d7                      ; cur_v

    ; Clip d3 (y_end) raz przed petla zamiast w kazdej iteracji!
    cmp.w   #479,d3
    ble.s   .sge_yend_ok
    move.w  #479,d3
.sge_yend_ok:
    tst.w   d3
    bmi.w   .gse_done
    cmp.w   d1,d3
    blt.w   .gse_done

    ; Jesli d1 < 0, przeskocz od razu do y = 0 bez pustej petli
    tst.w   d1
    bpl.s   .sge_yst_ok
    neg.w   d1
    ext.l   d1
    move.l  ge_dx,d0
    muls.l  d1,d0
    add.l   d0,d4
    move.l  ge_dz,d0
    muls.l  d1,d0
    add.l   d0,d5
    move.l  ge_du,d0
    muls.l  d1,d0
    add.l   d0,d6
    move.l  ge_dv,d0
    muls.l  d1,d0
    add.l   d0,d7
    moveq   #0,d1
.sge_yst_ok:
    ; a3 = v2_g_edge_buf + d1 * 40 (bez mulu.w!)
    lea     v2_g_edge_buf,a3
    moveq   #0,d0
    move.w  d1,d0
    lsl.l   #3,d0                   ; *8
    move.l  d0,d2
    lsl.l   #2,d0                   ; *32
    add.l   d2,d0                   ; *40
    adda.l  d0,a3

    sub.w   d1,d3                   ; d3 = liczba linii - 1 (dla dbf!)
    move.l  ge_dx,d0                ; kroki w rejestrach: zero odczytow RAM w petli!
    move.l  ge_dz,a0
    move.l  ge_du,a1
    move.l  ge_dv,a2
    cnop    0,4
.gse_lp:
    move.l  d4,d2
    swap    d2
    cmp.w   (a3),d2
    bge.s   .gchk_r
    move.l  d4,(a3)
    move.l  d5,4(a3)
    move.l  d6,8(a3)
    move.l  d7,12(a3)
.gchk_r:
    cmp.w   20(a3),d2
    ble.s   .gse_adv
    move.l  d4,20(a3)
    move.l  d5,24(a3)
    move.l  d6,28(a3)
    move.l  d7,32(a3)
.gse_adv:
    add.l   d0,d4
    add.l   a0,d5
    add.l   a1,d6
    add.l   a2,d7
    lea     40(a3),a3
    dbf     d3,.gse_lp

.gse_done:
    movem.l (sp)+,d0-d7/a0-a3
    rts

    section aura_env_data,data_p
    even
g_tex_ptr:  dc.l 0
g_dz:       dc.l 0
g_du:       dc.l 0
g_dv:       dc.l 0
g_ds:       dc.l 0
ge_dx:      dc.l 0
ge_dz:      dc.l 0
ge_du:      dc.l 0
ge_dv:      dc.l 0
ge_ds:      dc.l 0
g_ymin:     dc.w 0
g_ymax:     dc.w 0
g_cur_y:    dc.w 0
g_verts:    ds.w 18
v2_g_pkt:   ds.w 18

    section fastram_bss,data_p
v2_g_edge_buf: ds.b 480*40

    section code,code

; ============================================================================
;  MODUL Z-BUFFERED 3D LIGHT ORBS (draw_z_orb_v2)
; ============================================================================
; Input: d0.w = world X, d1.w = world Y, d2.w = world Z
;        d3.w = bazowy promien (np. 1100 -> ~8 px przy Z=140)
;        d4.b = indeks koloru w pal256 (np. 62 = zloty, 220 = turkusowy)
draw_z_orb_v2:
    movem.l d0-d7/a0-a4,-(sp)
    move.b  d4,orb_base_col

    ; Transformacja kamery (cam_ox, cam_oy, cam_oz, cam_sin, cam_cos)
    sub.w   cam_ox,d0
    sub.w   cam_oy,d1
    sub.w   cam_oz,d2

    move.w  d0,d4
    muls.w  cam_cos,d4
    move.w  d2,d5
    muls.w  cam_sin,d5
    sub.l   d5,d4
    asr.l   #8,d4                   ; rx

    muls.w  cam_sin,d0
    muls.w  cam_cos,d2
    add.l   d0,d2
    asr.l   #8,d2                   ; rz

    cmp.w   #420,d2
    blt.w   .orb_done               ; za kamera -> pomin
    move.w  d2,orb_z                ; zachowaj Z do Z-Buffera

    ; Rzutowanie perspektywiczne na 160x128
    ext.l   d4
    ext.l   d1
    ext.l   d2
    muls.l  #256,d4
    ifd FULL_RES
    muls.l  #256,d1
    divs.l  d2,d4
    divs.l  d2,d1
    add.w   #320,d4                  ; cx
    add.w   #240,d1                  ; cy
    else
    muls.l  #128,d1
    divs.l  d2,d4
    divs.l  d2,d1
    add.w   #320,d4                  ; cx
    add.w   #64,d1                  ; cy
    endif
    move.w  d4,orb_cx
    move.w  d1,orb_cy

    ; Perspektywiczny promien ekranowy r = d3 / rz (clamp 2..14)
    ext.l   d3
    divs.w  orb_z,d3
    cmp.w   #2,d3
    bge.s   .r_min
    moveq   #2,d3
.r_min:
    cmp.w   #14,d3
    ble.s   .r_max
    moveq   #14,d3
.r_max:
    move.w  d3,orb_r
    move.w  d3,d0
    muls.w  d0,d0
    move.w  d0,orb_r2               ; r^2 (granica poswiaty)
    lsr.w   #2,d0
    move.w  d0,orb_core_r2          ; (r/2)^2 (granica jasnego rdzenia)

    ; Przygotuj kolory: rdzen (jasnosc 15) i poswiata (jasnosc 8)
    lea     shade_lut_v2,a0
    moveq   #0,d0
    move.b  orb_base_col,d0
    move.b  15*256(a0,d0.w),orb_core_col
    move.b  8*256(a0,d0.w),orb_halo_col

    ; Petla dy = -r .. +r
    move.w  orb_r,d7
    neg.w   d7                      ; dy = -r
.oy_lp:
    move.w  orb_cy,d5
    add.w   d7,d5                   ; py = cy + dy
    bmi.w   .oy_next
    ifd FULL_RES
    cmp.w   #255,d5
    else
    cmp.w   #127,d5
    endif
    bgt.w   .orb_done

    move.w  d7,d4
    muls.w  d4,d4                   ; dy^2

    lea     chunky_buf,a1
    lea     zbuf_3d,a2
    move.w  d5,d0
    mulu.w  #640,d0
    add.l   d0,a1
    add.l   d0,d0
    add.l   d0,a2

    move.w  orb_r,d6
    neg.w   d6                      ; dx = -r
    move.w  orb_z,d3
    move.w  orb_r2,d2
    move.w  orb_core_r2,a3

.ox_lp:
    move.w  orb_cx,d5
    add.w   d6,d5                   ; px = cx + dx
    bmi.s   .ox_next
    cmp.w   #319,d5
    bgt.s   .oy_next

    move.w  d6,d0
    asr.w   #1,d0
    muls.w  d0,d0
    add.w   d4,d0                   ; dist2 = (dx/2)^2 + dy^2 (idealne kolo w 320x128)
    cmp.w   d2,d0
    bgt.s   .ox_next

    ; Test 16-bitowego Z-Buffera!
    cmp.w   (a2,d5.w*2),d3
    bge.s   .ox_next
    move.w  d3,(a2,d5.w*2)

    cmp.w   a3,d0
    ble.s   .is_core
    move.b  orb_halo_col,(a1,d5.w)
    bra.s   .ox_next
.is_core:
    move.b  orb_core_col,(a1,d5.w)

.ox_next:
    addq.w  #1,d6
    cmp.w   orb_r,d6
    ble.s   .ox_lp

.oy_next:
    addq.w  #1,d7
    cmp.w   orb_r,d7
    ble.w   .oy_lp

.orb_done:
    movem.l (sp)+,d0-d7/a0-a4
    rts

    section aura_env_data,data_p
    even
orb_z:        dc.w 0
orb_cx:       dc.w 0
orb_cy:       dc.w 0
orb_r:        dc.w 0
orb_r2:       dc.w 0
orb_core_r2:  dc.w 0
orb_base_col: dc.b 0
orb_core_col: dc.b 0
orb_halo_col: dc.b 0
    section code,code

; ============================================================================
;  MODUL PELNEJ KAMERY 3D 6DOF (Yaw / Pitch / Roll) - Krok 2
; ============================================================================
;     even
; build_cam_matrix_3d: wylicza macierz obrotu kamery cam_m00..cam_m22
; Input: d0.b = cam_yaw, d1.b = cam_pitch, d2.b = cam_roll
    even
build_cam_matrix_3d:
    movem.l d0-d7/a0-a1,-(sp)
    jsr     build_rot_matrix_3d
    lea     rot_m00,a0
    lea     cam_m00,a1
    ; Transpozycja macierzy obiektu = odwrotny obrot kamery!
    move.w  (a0),(a1)               ; cam_m00 = rot_m00
    move.w  6(a0),2(a1)             ; cam_m01 = rot_m10
    move.w  12(a0),4(a1)            ; cam_m02 = rot_m20
    move.w  2(a0),6(a1)             ; cam_m10 = rot_m01
    move.w  8(a0),8(a1)             ; cam_m11 = rot_m11
    move.w  14(a0),10(a1)           ; cam_m12 = rot_m21
    move.w  4(a0),12(a1)            ; cam_m20 = rot_m02
    move.w  10(a0),14(a1)           ; cam_m21 = rot_m12
    move.w  16(a0),16(a1)           ; cam_m22 = rot_m22
    move.b  #1,cam_3d_active
    movem.l (sp)+,d0-d7/a0-a1
    rts

    section aura_env_data,data_p
    even
cam_m00: dc.w 256
cam_m01: dc.w 0
cam_m02: dc.w 0
cam_m10: dc.w 0
cam_m11: dc.w 256
cam_m12: dc.w 0
cam_m20: dc.w 0
cam_m21: dc.w 0
cam_m22: dc.w 256
cam_3d_active: dc.b 0,0
    section code,code

; ============================================================================
;  MODUL 3D VERTEX MORPHING (Krok 4 - Interpolacja siatek 3D na M68020)
;  Input: a0 -> mesh_A [x.w, y.w, z.w] * N
;         a1 -> mesh_B [x.w, y.w, z.w] * N
;         a2 -> out_verts [x.w, y.w, z.w] * N (w Fast RAM)
;         d0.w -> waga alpha (0 = 100% mesh_A, 256 = 100% mesh_B)
;         d7.w -> liczba wierzcholkow N
; ============================================================================
morph_verts_3d:
    movem.l d0-d7/a0-a2,-(sp)
    subq.w  #1,d7
    bmi.s   .mv_done
    move.w  #256,d6
    sub.w   d0,d6                   ; d6 = 256 - alpha (waga A), d0 = alpha (waga B)
.mv_lp:
    ; X
    move.w  (a0)+,d1
    muls.w  d6,d1
    move.w  (a1)+,d2
    muls.w  d0,d2
    add.l   d2,d1
    asr.l   #8,d1
    move.w  d1,(a2)+
    ; Y
    move.w  (a0)+,d1
    muls.w  d6,d1
    move.w  (a1)+,d2
    muls.w  d0,d2
    add.l   d2,d1
    asr.l   #8,d1
    move.w  d1,(a2)+
    ; Z
    move.w  (a0)+,d1
    muls.w  d6,d1
    move.w  (a1)+,d2
    muls.w  d0,d2
    add.l   d2,d1
    asr.l   #8,d1
    move.w  d1,(a2)+
    dbf     d7,.mv_lp
.mv_done:
    movem.l (sp)+,d0-d7/a0-a2
    rts

    section fastram_bss,data_p
v2_morph_buf: ds.w 2048*3
    section code,code

    section rom_p,data_p
    even
inst_m00: ds.w 9
inst_cx:  dc.w 0
inst_cy:  dc.w 0
inst_cz:  dc.w 0
    section code,code
