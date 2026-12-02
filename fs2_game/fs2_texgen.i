        section code,code
; ============================================================================
; DETALICZNE TEKSTURY POSZYCIA 64x64 DLA STATKOW GTVA I SHIVAN (50 FPS AGA)
; ============================================================================
fs2_build_ship_textures:
        movem.l d0-d7/a0,-(sp)
        lea     uv_tex_bank,a0

        ; --------------------------------------------------------------------
        ; Slot 0: GTC FENRIS (stalowo-blekitny pancerz + plyty + iluminatory)
        ; --------------------------------------------------------------------
        moveq   #0,d1                   ; y = 0..63
.t0_y:  moveq   #0,d0                   ; x = 0..63
.t0_x:  move.b  #146,d2                 ; bazowy stalowy blekit
        move.w  d0,d3
        eor.w   d1,d3
        btst    #4,d3
        beq.s   .t0_p1
        move.b  #149,d2                 ; sasiednia plyta pancerza
.t0_p1: ; Ciemne linie laczenia blach co 16 px
        move.w  d0,d3
        and.w   #15,d3
        beq.s   .t0_ln
        move.w  d1,d3
        and.w   #15,d3
        bne.s   .t0_wn
.t0_ln: move.b  #134,d2
        bra.s   .t0_st
.t0_wn: ; Rzedy jasnych iluminatorow mostka i hangarow
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #7,d3
        bne.s   .t0_st
        move.w  d0,d3
        and.w   #7,d3
        cmp.w   #3,d3
        beq.s   .t0_w1
        cmp.w   #4,d3
        bne.s   .t0_st
.t0_w1: move.b  #159,d2
        btst    #4,d0
        beq.s   .t0_st
        move.b  #255,d2
.t0_st: move.b  d2,(a0)+
        addq.w  #1,d0
        cmp.w   #64,d0
        blt.s   .t0_x
        addq.w  #1,d1
        cmp.w   #64,d1
        blt.s   .t0_y

        ; --------------------------------------------------------------------
        ; Slot 1: GTF HERCULES (srebrzysty kadlub + pasy eskadry Alpha + nity)
        ; --------------------------------------------------------------------
        moveq   #0,d1
.t1_y:  moveq   #0,d0
.t1_x:  move.b  #152,d2                 ; jasny srebrzysty blekit
        ; Podluzne pasy taktyczne eskadry GTVA (x=12..17 oraz x=46..51)
        cmp.w   #12,d0
        blt.s   .t1_p1
        cmp.w   #17,d0
        ble.s   .t1_st1
.t1_p1: cmp.w   #46,d0
        blt.s   .t1_p2
        cmp.w   #51,d0
        bgt.s   .t1_p2
.t1_st1:move.b  #140,d2                 ; granatowy pas eskadry
        bra.s   .t1_st
.t1_p2: ; Poprzeczne linie paneli skrzydel i kadluba
        move.w  d1,d3
        and.w   #15,d3
        beq.s   .t1_ln
        move.w  d0,d3
        and.w   #15,d3
        bne.s   .t1_nv
.t1_ln: move.b  #138,d2
        bra.s   .t1_st
.t1_nv: ; Swiatla nawigacyjne i czujniki
        cmp.w   #31,d0
        bne.s   .t1_st
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #8,d3
        bne.s   .t1_st
        move.b  #190,d2
.t1_st: move.b  d2,(a0)+
        addq.w  #1,d0
        cmp.w   #64,d0
        blt.s   .t1_x
        addq.w  #1,d1
        cmp.w   #64,d1
        blt.s   .t1_y

        ; --------------------------------------------------------------------
        ; Slot 2: SF MARA (biomechaniczny pancerz Shivan + zylki energetyczne)
        ; --------------------------------------------------------------------
        moveq   #0,d1
.t2_y:  moveq   #0,d0
.t2_x:  move.b  #178,d2                 ; ciemny szkarlat Shivan
        move.w  d0,d3
        add.w   d1,d3
        and.w   #15,d3
        cmp.w   #7,d3
        bgt.s   .t2_b1
        move.b  #182,d2                 ; jasniejsze zebro bio-pancerza
.t2_b1: ; Ciemne bruzdy chityny
        tst.w   d3
        beq.s   .t2_dk
        move.w  d0,d4
        sub.w   d1,d4
        and.w   #15,d4
        bne.s   .t2_vn
.t2_dk: move.b  #170,d2
        bra.s   .t2_st
.t2_vn: ; Zarzace sie pomaranczowo-zlote zylki energetyczne
        cmp.w   #8,d3
        bne.s   .t2_st
        move.w  d1,d4
        and.w   #7,d4
        cmp.w   #4,d4
        bne.s   .t2_st
        move.b  #190,d2
.t2_st: move.b  d2,(a0)+
        addq.w  #1,d0
        cmp.w   #64,d0
        blt.s   .t2_x
        addq.w  #1,d1
        cmp.w   #64,d1
        blt.s   .t2_y

        ; --------------------------------------------------------------------
        ; Slot 3: SD LUCIFER (ciezki pancerz liniowca Shivan + rdzenie reaktora)
        ; --------------------------------------------------------------------
        moveq   #0,d1
.t3_y:  moveq   #0,d0
.t3_x:  move.b  #174,d2                 ; gleboki karmazyn Shivan
        move.w  d0,d3
        eor.w   d1,d3
        btst    #3,d3
        beq.s   .t3_p1
        move.b  #180,d2
.t3_p1: move.w  d0,d3
        and.w   #15,d3
        beq.s   .t3_dk
        move.w  d1,d3
        and.w   #15,d3
        bne.s   .t3_rc
.t3_dk: move.b  #168,d2
        bra.s   .t3_st
.t3_rc: ; Ogniste szczeliny reaktorow plazmowych
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #8,d3
        bne.s   .t3_st
        move.w  d0,d3
        and.w   #15,d3
        cmp.w   #6,d3
        blt.s   .t3_st
        cmp.w   #10,d3
        bgt.s   .t3_st
        move.b  #190,d2
        cmp.w   #8,d3
        bne.s   .t3_st
        move.b  #255,d2
.t3_st: move.b  d2,(a0)+
        addq.w  #1,d0
        cmp.w   #64,d0
        blt.s   .t3_x
        addq.w  #1,d1
        cmp.w   #64,d1
        blt.s   .t3_y

        movem.l (sp)+,d0-d7/a0
        rts
