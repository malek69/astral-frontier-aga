whd_gfx_init:
        move.l  #GFX_B,a6
        move.w  #39,20(a6)
        lea     s_tof(pc),a0
        move.w  #-270,d0                ; WaitTOF
        bsr.w   put_jmp
        lea     s_rgb32(pc),a0
        move.w  #-882,d0                ; LoadRGB32
        bsr.w   put_jmp
        lea     s_rts(pc),a0
        move.w  #-222,d0                ; OwnBlitter
        bsr.w   put_jmp
        move.w  #-228,d0                ; DisownBlitter
        bsr.w   put_jmp
        move.w  #-258,d0                ; WaitBlit
        bsr.w   put_jmp
        move.w  #-888,d0                ; VideoControl
        bsr.w   put_jmp
        move.l  #INT_B,a6
        move.w  #39,20(a6)
        lea     s_oscr(pc),a0
        move.w  #-612,d0                ; OpenScreenTagList
        bsr.w   put_jmp
        lea     s_asb(pc),a0
        move.w  #-768,d0                ; AllocScreenBuffer
        bsr.w   put_jmp
        lea     s_csb(pc),a0
        move.w  #-780,d0                ; ChangeScreenBuffer
        bsr.w   put_jmp
        lea     s_rts(pc),a0
        move.w  #-774,d0                ; FreeScreenBuffer
        bsr.w   put_jmp
        move.w  #-252,d0                ; ScreenToFront
        bsr.w   put_jmp
        move.w  #-378,d0                ; MakeScreen
        bsr.w   put_jmp
        move.w  #-390,d0                ; RethinkDisplay
        bsr.w   put_jmp
        move.w  #-66,d0                 ; CloseScreen
        bsr.w   put_jmp
        rts
s_tof:  move.l  $dff004,d0
        and.l   #$1ff00,d0
        cmp.l   #$12c00,d0
        blt.s   s_tof
        movem.l d0-d7/a0-a6,-(sp)
        move.l  vbl_c(pc),d0
        beq.s   .tf_e
        move.l  d0,a0
        move.l  vbl_d(pc),a1
        jsr     (a0)
.tf_e:  movem.l (sp)+,d0-d7/a0-a6
        rts
s_oscr: movem.l d1-d7/a0-a6,-(sp)
        bsr.w   build_aga_copper
        movem.l (sp)+,d1-d7/a0-a6
        lea     scr_st(pc),a0
        lea     ri_st(pc),a1
        move.l  a1,(a0)
        lea     bm0_st(pc),a1
        move.l  a1,8(a0)
        move.l  a0,d0
        rts
s_asb:  cmp.l   #1,d0
        beq.s   .asb0
        lea     sb1_st(pc),a0
        lea     bm1_st(pc),a1
        move.l  a1,(a0)
        move.l  a0,d0
        rts
.asb0:  lea     sb0_st(pc),a0
        lea     bm0_st(pc),a1
        move.l  a1,(a0)
        move.l  a0,d0
        rts
s_csb:  move.l  (a1),a1
        lea     8(a1),a1
        lea     COP_B+100,a0
        move.w  #$00e0,d2
        moveq   #7,d1
.cs_l:  move.l  (a1)+,d0
        swap    d0
        move.w  d2,(a0)+
        move.w  d0,(a0)+
        addq.w  #2,d2
        swap    d0
        move.w  d2,(a0)+
        move.w  d0,(a0)+
        addq.w  #2,d2
        dbf     d1,.cs_l
        moveq   #1,d0
        rts
s_rgb32:movem.l d2-d7/a2,-(sp)
.rg_blk:move.w  (a1)+,d2
        beq.w   .rg_e
        move.w  (a1)+,d3
        subq.w  #1,d2
