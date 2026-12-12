        section code,code
fs2_build_ship_textures:
        movem.l d0/a0-a1,-(sp)
        lea     fs2_texbank_src,a0
        lea     uv_tex_bank,a1
        move.w  #16383,d0
.cp_tb: move.l  (a0)+,(a1)+
        dbf     d0,.cp_tb
        movem.l (sp)+,d0/a0-a1
        rts

        section fs2_tex_src,data_p
        even
fs2_texbank_src:
        incbin  "fs2_texbank.bin"
        section code,code
