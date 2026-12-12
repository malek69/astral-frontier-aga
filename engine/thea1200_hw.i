        section code,code
thea1200_init_hw:
        move.w  #320,mouse_x
        move.w  #240,mouse_y
        move.w  $dff00a,mouse_prev_xy
        move.w  #256,aga_fade_lvl
        clr.w   screen_shake_cnt
        clr.w   hit_marker_timer
        rts

thea1200_read_peripherals:
        movem.l d0-d5/a0,-(sp)

        ; 1. Ruch myszy (Port 1 / Port 2)
        move.w  $dff00a,d0
        move.w  mouse_prev_xy,d1
        move.w  d0,mouse_prev_xy
        move.b  d0,d2
        sub.b   d1,d2
        ext.w   d2
        move.w  d2,mouse_dx
        beq.s   .nmx
        move.b  #120,mouse_active
        add.w   d2,mouse_x
.nmx:   lsr.w   #8,d0
        lsr.w   #8,d1
        sub.b   d1,d0
        ext.w   d0
        move.w  d0,mouse_dy
        beq.s   .nmy
        move.b  #120,mouse_active
        add.w   d0,mouse_y
.nmy:
        cmp.w   #4,mouse_x
        bge.s   .mx1
        move.w  #4,mouse_x
.mx1:   cmp.w   #635,mouse_x
        ble.s   .mx2
        move.w  #635,mouse_x
.mx2:   cmp.w   #4,mouse_y
        bge.s   .my1
        move.w  #4,mouse_y
.my1:   cmp.w   #475,mouse_y
        ble.s   .my2
        move.w  #475,mouse_y
.my2:

        ; 2. Przycisk RMB oraz LMB myszy
        clr.b   rmb_held
        btst    #2,$dff016
        bne.s   .nrm
        move.b  #1,rmb_held
.nrm:   clr.b   mouse_lmb_click
        btst    #6,$bfe001
        bne.s   .lmb_up
        tst.b   mouse_lmb_prev
        bne.s   .rd_pad
        move.b  #1,mouse_lmb_prev
        move.b  #1,mouse_lmb_click
        move.b  #120,mouse_active
        bra.s   .rd_pad
.lmb_up:clr.b   mouse_lmb_prev

        ; 3. Odczyt Pada CD32 / THEA1200 (Port 2 - POTGO/POTINP)
.rd_pad:
        clr.l   cd32_pad_buttons
        clr.b   pad_btn2_held

        ; Odczyt standardowego przycisku Red (Fire Port 2)
        btst    #7,$bfe001
        bne.s   .no_red
        bset    #CD32B_RED,cd32_pad_buttons
.no_red:
        ; Odczyt drugiego przycisku Blue z $DFF016 bit 6
        btst    #6,$dff016
        bne.s   .no_blue
        move.b  #1,pad_btn2_held
        bset    #CD32B_BLUE,cd32_pad_buttons
.no_blue:

        ; Odczyt rejestru POTINP ($DFF016) dla dodatkowych linii
        move.w  $dff016,d0
        btst    #14,d0                  ; Pin 5 (Middle / Green)
        bne.s   .no_green
        bset    #CD32B_GREEN,cd32_pad_buttons
.no_green:
        btst    #10,d0                  ; Pin 9 (Yellow)
        bne.s   .no_yellow
        bset    #CD32B_YELLOW,cd32_pad_buttons
.no_yellow:

.rd_end:movem.l (sp)+,d0-d5/a0
        rts

thea1200_trigger_shake:
        move.w  #8,screen_shake_cnt
        rts

thea1200_trigger_hit:
        move.w  #12,hit_marker_timer
        rts

thea1200_draw_mouse_cursor:
        tst.b   mouse_active
        beq.w   .mc_end
        subq.b  #1,mouse_active
        movem.l d0-d4/a0-a1,-(sp)
        move.w  mouse_x,d0
        move.w  mouse_y,d1
        cmp.w   #308,d0
        bls.s   .cx_ok
        move.w  #308,d0
.cx_ok: cmp.w   #470,d1
        bls.s   .cy_ok
        move.w  #470,d1
