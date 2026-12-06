        section code,code
; ============================================================================
; FREESPACE 2 (THEA1200) - STEROWANIE LOTEM, PRZEPUSTNICA I SYSTEMEM ETS
; ============================================================================
fs2_flight_update_360:
        movem.l d0-d5/a0,-(sp)
        tst.b   cine_active
        bne.w   .skip_ctrl

        ; 1. Odczyt klawiatury z kbd_held_raw (aktualizowanego przez fs2_input.i)
        move.b  kbd_held_raw(pc),d0
        cmp.b   #$ff,d0
        beq.w   .kbd_done

        ; Przepustnica: Backspace ($41)=0%, \ ($0d)=100%, Q ($10)=++, A ($20)=--
        cmp.b   #$41,d0
        bne.s   .k_100
        clr.b   ship_throttle
        bra.w   .kbd_done
.k_100: cmp.b   #$0d,d0
        bne.s   .k_up
        move.b  #100,ship_throttle
        bra.w   .kbd_done
.k_up:  cmp.b   #$10,d0
        bne.s   .k_dn
        cmp.b   #100,ship_throttle
        bge.w   .kbd_done
        addq.b  #2,ship_throttle
        bra.w   .kbd_done
.k_dn:  cmp.b   #$20,d0
        bne.s   .k_mts
        tst.b   ship_throttle
        beq.w   .kbd_done
        subq.b  #2,ship_throttle
        bra.w   .kbd_done
.k_mts: cmp.b   #$23,d0                 ; F = Match Target Speed (75% optymalny ciag bojowy)
        bne.s   .k_shq
        move.b  #75,ship_throttle
        bra.w   .kbd_done
.k_shq: cmp.b   #$13,d0                 ; R = Equalize Shields (wyrownanie 4 kwadrantow tarczy)
        bne.s   .k_sub
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_equalize_shields
        bra.w   .kbd_done
.k_sub: cmp.b   #$21,d0                 ; S = Subsystem Targeting (Kadlub -> Silniki -> Wiezyczki -> Gen Tarcz)
        bne.s   .k_wng
        move.b  #$ff,kbd_held_raw
        addq.b  #1,fs2_tgt_subsys
        and.b   #3,fs2_tgt_subsys
        bra.w   .kbd_done
.k_wng: cmp.b   #$34,d0                 ; V = Wingman Comms (Rozkazy dla eskadry Alpha)
        bne.s   .k_ctr
        move.b  #$ff,kbd_held_raw
        addq.b  #1,fs2_wing_order
        cmp.b   #3,fs2_wing_order
        blt.s   .wo_ok
        clr.b   fs2_wing_order
.wo_ok: jsr     fs2_play_voice_engage
        bra.w   .kbd_done
.k_ctr: cmp.b   #$33,d0                 ; C = centrowanie drazka
        bne.s   .k_ets1
        move.w  #160,mouse_x
        move.w  #116,mouse_y
        bra.w   .kbd_done

        ; ETS: 1 ($01)=Bron, 2 ($02)=Tarcze, 3 ($03)=Silniki, 4 ($04)=Reset
.k_ets1:cmp.b   #$01,d0
        bne.s   .k_ets2
        move.b  #2,ets_gun
        move.b  #1,ets_shd
        move.b  #1,ets_eng
        bra.w   .kbd_done
.k_ets2:cmp.b   #$02,d0
        bne.s   .k_ets3
        move.b  #1,ets_gun
        move.b  #2,ets_shd
        move.b  #1,ets_eng
        bra.w   .kbd_done
.k_ets3:cmp.b   #$03,d0
        bne.s   .k_ets4
        move.b  #1,ets_gun
        move.b  #1,ets_shd
        move.b  #2,ets_eng
        bra.w   .kbd_done
.k_ets4:cmp.b   #$04,d0
        bne.s   .kbd_done
        move.b  #1,ets_gun
        move.b  #1,ets_shd
        move.b  #1,ets_eng
.kbd_done:

        ; 2. Plynny, samocentrujacy drazek myszy (kompensacja 100% skoku z thea1200_hw.i -> 1/4 czulosci)
        move.w  mouse_dx(pc),d0
        beq.s   .spring_x
        sub.w   d0,mouse_x
        asr.w   #2,d0
        add.w   mouse_x(pc),d0
        cmp.w   #124,d0
        bge.s   .mx1
        move.w  #124,d0
