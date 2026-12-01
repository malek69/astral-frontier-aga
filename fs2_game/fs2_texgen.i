        section code,code
; ============================================================================
; CZYSTE, GLADKIE PANCERZE OKRETOW (BEZ SZUMU PIKSELI W 320x256)
; ============================================================================
fs2_build_ship_textures:
        movem.l d0-d5/a0,-(sp)
        lea     uv_tex_bank,a0

        ; Slot 0: GTC FENRIS (gladki stalowo-granatowy pancerz z krawedziami 32x32)
        moveq   #63,d1
.fn_y:  moveq   #63,d0
.fn_x:  move.b  #140,d2
        move.w  d0,d3
        and.w   #31,d3
        beq.s   .fn_ln
        move.w  d1,d3
        and.w   #31,d3
        bne.s   .fn_st
.fn_ln: move.b  #132,d2
.fn_st: move.b  d2,(a0)+
        dbf     d0,.fn_x
        dbf     d1,.fn_y

        ; Slot 1: GTF HERCULES (gladki jasnoniebieski mysliwiec GTVA)
        moveq   #63,d1
.gt_y:  moveq   #63,d0
.gt_x:  move.b  #152,d2
        move.w  d0,d3
        and.w   #31,d3
        beq.s   .gt_ln
        move.w  d1,d3
        and.w   #31,d3
        bne.s   .gt_st
.gt_ln: move.b  #142,d2
.gt_st: move.b  d2,(a0)+
        dbf     d0,.gt_x
        dbf     d1,.gt_y

        ; Slot 2: SF MARA (gladki ciemnoczerwony pancerz Shivan bez siatki szumu)
        moveq   #63,d1
.sh_y:  moveq   #63,d0
.sh_x:  move.b  #182,d2
        move.w  d0,d3
        and.w   #31,d3
        beq.s   .sh_ln
        move.w  d1,d3
        and.w   #31,d3
        bne.s   .sh_st
.sh_ln: move.b  #170,d2
.sh_st: move.b  d2,(a0)+
        dbf     d0,.sh_x
        dbf     d1,.sh_y

        ; Slot 3: SD LUCIFER (gleboki bordowo-purpurowy okret liniowy Shivan)
        moveq   #63,d1
.lu_y:  moveq   #63,d0
.lu_x:  move.b  #176,d2
        move.w  d0,d3
        and.w   #31,d3
        beq.s   .lu_ln
        move.w  d1,d3
        and.w   #31,d3
        bne.s   .lu_st
.lu_ln: move.b  #166,d2
.lu_st: move.b  d2,(a0)+
        dbf     d0,.lu_x
        dbf     d1,.lu_y

        movem.l (sp)+,d0-d5/a0
        rts
