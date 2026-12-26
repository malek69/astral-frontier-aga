        section code,code
        even
; vbl_poll_kbd_lmb - Wywolywane 50x/s z VBL IRQ (niezaleznie od FPS 3D!)
; Zatrzaskuje krotkie klikniecia LMB i klawisze w kbd_latched_raw / lmb_latched.
vbl_poll_kbd_lmb:
        movem.l d0-d2,-(sp)
        ; Zatrzask LMB (bit 6 CIAAPRA aktywny w stanie niskim)
        btst    #6,$bfe001
        bne.s   .vp_kbd
        move.b  #1,lmb_latched
.vp_kbd:
        move.b  $bfec01,d0
        cmp.b   kbd_last_sdr,d0
        beq.s   .vp_done
        move.b  d0,kbd_last_sdr

        ; Handshake klawiatury CIA-A (2 linie rastera)
        or.b    #$40,$bfee01
        moveq   #1,d2
.vp_ak: move.b  $dff006,d1
.vp_aw: cmp.b   $dff006,d1
        beq.s   .vp_aw
        dbf     d2,.vp_ak
        and.b   #$bf,$bfee01

        not.b   d0
        lsr.b   #1,d0
        bcs.s   .vp_up
        move.b  d0,kbd_held_raw
        move.b  d0,kbd_latched_raw      ; zatrzask: nie zginie po puszczeniu klawisza!
        bra.s   .vp_done
.vp_up: cmp.b   kbd_held_raw,d0
        bne.s   .vp_done
        move.b  #$ff,kbd_held_raw
.vp_done:
        movem.l (sp)+,d0-d2
        rts

input_update_controls:
        movem.l d0-d3,-(sp)
        bsr.w   vbl_poll_kbd_lmb

        ; Odczyt joysticka Port 2 ($dff00c) -> sterowanie lotem i ogniem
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

        section fs2_input_data,data_p
        even
user_yaw:       dc.w 0
user_pitch:     dc.w 0
user_zoom:      dc.w 0
joy_dx:         dc.w 0
joy_dy:         dc.w 0
kbd_held_raw:   dc.b $ff
kbd_last_sdr:   dc.b $ff
kbd_latched_raw:dc.b $ff
lmb_latched:    dc.b 0
        even
        section code,code
