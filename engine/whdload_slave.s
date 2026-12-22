        section code,code
ws:     moveq   #-1,d0
        rts
        dc.b    "WHDLOADS"
        dc.w    17,$0036
        dc.l    $00200000,0
        dc.w    _start-ws,0,0
        dc.b    0,$59
        dc.l    $00780000
        dc.w    _n-ws,_c-ws,_i-ws,0
        dc.l    0
        dc.w    0,0
_n:     dc.b    "Astral Frontier: OpenSpace AGA",0
_c:     dc.b    "malek69 & Gemini AI (2026)",0
_i:     dc.b    "AGA 640x480 256-Color 3D Space Combat + 28kHz Paula Audio",0
_e:     dc.b    "AstralFrontier",0
        even
rl:     dc.l    0
hb:     dcb.l   32,0
EXEC_B  equ     $1000
GFX_B   equ     $1400
INT_B   equ     $1800
DOS_B   equ     $1C00
COP_B   equ     $20000
BPL0_B  equ     $80000
BPL1_B  equ     $D0000
scr_st: dcb.b   44,0
vp_st:  dcb.b   40,0
ri_st:  dcb.b   16,0
sb0_st: dc.l    0,0,0,0
sb1_st: dc.l    0,0,0,0
bm0_st: dc.w    80,480
        dc.b    0,8,0,0
        dc.l    BPL0_B,BPL0_B+38400,BPL0_B+76800,BPL0_B+115200
        dc.l    BPL0_B+153600,BPL0_B+192000,BPL0_B+230400,BPL0_B+268800
bm1_st: dc.w    80,480
        dc.b    0,8,0,0
        dc.l    BPL1_B,BPL1_B+38400,BPL1_B+76800,BPL1_B+115200
        dc.l    BPL1_B+153600,BPL1_B+192000,BPL1_B+230400,BPL1_B+268800
fh_tab: dcb.l   16,0
_start:
        lea     rl(pc),a1
        move.l  a0,(a1)
        lea     bm0_st(pc),a0
        lea     sb0_st(pc),a1
        move.l  a0,(a1)
        lea     bm1_st(pc),a0
        lea     sb1_st(pc),a1
        move.l  a0,(a1)
        lea     EXEC_B.w,a6
        move.l  a6,4.w
        move.w  #$0003,296(a6)
        lea     s_sup(pc),a0
        move.w  #-30,d0
        bsr.w   put_jmp
        lea     s_cacr(pc),a0
        move.w  #-648,d0
        bsr.w   put_jmp
        lea     s_rts(pc),a0
        move.w  #-132,d0
        bsr.w   put_jmp
        move.w  #-138,d0
        bsr.w   put_jmp
        move.w  #-168,d0
        bsr.w   put_jmp
        move.w  #-174,d0
        bsr.w   put_jmp
        move.w  #-414,d0
        bsr.w   put_jmp
        lea     s_opn(pc),a0
        move.w  #-552,d0
        bsr.w   put_jmp
        lea     GFX_B.w,a6
        lea     s_rts(pc),a0
        move.w  #-66,d0
        bsr.w   put_jmp
        move.w  #-888,d0
        bsr.w   put_jmp
        move.w  #-222,d0
        bsr.w   put_jmp
        move.w  #-456,d0
        bsr.w   put_jmp
        move.w  #-462,d0
        bsr.w   put_jmp
        lea     s_tof(pc),a0
        move.w  #-270,d0
        bsr.w   put_jmp
        lea     s_rgb32(pc),a0
        move.w  #-882,d0
        bsr.w   put_jmp
        lea     INT_B.w,a6
        lea     s_oscr(pc),a0
        move.w  #-612,d0
        bsr.w   put_jmp
        lea     s_asb(pc),a0
        move.w  #-768,d0
        bsr.w   put_jmp
        lea     s_rts(pc),a0
        move.w  #-774,d0
        bsr.w   put_jmp
        lea     s_csb(pc),a0
        move.w  #-780,d0
        bsr.w   put_jmp
        lea     s_rts(pc),a0
        move.w  #-252,d0
        bsr.w   put_jmp
        move.w  #-378,d0
        bsr.w   put_jmp
        move.w  #-390,d0
        bsr.w   put_jmp
        move.w  #-66,d0
        bsr.w   put_jmp
        move.w  #-888,d0
        bsr.w   put_jmp
        lea     DOS_B.w,a6
        lea     s_dopen(pc),a0
        move.w  #-30,d0
        bsr.w   put_jmp
        lea     s_dclose(pc),a0
        move.w  #-36,d0
        bsr.w   put_jmp
        lea     s_dread(pc),a0
        move.w  #-42,d0
        bsr.w   put_jmp
        lea     s_dwrite(pc),a0
        move.w  #-48,d0
        bsr.w   put_jmp
        lea     s_sup(pc),a0
        move.w  #-150,d0
        bsr.w   put_jmp
        lea     s_rts(pc),a0
        move.w  #-156,d0
        bsr.w   put_jmp
        bsr.w   build_aga_copper
        lea     _e(pc),a0
        move.l  ws+$20(pc),a1
        add.l   #$00010000,a1
        move.l  rl(pc),a2
        jsr     8(a2)
        move.l  ws+$20(pc),a0
        add.l   #$00010000,a0
        cmp.l   #$000003f3,(a0)+
        bne.w   .ex
        addq.l  #4,a0
        move.l  (a0)+,d6
        addq.l  #8,a0
        move.l  #$00120000,d3
        move.l  ws+$20(pc),d4
        add.l   #$00200000,d4
        lea     hb(pc),a3
        move.w  d6,d7
        subq.w  #1,d7
