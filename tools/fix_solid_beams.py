p = "fs2_game/fs2_world.i"
s = open(p).read()

# 1. Symetryczny rozstaw lewego i prawego dzialka w ukladzie kamery (cam_m00..m02 = wektor RIGHT)
i_sp1 = s.index("fs2_spawn_player_bolts:")
i_sp2 = s.index("fs2_spawn_missile:")

clean_spawn = """fs2_spawn_player_bolts:
        movem.l d0-d6/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1               ; domyslny kierunek przodu X
        move.w  14(a0),d4               ; domyslny kierunek przodu Y
        move.w  16(a0),d2               ; domyslny kierunek przodu Z
        asr.w   #1,d1
        asr.w   #1,d4
        asr.w   #1,d2

        ; Jesli namierzony wrog zyje i jest przed dziobem (rz > 120), skieruj wiazki prosto w niego
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a1
        adda.w  d0,a1
        tst.w   24(a1)
        ble.s   .aim_ok
        cmp.b   #1,29(a1)
        bne.s   .aim_ok

        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx
        move.l  4(a1),d3
        sub.l   cam_y,d3
        asr.l   #8,d3
        asr.l   #6,d3                   ; dy
        move.l  8(a1),d5
        sub.l   cam_z,d5
        asr.l   #8,d5
        asr.l   #6,d5                   ; dz

        move.w  d0,-(sp)
        move.w  d3,-(sp)
        move.w  d5,-(sp)
        muls.w  12(a0),d0
        muls.w  14(a0),d3
        add.l   d3,d0
        muls.w  16(a0),d5
        add.l   d5,d0
        asr.l   #8,d0                   ; rz
        move.w  (sp)+,d5
        move.w  (sp)+,d3
        cmp.w   #120,d0
        bge.s   .aim_tgt
        addq.l  #2,sp
        bra.s   .aim_ok

.aim_tgt:
        move.w  d0,-(sp)
        move.w  d3,d4
        ext.l   d4
        asl.l   #7,d4
        divs.w  (sp),d4
        move.w  d5,d2
        ext.l   d2
        asl.l   #7,d2
        divs.w  (sp),d2
        move.w  2(sp),d1
        ext.l   d1
        asl.l   #7,d1
        divs.w  (sp)+,d1
        addq.l  #2,sp

.aim_ok:
        ; Wektor prawego skrzydla bezposrednio z 1. wiersza macierzy kamery (m00, m01, m02)
        lea     cam_m00,a0
        move.w  (a0),d3                 ; right X
        asr.w   #4,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3                   ; wing_dx (16.16)

        move.w  2(a0),d5                ; right Y
        asr.w   #4,d5
        ext.l   d5
        asl.l   #8,d5
        asl.l   #6,d5                   ; wing_dy (16.16)

        move.w  4(a0),d6                ; right Z
        asr.w   #4,d6
        ext.l   d6
        asl.l   #8,d6
        asl.l   #6,d6                   ; wing_dz (16.16)

        ; Lewy laser (-wing)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb1:   tst.w   18(a1)
        ble.s   .ok1
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb1
        bra.w   .sb_dn
.ok1:   move.l  cam_x,(a1)
        sub.l   d3,(a1)
        move.l  cam_y,4(a1)
        sub.l   d5,4(a1)
        add.l   #18<<16,4(a1)
        move.l  cam_z,8(a1)
        sub.l   d6,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #55,18(a1)
        clr.b   20(a1)

        ; Prawy laser (+wing)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb2:   tst.w   18(a1)
        ble.s   .ok2
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb2
        bra.w   .sb_dn
.ok2:   move.l  cam_x,(a1)
        add.l   d3,(a1)
        move.l  cam_y,4(a1)
        add.l   d5,4(a1)
        add.l   #18<<16,4(a1)
        move.l  cam_z,8(a1)
        add.l   d6,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #55,18(a1)
        clr.b   20(a1)
.sb_dn: movem.l (sp)+,d0-d6/a0-a1
        rts

"""
s = s[:i_sp1] + clean_spawn + s[i_sp2:]

# 2. Zastap 32 kropki ciagla, lita linia Bresenhama (od glowy bx1,by1 do ogona bx2,by2)
i_sc1 = s.index("; Rysuj ciagla, gesta wiazke 32-krokowa")
i_sc2 = s.index(".to_cam_3d:")

solid_line_code = """        ; Rysuj ciagla, lita wiazke plazmowa (algorytm Bresenhama - zero przerw i kropek!)
        lea     chunky_buf,a0
        move.b  #159,d2                 ; Cyjanowy laser Subach HL-7
        tst.b   20(a1)
        beq.s   .sc_ok
        move.b  #190,d2                 ; Czerwony laser Shivan
        cmp.b   #2,20(a1)
        bne.s   .sc_ok
        move.b  #188,d2                 ; Ognista rakieta MX-50

.sc_ok: move.w  fs2_bx1,d0              ; x0
        move.w  fs2_by1,d1              ; y0
        move.w  fs2_bx2,d3              ; x1
        move.w  fs2_by2,d4              ; y1

        ; dx = abs(x1 - x0), sx = sign(x1 - x0)
        moveq   #1,d5                   ; sx = +1
        sub.w   d0,d3                   ; d3 = x1 - x0
        bge.s   .dx_ok
        neg.w   d3
        moveq   #-1,d5                  ; sx = -1
.dx_ok: ; dy = -abs(y1 - y0), sy = sign(y1 - y0)
        move.w  #320,d6                 ; sy = +320 bajtow
        sub.w   d1,d4                   ; d4 = y1 - y0
        bge.s   .dy_ok
        neg.w   d4
        move.w  #-320,d6                ; sy = -320 bajtow
.dy_ok: neg.w   d4                      ; d4 = -abs(dy)

        ; Oblicz startowy offset w chunky_buf: a2 = a0 + y0*320 + x0
        mulu.w  #320,d1
        add.w   d0,d1
        lea     (a0,d1.l),a2

        ; Licznik krokow max(dx, -dy) ograniczony do 180 px (bezpieczenstwo)
        move.w  d3,d7
        move.w  d4,d0
        neg.w   d0
        cmp.w   d0,d7
        bge.s   .cnt_ok
        move.w  d0,d7
.cnt_ok:cmp.w   #180,d7
        ble.s   .cnt_c
        move.w  #180,d7
.cnt_c: move.w  d3,d0
        add.w   d4,d0                   ; err = dx + (-dy)

.br_lp: move.b  d2,(a2)
        move.b  d2,1(a2)
        move.b  #255,320(a2)            ; jasny rdzen wiazki
        cmp.b   #2,20(a1)
        bne.s   .br_st
        move.b  #190,-1(a2)             ; grubsza smuga spalinowa dla rakiety MX-50
        move.b  #190,2(a2)

.br_st: move.w  d0,d1
        add.w   d1,d1                   ; e2 = 2 * err
        cmp.w   d4,d1                   ; if e2 >= -dy
        blt.s   .br_y
        add.w   d4,d0                   ; err += -dy
        adda.w  d5,a2                   ; x += sx
.br_y:  cmp.w   d3,d1                   ; if e2 <= dx
        bgt.s   .br_nx
        add.w   d3,d0                   ; err += dx
        adda.w  d6,a2                   ; y += sy
.br_nx: dbf     d7,.br_lp
        bra.w   .bl_nx

"""
s = s[:i_sc1] + solid_line_code + s[i_sc2:]
open(p, "w").write(s)
print("OK: Wgrano symetryczny wylot dzialek i ciagle promienie Bresenhama!")