.mx1:   cmp.w   #196,d0
        ble.s   .mx2
        move.w  #196,d0
.mx2:   move.w  d0,mouse_x
        bra.s   .do_stick_y
.spring_x:
        move.w  mouse_x(pc),d0
        cmp.w   #160,d0
        beq.s   .do_stick_y
        blt.s   .sp_x_inc
        subq.w  #2,d0
        cmp.w   #160,d0
        bge.s   .sp_x_ok
        move.w  #160,d0
        bra.s   .sp_x_ok
.sp_x_inc:
        addq.w  #2,d0
        cmp.w   #160,d0
        ble.s   .sp_x_ok
        move.w  #160,d0
.sp_x_ok:
        move.w  d0,mouse_x

.do_stick_y:
        move.w  mouse_dy(pc),d0
        beq.s   .spring_y
        sub.w   d0,mouse_y
        asr.w   #2,d0
        add.w   mouse_y(pc),d0
        cmp.w   #80,d0
        bge.s   .my1
        move.w  #80,d0
.my1:   cmp.w   #152,d0
        ble.s   .my2
        move.w  #152,d0
.my2:   move.w  d0,mouse_y
        bra.s   .calc_ang
.spring_y:
        move.w  mouse_y(pc),d0
        cmp.w   #116,d0
        beq.s   .calc_ang
        blt.s   .sp_y_inc
        subq.w  #2,d0
        cmp.w   #116,d0
        bge.s   .sp_y_ok
        move.w  #116,d0
        bra.s   .sp_y_ok
.sp_y_inc:
        addq.w  #2,d0
        cmp.w   #116,d0
        ble.s   .sp_y_ok
        move.w  #116,d0
.sp_y_ok:
        move.w  d0,mouse_y

.calc_ang:

        move.w  mouse_x(pc),d0
        sub.w   #160,d0
        move.w  d0,d1
        bpl.s   .ax_p
        neg.w   d1
.ax_p:  cmp.w   #8,d1
        ble.s   .no_yaw
        asr.w   #2,d0                   ; plynna predkosc katowa 10-bit (2x szybszy zwrot 360 st.)
        add.w   d0,cam_yaw_10
        ; Plynne dążenie przechyłu ship_bank do docelowego kąta (bez skakania 0<->8!)
        asl.w   #1,d0
        cmp.w   ship_bank(pc),d0
        beq.s   .do_pt
        blt.s   .bk_dec
        addq.w  #1,ship_bank
        bra.s   .do_pt
.bk_dec:subq.w  #1,ship_bank
        bra.s   .do_pt
.no_yaw:clr.w   yaw_acc
        tst.w   ship_bank
        beq.s   .do_pt
        blt.s   .bk_inc
        subq.w  #1,ship_bank
        bra.s   .do_pt
.bk_inc:addq.w  #1,ship_bank

.do_pt: move.w  mouse_y(pc),d0
        sub.w   #116,d0
        move.w  d0,d1
        bpl.s   .ay_p
        neg.w   d1
.ay_p:  cmp.w   #8,d1
        ble.s   .no_pt
        asr.w   #2,d0
        sub.w   d0,cam_pitch_10
        bra.s   .skip_ctrl
.no_pt: clr.w   pitch_acc

.skip_ctrl:
        clr.w   mouse_dx
        clr.w   mouse_dy

        move.w  cam_yaw_10(pc),d0
        and.w   #$3ff,d0
        move.w  d0,cam_yaw_10
        lsr.w   #2,d0
        move.w  d0,user_yaw
        move.w  d0,cam_yaw

        move.w  cam_pitch_10(pc),d0
        and.w   #$3ff,d0
        move.w  d0,cam_pitch_10
        lsr.w   #2,d0
        move.w  d0,user_pitch
        move.w  d0,cam_pitch

        ; 3. Afterburner (Tab $42 lub PPM)
        clr.b   boost_held
        cmp.b   #$42,kbd_held_raw
        beq.s   .try_ab
        btst    #2,$dff016
        bne.s   .ab_regen