.rg_l:  move.w  d3,d7
        lsr.w   #5,d7
        lsl.w   #8,d7
        lsl.w   #5,d7
        or.w    #$0200,d7
        move.w  d7,$dff106
        move.b  (a1),d4
        addq.l  #4,a1
        move.b  (a1),d5
        addq.l  #4,a1
        move.b  (a1),d6
        addq.l  #4,a1
        move.w  d4,d0
        and.w   #$f0,d0
        lsl.w   #4,d0
        move.w  d5,d1
        and.w   #$f0,d1
        or.w    d1,d0
        move.w  d6,d1
        lsr.w   #4,d1
        and.w   #$0f,d1
        or.w    d1,d0
        move.w  d3,d1
        and.w   #$1f,d1
        add.w   d1,d1
        lea     $dff180,a2
        move.w  d0,(a2,d1.w)
        or.w    #$0200,d7
        move.w  d7,$dff106
        move.w  d4,d0
        and.w   #$0f,d0
        lsl.w   #8,d0
        move.w  d5,d1
        and.w   #$0f,d1
        lsl.w   #4,d1
        or.w    d1,d0
        move.w  d6,d1
        and.w   #$0f,d1
        or.w    d1,d0
        move.w  d3,d1
        and.w   #$1f,d1
        add.w   d1,d1
        move.w  d0,(a2,d1.w)
        addq.w  #1,d3
        dbf     d2,.rg_l
        bra.w   .rg_blk
.rg_e:  move.w  #$0000,$dff106
        movem.l (sp)+,d2-d7/a2
        rts
build_aga_copper:
        lea     COP_B,a0
        move.l  #$01008211,(a0)+        ; BPLCON0: 8 bitplanow, ECSENA
        move.l  #$01020000,(a0)+        ; BPLCON1
        move.l  #$01040024,(a0)+        ; BPLCON2
        move.l  #$01060000,(a0)+        ; BPLCON3: bank 0, LOCT=0
        move.l  #$010c0011,(a0)+        ; BPLCON4
        move.l  #$01fc0003,(a0)+        ; FMODE: 64-bit fetch
        move.l  #$01dc0b88,(a0)+        ; BEAMCON0: 640x480 Non-Interlace
        move.l  #$01c00071,(a0)+        ; HTOTAL
        move.l  #$01de000c,(a0)+        ; HSSTRT
        move.l  #$01e0001a,(a0)+        ; HSSTOP
        move.l  #$01c40001,(a0)+        ; HBSTRT
        move.l  #$01c6001e,(a0)+        ; HBSTOP
        move.l  #$01c8020c,(a0)+        ; VTOTAL (524 linie)
        move.l  #$01ca0002,(a0)+        ; VSSTRT
        move.l  #$01cc0004,(a0)+        ; VSSTOP
        move.l  #$01ce0000,(a0)+        ; VBSTRT
        move.l  #$01d00019,(a0)+        ; VBSTOP
        move.l  #$00920020,(a0)+        ; DDFSTRT
        move.l  #$00940058,(a0)+        ; DDFSTOP
        move.l  #$008e1d48,(a0)+        ; DIWSTRT
        move.l  #$0090fd88,(a0)+        ; DIWSTOP
        move.l  #$01e42100,(a0)+        ; DIWHIGH
        move.l  #$01080000,(a0)+        ; BPL1MOD
        move.l  #$010a0000,(a0)+        ; BPL2MOD
        move.l  #$01820fff,(a0)+        ; COLOR01 (offset COP_B+100 dalej!)
        move.w  #$00e0,d2               ; BPL1PTH..8PTL pod COP_B+100
        lea     bm0_st+8(pc),a1
        moveq   #7,d1
.bc_p:  move.l  (a1)+,d0
        swap    d0
        move.w  d2,(a0)+
        move.w  d0,(a0)+
        addq.w  #2,d2
        swap    d0
        move.w  d2,(a0)+
        move.w  d0,(a0)+
        addq.w  #2,d2
        dbf     d1,.bc_p
        move.l  #$fffffffe,(a0)+        ; COP_END
        lea     BPL0_B,a0
        move.l  #(655360/4)-1,d0
.clr_b: clr.l   (a0)+
        subq.l  #1,d0
        bpl.s   .clr_b
        move.l  #COP_B,$dff080
        clr.w   $dff088
        move.w  #$83c0,$dff096
        rts
