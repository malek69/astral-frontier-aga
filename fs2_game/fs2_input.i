    even
input_update_controls:
    movem.l d0-d3,-(sp)

    move.b  $bfec01,d0
    cmp.b   kbd_last_sdr(pc),d0
    beq.w   .held_keys
    move.b  d0,kbd_last_sdr

    ; Stabilne potwierdzenie ACK dla CIA-A (6 linii rastra ~380 us - dziala zawsze z JIT)
    or.b    #$40,$bfee01
    moveq   #5,d2
.ack_lp:
    move.b  $dff006,d1
.ack_w:
    cmp.b   $dff006,d1
    beq.s   .ack_w
    dbf     d2,.ack_lp
    and.b   #$bf,$bfee01

    not.b   d0
    lsr.b   #1,d0
    bcs.s   .key_up
    move.b  d0,kbd_held_raw
    bra.s   .held_keys

.key_up:
    cmp.b   kbd_held_raw(pc),d0
    bne.s   .held_keys
    move.b  #$ff,kbd_held_raw

.held_keys:
    move.b  kbd_held_raw(pc),d0
    cmp.b   #$4f,d0
    bne.s   .h_nl
    subq.w  #1,user_yaw
.h_nl:
    cmp.b   #$4e,d0
    bne.s   .h_nr
    addq.w  #1,user_yaw
.h_nr:
    cmp.b   #$4c,d0
    bne.s   .h_nu
    addq.w  #1,user_pitch
.h_nu:
    cmp.b   #$4d,d0
    bne.s   .h_nd
    subq.w  #1,user_pitch
.h_nd:
    movem.l (sp)+,d0-d3
    rts

    even
user_yaw:       dc.w 0
user_pitch:     dc.w 0
user_zoom:      dc.w 0
kbd_held_raw:   dc.b $ff
kbd_last_sdr:   dc.b $ff