.try_ab:cmp.w   #4,eng_energy
        ble.s   .ab_regen
        tst.b   boost_held
        bne.s   .ab_on
        jsr     fs2_play_msl_sfx
.ab_on: move.b  #1,boost_held
        subq.w  #1,eng_energy
        bra.s   .ets_regen
.ab_regen:
        moveq   #0,d0
        move.b  ets_eng(pc),d0
        add.w   d0,eng_energy
        cmp.w   #100,eng_energy
        ble.s   .ets_regen
        move.w  #100,eng_energy

.ets_regen:
        moveq   #0,d0
        move.b  ets_gun(pc),d0
        add.w   d0,weapon_energy
        cmp.w   #100,weapon_energy
        ble.s   .shd_rg
        move.w  #100,weapon_energy
.shd_rg:moveq   #0,d0
        move.b  ets_shd(pc),d0
        add.w   d0,player_shield
        cmp.w   #100,player_shield
        ble.s   .calc_vec
        move.w  #100,player_shield

.calc_vec:
        lea     sin_tab,a0
        move.w  cam_pitch(pc),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d4
        neg.w   d4
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d5

        move.w  cam_yaw(pc),d0
        add.w   d0,d0
        move.w  (a0,d0.w),d1
        add.w   #128,d0
        and.w   #510,d0
        move.w  (a0,d0.w),d2

        muls.w  d5,d1
        asr.l   #8,d1
        muls.w  d5,d2
        asr.l   #8,d2

        moveq   #0,d3
        move.b  ship_throttle(pc),d3
        lsr.w   #3,d3
        tst.b   boost_held
        beq.s   .sp_ok
        addq.w  #8,d3
.sp_ok: move.w  d3,ship_speed_val
        beq.s   .fl_dn

        muls.w  d3,d1
        muls.w  d3,d4
        muls.w  d3,d2
        asl.l   #7,d1
        asl.l   #7,d4
        asl.l   #7,d2
        add.l   d1,cam_x
        add.l   d4,cam_y
        add.l   d2,cam_z

.fl_dn: movem.l (sp)+,d0-d5/a0
        rts

        even
cam_x:              dc.l 0
cam_y:              dc.l 0
cam_z:              dc.l 0
cam_pitch:          dc.w 0
ship_bank:          dc.w 0
ship_speed_val:     dc.w 0
yaw_acc:            dc.w 0
pitch_acc:          dc.w 0
eng_energy:         dc.w 100
ets_gun:            dc.b 1
ets_shd:            dc.b 1
ets_eng:            dc.b 1
fs2_target_speed:   dc.b 40

cam_yaw_10:         dc.w 0
cam_pitch_10:       dc.w 0


; ============================================================================
; 4-KWADRANTOWE TARCZE KIERUNKOWE FREESPACE 2 (PRZOD, TYL, LEWA, PRAWA)
; ============================================================================
fs2_equalize_shields:
        movem.l d0-d1,-(sp)
        moveq   #0,d0
        move.b  fs2_shd_q0,d0
        moveq   #0,d1
        move.b  fs2_shd_q1,d1
        add.w   d1,d0
        move.b  fs2_shd_q2,d1
        add.w   d1,d0
        move.b  fs2_shd_q3,d1
        add.w   d1,d0
        lsr.w   #2,d0                   ; srednia na kwadrant (0..25)
        move.b  d0,fs2_shd_q0
        move.b  d0,fs2_shd_q1
        move.b  d0,fs2_shd_q2
        move.b  d0,fs2_shd_q3
        movem.l (sp)+,d0-d1
        rts

fs2_shd_q0:     dc.b 25                 ; Przod (0..25)
fs2_shd_q1:     dc.b 25                 ; Tyl (0..25)
fs2_shd_q2:     dc.b 25                 ; Lewa (0..25)
fs2_shd_q3:     dc.b 25                 ; Prawa (0..25)
fs2_tgt_subsys: dc.b 0                  ; 0=Kadlub, 1=Silniki, 2=Wiezyczki, 3=Gen Tarcz
fs2_wing_order: dc.b 0                  ; 0=Atakuj moj cel, 1=Oslaniaj mnie, 2=Niszcz bombowce
        even