.al:    move.l  (a0)+,d0
        move.l  d0,d1
        and.l   #$3fffffff,d1
        lsl.l   #2,d1
        add.l   #16,d1
        and.l   #$fffffff0,d1
        btst    #30,d0
        beq.s   .fa
        move.l  d3,(a3)+
        add.l   d1,d3
        bra.s   .an
.fa:    move.l  d4,(a3)+
        add.l   d1,d4
.an:    dbf     d7,.al
        lea     hb(pc),a3
        moveq   #0,d5
.hl:    cmp.w   d6,d5
        bhs.s   .rn
        move.l  (a0)+,d0
        and.l   #$0000ffff,d0
        cmp.w   #$03e9,d0
        beq.s   .cd
        cmp.w   #$03ea,d0
        beq.s   .cd
        cmp.w   #$03eb,d0
        beq.s   .db
        cmp.w   #$03ec,d0
        beq.s   .dr
        cmp.w   #$03f2,d0
        bne.s   .hl
        addq.w  #1,d5
        bra.s   .hl
.cd:    move.l  (a0)+,d1
        move.l  (a3,d5.w*4),a1
        tst.l   d1
        beq.s   .hl
.cl:    move.l  (a0)+,(a1)+
        subq.l  #1,d1
        bne.s   .cl
        bra.s   .hl
.db:    move.l  (a0)+,d1
        move.l  (a3,d5.w*4),a1
        tst.l   d1
        beq.s   .hl
.zb:    clr.l   (a1)+
        subq.l  #1,d1
        bne.s   .zb
        bra.s   .hl
.dr:    move.l  (a0)+,d1
        beq.s   .hl
        move.l  (a0)+,d2
        move.l  (a3,d2.w*4),d2
        move.l  (a3,d5.w*4),a1
.rl:    move.l  (a0)+,d4
        add.l   d2,(a1,d4.l)
        subq.l  #1,d1
        bne.s   .rl
        bra.s   .dr
.rn:    move.l  hb(pc),a0
        jsr     (a0)
.ex:    pea     -1.w
        move.l  rl(pc),a0
        jmp     4(a0)
put_jmp:move.w  #$4ef9,(a6,d0.w)
        move.l  a0,2(a6,d0.w)
        rts
s_opn:  move.b  (a1),d0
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
s_dwrite: move.l d3,d0
        rts
s_cacr: move.l  a5,-(sp)
        lea     .sup_c(pc),a5
        move.l  4.w,a6
        jsr     -30(a6)
        move.l  (sp)+,a5
        rts
.sup_c: moveq   #0,d0
        or.l    #$80008000,d0
        or.w    #$0808,d0
        nop
        rte
s_sup:  moveq   #0,d0
s_rts:  rts
s_tof:  move.l  $dff004,d0
        and.l   #$1ff00,d0
        cmp.l   #$10400,d0
        blo.s   s_tof
        rts
s_oscr: lea     scr_st(pc),a0
        lea     ri_st(pc),a1
        move.l  a1,80(a0)
        move.l  a0,d0
        rts
s_asb:  tst.l   d0
        beq.s   .b1
        lea     sb0_st(pc),a0
        move.l  a0,d0
        rts
.b1:    lea     sb1_st(pc),a0
        move.l  a0,d0
        rts
s_csb:  move.l  (a1),a0
        lea     8(a0),a0
        lea     COP_B+56,a1
        moveq   #7,d1
.cp_lp: move.l  (a0)+,d0
        swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1
        dbf     d1,.cp_lp
        moveq   #1,d0
        rts
s_rgb32:movem.l d2-d7/a2,-(sp)
        move.l  (a1)+,d7
        move.w  d7,d6
        swap    d7
        subq.w  #1,d7
        bmi.w   .rgb_dn
