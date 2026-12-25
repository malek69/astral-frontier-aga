whd_exec_init:
        lea     .libs(pc),a3
.lb_lp: move.l  (a3)+,d7
        beq.s   .lb_dn
        move.l  d7,a6
        move.w  #-6,d0
        lea     s_sup(pc),a0
.lv_lp: bsr.w   put_jmp
        subq.w  #6,d0
        cmp.w   #-1020,d0
        bge.s   .lv_lp
        bra.s   .lb_lp
.libs:  dc.l    EXEC_B,GFX_B,INT_B,DOS_B,0
.lb_dn:
        move.l  #EXEC_B,a6
        move.l  a6,$4.w
        move.w  #39,20(a6)
        lea     s_rts(pc),a0
        move.w  #-132,d0                ; Forbid
        bsr.w   put_jmp
        move.w  #-138,d0                ; Permit
        bsr.w   put_jmp
        move.w  #-414,d0                ; CloseLibrary
        bsr.w   put_jmp
        move.w  #-174,d0                ; RemIntServer
        bsr.w   put_jmp
        move.w  #-210,d0                ; FreeMem
        bsr.w   put_jmp
        lea     s_openl(pc),a0
        move.w  #-552,d0                ; OpenLibrary
        bsr.w   put_jmp
        lea     s_vbl(pc),a0
        move.w  #-168,d0                ; AddIntServer
        bsr.w   put_jmp
        lea     s_alloc(pc),a0
        move.w  #-198,d0                ; AllocMem
        bsr.w   put_jmp
        lea     s_cache(pc),a0
        move.w  #-648,d0                ; CacheControl
        bsr.w   put_jmp
        rts
s_cache:movem.l d1/a0-a2,-(sp)
        move.l  rl(pc),a2
        jsr     (resload_SetCACR,a2)
        movem.l (sp)+,d1/a0-a2
        rts
s_alloc:addq.l  #7,d0
        and.l   #$fffffff8,d0
        btst    #1,d1
        beq.s   .afast
        lea     chip_p(pc),a0
        move.l  (a0),d1
        add.l   d0,(a0)
        move.l  d1,d0
        rts
.afast: lea     fast_p(pc),a0
        move.l  (a0),d1
        add.l   d0,(a0)
        move.l  d1,d0
        rts
s_openl:move.b  (a1),d0
        cmp.b   #'g',d0
        beq.s   .og
        cmp.b   #'i',d0
        beq.s   .oi
        cmp.b   #'d',d0
        beq.s   .od
        move.l  #EXEC_B,d0
        rts
.og:    move.l  #GFX_B,d0
        rts
.oi:    move.l  #INT_B,d0
        rts
.od:    move.l  #DOS_B,d0
        rts
s_sup:  moveq   #0,d0
s_rts:  rts
s_vbl:  lea     vbl_c(pc),a0
        move.l  18(a1),(a0)
        lea     vbl_d(pc),a0
        move.l  14(a1),(a0)
        lea     vbl_irq(pc),a0
        move.l  a0,$6c.w
        move.w  #$0020,$dff09c
        move.w  #$c020,$dff09a
        rts
vbl_irq:movem.l d0-d7/a0-a6,-(sp)
        move.w  $dff01e,d0
        btst    #5,d0
        beq.s   .v_end
        move.l  vbl_c(pc),d0
        beq.s   .v_clr
        move.l  d0,a0
        move.l  vbl_d(pc),a1
        jsr     (a0)
.v_clr: move.w  #$0020,$dff09c
.v_end: movem.l (sp)+,d0-d7/a0-a6
        rte
