        section code,code
; ============================================================================
; WYSOKOKONTRASTOWE TEKSTURY POSZYCIA 64x64 (PLYTY PANCERZA, NITY, OKNA)
; ============================================================================
fs2_build_ship_textures:
        movem.l d0-d7/a0,-(sp)
        lea     uv_tex_bank,a0

        ; --------------------------------------------------------------------
        ; Slot 0: GTC FENRIS (stalowo-srebrne plyty + ciemne nity + zlote okna)
        ; --------------------------------------------------------------------
        moveq   #0,d1                   ; y = 0..63
.t0_y:  moveq   #0,d0                   ; x = 0..63
.t0_x:  move.b  #150,d2                 ; jasna stalowa plyta GTVA
        move.w  d0,d3
        eor.w   d1,d3
        btst    #5,d3
        beq.s   .t0_p1
        move.b  #156,d2                 ; druga jasniejsza plyta poszycia
.t0_p1: ; Ciemne, wyrazne rowki laczenia blach co 16 px (kolor 130)
        move.w  d0,d3
        and.w   #15,d3
        cmp.w   #1,d3
        ble.s   .t0_ln
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #1,d3
        bgt.s   .t0_wn
.t0_ln: move.b  #130,d2
        bra.s   .t0_st
.t0_wn: ; Rozswietlone zlote i biale iluminatory mostka i hangarow
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #8,d3
        blt.s   .t0_st
        cmp.w   #10,d3
        bgt.s   .t0_st
        move.w  d0,d3
        and.w   #15,d3
        cmp.w   #6,d3
        blt.s   .t0_st
        cmp.w   #10,d3
        bgt.s   .t0_st
        move.b  #190,d2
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
        ; Slot 1: GTF HERCULES (srebrzysty pancerz + ciemne pasy Alpha + nity)
        ; --------------------------------------------------------------------
        moveq   #0,d1
.t1_y:  moveq   #0,d0
.t1_x:  move.b  #156,d2                 ; jasny srebrzysto-blekitny kadlub
        ; Wyraziste ciemnogranatowe pasy taktyczne eskadry (x=10..19 i x=44..53)
        cmp.w   #10,d0
        blt.s   .t1_p1
        cmp.w   #19,d0
        ble.s   .t1_st1
.t1_p1: cmp.w   #44,d0
        blt.s   .t1_p2
        cmp.w   #53,d0
        bgt.s   .t1_p2
.t1_st1:move.b  #132,d2
        bra.s   .t1_st
.t1_p2: ; Ciemne linie paneli skrzydel co 16 px
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #1,d3
        ble.s   .t1_ln
        move.w  d0,d3
        and.w   #15,d3
        bne.s   .t1_nv
.t1_ln: move.b  #130,d2
        bra.s   .t1_st
.t1_nv: ; Zlote swiatla pozycyjne
        cmp.w   #32,d0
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
        ; Slot 2: SF MARA (ciemna chityna Shivan + krwiste zebra + zlote zyly)
        ; --------------------------------------------------------------------
        moveq   #0,d1
.t2_y:  moveq   #0,d0
.t2_x:  move.b  #180,d2                 ; krwistoczerwony bio-pancerz
        move.w  d0,d3
        add.w   d1,d3
        and.w   #15,d3
        cmp.w   #7,d3
        bgt.s   .t2_b1
        move.b  #186,d2                 ; jasniejsze zebro chityny
.t2_b1: ; Glebokie czarno-bordowe bruzdy chityny (kolor 162)
        cmp.w   #1,d3
        ble.s   .t2_dk
        move.w  d0,d4
        sub.w   d1,d4
        and.w   #15,d4
        cmp.w   #1,d4
        bgt.s   .t2_vn
.t2_dk: move.b  #162,d2
        bra.s   .t2_st
.t2_vn: ; Zarzace sie bialo-zlote kanaly energetyczne Shivan
        cmp.w   #8,d3
        bne.s   .t2_st
        move.b  #190,d2
        btst    #2,d1
        beq.s   .t2_st
        move.b  #255,d2
.t2_st: move.b  d2,(a0)+
        addq.w  #1,d0
        cmp.w   #64,d0
        blt.s   .t2_x
        addq.w  #1,d1
        cmp.w   #64,d1
        blt.s   .t2_y

        ; --------------------------------------------------------------------
        ; Slot 3: SD LUCIFER (ciezki pancerz liniowca + ogniste reaktory)
        ; --------------------------------------------------------------------
        moveq   #0,d1
.t3_y:  moveq   #0,d0
.t3_x:  move.b  #176,d2                 ; ciemny karmazyn liniowca
        move.w  d0,d3
        eor.w   d1,d3
        btst    #4,d3
        beq.s   .t3_p1
        move.b  #184,d2
.t3_p1: move.w  d0,d3
        and.w   #15,d3
        cmp.w   #1,d3
        ble.s   .t3_dk
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #1,d3
        bgt.s   .t3_rc
.t3_dk: move.b  #162,d2
        bra.s   .t3_st
.t3_rc: ; Ogniste szczeliny reaktorow plazmowych
        move.w  d1,d3
        and.w   #15,d3
        cmp.w   #7,d3
        blt.s   .t3_st
        cmp.w   #10,d3
        bgt.s   .t3_st
        move.w  d0,d3
        and.w   #15,d3
        cmp.w   #5,d3
        blt.s   .t3_st
        cmp.w   #11,d3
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
