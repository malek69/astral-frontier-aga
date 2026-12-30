        section code,code
; ============================================================================
; WIAZKI HITSCAN 3D (AI + CIAGLY LASER GRACZA — ZERO FIZYCZNYCH KROPEK!)
; Slot: 28 bajtow: [x1.l(0), y1.l(4), z1.l(8), x2.l(12), y2.l(16), z2.l(20), col.b(24), timer.b(25), pad.w(26)]
; ============================================================================
FS2_MAX_HBEAMS  equ 16
FS2_HBEAM_SIZE  equ 28

; Dodaje wiazke hitscan miedzy dwoma bytami: a4 (strzelec) -> a0 (cel), d7.b = kolor, d6.b = timer
fs2_add_hitscan_beam_ents:
        movem.l d0/a1,-(sp)
        lea     fs2_hbeams,a1
        moveq   #FS2_MAX_HBEAMS-1,d0
.ah_lp: tst.b   25(a1)
        beq.s   .ah_put
        lea     FS2_HBEAM_SIZE(a1),a1
        dbf     d0,.ah_lp
        lea     fs2_hbeams,a1           ; jesli pelne, nadpisz slot 0
.ah_put:
        move.l  A3D_E_POS_X(a4),(a1)
        move.l  A3D_E_POS_Y(a4),4(a1)
        move.l  A3D_E_POS_Z(a4),8(a1)
        move.l  A3D_E_POS_X(a0),12(a1)
        move.l  A3D_E_POS_Y(a0),16(a1)
        move.l  A3D_E_POS_Z(a0),20(a1)
        move.b  d7,24(a1)
        move.b  d6,25(a1)
        move.b  d5,26(a1)               ; 1 = cienki laser mysliwca, 0 = grube dzialo CAPITAL
        movem.l (sp)+,d0/a1
        rts

; Rysuje wszystkie aktywne wiazki hitscan 3D (gruby rdzen 2x2 + otoczka 4x4)
fs2_draw_hitscan_beams:
        movem.l d0-d7/a0-a1,-(sp)
        lea     fs2_hbeams,a1
        moveq   #FS2_MAX_HBEAMS-1,d5
.dhb_lp:
        tst.b   25(a1)
        beq.s   .dhb_nx
        subq.b  #1,25(a1)
        move.l  a1,a0
        move.b  #255,d6
        move.b  24(a1),d7
        move.b  26(a1),a3d_beam_thin
        jsr     a3d_draw_beam_3d
        clr.b   a3d_beam_thin
.dhb_nx:
        lea     FS2_HBEAM_SIZE(a1),a1
        dbf     d5,.dhb_lp

        ; Ciagly podwojny laser gracza (2D bez bledow Z_NEAR/<<14 — ZAWSZE widoczny!)
        tst.b   fire_held
        bne.s   .pb_drw
        tst.b   fs2_pbeam_timer
        beq.w   .pb_end
        subq.b  #1,fs2_pbeam_timer
.pb_drw:
        move.w  #320,d2                 ; domyslnie: srodek celownika (320, 240)
        move.w  #240,d3
        tst.b   fs2_tgt_onscreen
        beq.s   .pb_go
        ; Stozek autoaima: przyciagaj wiazke tylko gdy cel jest w +/-96 px od celownika (320, 240)
        move.w  fs2_pbeam_tx,d0
        sub.w   #320,d0
        bpl.s   .aa_x1
        neg.w   d0
.aa_x1: cmp.w   #96,d0
        bgt.s   .pb_go
        move.w  fs2_pbeam_ty,d0
        sub.w   #240,d0
        bpl.s   .aa_y1
        neg.w   d0
.aa_y1: cmp.w   #96,d0
        bgt.s   .pb_go
        move.w  fs2_pbeam_tx,d2
        move.w  fs2_pbeam_ty,d3
        cmp.w   #380,d3
        ble.s   .pb_go
        move.w  #380,d3
.pb_go:
        ; Wspolny model 3D dzialek statku gracza (rx = ship_x +/- 140, ry = ship_y, rz = ship_z)
        ; FPP: kamera na siedzeniu pilota -> dzialka tuz przed szybą (0, -45, 220)
        ; TPP i przejscie: kamera odlatuje za statek -> te same dzialka w pozycji modelu
        tst.w   tpp_cam_dist
        bne.s   .pb_tpp
        moveq   #0,d4                   ; ship_rx (FPP)
        move.w  #-45,d5                 ; ship_ry (FPP)
        move.w  #220,d6                 ; ship_rz (FPP)
        bra.s   .pb_proj
.pb_tpp:
        move.w  tpp_ship_rx,d4
        move.w  tpp_ship_ry,d5
        move.w  tpp_ship_rz,d6
        cmp.w   #200,d6
        bge.s   .pb_proj
        move.w  #1700,d6
.pb_proj:
        ; Zapamietaj cel (d2, d3) i rzutuj lewe dzialko (rx = d4 - 140, ry = d5, rz = d6)
        movem.w d2-d3,-(sp)
        move.w  d4,d0
        sub.w   #140,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #1,d0
        divs.w  d6,d0
        add.w   #320,d0
        move.w  d5,d1
        ext.l   d1
        asl.l   #8,d1
        asl.l   #1,d1
        divs.w  d6,d1
        neg.w   d1
        add.w   #240,d1
        movem.w (sp),d2-d3
        bsr.w   fs2_draw_pbeam_seg

        ; Rzutuj prawe dzialko (rx = d4 + 140, ry = d5, rz = d6)
        move.w  d4,d0
        add.w   #140,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #1,d0
        divs.w  d6,d0
        add.w   #320,d0
        move.w  d5,d1
        ext.l   d1
        asl.l   #8,d1
        asl.l   #1,d1
        divs.w  d6,d1
        neg.w   d1
        add.w   #240,d1
        movem.w (sp)+,d2-d3
        bsr.w   fs2_draw_pbeam_seg
