whd_dos_init:
        move.l  #DOS_B,a6
        move.w  #39,20(a6)
        lea     s_dopen(pc),a0
        move.w  #-30,d0                 ; Open
        bsr.w   put_jmp
        lea     s_dclose(pc),a0
        move.w  #-36,d0                 ; Close
        bsr.w   put_jmp
        lea     s_dread(pc),a0
        move.w  #-42,d0                 ; Read
        bsr.w   put_jmp
        lea     s_dwrite(pc),a0
        move.w  #-48,d0                 ; Write
        bsr.w   put_jmp
        lea     s_sup(pc),a0
        move.w  #-150,d0                ; Lock
        bsr.w   put_jmp
        lea     s_rts(pc),a0
        move.w  #-156,d0                ; UnLock
        bsr.w   put_jmp
        rts
s_dopen:movem.l d2-d3/a0-a3,-(sp)
        move.l  d1,a0
        move.l  rl(pc),a2
        jsr     (resload_GetFileSize,a2)
        tst.l   d0
        beq.s   .op_f
        move.l  d0,d3
        lea     fh_tab(pc),a3
        moveq   #1,d2
.op_s:  tst.l   12(a3)
        beq.s   .op_ok
        add.w   #16,a3
        addq.l  #1,d2
        cmp.l   #17,d2
        blt.s   .op_s
.op_f:  moveq   #0,d0
        movem.l (sp)+,d2-d3/a0-a3
        rts
.op_ok: move.l  d1,(a3)
        clr.l   4(a3)
        move.l  d3,8(a3)
        move.l  #1,12(a3)
        move.l  d2,d0
        movem.l (sp)+,d2-d3/a0-a3
        rts
s_dclose:tst.l  d1
        beq.s   .cl_e
        subq.l  #1,d1
        cmp.l   #16,d1
        bge.s   .cl_e
        lsl.l   #4,d1
        lea     fh_tab(pc),a0
        clr.l   12(a0,d1.l)
.cl_e:  moveq   #-1,d0
        rts
s_dread:movem.l d2-d5/a0-a3,-(sp)
        tst.l   d1
        beq.s   .rd_0
        subq.l  #1,d1
        cmp.l   #16,d1
        bge.s   .rd_0
        lsl.l   #4,d1
        lea     fh_tab(pc),a3
        adda.l  d1,a3
        tst.l   12(a3)
        beq.s   .rd_0
        move.l  8(a3),d4
        sub.l   4(a3),d4
        ble.s   .rd_0
        cmp.l   d4,d3
        ble.s   .rd_ok
        move.l  d4,d3
.rd_ok: move.l  d3,d0
        move.l  4(a3),d1
        move.l  (a3),a0
        move.l  d2,a1
        move.l  rl(pc),a2
        jsr     (resload_LoadFileOffset,a2)
        add.l   d3,4(a3)
        move.l  d3,d0
        movem.l (sp)+,d2-d5/a0-a3
        rts
.rd_0:  moveq   #0,d0
        movem.l (sp)+,d2-d5/a0-a3
        rts
s_dwrite:move.l d3,d0
        rts
