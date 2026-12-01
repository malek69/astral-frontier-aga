import re

p_hud = "fs2_game/fs2_hud.i"
s_hud = open(p_hud).read()

# 1. Jesli w fs2_hud.i lub fs2_world.i istnieje stara procedura radarowa (fs2_draw_radar / fs2_update_radar), zastap ja lub podepnij pod fs2_draw_cockpit_hud
if "fs2_draw_volition_radar" not in s_hud:
    # Wyczysc ewentualna stara petle rysujaca blipy na radarze w fs2_hud.i (szukamy etykiety z 'radar' przed rts)
    s_hud = re.sub(
        r"^(fs2_[a-z0-9_]*radar[a-z0-9_]*:.*?\n(?:(?!^[a-zA-Z0-9_]+:).*\n)*?\s*rts)",
        r"\1\n; (stary radar zastapiony przez fs2_draw_volition_radar)",
        s_hud,
        flags=re.M
    )
    # Podepnij wywolanie fs2_draw_volition_radar zaraz po fs2_draw_hud_labels
    assert "bsr.w   fs2_draw_hud_labels" in s_hud
    s_hud = s_hud.replace(
        "bsr.w   fs2_draw_hud_labels",
        "bsr.w   fs2_draw_hud_labels\n        bsr.w   fs2_draw_volition_radar"
    )

    radar_code = """
; ============================================================================
; VOLITION radar.cpp (radar_plot_object) + hudtarget.cpp (offscreen indicator)
; ============================================================================
fs2_draw_volition_radar:
        movem.l d0-d7/a0-a3,-(sp)
        ; Wyczysc wnetrze tarczy radaru (X=121..199, Y=207..241), zachowujac krzyz osi
        lea     chunky_buf+207*320+121,a0
        moveq   #34,d1
.cl_r:  moveq   #78,d0
.cl_x:  cmp.b   #158,(a0,d0.w)          ; nie kasuj linii krzyza i ramki radaru
        beq.s   .cl_sk
        clr.b   (a0,d0.w)
.cl_sk: dbf     d0,.cl_x
        adda.w  #320,a0
        dbf     d1,.cl_r

        lea     fs2_ships,a1
        lea     cam_m00,a2
        moveq   #FS2_MAX_SHIPS-1,d7

.rd_lp: tst.w   24(a1)                  ; czy statek zyje?
        ble.w   .rd_nx

        ; Wektor wzgledem gracza (dx, dy, dz) w jednostkach >>14
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2

        ; Obrot do ukladu kamery (rx = prawo/lewo, ry = gora/dol, rz = przod/tyl)
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; d3 = rx

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; d4 = ry

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0                   ; d0 = rz (>0 przed dziobem, <0 za plecami)

        ; Zachowaj rx, ry, rz w d5/d6/d0 dla wskaznika poza ekranem
        move.w  d3,fs2_rd_rx
        move.w  d4,fs2_rd_ry
        move.w  d0,fs2_rd_rz

        ; Skalowanie na tarcze radaru (zasieg ~2500 jednostek -> +-38 px X, +-16 px Y)
        asr.w   #6,d3                   ; rx / 64
        asr.w   #7,d4                   ; ry / 128

        ; Cele za plecami (rz < 0) wypychamy na zewnetrzny pierscien tarczy radaru
        tst.w   d0
        bge.s   .rd_clamp
        asl.w   #1,d3
        asl.w   #1,d4

.rd_clamp:
        cmp.w   #38,d3
        ble.s   .rx_hi
        move.w  #38,d3
.rx_hi: cmp.w   #-38,d3
        bge.s   .rx_lo
        move.w  #-38,d3
.rx_lo: cmp.w   #16,d4
        ble.s   .ry_hi
        move.w  #16,d4
.ry_hi: cmp.w   #-16,d4
        bge.s   .ry_lo
        move.w  #-16,d4
.ry_lo: add.w   #160,d3                 ; centrum X radaru
        add.w   #224,d4                 ; centrum Y radaru

        ; Kolor blipu: 190 = czerwony wrog (Shivan), 159 = jasnoniebieski sojusznik (GTVA)
        move.b  #159,d2
        cmp.b   #1,29(a1)
        bne.s   .rc_ok
        move.b  #190,d2

.rc_ok: lea     chunky_buf,a0
        mulu.w  #320,d4
        add.w   d3,d4
        move.b  d2,(a0,d4.l)
        move.b  d2,1(a0,d4.l)
        move.b  d2,320(a0,d4.l)
        move.b  d2,321(a0,d4.l)

        ; Jesli to aktualnie namierzony cel (fs2_locked_idx), dodaj biale nawiasy na radarze + strzalke poza ekranem!
        cmp.w   fs2_locked_idx,d7
        bne.w   .rd_nx
        move.b  #255,-322(a0,d4.l)
        move.b  #255,-317(a0,d4.l)
        move.b  #255,638(a0,d4.l)
        move.b  #255,643(a0,d4.l)

        ; Sprawdz czy cel jest poza szyba kokpitu (rz < 30 lub poza X/Y)
        move.w  fs2_rd_rx,d3
        move.w  fs2_rd_ry,d4
        move.w  fs2_rd_rz,d0
        cmp.w   #30,d0
        blt.s   .off_ind
        ext.l   d3
        asl.l   #8,d3
        divs.w  d0,d3
        add.w   #160,d3
        ext.l   d4
        asl.l   #8,d4
        divs.w  d0,d4
        add.w   #116,d4
        cmp.w   #26,d3
        blt.s   .off_ind
        cmp.w   #294,d3
        bgt.s   .off_ind
        cmp.w   #20,d4
        blt.s   .off_ind
        cmp.w   #184,d4
        bgt.s   .off_ind
        bra.s   .rd_nx

.off_ind:
        ; Znacznik kierunkowy na krawedzi szyby pokazujacy strone obrotu do celu
        move.w  #160,d5
        move.w  fs2_rd_rx,d3
        beq.s   .oi_y
        bpl.s   .oi_r
        move.w  #20,d5
        bra.s   .oi_y
.oi_r:  move.w  #298,d5
.oi_y:  move.w  #102,d6
        move.w  fs2_rd_ry,d4
        beq.s   .oi_drw
        bpl.s   .oi_dn
        move.w  #22,d6
        bra.s   .oi_drw
.oi_dn: move.w  #180,d6
.oi_drw:mulu.w  #320,d6
        add.w   d5,d6
        move.b  #190,(a0,d6.l)
        move.b  #255,-1(a0,d6.l)
        move.b  #255,1(a0,d6.l)
        move.b  #255,-320(a0,d6.l)
        move.b  #255,320(a0,d6.l)

.rd_nx: lea     FS2_SHIP_SIZE(a1),a1
        dbf     d7,.rd_lp

        movem.l (sp)+,d0-d7/a0-a3
        rts

fs2_rd_rx:      dc.w 0
fs2_rd_ry:      dc.w 0
fs2_rd_rz:      dc.w 0
        even
"""
    s_hud += radar_code
    open(p_hud, "w").write(s_hud)
    print("OK: Wgrano fs2_draw_volition_radar do fs2_hud.i")
