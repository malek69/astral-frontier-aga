; ===========================================================================
; MODULE: narrator_fx.i | Kinowy Narrator, Letterbox & Typewriter (320x256)
; Zaadaptowane z aura3d-aga-engine/engine/cinematic_fx.i dla potoku Eon C2P
; ===========================================================================

cine_draw_letterbox:
    movem.l d0-d3/a0,-(sp)
    move.w  cine_bar_h(pc),d2
    ble.s   .lb_end
    cmp.w   #40,d2
    ble.s   .lb_ok
    moveq   #40,d2
.lb_ok:
    lea     chunky_buf,a0
    move.w  d2,d3
    subq.w  #1,d3
.lb_t:
    moveq   #79,d0
.lb_tx:
    clr.l   (a0)+
    dbf     d0,.lb_tx
    dbf     d3,.lb_t

    lea     chunky_buf+256*320,a0
    move.w  d2,d0
    mulu.w  #320,d0
    suba.l  d0,a0
    move.w  d2,d3
    subq.w  #1,d3
.lb_b:
    moveq   #79,d0
.lb_bx:
    clr.l   (a0)+
    dbf     d0,.lb_bx
    dbf     d3,.lb_b
.lb_end:
    movem.l (sp)+,d0-d3/a0
    rts

cine_draw_portrait_anim:
    movem.l d0-d7/a0-a1,-(sp)
    lea     chunky_buf+182*320+22,a0
    moveq   #57,d7
.pt_bg:
    moveq   #47,d6
    move.b  cine_col_port_bg(pc),d0
.pt_bx:
    move.b  d0,(a0,d6.w)
    dbf     d6,.pt_bx
    adda.w  #320,a0
    dbf     d7,.pt_bg

    ; Helm / gorna czesc portretu
    lea     chunky_buf+187*320+35,a0
    moveq   #10,d7
.hm_lp:
    move.w  #21,d6
.hm_x:
    move.b  cine_col_helm_l(pc),d0
    cmp.w   #11,d6
    blt.s   .hm_c
    move.b  cine_col_helm_r(pc),d0
.hm_c:
    move.b  d0,(a0,d6.w)
    dbf     d6,.hm_x
    adda.w  #320,a0
    dbf     d7,.hm_lp

    ; Twarz pilota
    lea     chunky_buf+198*320+35,a0
    moveq   #24,d7
.fc_lp:
    move.w  d7,d5
    asr.w   #2,d5
    moveq   #17,d6
    sub.w   d5,d6
    move.w  d5,d4
    cmp.w   #9,d7
    blt.s   .ns_no
    cmp.w   #15,d7
    bgt.s   .ns_no
    addq.w  #2,d6
.ns_no:
    move.b  cine_col_face_l(pc),d0
    cmp.w   #11,d4
    blt.s   .fc_c2
    move.b  cine_col_face_r(pc),d0
.fc_c2:
    move.b  d0,(a0,d4.w)
    addq.w  #1,d4
    dbf     d6,.fc_x_done
    bra.s   .fc_row
.fc_x_done:
    bra.s   .ns_no
.fc_row:
    adda.w  #320,a0
    dbf     d7,.fc_lp

    ; Wizjer
    lea     chunky_buf+203*320+37,a0
    moveq   #2,d7
.vs_lp:
    moveq   #15,d6
    move.b  cine_col_visor(pc),d0
.vs_x:
    move.b  d0,(a0,d6.w)
    dbf     d6,.vs_x
    adda.w  #320,a0
    dbf     d7,.vs_lp

    ; Animacja ust podczas pisania (cine_talking == 1)
    lea     chunky_buf+216*320+40,a0
    move.w  cine_talking(pc),d0
    beq.s   .m_cls
    btst    #2,vbl_tick+3
    beq.s   .m_cls
    moveq   #7,d6
    move.b  cine_col_box_bg(pc),d0
    move.b  cine_col_text(pc),d1
.mo_x:
    move.b  d0,(a0,d6.w)
    move.b  d1,320(a0,d6.w)
    dbf     d6,.mo_x
    bra.s   .pt_end
.m_cls:
    moveq   #7,d6
    move.b  cine_col_mouth(pc),d0
.mc_x:
    move.b  d0,(a0,d6.w)
    dbf     d6,.mc_x

.pt_end:
    ; Ramiona / kombinezon
    lea     chunky_buf+224*320+27,a0
    moveq   #14,d7
.sh_lp:
    moveq   #37,d6
.sh_x:
    move.b  cine_col_suit_l(pc),d0
    cmp.w   #18,d6
    blt.s   .sh_c
    move.b  cine_col_suit_r(pc),d0
.sh_c:
    move.b  d0,(a0,d6.w)
    dbf     d6,.sh_x
    adda.w  #320,a0
    dbf     d7,.sh_lp
    movem.l (sp)+,d0-d7/a0-a1
    rts