.rgb_lp:move.b  (a1),d0
        move.b  4(a1),d1
        move.b  8(a1),d2
        lea     12(a1),a1
        move.w  d6,d3
        lsr.w   #5,d3
        lsl.w   #8,d3
        lsl.w   #5,d3
        or.w    #$0c00,d3
        move.w  d0,d4
        and.w   #$00f0,d4
        lsl.w   #4,d4
        move.w  d1,d5
        and.w   #$00f0,d5
        or.w    d5,d4
        move.w  d2,d5
        and.w   #$00f0,d5
        lsr.w   #4,d5
        or.w    d5,d4
        move.w  d6,d5
        and.w   #$001f,d5
        add.w   d5,d5
        lea     $dff180,a2
        move.w  d3,$dff106
        move.w  d4,(a2,d5.w)
        or.w    #$0200,d3
        move.w  d0,d4
        and.w   #$000f,d4
        lsl.w   #8,d4
        move.w  d1,d5
        and.w   #$000f,d5
        lsl.w   #4,d5
        or.w    d5,d4
        move.w  d2,d5
        and.w   #$000f,d5
        or.w    d5,d4
        move.w  d6,d5
        and.w   #$001f,d5
        add.w   d5,d5
        move.w  d3,$dff106
        move.w  d4,(a2,d5.w)
        addq.w  #1,d6
        dbf     d7,.rgb_lp
.rgb_dn:move.w  #$0c00,$dff106
        movem.l (sp)+,d2-d7/a2
        rts
s_dopen:movem.l d1-d3/a0-a2,-(sp)
        move.l  d1,a0
        move.l  rl(pc),a2
        jsr     36(a2)
        tst.l   d0
        beq.s   .op_fail
        move.l  d0,d3
        lea     fh_tab(pc),a1
        moveq   #1,d2
.op_fnd:tst.l   12(a1)
        beq.s   .op_got
        lea     16(a1),a1
        addq.w  #1,d2
        cmp.w   #5,d2
        blt.s   .op_fnd
.op_fail:moveq  #0,d0
        movem.l (sp)+,d1-d3/a0-a2
        rts
.op_got:move.l  (sp),(a1)
        clr.l   4(a1)
        move.l  d3,8(a1)
        move.l  #1,12(a1)
        move.l  d2,d0
        movem.l (sp)+,d1-d3/a0-a2
        rts
s_dclose:subq.l #1,d1
        bmi.s   .cl_dn
        cmp.l   #4,d1
        bge.s   .cl_dn
        lsl.l   #4,d1
        lea     fh_tab(pc),a0
        clr.l   12(a0,d1.l)
.cl_dn: moveq   #1,d0
        rts
s_dread:movem.l d2-d5/a0-a3,-(sp)
        subq.l  #1,d1
        bmi.s   .rd_0
        cmp.l   #4,d1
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
        jsr     76(a2)
        add.l   d3,4(a3)
        move.l  d3,d0
        movem.l (sp)+,d2-d5/a0-a3
        rts
.rd_0:  moveq   #0,d0
        movem.l (sp)+,d2-d5/a0-a3
        rts
build_aga_copper:
        lea     COP_B,a0
        move.l  #0x01008211,(a0)+
        move.l  #0x01020000,(a0)+
        move.l  #0x01040024,(a0)+
        move.l  #0x01060c20,(a0)+
        move.l  #0x010c0011,(a0)+
        move.l  #0x01fc0003,(a0)+
        move.l  #0x01dc0b88,(a0)+
        move.l  #0x01c00071,(a0)+
        move.l  #0x01c20018,(a0)+
        move.l  #0x01c40005,(a0)+
        move.l  #0x01c60023,(a0)+
        move.l  #0x01c8020c,(a0)+
        move.l  #0x01ca0005,(a0)+
        move.l  #0x01cc0000,(a0)+
        move.l  #0x01ce001e,(a0)+
        move.l  #0x01de000c,(a0)+
        move.l  #0x01e00002,(a0)+
        move.l  #0x00920038,(a0)+
        move.l  #0x009400a0,(a0)+
        move.l  #0x008e2081,(a0)+
        move.l  #0x009000c1,(a0)+
        move.l  #0x01e42100,(a0)+
        move.l  #0x01080000,(a0)+
        move.l  #0x010a0000,(a0)+
        move.w  #0x00e0,d2
        lea     bm1_st+8(pc),a1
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
        move.l  #0xfffffffe,(a0)+
        lea     BPL0_B,a0
        move.l  #(655360/4)-1,d0
.clr_b: clr.l   (a0)+
        subq.l  #1,d0
        bpl.s   .clr_b
        move.l  #COP_B,0xdff080
        clr.w   0xdff088
        move.w  #0x8380,0xdff096
        rts
        end