.pb_end:
        movem.l (sp)+,d0-d7/a0-a1
        rts

; Rysuje pojedyncza smukla wiazke lasera mysliwca gracza (d0,d1) -> (d2,d3) w oknie 3D (y<=381)
fs2_draw_pbeam_seg:
        movem.l d0-d7/a0-a1,-(sp)
        lea     chunky_buf,a0
        move.w  d2,d4
        sub.w   d0,d4                   ; dx
        move.w  d3,d5
        sub.w   d1,d5                   ; dy
        move.w  #127,d7                 ; 128 krokow (2x szybciej, ZERO divs.l!)
        ext.l   d4
        asl.l   #1,d4                   ; (dx << 8) / 128 == dx << 1
        ext.l   d5
        asl.l   #1,d5                   ; (dy << 8) / 128 == dy << 1
        ext.l   d0
        asl.l   #8,d0
        ext.l   d1
        asl.l   #8,d1
.pbs_lp:
        move.l  d0,d2
        asr.l   #8,d2                   ; sx
        move.l  d1,d3
        asr.l   #8,d3                   ; sy
        cmp.w   #2,d2
        blt.w   .pbs_nx
        cmp.w   #637,d2
        bgt.w   .pbs_nx
        move.w  a3d_clip_ymin,d6
        addq.w  #1,d6
        cmp.w   d6,d3                   ; zero pikseli -640(a1) na gornej belce HUD!
        blt.w   .pbs_nx
        move.w  a3d_clip_ymax,d6
        subq.w  #1,d6
        cmp.w   d6,d3                   ; zero pikseli +640(a1) na dolnej belce HUD!
        bgt.w   .pbs_nx
        moveq   #0,d6
        move.w  d3,d6
        lsl.l   #7,d6
        move.l  d6,a1
        lsl.l   #2,d6
        add.l   a1,d6                   ; sy * 640
        ext.l   d2
        add.l   d2,d6
        lea     (a0,d6.l),a1
        ; Wizualna roznica 4 broni glownych:
        ;   0 = MAXIM (smukla cyjanowa wiazka #154)
        ;   1 = PROM / VULCAN (ciezka pomaranczowo-zlota wiazka #190)
        ;   2 = PLASMA LANCE (jasna niebiesko-biala wiazka #111)
        ;   3 = SOLAR DISRUPTOR (szmaragdowo-zielona wiazka #55)
        move.w  fs2_wpn_primary,d6
        beq.s   .pbs_w0
        cmp.w   #1,d6
        beq.s   .pbs_w1
        cmp.w   #2,d6
        beq.s   .pbs_w2
        move.b  #55,d6                  ; 3 = SOLAR DISRUPTOR
        bra.s   .pbs_heavy
.pbs_w2:move.b  #111,d6                 ; 2 = PLASMA LANCE
        bra.s   .pbs_heavy
.pbs_w1:move.b  #190,d6                 ; 1 = PROM / VULCAN
        bra.s   .pbs_heavy
.pbs_w0:move.b  #154,-640(a1)
        move.b  #154,-1(a1)
        move.b  #255,(a1)
        move.b  #154,1(a1)
        move.b  #154,640(a1)
        bra.s   .pbs_nx
.pbs_heavy:
        move.b  d6,-641(a1)
        move.b  d6,-640(a1)
        move.b  d6,-639(a1)
        move.b  d6,-1(a1)
        move.b  #255,(a1)
        move.b  #255,1(a1)
        move.b  d6,639(a1)
        move.b  d6,640(a1)
        move.b  d6,641(a1)
.pbs_nx:
        add.l   d4,d0
        add.l   d5,d1
        dbf     d7,.pbs_lp
        movem.l (sp)+,d0-d7/a0-a1
        rts

; ============================================================================
; MODUL UZBROJENIA, RAKIET MX-50, KOLIZJI RAY-SPHERE I POCISKOW 3D
; ============================================================================
fs2_spawn_player_bolts:
        movem.l d0-d7/a0-a2,-(sp)
        bsr.w   fso_calc_bolt_vectors

        ; Aktywuj wizualny podwojny laser gracza (rysowany bezposrednio w 2D bez Z_NEAR!)
        move.b  #4,fs2_pbeam_timer

        ; Jesli wrog w stozku autoaima (+/-96 px od celownika) -> natychmiastowe DMG + hit marker!
        tst.b   fs2_tgt_onscreen
        beq.w   .pb_miss
        move.w  fs2_pbeam_tx,d0
        sub.w   #320,d0
        bpl.s   .ah_x1
        neg.w   d0
.ah_x1: cmp.w   #96,d0
        bgt.w   .pb_miss
        move.w  fs2_pbeam_ty,d0
        sub.w   #240,d0
        bpl.s   .ah_y1
        neg.w   d0
.ah_y1: cmp.w   #96,d0
        bgt.w   .pb_miss
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a2
        adda.w  d0,a2
        tst.w   24(a2)
        ble.w   .pb_miss
        cmp.b   #1,29(a2)               ; tylko wróg (team == 1)
        bne.w   .pb_miss
        ; Natychmiastowe DMG + iskry + blysk + wstrzas (wg 4 broni glownych!)
        moveq   #12,d1                  ; 0 = MAXIM: 12 DMG
        moveq   #3,d7                   ; 3 iskry
        move.b  #154,d6                 ; cyjan
        move.w  fs2_wpn_primary,d0
        beq.s   .pb_apply_dmg
        cmp.w   #1,d0
        beq.s   .pb_d1
        cmp.w   #2,d0
        beq.s   .pb_d2
        moveq   #20,d1                  ; 3 = SOLAR DISRUPTOR: 20 DMG
        moveq   #7,d7
        move.b  #55,d6                  ; zielony
        move.w  #1,a3d_flash_boost
        move.w  #2,screen_shake_cnt
        bra.s   .pb_apply_dmg
.pb_d2: moveq   #30,d1                  ; 2 = PLASMA LANCE: 30 DMG
        moveq   #8,d7
        move.b  #111,d6                 ; niebieski
        move.w  #2,a3d_flash_boost
        move.w  #3,screen_shake_cnt
        bra.s   .pb_apply_dmg
.pb_d1: moveq   #24,d1                  ; 1 = PROM / VULCAN: 24 DMG
        moveq   #6,d7
        move.b  #190,d6                 ; zloty
        move.w  #1,a3d_flash_boost
.pb_apply_dmg:
        move.w  d6,-(sp)
        sub.w   d1,24(a2)
        bgt.s   .pb_hit
        clr.w   24(a2)
        addq.w  #1,fs2_kills
        jsr     fs2_play_voice_kill
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        move.w  #18,fs2_boom_timer
        move.w  #4,a3d_flash_boost
        move.w  #6,screen_shake_cnt
.pb_hit:
        move.w  (sp)+,d6
        move.b  #8,spr_hit_timer
        move.w  #6,hit_marker_timer
        move.l  (a2),d0
        move.l  4(a2),d1
        move.l  8(a2),d2
        jsr     aura3d_spawn_particles
        bra.w   .sb_dn

.pb_miss:
        bra.w   .sb_dn

        move.w  fso_l_oy,d5
        ext.l   d5
        asl.l   #8,d5
        asl.l   #6,d5
        add.l   cam_y,d5
        move.l  d5,4(a1)

        move.w  fso_l_oz,d6
        ext.l   d6
        asl.l   #8,d6
        asl.l   #6,d6
        add.l   cam_z,d6
        move.l  d6,8(a1)

        move.w  fso_l_vx,12(a1)
        move.w  fso_l_vy,14(a1)
        move.w  fso_l_vz,16(a1)
        move.w  #110,18(a1)
        clr.b   20(a1)

        ; Prawy laser (wylot z prawej dolnej gondoli -> zbieznosc na celownik 320,240)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d0
.sb2:   tst.w   18(a1)
        ble.s   .ok2
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d0,.sb2
        bra.w   .sb_dn
.ok2:   move.w  fso_r_ox,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #6,d3
        add.l   cam_x,d3
        move.l  d3,(a1)

        move.w  fso_r_oy,d5
        ext.l   d5
        asl.l   #8,d5
        asl.l   #6,d5
        add.l   cam_y,d5
        move.l  d5,4(a1)

        move.w  fso_r_oz,d6
        ext.l   d6
        asl.l   #8,d6
        asl.l   #6,d6
        add.l   cam_z,d6
        move.l  d6,8(a1)

        move.w  fso_r_vx,12(a1)
        move.w  fso_r_vy,14(a1)
        move.w  fso_r_vz,16(a1)
        move.w  #110,18(a1)
        clr.b   20(a1)

        ; TM-081: krotki blysk wylotowy (mflash) z poprawnym ABI (<<14 + cam, d7=ilosc, d6=kolor!)
        movem.l d0-d2/d6-d7,-(sp)
        move.w  fso_r_ox,d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   cam_x,d0
        move.w  fso_r_oy,d1
        ext.l   d1
        asl.l   #8,d1
        asl.l   #6,d1
        add.l   cam_y,d1
        move.w  fso_r_oz,d2
        ext.l   d2
        asl.l   #8,d2
        asl.l   #6,d2
        add.l   cam_z,d2
        moveq   #TBL_MFLASH_SPARK_COUNT,d7
        move.b  #159,d6
        jsr     aura3d_spawn_particles
        movem.l (sp)+,d0-d2/d6-d7
.sb_dn: movem.l (sp)+,d0-d7/a0-a2
        rts

fs2_spawn_missile:
        movem.l d0-d5/a0-a1,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d1
        move.w  14(a0),d4
        move.w  16(a0),d2
        nop

        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d3
.ms_lp: tst.w   18(a1)
        ble.s   .ms_ok
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d3,.ms_lp
        bra.w   .ms_dn

.ms_ok: ; Start rakiety z fizycznej pozycji statku gracza + wysuniecie przed dziob (fwd * 320, up * -60)
        move.l  cam_x,d0
        move.l  cam_y,d3
        move.l  cam_z,d5
        tst.w   tpp_cam_dist
        beq.s   .ms_pos_ok
        move.l  fs2_cc_sx,d0
        move.l  fs2_cc_sy,d3
        move.l  fs2_cc_sz,d5
.ms_pos_ok:
        movem.l d1-d2/d4,-(sp)
        move.w  d1,d4
        muls.w  #320,d4
        asl.l   #6,d4
        add.l   d4,d0
        move.w  14(a0),d4
        muls.w  #320,d4
        asl.l   #6,d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  #320,d4
        asl.l   #6,d4
        add.l   d4,d5
        ; Obniz lekko pod nos kadluba (-60 * up)
        move.w  6(a0),d4
        muls.w  #-60,d4
        asl.l   #6,d4
        add.l   d4,d0
        move.w  8(a0),d4
        muls.w  #-60,d4
        asl.l   #6,d4
        add.l   d4,d3
        move.w  10(a0),d4
        muls.w  #-60,d4
        asl.l   #6,d4
        add.l   d4,d5
        movem.l (sp)+,d1-d2/d4
        move.l  d0,(a1)
        move.l  d3,4(a1)
        move.l  d5,8(a1)
        move.w  d1,12(a1)
        move.w  d4,14(a1)
        move.w  d2,16(a1)
        move.w  #95,18(a1)              ; dlugi zasieg rakiety (~2 sekundy)
        move.b  #2,20(a1)               ; OWNER = 2 (Rakieta naprowadzana MX-50)
.ms_dn: movem.l (sp)+,d0-d5/a0-a1
        rts

fs2_spawn_enemy_bolt:
        movem.l d0-d3/a1,-(sp)
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d3
.eb_lp: tst.w   18(a1)
        ble.s   .eb_ok
        lea     FS2_BOLT_SIZE(a1),a1
        dbf     d3,.eb_lp
        bra.w   .eb_dn

.eb_ok: ; TM-061: pobierz prawdziwy punkt lufy z fs2_ship_guns wg typu statku 28(a4)
        ; (tablica: 6 typow * 4 lufy * 6 B = 24 B na typ; faza 31(a4) wybiera lufe 0..3!)
        movem.l d4-d6/a0,-(sp)
        moveq   #0,d4
        move.b  28(a4),d4
        cmp.w   #5,d4
        ble.s   .eb_tok
        moveq   #5,d4
.eb_tok:mulu.w  #24,d4
        moveq   #0,d5
        move.b  31(a4),d5
        and.w   #3,d5
        mulu.w  #6,d5
        add.w   d5,d4
        lea     fs2_ship_guns,a0
        adda.w  d4,a0
        move.w  (a0)+,d4                ; gun_x (right)
        move.w  (a0)+,d5                ; gun_y (up)
        move.w  (a0)+,d6                ; gun_z (fwd)
        ; Klamra zasiegu dla bezpieczenstwa (duze okrety moga miec gun_z do +-900)
        cmp.w   #600,d6
        ble.s   .eb_gok
        move.w  #600,d6
.eb_gok:cmp.w   #-600,d6
        bge.s   .eb_gok2
        move.w  #-600,d6
.eb_gok2:
        ; TM-091: PELNA rotacja 3x3 punktu lufy (gun_x, gun_y, gun_z) macierza obiektu!
        ; Zero przyblizen i zero laserow wylatujacych z boku / spoza kadluba!
        movem.l d7/a0,-(sp)
        move.w  user_yaw,-(sp)
        move.w  user_pitch,-(sp)
        clr.w   user_yaw
        clr.w   user_pitch
        move.w  18(a4),d0
        move.w  20(a4),d1
        move.w  22(a4),d2
        jsr     build_rot_matrix_3d
        move.w  (sp)+,user_pitch
        move.w  (sp)+,user_yaw

        lea     rot_m00,a0
        ; wx = (gun_x*r00 + gun_y*r01 + gun_z*r02) >> 8
        move.w  d4,d0
        muls.w  (a0),d0
        move.w  d5,d7
        muls.w  2(a0),d7
        add.l   d7,d0
        move.w  d6,d7
        muls.w  4(a0),d7
        add.l   d7,d0
        asr.l   #8,d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   (a4),d0
        move.l  d0,(a1)

        ; wy = (gun_x*r10 + gun_y*r11 + gun_z*r12) >> 8
        move.w  d4,d0
        muls.w  6(a0),d0
        move.w  d5,d7
        muls.w  8(a0),d7
        add.l   d7,d0
        move.w  d6,d7
        muls.w  10(a0),d7
        add.l   d7,d0
        asr.l   #8,d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   4(a4),d0
        move.l  d0,4(a1)

        ; wz = (gun_x*r20 + gun_y*r21 + gun_z*r22) >> 8
        move.w  d4,d0
        muls.w  12(a0),d0
        move.w  d5,d7
        muls.w  14(a0),d7
        add.l   d7,d0
        move.w  d6,d7
        muls.w  16(a0),d7
        add.l   d7,d0
        asr.l   #8,d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   8(a4),d0
        move.l  d0,8(a1)
        movem.l (sp)+,d7/a0
        movem.l (sp)+,d4-d6/a0
        ; TM-098: Znormalizowana, STALA predkosc wylotowa pocisku (ok. 38 jedn./kl.)
        ;         niezalezna od dystansu celu!
        move.l  fs2_ai_tx,d0
        sub.l   (a4),d0
        asr.l   #8,d0
        asr.l   #6,d0                   ; dx (jedn. swiata)
        move.l  fs2_ai_ty,d1
        sub.l   4(a4),d1
        asr.l   #8,d1
        asr.l   #6,d1                   ; dy
        move.l  fs2_ai_tz,d2
        sub.l   8(a4),d2
        asr.l   #8,d2
        asr.l   #6,d2                   ; dz
        movem.w d0-d2,-(sp)
        jsr     a3d_approx_dist3
        move.w  d0,d3                   ; d3 = dist
        movem.w (sp)+,d0-d2
        cmp.w   #16,d3
        bge.s   .eb_dok
        moveq   #16,d3
.eb_dok:
        ; vx = dx * 38 / dist (skala stalej predkosci!)
        ext.l   d0
        muls.w  #38,d0
        divs.w  d3,d0
        move.w  d0,12(a1)
        ext.l   d1
        muls.w  #38,d1
        divs.w  d3,d1
        move.w  d1,14(a1)
        ext.l   d2
        muls.w  #38,d2
        divs.w  d3,d2
        move.w  d2,16(a1)
        move.w  #140,18(a1)
        move.b  29(a4),20(a1)
        ; Rozroznienie broni po typie statku (28(a4)): bombowiec (4) -> rakieta (2),
        ; okret liniowy (2/3/5) -> ciezka plazma (flag 21(a1)=1), mysliwiec -> laser (0)
        clr.b   21(a1)
        move.b  28(a4),d0
        cmp.b   #4,d0
        bne.s   .eb_nrm
        move.b  #2,21(a1)               ; bombowiec: ciezka rakieta/torpeda
        bra.s   .eb_dn
.eb_nrm:cmp.b   #2,d0
        blt.s   .eb_dn
        move.b  #1,21(a1)               ; okret liniowy: ciezka kula plazmy!
.eb_dn: movem.l (sp)+,d0-d3/a1
        rts

fs2_update_and_draw_bolts:
        movem.l d0-d7/a0-a3,-(sp)
        ; Plynne wygaszanie globalnego blysku eksplozji 3D (v2.0.7)
        tst.w   a3d_flash_boost
        ble.s   .fb_ok
        subq.w  #1,a3d_flash_boost
.fb_ok:
        lea     fs2_bolts,a1
        moveq   #FS2_MAX_BOLTS-1,d7

.bl_lp: tst.w   18(a1)
        ble.w   .bl_nx
        subq.w  #1,18(a1)

        ; Jesli rakieta naprowadzana (OWNER == 2), koryguj kurs na namierzony cel + smuga!
        cmp.b   #2,20(a1)
        bne.w   .bl_mv
        ; Krotka ognista smuga czasteczek 3D za rakieta (co 8. klatke, 1 iskra!)
        move.b  vbl_tick+3,d0
        and.b   #7,d0
        bne.s   .no_mtrail
        movem.l d0-d2/d6-d7,-(sp)
        move.l  (a1),d0
        move.l  4(a1),d1
        move.l  8(a1),d2
        moveq   #1,d7
        move.b  #191,d6
        jsr     aura3d_spawn_particles
        movem.l (sp)+,d0-d2/d6-d7
.no_mtrail:
        move.w  #FS2_MAX_SHIPS-1,d0
        sub.w   fs2_locked_idx,d0
        lsl.w   #5,d0
        lea     fs2_ships,a2
        adda.w  d0,a2
        tst.w   24(a2)
        ble.w   .bl_mv
        move.l  (a2),d0
        sub.l   (a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #1,d0
        cmp.w   #112,d0
        ble.s   .mx_hi
        move.w  #112,d0
.mx_hi: cmp.w   #-112,d0
        bge.s   .mx_lo
        move.w  #-112,d0
.mx_lo: move.w  d0,12(a1)

        move.l  4(a2),d0
        sub.l   4(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #1,d0
        cmp.w   #112,d0
        ble.s   .my_hi
        move.w  #112,d0
.my_hi: cmp.w   #-112,d0
        bge.s   .my_lo
        move.w  #-112,d0
.my_lo: move.w  d0,14(a1)

        move.l  8(a2),d0
        sub.l   8(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #1,d0
        cmp.w   #112,d0
        ble.s   .mz_hi
        move.w  #112,d0
.mz_hi: cmp.w   #-112,d0
        bge.s   .mz_lo
        move.w  #-112,d0
.mz_lo: move.w  d0,16(a1)
.bl_mv:
        move.w  12(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        add.l   d0,(a1)
        move.w  14(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        add.l   d0,4(a1)
        move.w  16(a1),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #5,d0
        add.l   d0,8(a1)

        lea     fs2_ships,a2
        moveq   #FS2_MAX_SHIPS-1,d6
.ht_lp: tst.w   24(a2)
        ble.w   .ht_nx
        ; TM-098: pocisk nie przelatuje przez duzy okret liniowy WLASTEJ frakcji!
        ;   (Blokada strzalu przez kadlub Artemis/Commonwealth/Qahtadnan!)
        move.b  20(a1),d0
        cmp.b   29(a2),d0
        bne.s   .ht_chk
        cmp.b   #2,28(a2)
        blt.w   .ht_nx                  ; mysliwce wlasnej druzyny przepuszczaja (avoid FF)
        cmp.w   #120,18(a1)             ; krotka ochrona przy wylocie z wlasnej lufy okretu
        bgt.w   .ht_nx
.ht_chk:

        ; Wektor C - P0 (srodek statku (a2) minus pozycja pocisku (a1))
        move.l  (a2),d0
        sub.l   (a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a2),d1
        sub.l   4(a1),d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a2),d2
        sub.l   8(a1),d2
        asr.l   #8,d2
        asr.l   #6,d2

        ; Wektor ruchu pocisku w tej klatce V = (12(a1), 14(a1), 16(a1)) / 2
        move.w  12(a1),d3
        asr.w   #1,d3
        move.w  14(a1),d4
        asr.w   #1,d4
        move.w  16(a1),d5
        asr.w   #1,d5

        ; Promien sfery kolizji R zalezny od klasy statku 28(a2):
        ; 0,1,4 (mysliwiec/bombowiec) = 260 | 2,5 (korweta/fregata) = 380 | 3,6 (krazownik/stacja) = 620
        move.w  d6,-(sp)
        move.w  #260,d6
        move.w  d0,-(sp)
        move.b  28(a2),d0
        cmp.b   #2,d0
        beq.s   .r_med
        cmp.b   #5,d0
        beq.s   .r_med
        cmp.b   #3,d0
        beq.s   .r_big
        cmp.b   #6,d0
        bne.s   .r_go
.r_big: move.w  #620,d6
        bra.s   .r_go
.r_med: move.w  #380,d6
.r_go:  move.w  (sp)+,d0
        movem.l d7/a1-a2,-(sp)
        bsr.w   fso_fvi_ray_sphere
        movem.l (sp)+,d7/a1-a2
        move.w  (sp)+,d6
        tst.l   d0
        beq.w   .ht_nx

        clr.w   18(a1)
        move.w  #6,hit_marker_timer
        movem.l d0-d2/d6-d7,-(sp)
        move.l  (a1),d0
        move.l  4(a1),d1
        move.l  8(a1),d2
        moveq   #4,d7
        move.b  #191,d6
        jsr     aura3d_spawn_particles
        movem.l (sp)+,d0-d2/d6-d7
        tst.b   fs2_tgt_subsys
        beq.s   .no_subd
        sub.w   #12,24(a2)              ; obrazenia krytyczne wybranego podsystemu!
.no_subd:
        cmp.b   #2,20(a1)
        bne.s   .no_mbm
        move.w  #12,fs2_boom_timer
        move.w  #3,a3d_flash_boost
        move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        jsr     thea1200_trigger_shake
        jsr     fs2_play_boom_sfx
.no_mbm:
        bset    #7,30(a2)
        move.w  #TBL_SUBACH_DMG,d0
        tst.w   fs2_wpn_primary
        beq.s   .chk_ms
        add.w   d0,d0                   ; Prometheus R zadaje 2x wieksze obrazenia!
.chk_ms:cmp.b   #1,21(a1)
        bne.s   .chk_ms2
        moveq   #48,d0                  ; Ciezka salwa plazmy CAPITAL realnie topi kadluby!
        bra.s   .ap_dmg
.chk_ms2:
        cmp.b   #2,20(a1)
        bne.s   .ap_dmg
        moveq   #60,d0                  ; Rakieta MX-50
        tst.w   fs2_wpn_secondary
        beq.s   .ap_dmg
        moveq   #45,d0                  ; Rakieta Hornet (szybka salwa)
.ap_dmg:sub.w   d0,24(a2)
        bgt.w   .bl_nx
        ; Wzmocniona eksplozja + wstrzas kamery + seria odlamkow 3D (v2.0.7)
        move.w  #18,fs2_boom_timer
        move.w  #4,a3d_flash_boost
        cmp.b   #2,28(a2)
        beq.s   .cap_bm
        cmp.b   #3,28(a2)
        beq.s   .cap_bm
        cmp.b   #5,28(a2)
        bne.s   .std_bm
.cap_bm:move.w  #28,fs2_boom_timer
.std_bm:move.l  (a2),fs2_boom_x
        move.l  4(a2),fs2_boom_y
        move.l  8(a2),fs2_boom_z
        movem.l d0-d2/d6-d7,-(sp)
        move.l  (a2),d0
        move.l  4(a2),d1
        move.l  8(a2),d2
        moveq   #22,d7
        move.b  #224,d6
        jsr     aura3d_spawn_particles
        movem.l (sp)+,d0-d2/d6-d7
        jsr     thea1200_trigger_shake
        jsr     fs2_play_boom_sfx
        addq.w  #1,fs2_kills
        move.w  #3,fs2_msg_id
        jsr     fs2_play_voice_kill
        move.w  #140,fs2_msg_timer
        clr.w   24(a2)                  ; najpierw wyzeruj HP celu (nie namierzaj go ponownie!)
        bsr.w   fs2_target_nearest_enemy
        bra.w   .bl_nx

.ht_nx: lea     FS2_SHIP_SIZE(a2),a2
        dbf     d6,.ht_lp
        cmp.b   #1,20(a1)
        bne.w   .proj_bolt

.chk_hit_pl:
        cmp.w   #72,18(a1)
        bgt.w   .proj_bolt              ; ochrona przed samostrzalem przy wylocie z lufy!
        move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        bpl.s   .pxp
        neg.w   d0
.pxp:   cmp.w   #110,d0
        bgt.w   .proj_bolt
        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        bpl.s   .pzp
        neg.w   d2
.pzp:   cmp.w   #110,d2
        bgt.w   .proj_bolt
        clr.w   18(a1)
        ; Wyznacz trafiony kwadrant tarczy (0=Przod, 1=Tyl, 2=Lewa, 3=Prawa) przez rzut wektora pocisku na fvec i rvec!
        movem.l d0-d5/a0,-(sp)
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
        ; Zachowaj wektor trafienia (d0,d1,d2) do obliczenia dot(H,fvec) oraz dot(H,rvec)
        move.w  d0,-(sp)
        move.w  d1,-(sp)
        move.w  d2,-(sp)
        lea     cam_m00,a0
        move.w  12(a0),d3
        move.w  14(a0),d4
        move.w  16(a0),d5
        bsr.w   fso_vm_vec_dot          ; d0.l = dot_F (+ przod, - tyl)
        move.l  d0,a2                   ; a2 = dot_F
        move.w  (sp)+,d2
        move.w  (sp)+,d1
        move.w  (sp)+,d0
        lea     cam_m00,a0
        move.w  (a0),d3
        move.w  2(a0),d4
        move.w  4(a0),d5
        bsr.w   fso_vm_vec_dot          ; d0.l = dot_R (+ prawa, - lewa)

        ; Porownaj |dot_F| vs |dot_R|
        move.l  a2,d3
        bpl.s   .af_ok
        neg.l   d3
.af_ok: move.l  d0,d4
        bpl.s   .ar_ok
        neg.l   d4
.ar_ok: lea     fs2_shd_q0,a0
        cmp.l   d4,d3
        blt.s   .q_side
        ; Przod (Q0) lub Tyl (Q1)
        move.l  a2,d3
        bpl.s   .q_frt
        addq.l  #1,a0                   ; Q1 = Tyl
        bra.s   .q_frt
.q_side:
        ; Lewa (Q2) lub Prawa (Q3)
        addq.l  #2,a0                   ; Q2 = Lewa
        tst.l   d0
        bmi.s   .q_frt
        addq.l  #1,a0                   ; Q3 = Prawa
.q_frt: tst.b   (a0)
        beq.s   .q_bleed
        subq.b  #2,(a0)
        bcc.s   .q_ok
        clr.b   (a0)
.q_ok:  movem.l (sp)+,d0-d5/a0
        subq.w  #2,player_shield
        bpl.w   .bl_nx
        clr.w   player_shield
        bra.w   .bl_nx
.q_bleed:
        movem.l (sp)+,d0-d5/a0
        subq.w  #2,player_hull
        cmp.w   #35,player_hull
        bgt.s   .bh_ok
        tst.b   fs2_betty_hull_warned
        bne.s   .bh_ok
        move.b  #1,fs2_betty_hull_warned
        jsr     fs2_play_betty_hull
.bh_ok:
        bpl.w   .bl_nx
        ; TM-053: koniec niesmiertelnosci gracza -> prawdziwy ekran porazki fs2_check_defeat!
        clr.w   player_hull
        bra.w   .bl_nx

.proj_bolt:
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
        bsr.w   .to_cam_3d
        cmp.w   #280,d5
        ble.w   .bl_nx
        move.w  d5,d6
        add.w   d6,d6
        move.w  d3,d0
        bpl.s   .hxp
        neg.w   d0
.hxp:   cmp.w   d6,d0
        bge.w   .bl_nx
        move.w  d4,d0
        bpl.s   .hyp
        neg.w   d0
.hyp:   cmp.w   d6,d0
        bge.w   .bl_nx
        move.w  d3,fs2_cam_x1
        move.w  d4,fs2_cam_y1
        move.w  d5,fs2_cam_z1

        move.w  12(a1),d6
        move.w  14(a1),d3
        move.w  16(a1),d4
        cmp.b   #2,20(a1)
        beq.s   .t_len
        tst.b   fs2_chase_cam           ; TM-059: w TPP krotszy ogon smugi (zero wejscia w kadlub!)
        bne.s   .t_len
        asl.w   #1,d6
        asl.w   #1,d3
        asl.w   #1,d4
.t_len: move.l  (a1),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        sub.w   d6,d0

        move.l  4(a1),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        sub.w   d3,d1

        move.l  8(a1),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2
        sub.w   d4,d2
        bsr.w   .to_cam_3d

        cmp.w   #280,d5
        ble.w   .bl_nx
        move.w  d5,d6
        add.w   d6,d6
        move.w  d3,d0
        bpl.s   .txp
        neg.w   d0
.txp:   cmp.w   d6,d0
        bge.w   .bl_nx
        move.w  d4,d0
        bpl.s   .typ
        neg.w   d0
.typ:   cmp.w   d6,d0
        bge.w   .bl_nx

        ext.l   d5
        ext.l   d3
        asl.l   #8,d3
        asl.l   #1,d3
        divs.l  d5,d3
        add.w   #320,d3
        ext.l   d4
        asl.l   #8,d4
        asl.l   #1,d4
        divs.l  d5,d4
        neg.w   d4
        add.w   #240,d4
        bsr.w   .chk_scr_ok
        tst.w   d5
        bmi.w   .bl_nx
        move.w  d3,fs2_bx2
        move.w  d4,fs2_by2

        move.w  fs2_cam_z1,d5
        ext.l   d5
        move.w  fs2_cam_x1,d3
        ext.l   d3
        asl.l   #8,d3
        asl.l   #1,d3
        divs.l  d5,d3
        add.w   #320,d3
        move.w  fs2_cam_y1,d4
        ext.l   d4
        asl.l   #8,d4
        asl.l   #1,d4
        divs.l  d5,d4
        neg.w   d4
        add.w   #240,d4
        bsr.w   .chk_scr_ok
        tst.w   d5
        bmi.w   .bl_nx
        move.w  d3,fs2_bx1
        move.w  d4,fs2_by1

        ; Rysuj ciagla, lita wiazke plazmowa (algorytm Bresenhama - zero przerw i kropek!)
        lea     chunky_buf,a0
        move.b  #154,d2                 ; Cyjanowy laser SOLARIS
        tst.b   20(a1)
        beq.s   .sc_ok
        move.b  #188,d2                 ; Karmazynowy laser QAHTADNAN
        cmp.b   #2,20(a1)
        bne.s   .sc_ok
        move.b  #190,d2                 ; Ognista rakieta MX-50

.sc_ok: tst.b   20(a1)
        beq.s   .sc_go                  ; wlasne lasery gracza moga wychodzic w strone celownika
        move.w  fs2_bx1,d0
        sub.w   #320,d0
        bpl.s   .c1x
        neg.w   d0
.c1x:   cmp.w   #28,d0
        bge.s   .c2_chk
        move.w  fs2_by1,d0
        sub.w   #240,d0
        bpl.s   .c1y
        neg.w   d0
.c1y:   cmp.w   #28,d0
        blt.w   .bl_nx
.c2_chk:move.w  fs2_bx2,d0
        sub.w   #320,d0
        bpl.s   .c2x
        neg.w   d0
.c2x:   cmp.w   #28,d0
        bge.s   .sc_go
        move.w  fs2_by2,d0
        sub.w   #240,d0
        bpl.s   .c2y
        neg.w   d0
.c2y:   cmp.w   #28,d0
        blt.w   .bl_nx
.sc_go: move.w  d7,-(sp)
        move.w  fs2_bx1,d0              ; x0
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
        move.w  #640,d6                 ; sy = +320 bajtow
        sub.w   d1,d4                   ; d4 = y1 - y0
        bge.s   .dy_ok
        neg.w   d4
        move.w  #-640,d6                ; sy = -320 bajtow
.dy_ok: neg.w   d4                      ; d4 = -abs(dy)

        ; Oblicz startowy offset w chunky_buf: a2 = a0 + y0*320 + x0
        mulu.w  #640,d1
        add.w   d0,d1
        lea     (a0,d1.l),a2

        ; Licznik krokow max(dx, -dy) ograniczony do 180 px (bezpieczenstwo)
        move.w  d3,d7
        move.w  d4,d0
        neg.w   d0
        cmp.w   d0,d7
        bge.s   .cnt_ok
        move.w  d0,d7
.cnt_ok:cmp.w   #480,d7
        ble.s   .cnt_c
        move.w  #480,d7
.cnt_c: move.w  d3,d0
        add.w   d4,d0                   ; err = dx + (-dy)

        ; Wiazka / pocisk: bezpieczne granice Y okna 3D (a3d_clip_ymin+3 .. a3d_clip_ymax-3)
        movem.l a3-a4,-(sp)
        moveq   #0,d1
        move.w  a3d_clip_ymin,d1
        addq.w  #3,d1
        mulu.w  #640,d1
        lea     (a0,d1.l),a3            ; min bezpieczny adres dla -1920(a2)
        moveq   #0,d1
        move.w  a3d_clip_ymax,d1
        subq.w  #3,d1
        mulu.w  #640,d1
        lea     (a0,d1.l),a4            ; max bezpieczny adres dla +1920(a2)

        cmp.b   #1,21(a1)
        bne.w   .br_nrm
.br_cap:
        ; Potezna, swiecaca smuga plazmowa okretu liniowego (7px) — przycieta do okna 3D!
        cmpa.l  a3,a2
        blo.w   .bc_st
        cmpa.l  a4,a2
        bhi.w   .bc_st
        move.b  #190,-1920(a2)
        move.b  #25,-1281(a2)
        move.b  #25,-1280(a2)
        move.b  #25,-1279(a2)
        move.b  #25,-642(a2)
        move.b  #25,-641(a2)
        move.b  #255,-640(a2)
        move.b  #25,-639(a2)
        move.b  #25,-638(a2)
        move.b  #190,-3(a2)
        move.b  #25,-2(a2)
        move.b  #255,-1(a2)
        move.b  #255,(a2)
        move.b  #255,1(a2)
        move.b  #25,2(a2)
        move.b  #190,3(a2)
        move.b  #25,638(a2)
        move.b  #25,639(a2)
        move.b  #255,640(a2)
        move.b  #25,641(a2)
        move.b  #25,642(a2)
        move.b  #25,1279(a2)
        move.b  #25,1280(a2)
        move.b  #25,1281(a2)
        move.b  #190,1920(a2)
.bc_st: move.w  d0,d1
        add.w   d1,d1
        cmp.w   d4,d1
        blt.s   .bc_y
        add.w   d4,d0
        adda.w  d5,a2
.bc_y:  cmp.w   d3,d1
        bgt.s   .bc_nx
        add.w   d3,d0
        adda.w  d6,a2
.bc_nx: dbf     d7,.br_cap
        movem.l (sp)+,a3-a4
        move.w  (sp)+,d7
        bra.w   .bl_nx
.br_nrm:
.br_lp: cmpa.l  a3,a2
        blo.s   .br_st
        cmpa.l  a4,a2
        bhi.s   .br_st
        move.b  d2,-1(a2)
        move.b  #255,(a2)
        move.b  d2,1(a2)
        move.b  d2,-640(a2)
        move.b  #255,640(a2)
        move.b  d2,641(a2)
        move.b  d2,-641(a2)
        move.b  d2,642(a2)
        cmp.b   #2,20(a1)
        beq.s   .br_msl
        cmp.b   #2,21(a1)
        bne.s   .br_st
.br_msl:move.b  #190,-2(a2)             ; gruba ognista smuga rakiety/torpedy
        move.b  #25,-1(a2)
        move.b  #255,2(a2)
        move.b  #190,3(a2)
        move.b  #25,-640(a2)
        move.b  #25,640(a2)
        move.b  #190,-1280(a2)
        move.b  #190,1280(a2)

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
        movem.l (sp)+,a3-a4
        move.w  (sp)+,d7
        bra.w   .bl_nx

.to_cam_3d:
        lea     cam_m00,a2
        move.w  d0,d3
        muls.w  (a2),d3
        move.w  d1,d4
        muls.w  2(a2),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a2),d4
        add.l   d4,d3
        asr.l   #8,d3                   ; rx

        move.w  d0,d4
        muls.w  6(a2),d4
        move.w  d1,d5
        muls.w  8(a2),d5
        add.l   d5,d4
        move.w  d2,d5
        muls.w  10(a2),d5
        add.l   d5,d4
        asr.l   #8,d4                   ; ry

        muls.w  12(a2),d0
        muls.w  14(a2),d1
        add.l   d1,d0
        muls.w  16(a2),d2
        add.l   d2,d0
        asr.l   #8,d0
        move.w  d0,d5                   ; rz
        rts

; TM-095: Culling laserow poza ekranem (zamiast przyklejania do krawedzi!)
; Wyjscie: d5.w = 0 (widoczny) lub -1 (poza ekranem -> pomin!)
.chk_scr_ok:
        cmp.w   #16,d3
        blt.s   .cs_out
        cmp.w   #623,d3
        bgt.s   .cs_out
        cmp.w   #12,d4
        blt.s   .cs_out
        cmp.w   #468,d4
        bgt.s   .cs_out
        moveq   #0,d5
        rts
.cs_out:
        moveq   #-1,d5
        rts

.bl_nx: lea     FS2_BOLT_SIZE(a1),a1
        dbf     d7,.bl_lp
        movem.l (sp)+,d0-d7/a0-a3
        rts

