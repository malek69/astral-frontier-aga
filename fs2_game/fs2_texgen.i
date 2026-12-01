        section code,code
; ============================================================================
; CZYSTE, JEDNORODNE POWIERZCHNIE PANCERZA (ZERO FALUJACYCH PASKOW W RUCHU)
; ============================================================================
fs2_build_ship_textures:
        movem.l d0-d2/a0,-(sp)
        lea     uv_tex_bank,a0

        ; Slot 0: GTC FENRIS (czysty stalowo-blekitny pancerz GTVA)
        move.w  #1023,d0
        move.l  #$92929292,d1           ; 146 ($92)
.t0:    move.l  d1,(a0)+
        dbf     d0,.t0

        ; Slot 1: GTF HERCULES (jasny srebrzysto-blekitny kadlub eskadry)
        move.w  #1023,d0
        move.l  #$98989898,d1           ; 152 ($98)
.t1:    move.l  d1,(a0)+
        dbf     d0,.t1

        ; Slot 2: SF MARA (ciemny szkarlatno-bordowy kadlub Shivan)
        move.w  #1023,d0
        move.l  #$b4b4b4b4,d1           ; 180 ($b4)
.t2:    move.l  d1,(a0)+
        dbf     d0,.t2

        ; Slot 3: SD LUCIFER (gleboki rdzawo-czerwony pancerz liniowca Shivan)
        move.w  #1023,d0
        move.l  #$b2b2b2b2,d1           ; 178 ($b2)
.t3:    move.l  d1,(a0)+
        dbf     d0,.t3

        movem.l (sp)+,d0-d2/a0
        rts