cine_draw_dialogue_panel:
    movem.l d0-d7/a0-a5,-(sp)
    lea     chunky_buf+178*320+16,a0
    moveq   #65,d7
    move.b  cine_col_box_bg(pc),d0
.dp_y:
    move.w  #287,d6
.dp_x:
    move.b  d0,(a0,d6.w)
    dbf     d6,.dp_x
    adda.w  #320,a0
    dbf     d7,.dp_y

    lea     chunky_buf+178*320+16,a0
    move.w  #287,d6
    move.b  cine_col_border(pc),d0
.bd_x:
    move.b  d0,(a0,d6.w)
    move.b  d0,65*320(a0,d6.w)
    dbf     d6,.bd_x

    bsr.w   cine_draw_portrait_anim
    clr.w   cine_talking
    move.w  cine_type_chars(pc),d7

    tst.l   cine_line1_ptr
    beq.s   .dp_no1
    move.l  cine_line1_ptr(pc),a2
    lea     chunky_buf+186*320+78,a3
    bsr.s   cine_print_n_5x7
.dp_no1:
    tst.l   cine_line2_ptr
    beq.s   .dp_no2
    move.l  cine_line2_ptr(pc),a2
    lea     chunky_buf+198*320+78,a3
    bsr.s   cine_print_n_5x7
.dp_no2:
    tst.w   d7
    bgt.s   .dp_no3
    tst.l   cine_line3_ptr
    beq.s   .dp_no3
    move.l  cine_line3_ptr(pc),a2
    lea     chunky_buf+216*320+78,a3
    move.w  #64,d7
    bsr.s   cine_print_n_5x7
.dp_no3:
    movem.l (sp)+,d0-d7/a0-a5
    rts

cine_print_n_5x7:
    tst.w   d7
    ble.s   .cp_end
    moveq   #0,d0
    move.b  (a2)+,d0
    beq.s   .cp_end
    subq.w  #1,d7
    bne.s   .c_char_ok
    move.w  #1,cine_talking
.c_char_ok:
    sub.w   #32,d0
    bmi.s   cine_print_n_5x7
    lsl.w   #3,d0
    lea     hud_ascii_5x7,a4
    add.l   d0,a4
    move.l  a3,a5
    move.b  cine_col_text(pc),d5
    moveq   #6,d3
.py_lp:
    move.b  (a4)+,d4
    btst    #4,d4
    beq.s   .b3
    move.b  d5,(a5)
.b3:btst    #3,d4
    beq.s   .b2
    move.b  d5,1(a5)
.b2:btst    #2,d4
    beq.s   .b1
    move.b  d5,2(a5)
.b1:btst    #1,d4
    beq.s   .b0
    move.b  d5,3(a5)
.b0:btst    #0,d4
    beq.s   .nx
    move.b  d5,4(a5)
.nx:adda.w  #320,a5
    dbf     d3,.py_lp
    addq.l  #6,a3
    bra.s   cine_print_n_5x7
.cp_end:
    rts

; Wygodna funkcja wywolania z gry 3D / cutscenki:
; a0 = linia 1, a1 = linia 2, a2 = linia 3 (stopka)
cine_set_dialogue:
    move.l  a0,cine_line1_ptr
    move.l  a1,cine_line2_ptr
    move.l  a2,cine_line3_ptr
    move.w  #1,cine_type_chars
    move.b  #1,cine_active
    rts

cine_update_and_draw:
    move.w  cine_bar_target(pc),d0
    cmp.w   cine_bar_h(pc),d0
    beq.s   .cb_done
    bgt.s   .cb_inc
    subq.w  #1,cine_bar_h
    bra.s   .cb_done
.cb_inc:
    addq.w  #1,cine_bar_h
.cb_done:
    bsr.w   cine_draw_letterbox
    tst.b   cine_active
    beq.s   .cu_end
    cmp.w   #18,cine_bar_h
    blt.s   .cu_end
    addq.w  #1,cine_type_chars
    bsr.w   cine_draw_dialogue_panel
.cu_end:
    rts

    even
cine_bar_h:       dc.w 0
cine_bar_target:  dc.w 24
cine_talking:     dc.w 0
cine_type_chars:  dc.w 1
cine_active:      dc.b 1,0
cine_line1_ptr:   dc.l 0
cine_line2_ptr:   dc.l 0
cine_line3_ptr:   dc.l 0

; Konfigurowalne indeksy palety AGA (domyslnie dla palety 16-kolorowej Eon)
cine_col_box_bg:  dc.b 1
cine_col_port_bg: dc.b 2
cine_col_border:  dc.b 4
cine_col_text:    dc.b 4
cine_col_helm_l:  dc.b 3
cine_col_helm_r:  dc.b 2
cine_col_face_l:  dc.b 11
cine_col_face_r:  dc.b 10
cine_col_visor:   dc.b 8
cine_col_mouth:   dc.b 9
cine_col_suit_l:  dc.b 14
cine_col_suit_r:  dc.b 13
    even

