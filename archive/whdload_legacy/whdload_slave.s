        INCLUDE "whdload.i"
ws      SLAVE_HEADER
        dc.w    17
        dc.w    WHDLF_NoError|WHDLF_EmulTrap|WHDLF_ReqAGA|WHDLF_ClearMem
        dc.l    $00200000
        dc.l    0
        dc.w    _start-ws,0,0
        dc.b    $58,$59
ws_exp  dc.l    $00600000
        dc.w    _n-ws,_c-ws,_i-ws
        dc.w    0
        dc.l    0
        dc.w    0
        dc.w    _cfg-ws
_cfg:   dc.b    0
_n:     dc.b    "Astral Frontier: OpenSpace AGA",0
_c:     dc.b    "malek69 & Gemini AI (2026)",0
_i:     dc.b    "AGA 640x480 256-Color 3D Space Combat + 28kHz Paula Audio",0
_e:     dc.b    "AstralFrontier",0
        cnop    0,4
_rtags: dc.l    WHDLTAG_CHIPPTR,$40000,TAG_DONE
rl:     dc.l    0
old_sp: dc.l    0
EXEC_B  equ     $1000
GFX_B   equ     $1400
INT_B   equ     $1800
DOS_B   equ     $1C00
COP_B   equ     $20000
BPL0_B  equ     $80000
BPL1_B  equ     $D0000
scr_st: dcb.b   44,0
vbl_c:  dc.l    0
vbl_d:  dc.l    0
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
chip_p: dc.l    $00130000
fast_p: dc.l    $00850000
_start: lea     rl(pc),a1
        move.l  a0,(a1)
        move.w  #$7fff,$dff09a
        move.w  #$7fff,$dff09c
        bsr.w   whd_exec_init
        bsr.w   whd_gfx_init
        bsr.w   whd_dos_init
        move.l  rl(pc),a2
        lea     _e(pc),a0
        jsr     (resload_GetFileSize,a2)
        move.l  d0,d4
        beq.w   .err_f
        move.l  ws_exp(pc),a3
        lea     (a3,d4.l),a0
        add.l   #$1000,a0
        lea     fast_p(pc),a1
        move.l  a0,(a1)
        moveq   #0,d5
.ld_lp: move.l  d4,d0
        sub.l   d5,d0
        ble.s   .ld_dn
        cmp.l   #$80000,d0
        ble.s   .ld_ch
        move.l  #$80000,d0
.ld_ch: move.l  d0,d6
        move.l  d5,d1
        lea     _e(pc),a0
        move.l  a3,a1
        add.l   d5,a1
        jsr     (resload_LoadFileOffset,a2)
        add.l   d6,d5
        bra.s   .ld_lp
.ld_dn: move.l  28(a3),d0
        and.l   #$3fffffff,d0
        lsl.l   #2,d0
        lea     36(a3),a4
        move.l  a4,d2
        lea     (a4,d0.l),a0
.rl0_nx:move.l  (a0)+,d0
        cmp.l   #$3f2,d0
        beq.s   .h1_st
        cmp.l   #$3ec,d0
        bne.s   .h1_st
.rl0_bk:move.l  (a0)+,d1
        beq.s   .rl0_nx
        move.l  (a0)+,d4
        move.l  d2,d5
        tst.l   d4
        beq.s   .rl0_lp
        move.l  #$00040000,d5
.rl0_lp:move.l  (a0)+,d3
        add.l   d5,(a4,d3.l)
        subq.l  #1,d1
        bne.s   .rl0_lp
        bra.s   .rl0_bk
.h1_st: addq.l  #4,a0
        move.l  (a0)+,d0
        and.l   #$3fffffff,d0
        lea     $00040000,a1
        subq.l  #1,d0
.cp_h1: move.l  (a0)+,(a1)+
        dbf     d0,.cp_h1
.rl_ok: jsr     (resload_FlushCache,a2)
        lea     old_sp(pc),a0
        move.l  sp,(a0)
        move.l  a3,sp
        add.l   ws_exp(pc),sp
        sub.l   #$100,sp
        jsr     (a4)
        move.l  old_sp(pc),sp
        move.l  rl(pc),a2
        pea     TDREASON_OK
        jmp     (resload_Abort,a2)
.err_f: move.l  rl(pc),a2
        pea     TDREASON_DOSREAD
        jmp     (resload_Abort,a2)
put_jmp:move.w  #$4ef9,(a6,d0.w)
        move.l  a0,2(a6,d0.w)
        rts
        INCLUDE "whd_exec_emu.i"
        INCLUDE "whd_gfx_int_emu.i"
        INCLUDE "whd_dos_emu.i"
