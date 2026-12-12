        section code,code
        even
input_update_controls:
        movem.l d0-d3,-(sp)

        ; 1. Odczyt klawiatury CIA-A ($bfec01)
        move.b  $bfec01,d0
        cmp.b   kbd_last_sdr(pc),d0
        beq.s   .chk_joy
        move.b  d0,kbd_last_sdr

        or.b    #$40,$bfee01
        moveq   #5,d2
.ack_lp:move.b  $dff006,d1
.ack_w: cmp.b   $dff006,d1
        beq.s   .ack_w
        dbf     d2,.ack_lp
        and.b   #$bf,$bfee01

        not.b   d0
        lsr.b   #1,d0
        bcs.s   .key_up
        move.b  d0,kbd_held_raw
        bra.s   .chk_joy

.key_up:cmp.b   kbd_held_raw(pc),d0
        bne.s   .chk_joy
        move.b  #$ff,kbd_held_raw

        ; 2. Odczyt joysticka Port 2 ($dff00c) -> sterowanie lotem i ogniem
.chk_joy:
        clr.w   joy_dx
        clr.w   joy_dy
        move.w  $dff00c,d0
        move.w  d0,d1
        lsr.w   #1,d1
        eor.w   d0,d1
        btst    #8,d1
        beq.s   .jy_dn
        move.w  #-12,joy_dy
.jy_dn: btst    #0,d1
        beq.s   .jy_lt
        move.w  #12,joy_dy
.jy_lt: btst    #9,d0
        beq.s   .jy_rt
        move.w  #-14,joy_dx
.jy_rt: btst    #1,d0
        beq.s   .joy_dn
        move.w  #14,joy_dx
.joy_dn:
        movem.l (sp)+,d0-d3
        rts

        even
user_yaw:       dc.w 0
user_pitch:     dc.w 0
user_zoom:      dc.w 0
joy_dx:         dc.w 0
joy_dy:         dc.w 0
kbd_held_raw:   dc.b $ff
kbd_last_sdr:   dc.b $ff
