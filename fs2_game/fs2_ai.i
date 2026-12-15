        section code,code
; ============================================================================
; MODUL AI WALKI KOLOWEJ I OKRETOW LINIOWYCH (WYDZIELONY Z FS2_WORLD.I)
; ============================================================================
fs2_update_shivan_ai:
        move.l  #$7fffffff,d5
        move.l  cam_x,d1
        move.l  cam_y,d2
        move.l  cam_z,d3

        tst.b   29(a4)
        bne.s   .ai_scan
        tst.b   fs2_wing_order
        bne.s   .ai_scan
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a0
        adda.w  d0,a0
        tst.w   24(a0)
        ble.s   .ai_scan
        tst.b   29(a0)
        beq.s   .ai_scan
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
        bra.w   .ai_tgt_ready

.ai_scan:
        tst.b   29(a4)
        beq.s   .ai_scan_ships
        move.l  cam_x,d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .pgx
        neg.w   d0
.pgx:   move.l  cam_y,d4
        sub.l   4(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .pgy
        neg.w   d4
.pgy:   add.w   d4,d0
        move.l  cam_z,d4
        sub.l   8(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .pgz
        neg.w   d4
.pgz:   add.w   d4,d0
        ext.l   d0
        move.l  d0,d5

.ai_scan_ships:
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d6
.sn_lp: cmpa.l  a0,a4
        beq.s   .sn_nx
        tst.w   24(a0)
        ble.s   .sn_nx
        move.b  29(a4),d0
        cmp.b   29(a0),d0
        beq.s   .sn_nx
        move.l  (a0),d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #6,d0
        bpl.s   .sx_p
        neg.w   d0
.sx_p:  move.l  4(a0),d4
        sub.l   4(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .sy_p
        neg.w   d4
.sy_p:  add.w   d4,d0
        move.l  8(a0),d4
        sub.l   8(a4),d4
        asr.l   #8,d4
        asr.l   #6,d4
        bpl.s   .sz_p
        neg.w   d4
.sz_p:  add.w   d4,d0
        ext.l   d0
        cmp.l   d5,d0
        bge.s   .sn_nx
        move.l  d0,d5
        move.l  (a0),d1
        move.l  4(a0),d2
        move.l  8(a0),d3
.sn_nx: lea     FS2_SHIP_SIZE(a0),a0
        dbf     d6,.sn_lp
.ai_tgt_ready:
        move.l  d1,fs2_ai_tx
        move.l  d2,fs2_ai_ty
        move.l  d3,fs2_ai_tz

        sub.l   (a4),d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.l   4(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.l   8(a4),d3
        asr.l   #8,d3
        asr.l   #6,d3

        move.b  28(a4),d0
        cmp.b   #2,d0
        beq.w   .ai_capital
        cmp.b   #3,d0
        beq.w   .ai_capital
        cmp.b   #5,d0
        beq.w   .ai_capital
        cmp.b   #6,d0
        beq.w   .ai_capital

        move.w  d1,d6
        bpl.s   .ax
        neg.w   d6
.ax:    move.w  d2,d0
        bpl.s   .ay
        neg.w   d0
.ay:    add.w   d0,d6
        move.w  d3,d0
        bpl.s   .az
        neg.w   d0
.az:    add.w   d0,d6

        move.b  30(a4),d0
        lsr.b   #5,d0
        and.b   #3,d0
        cmp.b   #1,d0
        beq.s   .st_breakoff
        cmp.b   #2,d0
        beq.w   .st_reengage

        cmp.w   #1150,d6
        bge.s   .st0_fly
        move.b  30(a4),d0
        and.b   #$80,d0
        or.b    #(1<<5)|31,d0
        move.b  d0,30(a4)
        bra.s   .st_breakoff

.st0_fly:
        move.w  d7,d0
        and.w   #3,d0
        subq.w  #1,d0
        muls.w  #260,d0
        add.w   d0,d1
        move.w  d7,d0
        and.w   #1,d0
        muls.w  #200,d0
        sub.w   #100,d0
        add.w   d0,d2
        moveq   #4,d4
        bra.w   .ai_steer

.st_breakoff:
        move.b  30(a4),d0
        move.b  d0,d4
        and.b   #$1f,d4
        beq.w   .to_st2
        subq.b  #1,d4
        and.b   #$e0,d0
        or.b    d4,d0
        move.b  d0,30(a4)
        btst    #0,d7
        beq.s   .bo_l
        addq.w  #5,18(a4)
        move.w  #28,20(a4)
        move.w  #-48,22(a4)
        bra.w   .bo_vel
.bo_l:  subq.w  #5,18(a4)
        move.w  #232,20(a4)
        move.w  #48,22(a4)
.bo_vel:and.w   #255,18(a4)
        lea     sin_tab,a0
        move.w  20(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d2
        neg.w   d2
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d4
        move.w  18(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        muls.w  d4,d1
        asr.l   #8,d1
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3
        muls.w  d4,d3
        asr.l   #8,d3
        asr.w   #3,d1
        asr.w   #3,d2
        asr.w   #3,d3
        move.w  d1,12(a4)
        move.w  d2,14(a4)
        move.w  d3,16(a4)
        rts

.to_st2:
        move.b  30(a4),d0
        and.b   #$80,d0
        or.b    #(2<<5)|31,d0
        move.b  d0,30(a4)
.st_reengage:
        move.b  30(a4),d0
        move.b  d0,d4
        and.b   #$1f,d4
        beq.s   .to_st0
        cmp.w   #1550,d6
        bge.s   .to_st0
        subq.b  #1,d4
        and.b   #$e0,d0
        or.b    d4,d0
        move.b  d0,30(a4)
        moveq   #3,d4
        bra.w   .ai_steer

.to_st0:
        move.b  30(a4),d0
        and.b   #$80,d0
        move.b  d0,30(a4)
        moveq   #4,d4

.ai_steer:
        move.w  d4,-(sp)
        move.w  d1,d0
        move.w  d3,d4
        moveq   #0,d5
        tst.w   d4
        bge.s   .az_p
        move.w  #128,d5
        neg.w   d4
        neg.w   d0
.az_p:  cmp.w   #8,d4
        bge.s   .az_ok
        moveq   #8,d4
.az_ok: ext.l   d0
        asl.l   #5,d0
        divs.w  d4,d0
        cmp.w   #60,d0
        ble.s   .ay1
        moveq   #60,d0
.ay1:   cmp.w   #-60,d0
        bge.s   .ay2
        moveq   #-60,d0
.ay2:   add.w   d5,d0
        and.w   #255,d0

        move.w  (sp)+,d5
        move.w  18(a4),d4
        sub.w   d4,d0
        ext.w   d0
        cmp.w   #128,d0
        ble.s   .yw1
        sub.w   #256,d0
.yw1:   cmp.w   #-128,d0
        bge.s   .yw2
        add.w   #256,d0
.yw2:   asr.w   d5,d0
        add.w   d0,18(a4)
        and.w   #255,18(a4)
        asl.w   #3,d0
        neg.w   d0
        move.w  d0,22(a4)

        move.w  d2,d0
        asr.w   #4,d0
        cmp.w   #48,d0
        ble.s   .pt1
        moveq   #48,d0
.pt1:   cmp.w   #-48,d0
        bge.s   .pt2
        moveq   #-48,d0
.pt2:   neg.w   d0
        move.w  20(a4),d4
        ext.w   d4
        sub.w   d4,d0
        asr.w   #3,d0
        add.w   d0,d4
        and.w   #255,d4
        move.w  d4,20(a4)

        lea     sin_tab,a0
        move.w  20(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d2
        neg.w   d2
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d4

        move.w  18(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        muls.w  d4,d1
        asr.l   #8,d1
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3
        muls.w  d4,d3
        asr.l   #8,d3

        asr.w   #3,d1
        asr.w   #3,d2
        asr.w   #3,d3
        move.w  d1,12(a4)
        move.w  d2,14(a4)
        move.w  d3,16(a4)

        move.b  30(a4),d0
        and.b   #$60,d0
        bne.s   .ai_dn
        moveq   #0,d0
        move.b  31(a4),d0
        tst.b   29(a4)
        beq.s   .fr_f
        and.w   #TBL_AI_HOSTILE_MASK,d0
        cmp.w   #20,d0
        bne.s   .ai_dn
        bsr.w   fso_ai_check_firing_cone
        tst.l   d0
        beq.s   .ai_dn
        bsr.w   fs2_spawn_enemy_bolt
        bra.s   .ai_dn
.fr_f:  and.w   #TBL_AI_FRIENDLY_MASK,d0
        cmp.w   #38,d0
        bne.s   .ai_dn
        bsr.w   fso_ai_check_firing_cone
        tst.l   d0
        beq.s   .ai_dn
        bsr.w   fs2_spawn_enemy_bolt
.ai_dn: rts

.ai_capital:
        clr.w   20(a4)
        clr.w   22(a4)
        lea     sin_tab,a0
        move.w  18(a4),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d3
        asr.w   #6,d1
        asr.w   #6,d3
        move.w  d1,12(a4)
        clr.w   14(a4)
        move.w  d3,16(a4)
        moveq   #0,d0
        move.b  31(a4),d0
        and.w   #63,d0
        cmp.w   #12,d0
        bne.s   .cap_dn
        bsr.w   fs2_spawn_enemy_bolt
.cap_dn:rts