.cy_ok: lea     chunky_buf,a0
        mulu.w  #640,d1
        add.l   d1,a0
        add.w   d0,a0
        lea     .cur_spr,a1
        moveq   #9,d3
.mc_y:  moveq   #0,d2
.mc_x:  move.b  (a1)+,d4
        beq.s   .mc_sk
        move.b  d4,(a0,d2.w)
.mc_sk: addq.w  #1,d2
        cmp.w   #9,d2
        blt.s   .mc_x
        adda.w  #640,a0
        dbf     d3,.mc_y
        movem.l (sp)+,d0-d4/a0-a1
.mc_end:rts
.cur_spr:
        dc.b 190,128,0,0,0,0,0,0,0
        dc.b 128,255,128,0,0,0,0,0,0
        dc.b 128,255,255,128,0,0,0,0,0
        dc.b 128,255,255,255,128,0,0,0,0
        dc.b 128,255,255,255,255,128,0,0,0
        dc.b 128,255,255,255,255,255,128,0,0
        dc.b 128,128,128,128,255,255,255,128,0
        dc.b 0,0,0,128,255,128,255,255,128
        dc.b 0,0,0,0,128,255,128,128,128
        dc.b 0,0,0,0,0,128,128,0,0
        even

CD32B_RED       equ 0
CD32B_BLUE      equ 1
CD32B_GREEN     equ 2
CD32B_YELLOW    equ 3
CD32B_FORWARD   equ 4
CD32B_REVERSE   equ 5
CD32B_PLAY      equ 6

mouse_active:       dc.b 0
mouse_lmb_prev:     dc.b 0
mouse_lmb_click:    dc.b 0,0
cd32_pad_buttons:   dc.l 0
screen_shake_cnt:   dc.w 0
hit_marker_timer:   dc.w 0

aga_apply_24bit_fade:
        movem.l d0-d6/a0-a2/a6,-(sp)
        tst.l   scr_ptr
        beq.w   .fd_done
        lea     rgb32_dyn_buf,a1
        move.w  #256,(a1)+
        clr.w   (a1)+
        move.w  aga_fade_lvl,d6
        move.w  #255,d5
.fd_lp: move.l  (a0)+,d0
        move.l  d0,d1
        swap    d1
        and.w   #$ff,d1
        mulu.w  d6,d1
        lsr.w   #8,d1
        move.l  d1,d2
        lsl.l   #8,d2
        or.l    d2,d1
        move.l  d1,d2
        swap    d2
        or.l    d2,d1
        move.l  d1,(a1)+

        move.w  d0,d1
        lsr.w   #8,d1
        and.w   #$ff,d1
        mulu.w  d6,d1
        lsr.w   #8,d1
        move.l  d1,d2
        lsl.l   #8,d2
        or.l    d2,d1
        move.l  d1,d2
        swap    d2
        or.l    d2,d1
        move.l  d1,(a1)+

        move.w  d0,d1
        and.w   #$ff,d1
        mulu.w  d6,d1
        lsr.w   #8,d1
        move.l  d1,d2
        lsl.l   #8,d2
        or.l    d2,d1
        move.l  d1,d2
        swap    d2
        or.l    d2,d1
        move.l  d1,(a1)+
        dbf     d5,.fd_lp
        clr.l   (a1)+

        move.l  scr_ptr,a0
        lea     44(a0),a0
        lea     rgb32_dyn_buf,a1
        move.l  gfx_base,a6
        jsr     -882(a6)
.fd_done:
        movem.l (sp)+,d0-d6/a0-a2/a6
        rts


        section fs2_hw_data,data_p
        even
aga_tint_r: dc.w 256
aga_tint_g: dc.w 256
aga_tint_b: dc.w 256
aga_mood:   dc.b 0,0
mouse_dx:      dc.w 0
mouse_dy:      dc.w 0
mouse_x:       dc.w 160
mouse_y:       dc.w 128
mouse_prev_xy: dc.w 0
aga_fade_lvl:  dc.w 256
pad_btn2_held: dc.b 0
rmb_held:      dc.b 0

        section code,code
