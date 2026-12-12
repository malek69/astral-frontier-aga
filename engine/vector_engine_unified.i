        section code,code
; ============================================================================
; ENGINE/VECTOR_ENGINE_UNIFIED.I — VectorEngine AGA 3.0 (Gouraud + High-Poly)
; ============================================================================

vec_transform_hp_mesh:
        movem.l d0-d7/a0-a3,-(sp)
        subq.w  #1,d7
        bmi.w   .thp_dn
        lea     rot_m00,a2
        lea     hp_proj_buf,a1

.thp_lp:
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.w  (a0)+,d2


        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,-(sp)
        muls.w  2(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  4(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        add.w   d4,d3
        move.w  (sp)+,d1

        move.w  d3,-(sp)
        move.w  d0,d3
        muls.w  6(a2),d3
        move.w  d1,-(sp)
        muls.w  8(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  10(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        add.w   d5,d3
        move.w  (sp)+,d1

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        add.w   d6,d0
        sub.w   vec_cam_z,d0
        move.w  d0,d2
        move.w  d3,d1
        sub.w   vec_cam_y,d1
        move.w  (sp)+,d0
        sub.w   vec_cam_x,d0

        cmp.w   #220,d2
        bgt.s   .z_ok
        clr.l   (a1)+
        move.w  #$7fff,(a1)+
        clr.w   (a1)+
        addq.l  #6,a0
        dbf     d7,.thp_lp
        bra.w   .thp_dn

.rej_v: clr.l   (a1)+
        move.w  #$7fff,(a1)+
        clr.w   (a1)+
        addq.l  #6,a0
        dbf     d7,.thp_lp
        bra.w   .thp_dn
.z_ok:  move.w  d0,d3
        bpl.s   .ax_ok
        neg.w   d3
.ax_ok: cmp.w   d2,d3
        bgt.s   .rej_v
        muls.w  #440,d0
        divs.w  d2,d0
        bvs.s   .rej_v
        add.w   #320,d0
        move.w  d0,(a1)+

        muls.w  #440,d1
        divs.w  d2,d1
        neg.w   d1
        tst.b   vec_cockpit_mode
        beq.s   .cy_std
        add.w   #155,d1
        bra.s   .cy_dn
.cy_std:add.w   #240,d1
.cy_dn:
        move.w  d1,(a1)+
        move.w  d2,(a1)+

        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.w  (a0)+,d2

        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,-(sp)
        muls.w  2(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  4(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        move.w  (sp)+,d1

        move.w  d3,-(sp)
        move.w  d0,d3
        muls.w  6(a2),d3
        move.w  d1,-(sp)
        muls.w  8(a2),d1
        add.l   d1,d3
        move.w  d2,d1
        muls.w  10(a2),d1
        add.l   d1,d3
        asr.l   #8,d3
        move.w  (sp)+,d1

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  (sp)+,d1

        muls.w  vec_light_x,d1
        muls.w  vec_light_y,d3
        add.l   d3,d1
        muls.w  vec_light_z,d0
        add.l   d0,d1
        asr.l   #8,d1

        add.w   #256,d1
        asr.w   #4,d1
        add.w   vec_light_boost,d1
        cmp.w   #24,d1
        blt.s   .no_spec
        addq.w  #3,d1
.no_spec:
        tst.b   vec_cockpit_mode
        beq.s   .s_chk2
        cmp.w   #6,d1
        bge.s   .s_mn
        moveq   #6,d1
        bra.s   .s_mn
.s_chk2:cmp.w   #2,d1
        bge.s   .s_mn
        moveq   #2,d1
.s_mn:  cmp.w   #28,d1
        ble.s   .s_mx
        moveq   #28,d1
.s_mx:  lsl.w   #8,d1
        move.w  d1,(a1)+
        dbf     d7,.thp_lp
.thp_dn:movem.l (sp)+,d0-d7/a0-a3
        rts

vec_draw_gouraud_mesh:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  (a0)+,d7
        subq.w  #1,d7
        blt.w   .dgm_dn
        move.b  d5,vec_base_col
        lea     hp_proj_buf,a1

.dgm_lp:
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.w  (a0)+,d2
        move.w  (a0)+,d3
        move.b  d3,vec_base_col
        movem.l d7/a0-a1,-(sp)

        lsl.w   #3,d0
        lsl.w   #3,d1
        lsl.w   #3,d2
        lea     (a1,d0.w),a2
        lea     (a1,d1.w),a3
        lea     (a1,d2.w),a4

        move.w  4(a2),d3
        cmp.w   #$7fff,d3
        beq.w   .dgm_sk
        move.w  4(a3),d4
        cmp.w   #$7fff,d4
        beq.w   .dgm_sk
        move.w  4(a4),d5
        cmp.w   #$7fff,d5
        beq.w   .dgm_sk
        add.w   d4,d3
        add.w   d5,d3
        divs.w  #3,d3
        move.w  d3,vec_tri_z

        move.w  (a3),d0
        sub.w   (a2),d0
        move.w  2(a4),d1
        sub.w   2(a2),d1
        muls.w  d1,d0
        move.w  2(a3),d2
        sub.w   2(a2),d2
        move.w  (a4),d3
        sub.w   (a2),d3
        muls.w  d3,d2
        sub.l   d2,d0
        ble.w   .dgm_sk

        move.w  (a2),d0
        move.w  2(a2),d1
        move.w  (a3),d2
        move.w  2(a3),d3
        move.w  (a4),d4
        move.w  2(a4),d5
        ; Ochrona przed rozciagnietymi trojkatami (wszystkie 3 boki <= 150 px)
        move.w  d0,d6
        sub.w   d2,d6
        bpl.s   .dx1ok
        neg.w   d6
.dx1ok: cmp.w   #150,d6
        bgt.w   .dgm_sk
        move.w  d0,d6
        sub.w   d4,d6
        bpl.s   .dx2ok
        neg.w   d6
.dx2ok: cmp.w   #150,d6
        bgt.w   .dgm_sk
        move.w  d2,d6
        sub.w   d4,d6
        bpl.s   .dx3ok
        neg.w   d6
.dx3ok: cmp.w   #150,d6
        bgt.w   .dgm_sk
        move.w  d1,d6
        sub.w   d3,d6
        bpl.s   .dy1ok
        neg.w   d6
.dy1ok: cmp.w   #150,d6
        bgt.w   .dgm_sk
        move.w  d1,d6
        sub.w   d5,d6
        bpl.s   .dy2ok
        neg.w   d6
.dy2ok: cmp.w   #150,d6
        bgt.w   .dgm_sk
        move.w  d3,d6
        sub.w   d5,d6
        bpl.s   .dy3ok
        neg.w   d6
.dy3ok: cmp.w   #150,d6
        bgt.w   .dgm_sk
        move.w  6(a2),vec_vs0
        move.w  6(a3),vec_vs1
        move.w  6(a4),vec_vs2
        bsr.w   vec_fill_gouraud_tri

.dgm_sk:movem.l (sp)+,d7/a0-a1
        dbf     d7,.dgm_lp
.dgm_dn:movem.l (sp)+,d0-d7/a0-a5
        rts

vec_fill_gouraud_tri:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  vec_vs0,d6
        move.w  vec_vs1,d7
        move.w  vec_vs2,a5

        cmp.w   d3,d1
        ble.s   .g1
        exg     d0,d2
        exg     d1,d3
        exg     d6,d7
.g1:    cmp.w   d5,d1
        ble.s   .g2
        exg     d0,d4
        exg     d1,d5
        exg     d6,a5
.g2:    cmp.w   d5,d3
        ble.s   .g3
        exg     d2,d4
        exg     d3,d5
        exg     d7,a5
.g3:    move.w  d0,vec_vx0
        move.w  d1,vec_vy0
        move.w  d6,vec_vs0
        move.w  d2,vec_vx1
        move.w  d3,vec_vy1
        move.w  d7,vec_vs1
        move.w  d4,vec_vx2
        move.w  d5,vec_vy2
        move.w  a5,vec_vs2

        move.w  d1,d6
        move.w  d5,d7
        cmp.w   d7,d6
        beq.w   .gt_end
        tst.w   d6
        bge.s   .gymn
        moveq   #0,d6
.gymn:  cmp.w   #479,d7
        ble.s   .gymx
        move.w  #479,d7
.gymx:  cmp.w   d7,d6
        bgt.w   .gt_end

.gylp:  move.w  vec_vy2,d3
        sub.w   vec_vy0,d3
        beq.w   .gnxt
        move.w  d6,d2
        sub.w   vec_vy0,d2

        move.w  vec_vx2,d4
        sub.w   vec_vx0,d4
        muls.w  d2,d4
        divs.w  d3,d4
        bvs.w   .gnxt
        add.w   vec_vx0,d4

        move.w  vec_vs2,d0
        sub.w   vec_vs0,d0
        muls.w  d2,d0
        divs.w  d3,d0
        add.w   vec_vs0,d0
        move.w  d0,vec_sl

        move.w  vec_vy1,d3
        cmp.w   d3,d6
        bge.s   .gbh
        sub.w   vec_vy0,d3
        beq.s   .gxb0
        move.w  vec_vx1,d5
        sub.w   vec_vx0,d5
        muls.w  d2,d5
        divs.w  d3,d5
        bvs.w   .gnxt
        add.w   vec_vx0,d5
        move.w  vec_vs1,d0
        sub.w   vec_vs0,d0
        muls.w  d2,d0
        divs.w  d3,d0
        add.w   vec_vs0,d0
        move.w  d0,vec_sr
        bra.s   .gsp
.gxb0:  move.w  vec_vx0,d5
        move.w  vec_vs0,vec_sr
        bra.s   .gsp

.gbh:   move.w  vec_vy2,d3
        sub.w   vec_vy1,d3
        beq.s   .gxb1
        move.w  d6,d2
        sub.w   vec_vy1,d2
        move.w  vec_vx2,d5
        sub.w   vec_vx1,d5
        muls.w  d2,d5
        divs.w  d3,d5
        bvs.w   .gnxt
        add.w   vec_vx1,d5
        move.w  vec_vs2,d0
        sub.w   vec_vs1,d0
        muls.w  d2,d0
        divs.w  d3,d0
        add.w   vec_vs1,d0
        move.w  d0,vec_sr
        bra.s   .gsp
.gxb1:  move.w  vec_vx1,d5
        move.w  vec_vs1,vec_sr

.gsp:   move.w  vec_sl,d0
        move.w  vec_sr,d1
        cmp.w   d5,d4
        ble.s   .glr
        exg     d4,d5
        exg     d0,d1
.glr:   move.w  d5,d3
        sub.w   d4,d3
        blt.w   .gnxt
        bne.s   .gdiv
        moveq   #1,d3
.gdiv:  cmp.w   #420,d3
        bgt.w   .gnxt
        sub.w   d0,d1
        ext.l   d1
        divs.w  d3,d1
        bvs.w   .gnxt

        tst.w   d4
        bge.s   .gxl
        neg.w   d4
        move.w  d4,d2
        muls.w  d1,d2
        add.w   d2,d0
        moveq   #0,d4
.gxl:   cmp.w   #638,d5
        bgt.s   .gxr_m
        addq.w  #1,d5
        bra.s   .gxr
.gxr_m: move.w  #639,d5
.gxr:   sub.w   d4,d5
        blt.s   .gnxt

        moveq   #0,d2
        move.w  d6,d2
        mulu.w  #640,d2
        ext.l   d4
        add.l   d4,d2
        lea     chunky_buf,a3
        add.l   d2,a3
        lea     zbuf_3d,a4
        add.l   d2,d2
        add.l   d2,a4
        move.w  vec_tri_z,d2
        move.b  vec_base_col,d4

.gpx:   cmp.w   (a4),d2
        bge.s   .gsk
        move.w  d2,(a4)
        move.w  d0,d3
        bpl.s   .g_pos
        moveq   #0,d3
.g_pos: lsr.w   #8,d3
        cmp.w   #31,d3
        ble.s   .g_max
        moveq   #31,d3
.g_max: add.b   d4,d3
        move.b  d3,(a3)
.gsk:   add.w   d1,d0
        addq.l  #2,a4
        addq.l  #1,a3
        dbf     d5,.gpx

.gnxt:  addq.w  #1,d6
        cmp.w   d7,d6
        ble.w   .gylp
.gt_end:movem.l (sp)+,d0-d7/a0-a5
        rts

vec_set_rot_y:
        moveq   #0,d1
        moveq   #0,d2

; Pelna macierz obrotu 3D Euler XYZ: d0 = Yaw (Y), d1 = Pitch (X), d2 = Roll (Z) [0..1023]
vec_set_rot_xyz:
        movem.l d0-d7/a0-a2,-(sp)
        lea     sin_tab_1024,a0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3          ; sy
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d4          ; cy

        and.w   #$3ff,d1
        move.w  (a0,d1.w*2),d5          ; sx
        add.w   #256,d1
        and.w   #$3ff,d1
        move.w  (a0,d1.w*2),d6          ; cx

        and.w   #$3ff,d2
        move.w  (a0,d2.w*2),d7          ; sz
        add.w   #256,d2
        and.w   #$3ff,d2
        move.w  (a0,d2.w*2),d0          ; cz

        lea     rot_m00,a2
        ; m00 = cy*cz
        move.w  d4,d1
        muls.w  d0,d1
        asr.l   #8,d1
        move.w  d1,(a2)
        ; m01 = -cy*sz
        move.w  d4,d1
        muls.w  d7,d1
        asr.l   #8,d1
        neg.w   d1
        move.w  d1,2(a2)
        ; m02 = sy
        move.w  d3,4(a2)

        ; m10 = cx*sz + sx*sy*cz
        move.w  d6,d1
        muls.w  d7,d1
        asr.l   #8,d1
        move.w  d5,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d0,d2
        asr.l   #8,d2
        add.w   d2,d1
        move.w  d1,6(a2)

        ; m11 = cx*cz - sx*sy*sz
        move.w  d6,d1
        muls.w  d0,d1
        asr.l   #8,d1
        move.w  d5,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d7,d2
        asr.l   #8,d2
        sub.w   d2,d1
        move.w  d1,8(a2)

        ; m12 = -sx*cy
        move.w  d5,d1
        muls.w  d4,d1
        asr.l   #8,d1
        neg.w   d1
        move.w  d1,10(a2)

        ; m20 = sx*sz - cx*sy*cz
        move.w  d5,d1
        muls.w  d7,d1
        asr.l   #8,d1
        move.w  d6,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d0,d2
        asr.l   #8,d2
        sub.w   d2,d1
        move.w  d1,12(a2)

        ; m21 = sx*cz + cx*sy*sz
        move.w  d5,d1
        muls.w  d0,d1
        asr.l   #8,d1
        move.w  d6,d2
        muls.w  d3,d2
        asr.l   #8,d2
        muls.w  d7,d2
        asr.l   #8,d2
        add.w   d2,d1
        move.w  d1,14(a2)

        ; m22 = cx*cy
        move.w  d6,d1
        muls.w  d4,d1
        asr.l   #8,d1
        move.w  d1,16(a2)

        movem.l (sp)+,d0-d7/a0-a2
        rts

vec_play_intro:
        movem.l d0-d7/a0-a6,-(sp)
        tst.l   scr_ptr
        beq.s   .vpi_np
        move.l  scr_ptr,a0
        lea     44(a0),a0
        lea     vec_intro_rgb32,a1
        move.l  gfx_base,a6
        jsr     -882(a6)
.vpi_np:
        move.w  #360,fs2_pr_timer
        move.b  #$ff,kbd_held_raw

.vci_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars

        jsr     clear_zbuffer_v2
        move.w  #-165,vec_light_x
        move.w  #-125,vec_light_y
        move.w  #-145,vec_light_z

        move.w  #360,d2
        sub.w   fs2_pr_timer,d2
        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        ble.w   .vci_a23

        move.w  d2,d0
        muls.w  #3,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #3,d6
        neg.w   d6
        add.w   #1850,d6
        lea     g_fs2_capital_verts,a0
        move.w  #g_fs2_capital_vcount,d7
        move.w  #175,d4
        move.w  #55,d5
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_capital_tris,a0
        move.b  #32,d5
        bsr.w   vec_draw_gouraud_mesh

        move.w  #195,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d4
        muls.w  #2,d4
        sub.w   #240,d4
        lea     g_fs2_hercules_verts,a0
        move.w  #g_fs2_hercules_vcount,d7
        move.w  #-115,d5
        move.w  #960,d6
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_hercules_tris,a0
        move.b  #128,d5
        bsr.w   vec_draw_gouraud_mesh

        move.w  d2,d0
        and.w   #15,d0
        muls.w  #8,d0
        add.w   #105,d0
        move.w  d0,d2
        add.w   #26,d2
        move.w  #123,d1
        move.b  #158,d6
        bsr.w   vec_draw_beam
        cmp.w   #195,d0
        blt.w   .vci_hud
        move.w  #215,d0
        move.w  #108,d1
        move.w  #24,d2
        bsr.w   vec_draw_particles
        bra.w   .vci_hud

.vci_a23:
        cmp.w   #120,d0
        ble.w   .vci_a3

        sub.w   #120,d2
        move.w  #36,d0
        add.w   d2,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #5,d6
        neg.w   d6
        add.w   #1650,d6
        lea     g_fs2_capital_verts,a0
        move.w  #g_fs2_capital_vcount,d7
        clr.w   d4
        move.w  #-15,d5
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_capital_tris,a0
        move.b  #96,d5
        bsr.w   vec_draw_gouraud_mesh
        bra.w   .vci_hud

.vci_a3:
        sub.w   #240,d2
        lea     sin_tab_1024,a0
        move.w  d2,d0
        muls.w  #8,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d3
        add.w   #256,d0
        and.w   #$3ff,d0
        move.w  (a0,d0.w*2),d1
        lea     rot_m00,a2
        move.w  d1,(a2)
        move.w  d3,2(a2)
        move.w  #45,4(a2)
        neg.w   d3
        move.w  d3,6(a2)
        move.w  d1,8(a2)
        clr.w   10(a2)
        move.w  #-45,12(a2)
        clr.w   14(a2)
        move.w  #252,16(a2)

        move.w  d2,d6
        muls.w  #6,d6
        neg.w   d6
        add.w   #920,d6
        cmp.w   #440,d6
        bge.s   .z3ok
        move.w  #440,d6
.z3ok:
        lea     g_fs2_hercules_verts,a0
        move.w  #g_fs2_hercules_vcount,d7
        clr.w   d4
        move.w  #-20,d5
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_hercules_tris,a0
        move.b  #32,d5
        bsr.w   vec_draw_gouraud_mesh

.vci_hud:
        bsr.w   vec_draw_letterbox
        lea     fs2_in_a1_0,a2
        lea     chunky_buf+20*640+104,a3
        jsr     fs2_draw_mini_text
        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        bgt.s   .it1
        cmp.w   #120,d0
        bgt.s   .it2
        lea     fs2_in_a3_1,a4
        lea     fs2_in_a3_2,a5
        bra.s   .itd
.it2:   lea     fs2_in_a2_1,a4
        lea     fs2_in_a2_2,a5
        bra.s   .itd
.it1:   lea     fs2_in_a1_1,a4
        lea     fs2_in_a1_2,a5
.itd:   move.l  a4,a2
        lea     chunky_buf+432*640+48,a3
        jsr     fs2_draw_mini_text
        move.l  a5,a2
        lea     chunky_buf+456*640+48,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_640x480_to_aga
        move.b  #1,swap_ready
        subq.w  #1,fs2_pr_timer
        ble.s   .vci_end
        cmp.w   #340,fs2_pr_timer
        bgt.w   .vci_lp
        btst    #6,CIAAPRA
        beq.s   .vci_end
        move.b  kbd_held_raw,d0
        cmp.b   #$40,d0
        beq.s   .vci_end
        cmp.b   #$44,d0
        beq.s   .vci_end
        cmp.b   #$45,d0
        beq.s   .vci_end
        bra.w   .vci_lp
.vci_end:
        move.b  #$ff,kbd_held_raw
        jsr     fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a6
        rts

vec_play_jump:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #110,fs2_pr_timer
.vcj_lp:jsr     wait_vbl
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.vcj_zb:move.l  d1,(a0)+
        dbf     d0,.vcj_zb
        move.w  #110,d2
        sub.w   fs2_pr_timer,d2
        move.w  d2,d0
        muls.w  #6,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #8,d6
        neg.w   d6
        add.w   #1250,d6
        lea     g_fs2_capital_verts,a0
        move.w  #g_fs2_capital_vcount,d7
        clr.w   d4
        clr.w   d5
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_capital_tris,a0
        move.b  #128,d5
        bsr.w   vec_draw_gouraud_mesh
        bsr.w   vec_draw_letterbox
        lea     vec_jg_txt(pc),a2
        lea     chunky_buf+226*320+40,a3
        jsr     fs2_draw_mini_text
        jsr     c2p_640x480_to_aga
        move.b  #1,swap_ready
        subq.w  #1,fs2_pr_timer
        bgt.w   .vcj_lp
        movem.l (sp)+,d0-d7/a0-a5
        rts

vec_play_victory:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  #360,fs2_pr_timer
        move.b  #$ff,kbd_held_raw
.vcv_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick
        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars
        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.vcv_zb:move.l  d1,(a0)+
        dbf     d0,.vcv_zb
        move.w  #360,d2
        sub.w   fs2_pr_timer,d2
        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        ble.w   .vcv_a23

        move.w  d2,d0
        muls.w  #5,d0
        bsr.w   vec_set_rot_y
        lea     g_fs2_capital_verts,a0
        move.w  #g_fs2_capital_vcount,d7
        clr.w   d4
        move.w  #-15,d5
        move.w  #1050,d6
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_capital_tris,a0
        move.b  #96,d5
        bsr.w   vec_draw_gouraud_mesh
        move.w  d2,d0
        and.w   #15,d0
        asr.w   #1,d0
        move.w  d0,vec_light_boost      ; blysk wybuchu rozswietla pancernik 3D!
        move.w  #160,d0
        move.w  #112,d1
        lsr.w   #1,d2
        add.w   #12,d2
        bsr.w   vec_draw_particles
        move.b  #96,d5
        bsr.w   vec_draw_3d_debris
        clr.w   vec_light_boost
        bra.w   .vcv_hud

.vcv_a23:
        cmp.w   #120,d0
        ble.w   .vcv_a3
        sub.w   #120,d2
        move.w  d2,d0
        muls.w  #4,d0
        bsr.w   vec_set_rot_y
        lea     g_fs2_capital_verts,a0
        move.w  #g_fs2_capital_vcount,d7
        clr.w   d4
        clr.w   d5
        move.w  #980,d6
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_capital_tris,a0
        move.b  #128,d5
        bsr.w   vec_draw_gouraud_mesh
        bra.w   .vcv_hud

.vcv_a3:
        sub.w   #240,d2
        move.w  d2,d0
        muls.w  #3,d0
        bsr.w   vec_set_rot_y
        move.w  d2,d6
        muls.w  #4,d6
        neg.w   d6
        add.w   #1050,d6
        lea     g_fs2_hercules_verts,a0
        move.w  #g_fs2_hercules_vcount,d7
        clr.w   d4
        move.w  #-15,d5
        bsr.w   vec_transform_hp_mesh
        lea     g_fs2_hercules_tris,a0
        move.b  #32,d5
        bsr.w   vec_draw_gouraud_mesh

.vcv_hud:
        bsr.w   vec_draw_letterbox
        lea     vec_out_a1_0,a2
        lea     chunky_buf+10*320+44,a3
        jsr     fs2_draw_mini_text
        move.w  fs2_pr_timer,d0
        cmp.w   #240,d0
        bgt.s   .ot1
        cmp.w   #120,d0
        bgt.s   .ot2
        lea     vec_out_a3_1,a4
        lea     vec_out_a3_2,a5
        bra.s   .otd
.ot2:   lea     vec_out_a2_1,a4
        lea     vec_out_a2_2,a5
        bra.s   .otd
.ot1:   lea     vec_out_a1_1,a4
        lea     vec_out_a1_2,a5
.otd:   move.l  a4,a2
        lea     chunky_buf+432*640+48,a3
        jsr     fs2_draw_mini_text
        move.l  a5,a2
        lea     chunky_buf+456*640+48,a3
        jsr     fs2_draw_mini_text
        jsr     c2p_640x480_to_aga
        move.b  #1,swap_ready
        subq.w  #1,fs2_pr_timer
        ble.s   .vcv_end
        cmp.w   #340,fs2_pr_timer
        bgt.w   .vcv_lp
        btst    #6,CIAAPRA
        beq.s   .vcv_end
        move.b  kbd_held_raw,d0
        cmp.b   #$40,d0
        beq.s   .vcv_end
        cmp.b   #$44,d0
        beq.s   .vcv_end
        cmp.b   #$45,d0
        beq.s   .vcv_end
        bra.w   .vcv_lp
.vcv_end:
        move.b  #$ff,kbd_held_raw
        jsr     fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a6
        rts

vec_clear_nebula:
        lea     chunky_buf,a0
        move.w  #479,d0
        moveq   #0,d1
.nb_y:  move.w  d1,d2
        sub.w   #240,d2
        bpl.s   .nb_p
        neg.w   d2
.nb_p:  lsr.w   #4,d2
        moveq   #5,d3
        sub.w   d2,d3
        bpl.s   .nb_c
        moveq   #0,d3
.nb_c:  cmp.w   #5,d3
        ble.s   .nb_ok
        moveq   #5,d3
.nb_ok:  move.b  d3,d4
        lsl.w   #8,d4
        move.b  d3,d4
        move.w  d4,d5
        swap    d4
        move.w  d5,d4
        move.w  #159,d5
.nb_x:  move.l  d4,(a0)+
        dbf     d5,.nb_x
        addq.w  #1,d1
        dbf     d0,.nb_y
        rts

vec_draw_beam:
        movem.l d0-d7/a0,-(sp)
        lea     chunky_buf,a0
        move.w  d2,d4
        sub.w   d0,d4                   ; dx
        move.w  d3,d5
        sub.w   d1,d5                   ; dy
        swap    d0
        clr.w   d0
        swap    d1
        clr.w   d1
        ext.l   d4
        asl.l   #8,d4
        ext.l   d5
        asl.l   #8,d5
        move.w  #255,d7
.bm_lp: move.l  d0,d2
        swap    d2
        move.l  d1,d3
        swap    d3
        cmp.w   #2,d2
        blt.s   .bm_nx
        cmp.w   #636,d2
        bgt.s   .bm_nx
        cmp.w   #2,d3
        blt.s   .bm_nx
        cmp.w   #477,d3
        bgt.s   .bm_nx
        mulu.w  #640,d3
        ext.l   d2
        add.l   d2,d3
        move.b  d6,(a0,d3.l)
        move.b  #255,1(a0,d3.l)
        move.b  d6,640(a0,d3.l)
.bm_nx: add.l   d4,d0
        add.l   d5,d1
        dbf     d7,.bm_lp
        movem.l (sp)+,d0-d7/a0
        rts

vec_draw_particles:
        movem.l d0-d7/a0-a2,-(sp)
        move.w  d2,vec_pt_rad
        moveq   #63,d7
        move.w  #$2b9d,d6
.pt_lp: rol.w   #5,d6
        eor.w   #$4d27,d6
        ; Wylicz pozycje 3D czasteczki wokol zrodla (wx=0, wy=-15, wz=1050)
        move.w  d6,d2
        ext.w   d2
        muls.w  vec_pt_rad,d2
        asr.l   #5,d2
        add.w   #1050,d2
        sub.w   vec_cam_z,d2
        cmp.w   #64,d2
        ble.w   .pt_nx                  ; pz <= 64 -> odrzuc

        rol.w   #3,d6
        move.w  d6,d0
        ext.w   d0
        muls.w  vec_pt_rad,d0
        asr.l   #5,d0
        sub.w   vec_cam_x,d0
        ext.l   d0
        asl.l   #8,d0
        divs.w  d2,d0
        tst.b   vec_hires_mode
        beq.s   .px3
        add.w   d0,d0
        add.w   #320,d0
        move.w  #636,d5
        bra.s   .px_c
.px3:   add.w   #160,d0
        move.w  #316,d5
.px_c:  cmp.w   #4,d0
        blt.w   .pt_nx
        cmp.w   d5,d0
        bgt.w   .pt_nx

        rol.w   #3,d6
        move.w  d6,d1
        ext.w   d1
        muls.w  vec_pt_rad,d1
        asr.l   #5,d1
        sub.w   #15,d1
        sub.w   vec_cam_y,d1
        ext.l   d1
        asl.l   #8,d1
        divs.w  d2,d1
        neg.w   d1
        add.w   #240,d1
        cmp.w   #27,d1
        blt.s   .pt_nx
        cmp.w   #210,d1
        bgt.s   .pt_nx

        ; Test w Z-Buforze 3D (iskry przelatuja przed i za statkiem!)
        moveq   #0,d3
        move.w  d1,d3
        tst.b   vec_hires_mode
        beq.s   .pm3
        mulu.w  #640,d3
        bra.s   .pm_o
.pm3:   mulu.w  #640,d3
.pm_o:  add.w   d0,d3
        lea     zbuf_3d,a1
        cmp.w   (a1,d3.l*2),d2
        bge.s   .pt_nx
        move.w  d2,(a1,d3.l*2)

        lea     chunky_buf,a0
        move.b  #56,d4
        cmp.w   #20,d7
        bge.s   .pt_c
        move.b  #7,d4
.pt_c:  move.b  d4,(a0,d3.l)
        move.b  #50,1(a0,d3.l)
.pt_nx: dbf     d7,.pt_lp
        movem.l (sp)+,d0-d7/a0-a2
        rts

vec_draw_letterbox:
        bra.s   .lb_hi
        lea     chunky_buf,a0
        move.w  #26*80-1,d0
        moveq   #0,d1
.vl1:   move.l  d1,(a0)+
        dbf     d0,.vl1
        lea     chunky_buf+212*320,a0
        move.w  #44*80-1,d0
.vl2:   move.l  d1,(a0)+
        dbf     d0,.vl2
        rts
.lb_hi: lea     chunky_buf,a0
        move.w  #26*160-1,d0
        moveq   #0,d1
.vh1:   move.l  d1,(a0)+
        dbf     d0,.vh1
        lea     chunky_buf+416*640,a0
        move.w  #44*160-1,d0
.vh2:   move.l  d1,(a0)+
        dbf     d0,.vh2
        rts

vec_draw_stars:
        movem.l d0-d7/a0,-(sp)
        lea     chunky_buf,a0
        move.w  vbl_tick+2,d7
        lsl.w   #3,d7
        move.w  #349,d6
        move.w  #$3a71,d5
.st_lp: rol.w   #5,d5
        eor.w   #$5935,d5
        ; Glebia Z gwiazdy (32..543) malejaca w czasie
        move.w  d5,d2
        sub.w   d7,d2
        and.w   #511,d2
        add.w   #32,d2

        ; X3D (-512..+511) -> sx = (x*256)/z + 320
        rol.w   #7,d5
        move.w  d5,d0
        ext.w   d0
        asl.w   #2,d0
        ext.l   d0
        asl.l   #8,d0
        divs.w  d2,d0
        add.w   #320,d0
        cmp.w   #2,d0
        blt.s   .st_nx
        cmp.w   #636,d0
        bgt.s   .st_nx

        ; Y3D (-384..+383) -> sy = (y*256)/z + 240
        rol.w   #3,d5
        move.w  d5,d1
        ext.w   d1
        muls.w  #6,d1
        ext.l   d1
        asl.l   #8,d1
        divs.w  d2,d1
        add.w   #240,d1
        cmp.w   #2,d1
        blt.s   .st_nx
        cmp.w   #477,d1
        bgt.s   .st_nx

        mulu.w  #640,d1
        ext.l   d0
        add.l   d0,d1
        move.b  #254,d3
        cmp.w   #320,d2
        bgt.s   .st_p
        move.b  #255,d3
        cmp.w   #120,d2
        bgt.s   .st_p
        move.b  #7,d3
.st_p:  move.b  d3,(a0,d1.l)
        move.b  d3,1(a0,d1.l)
        cmp.w   #280,d2
        bgt.s   .st_nx
        move.b  d3,640(a0,d1.l)
        move.b  d3,641(a0,d1.l)
        cmp.w   #140,d2
        bgt.s   .st_nx
        move.b  d3,2(a0,d1.l)
        move.b  d3,642(a0,d1.l)
.st_nx: dbf     d6,.st_lp
        movem.l (sp)+,d0-d7/a0
        rts

vec_draw_3d_debris:
        movem.l d0-d7/a0-a4,-(sp)
        move.w  d2,vec_pt_rad
        move.b  d5,vec_base_col
        moveq   #15,d7                  ; 16 wirujacych trojkatnych odlamkow 3D
        move.w  #$61a3,d6

.db_lp: rol.w   #5,d6
        eor.w   #$3c91,d6
        ; Srodek odlamka w 3D (wx, wy, wz)
        move.w  d6,d2
        ext.w   d2
        muls.w  vec_pt_rad,d2
        asr.l   #5,d2
        add.w   #1020,d2
        sub.w   vec_cam_z,d2
        cmp.w   #64,d2
        ble.w   .db_nx
        move.w  d2,vec_tri_z

        rol.w   #3,d6
        move.w  d6,d0
        ext.w   d0
        muls.w  vec_pt_rad,d0
        asr.l   #5,d0
        sub.w   vec_cam_x,d0
        ext.l   d0
        asl.l   #8,d0
        divs.w  d2,d0
        add.w   d0,d0
        add.w   #320,d0
        move.w  d0,d4                   ; sx srodka odlamka

        rol.w   #3,d6
        move.w  d6,d1
        ext.w   d1
        muls.w  vec_pt_rad,d1
        asr.l   #5,d1
        sub.w   #15,d1
        sub.w   vec_cam_y,d1
        ext.l   d1
        asl.l   #8,d1
        divs.w  d2,d1
        neg.w   d1
        add.w   #240,d1                 ; sy srodka odlamka

        ; 3 wirujace wierzcholki odlamka wokol (d4, d1)
        move.w  d4,d0
        subq.w  #7,d0
        move.w  d1,d2
        addq.w  #5,d2
        move.w  d4,d3
        addq.w  #8,d3
        move.w  d1,d5
        addq.w  #3,d5
        exg     d1,d2                   ; (x0,y0) = (d0,d1)
        move.w  d3,d2
        move.w  d5,d3                   ; (x1,y1) = (d2,d3)
        subq.w  #6,d4
        subq.w  #8,d5                   ; (x2,y2) = (d4,d5)
        move.w  #$1a00,vec_vs0
        move.w  #$0c00,vec_vs1
        move.w  #$1f00,vec_vs2
        bsr.w   vec_fill_gouraud_tri

.db_nx: dbf     d7,.db_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts

; ============================================================================
; UNIWERSALNY ODTWARZACZ OSI CZASU PRZERYWNIKOW (vec_play_cutscene)
; Wejscie: a0 = wskaznik na tablice ujec (Shot Table):
;   Kazdy wpis (36 bajtow):
;     +0:  dur.w (liczba klatek, 0 = koniec filmu)
;     +2:  verts_ptr.l, +6: tris_ptr.l
;     +10: ramp_col.w (32=GTVA, 96=Vane, 128=Turkus)
;     +12: z_start.w, +14: z_step.w
;     +16: yaw_start.w, +18: yaw_step.w
;     +20: pitch.w, +22: roll_step.w
;     +24: fx_flags.w (bit0=particles/debris, bit1=light_pulse)
;     +26: title_ptr.l, +30: line1_ptr.l, +34: line2_ptr.l (razem 38 bajtow)
; ============================================================================
vec_play_cutscene:
        movem.l d0-d7/a0-a6,-(sp)
        move.l  a0,a6
        move.b  #$ff,kbd_held_raw

.shot_lp:
        move.w  (a6),d0                 ; dur
        beq.w   .cs_done
        move.w  d0,fs2_pr_timer
        clr.w   vec_shot_tick

.frm_lp:jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     pt_music
        jsr     fs2_audio_tick

        bsr.w   vec_clear_nebula
        bsr.w   vec_draw_stars

        lea     zbuf_3d,a0
        move.w  #40959,d0
        move.l  #$7fff7fff,d1
.cs_zb: move.l  d1,(a0)+
        dbf     d0,.cs_zb

        move.w  vec_shot_tick,d4
        ; Oblicz katy obrotu Eulera XYZ
        move.w  d4,d0
        muls.w  18(a6),d0
        add.w   16(a6),d0               ; yaw
        move.w  20(a6),d1               ; pitch
        move.w  d4,d2
        muls.w  22(a6),d2               ; roll
        bsr.w   vec_set_rot_xyz

        ; Oblicz glebie Z obiektu
        move.w  d4,d6
        muls.w  14(a6),d6
        add.w   12(a6),d6

        ; Dynamiczny blysk swiatla jesli ustawiony bit 1 w fx_flags
        clr.w   vec_light_boost
        btst    #1,25(a6)
        beq.s   .no_lp
        move.w  d4,d0
        and.w   #15,d0
        asr.w   #1,d0
        move.w  d0,vec_light_boost
.no_lp:
        move.l  2(a6),a0                ; verts
        move.w  -2(a0),d7               ; vcount (zapisany przed etykieta lub w naglowku)
        clr.w   d4
        move.w  #-15,d5
        bsr.w   vec_transform_hp_mesh
        move.l  6(a6),a0                ; tris
        move.b  11(a6),d5               ; ramp_col
        bsr.w   vec_draw_gouraud_mesh

        ; Czasteczki 3D i odlamki jesli ustawiony bit 0 w fx_flags
        btst    #0,25(a6)
        beq.s   .no_fx
        move.w  vec_shot_tick,d2
        lsr.w   #1,d2
        add.w   #10,d2
        bsr.w   vec_draw_particles
        move.b  11(a6),d5
        bsr.w   vec_draw_3d_debris
.no_fx:
        clr.w   vec_light_boost
        bsr.w   vec_draw_letterbox

        move.l  26(a6),a2
        lea     chunky_buf+10*320+48,a3
        jsr     fs2_draw_mini_text
        move.l  30(a6),a2
        lea     chunky_buf+432*640+48,a3
        jsr     fs2_draw_mini_text
        move.l  34(a6),a2
        lea     chunky_buf+456*640+48,a3
        jsr     fs2_draw_mini_text

        jsr     c2p_640x480_to_aga
        addq.w  #1,vec_shot_tick
        subq.w  #1,fs2_pr_timer
        ble.s   .nxt_sh

        btst    #6,CIAAPRA
        beq.s   .cs_done
        move.b  kbd_held_raw,d0
        cmp.b   #$40,d0
        beq.s   .cs_done
        cmp.b   #$45,d0
        beq.s   .cs_done
        bra.w   .frm_lp

.nxt_sh:lea     38(a6),a6
        bra.w   .shot_lp

.cs_done:
        move.b  #$ff,kbd_held_raw
        jsr     fs2_wait_release
        movem.l (sp)+,d0-d7/a0-a6
        rts

        ifd LANG_PL
vec_jg_txt:   dc.b "SKOK NADPRZESTRZENNY  TUNEL GTVA",0
vec_out_a1_0: dc.b "KAMPANIA VANGUARD  ZWYCIESTWO 6/6",0
vec_out_a1_1: dc.b "AKT I  ARMADA KAELENA VANE ROZBITA",0
vec_out_a1_2: dc.b "OKRET FLAGOWY SD LUCIFER ZNISZCZONY",0
vec_out_a2_1: dc.b "AKT II  SZESC SEKTOROW WYZWOLONYCH",0
vec_out_a2_2: dc.b "SZLAK NADPRZESTRZENNY GTVA OTWARTY",0
vec_out_a3_1: dc.b "AKT III  POWROT ESKADRY NA TCS AETHER",0
vec_out_a3_2: dc.b "DZIEKUJEMY ZA GRE  MISJA WYKONANA",0
        else
vec_jg_txt:   dc.b "HYPERSPACE TRANSIT  GTVA CONDUIT",0
vec_out_a1_0: dc.b "VANGUARD CAMPAIGN  VICTORY 6/6",0
vec_out_a1_1: dc.b "ACT I  KAELEN VANE ARMADA DEFEATED",0
vec_out_a1_2: dc.b "FLAGSHIP SD LUCIFER DESTROYED",0
vec_out_a2_1: dc.b "ACT II  ALL SIX SECTORS LIBERATED",0
vec_out_a2_2: dc.b "GTVA SUBSPACE CORRIDORS SECURED",0
vec_out_a3_1: dc.b "ACT III  VANGUARD RETURNS TO AETHER",0
vec_out_a3_2: dc.b "THANK YOU FOR PLAYING  MISSION DONE",0
        endif
        even

        include "hp_meshes.i"


        section vec_ctrl,data
        even
vec_cam_x:       dc.w 0
vec_cam_y:       dc.w 0
vec_cam_z:       dc.w 0
vec_light_x:     dc.w 115
vec_light_y:     dc.w 165
vec_light_z:     dc.w -155
vec_light_boost: dc.w 0
vec_pt_rad:      dc.w 16
vec_shot_tick:   dc.w 0
        section code,code

        section fastram_bss,bss
        even
hp_proj_buf:  ds.l 256
vec_tri_z:    ds.w 1
vec_vx0:      ds.w 1
vec_vy0:      ds.w 1
vec_vs0:      ds.w 1
vec_vx1:      ds.w 1
vec_vy1:      ds.w 1
vec_vs1:      ds.w 1
vec_vx2:      ds.w 1
vec_vy2:      ds.w 1
vec_vs2:      ds.w 1
vec_sl:       ds.w 1
vec_sr:       ds.w 1
vec_base_col: ds.b 1
vec_cur_col:    ds.b 1
vec_hires_mode: ds.b 1
        even
        section code,code


; ============================================================================
; vec_morph_hp_mesh - Plynny 3D Vertex Morphing miedzy dwiema brylami 3D
; ============================================================================
vec_morph_hp_mesh:
        movem.l d0-d7/a0-a2,-(sp)
        subq.w  #1,d7
        blt.s   .mr_dn
        move.w  #256,d5
        sub.w   d6,d5
.mr_lp: moveq   #5,d4
.mr_c:  move.w  (a0)+,d0
        muls.w  d5,d0
        move.w  (a1)+,d1
        muls.w  d6,d1
        add.l   d1,d0
        asr.l   #8,d0
        move.w  d0,(a2)+
        dbf     d4,.mr_c
        dbf     d7,.mr_lp
.mr_dn: movem.l (sp)+,d0-d7/a0-a2
        rts

; === HARDMESH MODELS ===
        cnop    0,4
vec_intro_rgb32:
        dc.w    256,0
        dc.l    $00000000,$00000000,$00000000
        dc.l    $00000000,$00000000,$00000000
        dc.l    $01010101,$01010101,$01010101
        dc.l    $01010101,$01010101,$02020202
        dc.l    $01010101,$02020202,$03030303
        dc.l    $02020202,$02020202,$04040404
        dc.l    $02020202,$03030303,$05050505
        dc.l    $02020202,$03030303,$06060606
        dc.l    $03030303,$04040404,$07070707
        dc.l    $03030303,$05050505,$08080808
        dc.l    $04040404,$05050505,$09090909
        dc.l    $04040404,$06060606,$0a0a0a0a
        dc.l    $05050505,$07070707,$0b0b0b0b
        dc.l    $05050505,$07070707,$0c0c0c0c
        dc.l    $06060606,$08080808,$0d0d0d0d
        dc.l    $06060606,$09090909,$0f0f0f0f
        dc.l    $07070707,$0a0a0a0a,$10101010
        dc.l    $08080808,$0a0a0a0a,$11111111
        dc.l    $08080808,$0b0b0b0b,$12121212
        dc.l    $09090909,$0c0c0c0c,$14141414
        dc.l    $09090909,$0d0d0d0d,$15151515
        dc.l    $0a0a0a0a,$0e0e0e0e,$16161616
        dc.l    $0a0a0a0a,$0e0e0e0e,$17171717
        dc.l    $0b0b0b0b,$0f0f0f0f,$19191919
        dc.l    $0c0c0c0c,$10101010,$1a1a1a1a
        dc.l    $0c0c0c0c,$11111111,$1c1c1c1c
        dc.l    $0d0d0d0d,$12121212,$1d1d1d1d
        dc.l    $0d0d0d0d,$13131313,$1e1e1e1e
        dc.l    $0e0e0e0e,$13131313,$20202020
        dc.l    $0f0f0f0f,$14141414,$21212121
        dc.l    $0f0f0f0f,$15151515,$23232323
        dc.l    $10101010,$16161616,$24242424
        dc.l    $12121212,$16161616,$1c1c1c1c
        dc.l    $14141414,$18181818,$1e1e1e1e
        dc.l    $16161616,$1a1a1a1a,$21212121
        dc.l    $18181818,$1d1d1d1d,$24242424
        dc.l    $1b1b1b1b,$20202020,$27272727
        dc.l    $1e1e1e1e,$23232323,$2a2a2a2a
        dc.l    $21212121,$27272727,$2e2e2e2e
        dc.l    $25252525,$2a2a2a2a,$32323232
        dc.l    $28282828,$2e2e2e2e,$36363636
        dc.l    $2c2c2c2c,$32323232,$3a3a3a3a
        dc.l    $2f2f2f2f,$36363636,$3e3e3e3e
        dc.l    $33333333,$3a3a3a3a,$42424242
        dc.l    $37373737,$3e3e3e3e,$47474747
        dc.l    $3a3a3a3a,$42424242,$4b4b4b4b
        dc.l    $3e3e3e3e,$46464646,$50505050
        dc.l    $42424242,$4a4a4a4a,$54545454
        dc.l    $46464646,$4f4f4f4f,$59595959
        dc.l    $4b4b4b4b,$53535353,$5e5e5e5e
        dc.l    $4f4f4f4f,$58585858,$63636363
        dc.l    $53535353,$5c5c5c5c,$68686868
        dc.l    $57575757,$61616161,$6d6d6d6d
        dc.l    $5c5c5c5c,$66666666,$72727272
        dc.l    $60606060,$6b6b6b6b,$77777777
        dc.l    $65656565,$70707070,$7c7c7c7c
        dc.l    $69696969,$74747474,$82828282
        dc.l    $6e6e6e6e,$79797979,$87878787
        dc.l    $72727272,$7e7e7e7e,$8c8c8c8c
        dc.l    $77777777,$83838383,$92929292
        dc.l    $7c7c7c7c,$88888888,$97979797
        dc.l    $80808080,$8e8e8e8e,$9d9d9d9d
        dc.l    $85858585,$93939393,$a2a2a2a2
        dc.l    $8a8a8a8a,$98989898,$a8a8a8a8
        dc.l    $22222222,$26262626,$2c2c2c2c
        dc.l    $25252525,$29292929,$2f2f2f2f
        dc.l    $28282828,$2c2c2c2c,$32323232
        dc.l    $2c2c2c2c,$30303030,$36363636
        dc.l    $30303030,$35353535,$3b3b3b3b
        dc.l    $35353535,$39393939,$40404040
        dc.l    $3a3a3a3a,$3e3e3e3e,$45454545
        dc.l    $3f3f3f3f,$43434343,$4a4a4a4a
        dc.l    $44444444,$49494949,$4f4f4f4f
        dc.l    $49494949,$4e4e4e4e,$55555555
        dc.l    $4f4f4f4f,$54545454,$5b5b5b5b
        dc.l    $54545454,$59595959,$61616161
        dc.l    $5a5a5a5a,$5f5f5f5f,$67676767
        dc.l    $60606060,$65656565,$6d6d6d6d
        dc.l    $66666666,$6c6c6c6c,$73737373
        dc.l    $6c6c6c6c,$72727272,$79797979
        dc.l    $72727272,$78787878,$80808080
        dc.l    $79797979,$7f7f7f7f,$87878787
        dc.l    $7f7f7f7f,$85858585,$8d8d8d8d
        dc.l    $86868686,$8c8c8c8c,$94949494
        dc.l    $8c8c8c8c,$93939393,$9b9b9b9b
        dc.l    $93939393,$9a9a9a9a,$a2a2a2a2
        dc.l    $9a9a9a9a,$a0a0a0a0,$a9a9a9a9
        dc.l    $a1a1a1a1,$a7a7a7a7,$b0b0b0b0
        dc.l    $a8a8a8a8,$afafafaf,$b7b7b7b7
        dc.l    $afafafaf,$b6b6b6b6,$bfbfbfbf
        dc.l    $b6b6b6b6,$bdbdbdbd,$c6c6c6c6
        dc.l    $bdbdbdbd,$c4c4c4c4,$cececece
        dc.l    $c4c4c4c4,$cccccccc,$d5d5d5d5
        dc.l    $cbcbcbcb,$d3d3d3d3,$dddddddd
        dc.l    $d3d3d3d3,$dadadada,$e4e4e4e4
        dc.l    $dadadada,$e2e2e2e2,$ecececec
        dc.l    $20202020,$0a0a0a0a,$0c0c0c0c
        dc.l    $22222222,$0a0a0a0a,$0c0c0c0c
        dc.l    $25252525,$0b0b0b0b,$0d0d0d0d
        dc.l    $28282828,$0c0c0c0c,$0e0e0e0e
        dc.l    $2b2b2b2b,$0c0c0c0c,$0e0e0e0e
        dc.l    $2f2f2f2f,$0d0d0d0d,$0f0f0f0f
        dc.l    $32323232,$0e0e0e0e,$10101010
        dc.l    $36363636,$0e0e0e0e,$11111111
        dc.l    $3a3a3a3a,$0f0f0f0f,$12121212
        dc.l    $3e3e3e3e,$10101010,$13131313
        dc.l    $43434343,$11111111,$14141414
        dc.l    $47474747,$12121212,$15151515
        dc.l    $4c4c4c4c,$13131313,$16161616
        dc.l    $50505050,$13131313,$17171717
        dc.l    $55555555,$14141414,$18181818
        dc.l    $5a5a5a5a,$15151515,$19191919
        dc.l    $5f5f5f5f,$16161616,$1a1a1a1a
        dc.l    $63636363,$17171717,$1b1b1b1b
        dc.l    $68686868,$18181818,$1c1c1c1c
        dc.l    $6e6e6e6e,$19191919,$1d1d1d1d
        dc.l    $73737373,$1a1a1a1a,$1f1f1f1f
        dc.l    $78787878,$1b1b1b1b,$20202020
        dc.l    $7d7d7d7d,$1c1c1c1c,$21212121
        dc.l    $82828282,$1d1d1d1d,$22222222
        dc.l    $88888888,$1e1e1e1e,$23232323
        dc.l    $8d8d8d8d,$1f1f1f1f,$24242424
        dc.l    $93939393,$20202020,$26262626
        dc.l    $98989898,$22222222,$27272727
        dc.l    $9e9e9e9e,$23232323,$28282828
        dc.l    $a4a4a4a4,$24242424,$29292929
        dc.l    $a9a9a9a9,$25252525,$2b2b2b2b
        dc.l    $afafafaf,$26262626,$2c2c2c2c
        dc.l    $0a0a0a0a,$20202020,$2a2a2a2a
        dc.l    $0b0b0b0b,$22222222,$2d2d2d2d
        dc.l    $0d0d0d0d,$26262626,$30303030
        dc.l    $0f0f0f0f,$29292929,$34343434
        dc.l    $11111111,$2d2d2d2d,$39393939
        dc.l    $13131313,$32323232,$3d3d3d3d
        dc.l    $15151515,$36363636,$42424242
        dc.l    $17171717,$3b3b3b3b,$47474747
        dc.l    $1a1a1a1a,$40404040,$4d4d4d4d
        dc.l    $1c1c1c1c,$45454545,$52525252
        dc.l    $1f1f1f1f,$4a4a4a4a,$58585858
        dc.l    $21212121,$4f4f4f4f,$5d5d5d5d
        dc.l    $24242424,$55555555,$63636363
        dc.l    $27272727,$5a5a5a5a,$69696969
        dc.l    $29292929,$60606060,$70707070
        dc.l    $2c2c2c2c,$66666666,$76767676
        dc.l    $2f2f2f2f,$6c6c6c6c,$7c7c7c7c
        dc.l    $32323232,$72727272,$83838383
        dc.l    $35353535,$78787878,$89898989
        dc.l    $38383838,$7e7e7e7e,$90909090
        dc.l    $3b3b3b3b,$84848484,$97979797
        dc.l    $3e3e3e3e,$8a8a8a8a,$9e9e9e9e
        dc.l    $41414141,$91919191,$a4a4a4a4
        dc.l    $45454545,$97979797,$abababab
        dc.l    $48484848,$9e9e9e9e,$b3b3b3b3
        dc.l    $4b4b4b4b,$a4a4a4a4,$babababa
        dc.l    $4e4e4e4e,$abababab,$c1c1c1c1
        dc.l    $52525252,$b2b2b2b2,$c8c8c8c8
        dc.l    $55555555,$b8b8b8b8,$d0d0d0d0
        dc.l    $58585858,$bfbfbfbf,$d7d7d7d7
        dc.l    $5c5c5c5c,$c6c6c6c6,$dededede
        dc.l    $5f5f5f5f,$cdcdcdcd,$e6e6e6e6
        dc.l    $2d2d2d2d,$12121212,$04040404
        dc.l    $30303030,$14141414,$05050505
        dc.l    $34343434,$17171717,$06060606
        dc.l    $38383838,$1a1a1a1a,$07070707
        dc.l    $3d3d3d3d,$1e1e1e1e,$08080808
        dc.l    $42424242,$22222222,$09090909
        dc.l    $48484848,$26262626,$0b0b0b0b
        dc.l    $4e4e4e4e,$2a2a2a2a,$0c0c0c0c
        dc.l    $54545454,$2f2f2f2f,$0d0d0d0d
        dc.l    $5a5a5a5a,$33333333,$0f0f0f0f
        dc.l    $60606060,$38383838,$10101010
        dc.l    $67676767,$3d3d3d3d,$12121212
        dc.l    $6d6d6d6d,$42424242,$14141414
        dc.l    $74747474,$47474747,$15151515
        dc.l    $7b7b7b7b,$4c4c4c4c,$17171717
        dc.l    $82828282,$51515151,$19191919
        dc.l    $89898989,$57575757,$1a1a1a1a
        dc.l    $90909090,$5c5c5c5c,$1c1c1c1c
        dc.l    $97979797,$62626262,$1e1e1e1e
        dc.l    $9f9f9f9f,$67676767,$20202020
        dc.l    $a6a6a6a6,$6d6d6d6d,$21212121
        dc.l    $aeaeaeae,$72727272,$23232323
        dc.l    $b6b6b6b6,$78787878,$25252525
        dc.l    $bebebebe,$7e7e7e7e,$27272727
        dc.l    $c6c6c6c6,$84848484,$29292929
        dc.l    $cdcdcdcd,$8a8a8a8a,$2b2b2b2b
        dc.l    $d6d6d6d6,$90909090,$2d2d2d2d
        dc.l    $dededede,$96969696,$2f2f2f2f
        dc.l    $e6e6e6e6,$9c9c9c9c,$31313131
        dc.l    $eeeeeeee,$a2a2a2a2,$33333333
        dc.l    $f7f7f7f7,$a9a9a9a9,$35353535
        dc.l    $ffffffff,$afafafaf,$37373737
        dc.l    $0e0e0e0e,$10101010,$1a1a1a1a
        dc.l    $0f0f0f0f,$11111111,$1b1b1b1b
        dc.l    $10101010,$12121212,$1d1d1d1d
        dc.l    $11111111,$14141414,$1e1e1e1e
        dc.l    $12121212,$15151515,$20202020
        dc.l    $14141414,$17171717,$22222222
        dc.l    $15151515,$18181818,$25252525
        dc.l    $17171717,$1a1a1a1a,$27272727
        dc.l    $19191919,$1c1c1c1c,$29292929
        dc.l    $1a1a1a1a,$1e1e1e1e,$2b2b2b2b
        dc.l    $1c1c1c1c,$20202020,$2e2e2e2e
        dc.l    $1e1e1e1e,$22222222,$30303030
        dc.l    $20202020,$24242424,$33333333
        dc.l    $22222222,$26262626,$36363636
        dc.l    $23232323,$28282828,$38383838
        dc.l    $25252525,$2b2b2b2b,$3b3b3b3b
        dc.l    $27272727,$2d2d2d2d,$3e3e3e3e
        dc.l    $29292929,$2f2f2f2f,$41414141
        dc.l    $2b2b2b2b,$31313131,$44444444
        dc.l    $2d2d2d2d,$34343434,$46464646
        dc.l    $30303030,$36363636,$49494949
        dc.l    $32323232,$39393939,$4c4c4c4c
        dc.l    $34343434,$3b3b3b3b,$4f4f4f4f
        dc.l    $36363636,$3d3d3d3d,$52525252
        dc.l    $38383838,$40404040,$56565656
        dc.l    $3a3a3a3a,$42424242,$59595959
        dc.l    $3d3d3d3d,$45454545,$5c5c5c5c
        dc.l    $3f3f3f3f,$48484848,$5f5f5f5f
        dc.l    $41414141,$4a4a4a4a,$62626262
        dc.l    $43434343,$4d4d4d4d,$65656565
        dc.l    $46464646,$4f4f4f4f,$69696969
        dc.l    $48484848,$52525252,$6c6c6c6c
        dc.l    $1c1c1c1c,$1e1e1e1e,$22222222
        dc.l    $1f1f1f1f,$21212121,$25252525
        dc.l    $23232323,$25252525,$29292929
        dc.l    $28282828,$2a2a2a2a,$2e2e2e2e
        dc.l    $2e2e2e2e,$2f2f2f2f,$33333333
        dc.l    $33333333,$35353535,$39393939
        dc.l    $39393939,$3b3b3b3b,$3e3e3e3e
        dc.l    $3f3f3f3f,$41414141,$44444444
        dc.l    $46464646,$47474747,$4b4b4b4b
        dc.l    $4c4c4c4c,$4e4e4e4e,$51515151
        dc.l    $53535353,$55555555,$58585858
        dc.l    $5a5a5a5a,$5c5c5c5c,$5f5f5f5f
        dc.l    $61616161,$63636363,$65656565
        dc.l    $69696969,$6a6a6a6a,$6d6d6d6d
        dc.l    $70707070,$71717171,$74747474
        dc.l    $78787878,$79797979,$7b7b7b7b
        dc.l    $7f7f7f7f,$80808080,$83838383
        dc.l    $87878787,$88888888,$8a8a8a8a
        dc.l    $8f8f8f8f,$90909090,$92929292
        dc.l    $97979797,$98989898,$9a9a9a9a
        dc.l    $9f9f9f9f,$a0a0a0a0,$a2a2a2a2
        dc.l    $a8a8a8a8,$a8a8a8a8,$aaaaaaaa
        dc.l    $b0b0b0b0,$b1b1b1b1,$b2b2b2b2
        dc.l    $b8b8b8b8,$b9b9b9b9,$babababa
        dc.l    $c1c1c1c1,$c1c1c1c1,$c2c2c2c2
        dc.l    $c9c9c9c9,$cacacaca,$cbcbcbcb
        dc.l    $d2d2d2d2,$d3d3d3d3,$d3d3d3d3
        dc.l    $dbdbdbdb,$dbdbdbdb,$dcdcdcdc
        dc.l    $e4e4e4e4,$e4e4e4e4,$e5e5e5e5
        dc.l    $edededed,$edededed,$edededed
        dc.l    $f6f6f6f6,$f6f6f6f6,$f6f6f6f6
        dc.l    $ffffffff,$ffffffff,$ffffffff
        dc.l    0

vec_cockpit_mode: dc.b 0
        even
