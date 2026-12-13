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
        bne.s   .k_tgt_e
        move.b  #75,ship_throttle
        bra.w   .kbd_done
.k_tgt_e:cmp.b  #$12,d0                 ; E = namierz najblizszego wroga
        bne.s   .k_tgt_t
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.w   .kbd_done
.k_tgt_t:cmp.b  #$14,d0                 ; T = przelacz na kolejnego wroga
        bne.s   .k_shq
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_cycle_next_enemy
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
        move.w  #320,mouse_x
        move.w  #240,mouse_y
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
.k_ets4:cmp.b   #$51,d0         ; F2 = przelacz kamere Kokpit / Widok zewnetrzny 3D (Chase Cam)
        beq.s   .tgl_cam
        cmp.b   #$04,d0
        bne.s   .kbd_done
        move.b  #1,ets_gun
        move.b  #1,ets_shd
        move.b  #1,ets_eng
        bra.s   .kbd_done
.tgl_cam:
        move.b  #$ff,kbd_held_raw
        eor.b   #1,fs2_chase_cam
.kbd_done:

        ; 2. Bezposrednie sterowanie mysza 1:1 (wyważona czulosc)
        move.w  mouse_dx,d0
        beq.s   .no_mdx
        cmp.w   #28,d0
        ble.s   .mx_hi
        moveq   #18,d0
.mx_hi: cmp.w   #-28,d0
        bge.s   .mx_lo
        moveq   #-18,d0
.mx_lo: add.w   d0,cam_yaw_10
        move.w  d0,ship_bank
        bra.s   .chk_mdy
.no_mdx:tst.w   ship_bank
        beq.s   .chk_mdy
        blt.s   .bk_inc
        subq.w  #1,ship_bank
        bra.s   .chk_mdy
.bk_inc:addq.w  #1,ship_bank

.chk_mdy:
        move.w  mouse_dy,d0
        beq.s   .chk_pad
        cmp.w   #24,d0
        ble.s   .my_hi
        moveq   #16,d0
.my_hi: cmp.w   #-24,d0
        bge.s   .my_lo
        moveq   #-16,d0
.my_lo: sub.w   d0,cam_pitch_10

.chk_pad:
        move.w  joy_dx(pc),d0
        beq.s   .no_jx
        asl.w   #3,d0
        add.w   d0,cam_yaw_10
        asr.w   #3,d0
        move.w  d0,ship_bank
.no_jx: move.w  joy_dy(pc),d0
        beq.s   .chk_arr
        asl.w   #3,d0
        sub.w   d0,cam_pitch_10

.chk_arr:
        move.b  kbd_held_raw(pc),d0
        cmp.b   #$4f,d0                 ; Strzalka Lewo
        bne.s   .ar_r
        sub.w   #24,cam_yaw_10
        move.w  #-22,ship_bank
.ar_r:  cmp.b   #$4e,d0                 ; Strzalka Prawo
        bne.s   .ar_u
        add.w   #24,cam_yaw_10
        move.w  #22,ship_bank
.ar_u:  cmp.b   #$4c,d0                 ; Strzalka Gora
        bne.s   .ar_d
        add.w   #24,cam_pitch_10
.ar_d:  cmp.b   #$4d,d0                 ; Strzalka Dol
        bne.s   .skip_ctrl
        sub.w   #24,cam_pitch_10

.skip_ctrl:
        tst.w   ship_bank
        beq.s   .bk_0
        bgt.s   .bk_p
        addq.w  #1,ship_bank
        bra.s   .bk_0
.bk_p:  subq.w  #1,ship_bank
.bk_0:  clr.w   mouse_dx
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
        ; Pobierz wektor FORWARD (m20, m21, m22) z macierzy kamery
        lea     cam_m00,a0
        move.w  12(a0),d1       ; fvec.x
        move.w  14(a0),d4       ; fvec.y
        move.w  16(a0),d2       ; fvec.z

        moveq   #0,d3
        move.b  ship_throttle(pc),d3
        lsr.w   #3,d3
        tst.b   boost_held
        beq.s   .sp_ok
        add.w   #10,d3
.sp_ok: move.w  d3,ship_speed_val

        ; Predkosc zadana v_des = fvec * speed_val << 7
        muls.w  d3,d1
        muls.w  d3,d4
        muls.w  d3,d2
        asl.l   #7,d1
        asl.l   #7,d4
        asl.l   #7,d2

        ; Bezwladnosc 6DoF (fs2_open physics_apply_physics): v += (v_des - v) / 4
        move.l  ship_vx(pc),d0
        sub.l   d0,d1
        asr.l   #2,d1
        add.l   d1,d0
        move.l  d0,ship_vx
        add.l   d0,cam_x

        move.l  ship_vy(pc),d0
        sub.l   d0,d4
        asr.l   #2,d4
        add.l   d4,d0
        move.l  d0,ship_vy
        add.l   d0,cam_y

        move.l  ship_vz(pc),d0
        sub.l   d0,d2
        asr.l   #2,d2
        add.l   d2,d0
        move.l  d0,ship_vz
        add.l   d0,cam_z

.fl_dn: movem.l (sp)+,d0-d5/a0
        rts

ship_vx: dc.l 0
ship_vy: dc.l 0
ship_vz: dc.l 0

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

        section rom_p,data_p
fs2_chase_cam: dc.b 0,0
        section code,code
