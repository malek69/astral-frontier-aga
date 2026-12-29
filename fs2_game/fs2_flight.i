        section code,code
fs2_flight_init_6dof:
        move.b  #4,ets_gun
        move.b  #4,ets_shd
        move.b  #4,ets_eng
        move.b  #25,fs2_shd_q0
        move.b  #25,fs2_shd_q1
        move.b  #25,fs2_shd_q2
        move.b  #25,fs2_shd_q3
        lea     cam_m00,a0
        move.w  #256,(a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        move.w  #256,(a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        clr.w   (a0)+
        move.w  #256,(a0)+
        clr.w   ship_roll_rate
        clr.b   ab_was_held
        rts

fs2_flight_update_360:
        movem.l d0-d7/a0-a2,-(sp)
        tst.b   cine_active
        bne.w   .skip_ctrl

        move.b  kbd_latched_raw,d0
        cmp.b   #$51,d0                 ; F2 (zatrzask) -> przelacz FPP / TPP!
        beq.s   .tgl_cam_lat
        cmp.b   #$52,d0                 ; F3 (zatrzask) -> przelacz FPP / TPP!
        beq.s   .tgl_cam_lat
        bra.s   .chk_held
.tgl_cam_lat:
        move.b  #$ff,kbd_latched_raw
        move.b  #$ff,kbd_held_raw
        eor.b   #1,fs2_chase_cam
        jsr     fs2_play_radio_sfx
        bra.w   .kbd_done
.chk_held:
        move.b  kbd_held_raw,d0
        cmp.b   #$ff,d0
        beq.w   .kbd_done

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
.k_mts: cmp.b   #$23,d0
        bne.s   .k_tgt_e
        move.b  #75,ship_throttle
        bra.w   .kbd_done
.k_tgt_e:cmp.b   #$12,d0
        bne.s   .k_tgt_t
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_target_nearest_enemy
        bra.w   .kbd_done
.k_tgt_t:cmp.b   #$14,d0
        bne.s   .k_shq
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_cycle_next_enemy
        bra.w   .kbd_done
.k_shq: cmp.b   #$13,d0
        bne.s   .k_sub
        move.b  #$ff,kbd_held_raw
        bsr.w   fs2_equalize_shields
        bra.w   .kbd_done
.k_sub: cmp.b   #$21,d0
        bne.s   .k_wng
        move.b  #$ff,kbd_held_raw
        addq.b  #1,fs2_tgt_subsys
        and.b   #3,fs2_tgt_subsys
        bra.w   .kbd_done
.k_wng: cmp.b   #$34,d0
        bne.s   .k_ctr
        move.b  #$ff,kbd_held_raw
        addq.b  #1,fs2_wing_order
        cmp.b   #3,fs2_wing_order
        blt.s   .wo_ok
        clr.b   fs2_wing_order
.wo_ok: move.b  fs2_wing_order,d0
        beq.s   .wo_s0
        cmp.b   #1,d0
        beq.s   .wo_s1
        jsr     fs2_play_radio_sfx
        bra.w   .kbd_done
.wo_s1: jsr     fs2_play_betty_comms
        bra.w   .kbd_done
.wo_s0: jsr     fs2_play_voice_engage
        bra.w   .kbd_done
.k_ctr: cmp.b   #$33,d0
        bne.s   .k_ets1
        move.w  #320,mouse_x
        move.w  #240,mouse_y
        bsr.w   fs2_flight_init_6dof
        bra.w   .kbd_done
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
.k_ets4:cmp.b   #$51,d0
        beq.s   .tgl_cam
        cmp.b   #$04,d0
        bne.s   .chk_f10
        move.b  #1,ets_gun
        move.b  #1,ets_shd
        move.b  #1,ets_eng
        bra.s   .kbd_done
.tgl_cam:
        move.b  #$ff,kbd_held_raw
        eor.b   #1,fs2_chase_cam
        bra.s   .kbd_done
.chk_f10:
        cmp.b   #$59,d0
        bne.s   .kbd_done
        move.b  #$ff,kbd_held_raw
        eor.b   #1,fs2_tech_demo
        clr.w   fs2_td_timer
        clr.w   fs2_chase_roll
        clr.b   fs2_chase_cam
.kbd_done:
        ; Obsluga przyciskow pada THEA1200 / CD32 (zbocza i hamulec)
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_YELLOW,d0        ; Y (Yellow) -> przelacz kamere FPP / TPP
        beq.s   .pad_n_y
        eor.b   #1,fs2_chase_cam
        jsr     fs2_play_radio_sfx
.pad_n_y:
        btst    #CD32B_GREEN,d0         ; X (Green) -> nastepny cel wroga
        beq.s   .pad_n_x
        bsr.w   fs2_cycle_next_enemy
.pad_n_x:
        btst    #CD32B_PLAY,d0          ; Play / Guide -> wyrownaj tarcze
        beq.s   .pad_n_p
        bsr.w   fs2_equalize_shields
        jsr     fs2_play_radio_sfx
.pad_n_p:
        move.l  cd32_pad_buttons,d0
        ; Kombinacja L1 + R1 (dla pada THEA1200 bez przycisku Play) -> wyrownaj tarcze
        btst    #CD32B_REVERSE,d0
        beq.s   .pad_no_lr
        btst    #CD32B_FORWARD,d0
        beq.s   .pad_no_lr
        move.l  cd32_pad_pressed,d1
        btst    #CD32B_REVERSE,d1
        bne.s   .pad_eq_lr
        btst    #CD32B_FORWARD,d1
        beq.s   .pad_n_r1
.pad_eq_lr:
        bsr.w   fs2_equalize_shields
        jsr     fs2_play_radio_sfx
        bra.s   .pad_n_r1
.pad_no_lr:
        btst    #CD32B_REVERSE,d0       ; L1 (Reverse/RWD) -> hamulec / zmniejsz ciag
        beq.s   .pad_n_l1
        tst.b   ship_throttle
        beq.s   .pad_n_l1
        subq.b  #2,ship_throttle
        bcc.s   .pad_n_l1
        clr.b   ship_throttle
.pad_n_l1:
        btst    #CD32B_FORWARD,d0       ; R1 (Forward/FFW) -> zwieksz ciag (+ dopalacz nizej)
        beq.s   .pad_n_r1
        cmp.b   #100,ship_throttle
        bge.s   .pad_n_r1
        addq.b  #2,ship_throttle
.pad_n_r1:

        moveq   #0,d5
        moveq   #0,d6
        moveq   #0,d7

        move.w  mouse_dx,d0
        beq.s   .chk_mdy
        cmp.w   #28,d0
        ble.s   .mx_hi
        moveq   #28,d0
.mx_hi: cmp.w   #-28,d0
        bge.s   .mx_lo
        moveq   #-28,d0
.mx_lo: move.w  d0,d5
        neg.w   d5
        asl.w   #1,d5
        move.w  d0,d7
        neg.w   d7

.chk_mdy:
        move.w  mouse_dy,d0
        beq.s   .chk_pad
        cmp.w   #24,d0
        ble.s   .my_hi
        moveq   #24,d0
.my_hi: cmp.w   #-24,d0
        bge.s   .my_lo
        moveq   #-24,d0
.my_lo: move.w  d0,d6
        asl.w   #1,d6

.chk_pad:
        move.w  joy_dx,d0
        beq.s   .no_jx
        asl.w   #3,d0
        sub.w   d0,d5
        sub.w   d0,d7
.no_jx: move.w  joy_dy,d0
        beq.s   .chk_arr
        asl.w   #3,d0
        add.w   d0,d6

.chk_arr:
        move.b  kbd_held_raw,d0
        cmp.b   #$4f,d0
        bne.s   .ar_r
        add.w   #14,d5
        add.w   #10,d7
.ar_r:  cmp.b   #$4e,d0
        bne.s   .ar_u
        sub.w   #14,d5
        sub.w   #10,d7
.ar_u:  cmp.b   #$4c,d0
        bne.s   .ar_d
        sub.w   #14,d6
.ar_d:  cmp.b   #$4d,d0
        bne.s   .ar_rl
        add.w   #14,d6
.ar_rl: cmp.b   #$31,d0
        bne.s   .ar_rr
        sub.w   #18,d7
.ar_rr: cmp.b   #$32,d0
        bne.s   .ar_end
        add.w   #18,d7
.ar_end:

        tst.b   fs2_tech_demo
        beq.w   .skip_ctrl
        move.b  kbd_held_raw,d0
        cmp.b   #$ff,d0
        beq.s   .td_run
        cmp.b   #$59,d0                 ; F10
        beq.s   .td_run
        cmp.b   #$04,d0                 ; TM-064: nie zabijaj Tech Demo klawiszem 4 z hangaru!
        beq.s   .td_run
        cmp.b   #$51,d0                 ; pozwol przelaczac FPP/TPP w Tech Demo (F2/F3)!
        beq.s   .td_run
        cmp.b   #$52,d0
        beq.s   .td_run
        clr.b   fs2_tech_demo
        clr.b   fs2_chase_cam
        bra.w   .skip_ctrl
.td_run:
        ; TM-064: nie wymuszaj juz nadpisywania fs2_ships+28 (psulo solaris_objs!)
        moveq   #0,d5
        moveq   #0,d6
        moveq   #0,d7                   ; stabilny lot mysliwski za celem

        ; Znajdz zywy okret liniowy (type >= 2) jako glowny punkt odniesienia pokazu 3D
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d2
.td_cap:tst.w   24(a0)
        ble.s   .td_cnx
        cmp.b   #2,28(a0)
        bge.s   .td_ht
.td_cnx:lea     FS2_SHIP_SIZE(a0),a0
        dbf     d2,.td_cap

        ; Fallback na najblizszego wroga jesli brak okretu liniowego
        move.w  #FS2_MAX_SHIPS-1,d2
        sub.w   fs2_locked_idx,d2
        lsl.w   #5,d2
        lea     fs2_ships,a0
        adda.w  d2,a0
        tst.w   24(a0)
        bgt.s   .td_ht
        bsr.w   fs2_target_nearest_enemy
        move.b  #55,ship_throttle
        bra.w   .skip_ctrl

.td_ht: move.l  (a0),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a0),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a0),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2

        ; Automatyczna regulacja ciagu: zwalnia blisko celu (dystans < 1400), przyspiesza z daleka
        move.w  d0,d3
        bpl.s   .ax
        neg.w   d3
.ax:    move.w  d2,d4
        bpl.s   .az
        neg.w   d4
.az:    add.w   d4,d3
        move.b  #65,ship_throttle
        cmp.w   #1600,d3
        bgt.s   .spd_ok
        move.b  #25,ship_throttle
.spd_ok:
        lea     cam_m00,a1
        move.w  d0,d3
        muls.w  (a1),d3
        move.w  d1,d4
        muls.w  2(a1),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  4(a1),d4
        add.l   d4,d3
        asr.l   #8,d3
        asr.w   #6,d3                   ; TM-065: plynny filmowy poscig zamiast szarpania +-24!
        cmp.w   #6,d3
        ble.s   .ty1
        moveq   #6,d3
.ty1:   cmp.w   #-6,d3
        bge.s   .ty2
        moveq   #-6,d3
.ty2:   move.w  d3,d5

        move.w  d0,d3
        muls.w  6(a1),d3
        move.w  d1,d4
        muls.w  8(a1),d4
        add.l   d4,d3
        move.w  d2,d4
        muls.w  10(a1),d4
        add.l   d4,d3
        asr.l   #8,d3
        asr.w   #6,d3
        cmp.w   #5,d3
        ble.s   .tp1
        moveq   #5,d3
.tp1:   cmp.w   #-5,d3
        bge.s   .tp2
        moveq   #-5,d3
.tp2:   move.w  d3,d6

        ; Delikatny przechył skrzydel proporcjonalny do skretu
        move.w  d5,d7
        neg.w   d7
        asr.w   #1,d7

        ; Sprawdz Z_cam: jesli cel minal dziob (Z < 850), zrob lagodny luk mysliwski!
        move.w  d0,d4
        muls.w  12(a1),d4
        move.l  d4,-(sp)
        move.w  d1,d4
        muls.w  14(a1),d4
        add.l   d4,(sp)
        move.w  d2,d4
        muls.w  16(a1),d4
        add.l   (sp)+,d4
        asr.l   #8,d4
        cmp.l   #850,d4
        bge.s   .td_front
        moveq   #6,d5
        moveq   #2,d6
        moveq   #3,d7
.td_front:

        ; Salwy laserowe i rakiety wyzwalajace iskry 3D (aura3d_spawn_particles)
        move.w  vbl_tick+2,d0
        and.w   #7,d0
        bne.s   .chk_ms
        jsr     fs2_spawn_player_bolts
        jsr     fs2_play_laser_sfx
.chk_ms:move.w  vbl_tick+2,d0
        and.w   #63,d0
        bne.w   .skip_ctrl
        jsr     fs2_spawn_missile
        jsr     fs2_play_msl_sfx
        bra.w   .skip_ctrl

.skip_ctrl:
        clr.w   mouse_dx
        clr.w   mouse_dy

        lea     cam_m00,a0
        move.w  (a0),d0
        or.w    8(a0),d0
        or.w    16(a0),d0
        bne.s   .m_ok
        bsr.w   fs2_flight_init_6dof
.m_ok:
        moveq   #2,d4
.rot6_lp:
        move.w  d4,-(sp)
        move.w  (a0),d0
        move.w  6(a0),d1
        move.w  12(a0),d2

        move.w  d5,d3
        muls.w  d2,d3
        move.w  d7,d4
        muls.w  d1,d4
        add.l   d4,d3
        asr.l   #8,d3
        asr.l   #1,d3
        add.w   d0,d3
        move.w  d3,-(sp)

        move.w  d6,d3
        muls.w  d2,d3
        move.w  d7,d4
        muls.w  d0,d4
        sub.l   d4,d3
        asr.l   #8,d3
        asr.l   #1,d3
        add.w   d1,d3
        move.w  d3,-(sp)

        move.w  d5,d3
        muls.w  d0,d3
        move.w  d6,d4
        muls.w  d1,d4
        add.l   d4,d3
        asr.l   #8,d3
        asr.l   #1,d3
        sub.w   d3,d2

        move.w  (sp)+,6(a0)
        move.w  (sp)+,(a0)
        move.w  d2,12(a0)
        addq.l  #2,a0
        move.w  (sp)+,d4
        dbf     d4,.rot6_lp

        bsr.w   fs2_orthonormalize_cam

        lea     cam_m00,a0
        move.w  12(a0),d0
        asr.w   #2,d0
        and.w   #$ff,d0
        move.w  d0,cam_yaw
        move.w  14(a0),d0
        neg.w   d0
        asr.w   #2,d0
        and.w   #$ff,d0
        move.w  d0,cam_pitch
        move.w  d7,ship_bank

        clr.b   boost_held
        cmp.b   #$42,kbd_held_raw
        beq.s   .try_ab
        btst    #2,$dff016
        beq.s   .try_ab
        move.l  cd32_pad_buttons,d0
        btst    #CD32B_FORWARD,d0       ; R1 (Forward/FFW) -> dopalacz (Afterburner)
        beq.s   .ab_off
.try_ab:cmp.w   #4,eng_energy
        ble.s   .ab_off
        move.b  #1,boost_held
        tst.b   ab_was_held
        bne.s   .ab_on
        move.b  #1,ab_was_held
        jsr     fs2_play_msl_sfx
.ab_on: subq.w  #1,eng_energy
        bra.s   .ets_regen
.ab_off:clr.b   ab_was_held
        moveq   #0,d0
        move.b  ets_eng,d0
        add.w   d0,eng_energy
        cmp.w   #100,eng_energy
        ble.s   .ets_regen
        move.w  #100,eng_energy

.ets_regen:
        moveq   #0,d0
        move.b  ets_gun,d0
        add.w   d0,weapon_energy
        cmp.w   #100,weapon_energy
        ble.s   .shd_rg
        move.w  #100,weapon_energy
.shd_rg:move.b  ets_shd,d0
        beq.s   .calc_vec
        lea     fs2_shd_q0,a0
        moveq   #3,d1
.qrg_lp:cmp.b   #25,(a0)
        bge.s   .qrg_nx
        addq.b  #1,(a0)
.qrg_nx:addq.l  #1,a0
        dbf     d1,.qrg_lp
        moveq   #0,d0
        move.b  fs2_shd_q0,d0
        moveq   #0,d1
        move.b  fs2_shd_q1,d1
        add.w   d1,d0
        move.b  fs2_shd_q2,d1
        add.w   d1,d0
        move.b  fs2_shd_q3,d1
        add.w   d1,d0
        move.w  d0,player_shield

.calc_vec:
        lea     cam_m00,a0
        move.w  12(a0),d1
        move.w  14(a0),d4
        move.w  16(a0),d2

        moveq   #0,d3
        move.b  ship_throttle,d3
        lsr.w   #3,d3
        tst.b   boost_held
        beq.s   .sp_ok
        add.w   #10,d3
.sp_ok: move.w  d3,ship_speed_val

        muls.w  d3,d1
        muls.w  d3,d4
        muls.w  d3,d2
        ; TM-047: balans dogfight Solaris (throttle 75 -> 9.0 jedn./kl., AI -> 8.0, dopalacz -> 22.0)
        asl.l   #6,d1
        asl.l   #6,d4
        asl.l   #6,d2

        move.l  ship_vx,d0
        sub.l   d0,d1
        asr.l   #4,d1
        add.l   d1,d0
        move.l  d0,ship_vx
        add.l   d0,cam_x

        move.l  ship_vy,d0
        sub.l   d0,d4
        asr.l   #4,d4
        add.l   d4,d0
        move.l  d0,ship_vy
        add.l   d0,cam_y

        move.l  ship_vz,d0
        sub.l   d0,d2
        asr.l   #4,d2
        add.l   d2,d0
        move.l  d0,ship_vz
        add.l   d0,cam_z

        ; Twarde granice przestrzeni kosmicznej (nie da sie wyleciec z mapy ani przepelnic <<14!)
        moveq   #0,d2
        move.l  #12000<<14,d0
        move.l  #-12000<<14,d1
        cmp.l   cam_x,d0
        bge.s   .cx_hi
        move.l  d0,cam_x
        clr.l   ship_vx
        moveq   #1,d2
.cx_hi: cmp.l   cam_x,d1
        ble.s   .cx_lo
        move.l  d1,cam_x
        clr.l   ship_vx
        moveq   #1,d2
.cx_lo: cmp.l   cam_z,d0
        bge.s   .cz_hi
        move.l  d0,cam_z
        clr.l   ship_vz
        moveq   #1,d2
.cz_hi: cmp.l   cam_z,d1
        ble.s   .cz_lo
        move.l  d1,cam_z
        clr.l   ship_vz
        moveq   #1,d2
.cz_lo: move.l  #6000<<14,d0
        move.l  #-6000<<14,d1
        cmp.l   cam_y,d0
        bge.s   .cy_hi
        move.l  d0,cam_y
        clr.l   ship_vy
        moveq   #1,d2
.cy_hi: cmp.l   cam_y,d1
        ble.s   .chk_bnd_msg
        move.l  d1,cam_y
        clr.l   ship_vy
        moveq   #1,d2
.chk_bnd_msg:
        tst.b   d2
        beq.s   .fl_dn
        cmp.w   #40,se_msg_timer
        bge.s   .fl_dn
        move.b  #1,se_speaker           ; FNS Artemis
        lea     fl_txt_turnback(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #90,se_msg_timer
        move.b  #40,spr_alert_timer

.fl_dn: movem.l (sp)+,d0-d7/a0-a2
        rts

fl_txt_turnback: dc.b "ARTEMIS  ZAWROC NA POLE WALKI",0
        even

fs2_orthonormalize_cam:
        movem.l d0-d6/a0-a1,-(sp)
        lea     cam_m00,a0
        lea     12(a0),a1
        bsr.w   .norm_vec

        move.w  8(a0),d0
        muls.w  16(a0),d0
        move.w  10(a0),d1
        muls.w  14(a0),d1
        sub.l   d1,d0
        asr.l   #8,d0
        move.w  d0,(a0)

        move.w  10(a0),d0
        muls.w  12(a0),d0
        move.w  6(a0),d1
        muls.w  16(a0),d1
        sub.l   d1,d0
        asr.l   #8,d0
        move.w  d0,2(a0)

        move.w  6(a0),d0
        muls.w  14(a0),d0
        move.w  8(a0),d1
        muls.w  12(a0),d1
        sub.l   d1,d0
        asr.l   #8,d0
        move.w  d0,4(a0)

        move.l  a0,a1
        bsr.w   .norm_vec

        move.w  14(a0),d0
        muls.w  4(a0),d0
        move.w  16(a0),d1
        muls.w  2(a0),d1
        sub.l   d1,d0
        asr.l   #8,d0
        move.w  d0,6(a0)

        move.w  16(a0),d0
        muls.w  (a0),d0
        move.w  12(a0),d1
        muls.w  4(a0),d1
        sub.l   d1,d0
        asr.l   #8,d0
        move.w  d0,8(a0)

        move.w  12(a0),d0
        muls.w  2(a0),d0
        move.w  14(a0),d1
        muls.w  (a0),d1
        sub.l   d1,d0
        asr.l   #8,d0
        move.w  d0,10(a0)
        movem.l (sp)+,d0-d6/a0-a1
        rts

.norm_vec:
        move.w  (a1),d0
        muls.w  d0,d0
        move.w  2(a1),d1
        muls.w  d1,d1
        add.l   d1,d0
        move.w  4(a1),d1
        muls.w  d1,d1
        add.l   d1,d0
        beq.s   .nv_dn
        move.l  #196608,d1
        sub.l   d0,d1
        asr.l   #8,d1
        asr.l   #1,d1
        move.w  (a1),d0
        muls.w  d1,d0
        asr.l   #8,d0
        move.w  d0,(a1)
        move.w  2(a1),d0
        muls.w  d1,d0
        asr.l   #8,d0
        move.w  d0,2(a1)
        move.w  4(a1),d0
        muls.w  d1,d0
        asr.l   #8,d0
        move.w  d0,4(a1)
.nv_dn: rts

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
        lsr.w   #2,d0
        move.b  d0,fs2_shd_q0
        move.b  d0,fs2_shd_q1
        move.b  d0,fs2_shd_q2
        move.b  d0,fs2_shd_q3
        movem.l (sp)+,d0-d1
        rts

        section fs2_bss,data_p
        even
ship_vx:            ds.l 1
ship_vy:            ds.l 1
ship_vz:            ds.l 1
cam_x:              ds.l 1
cam_y:              ds.l 1
cam_z:              ds.l 1
cam_pitch:          ds.w 1
ship_bank:          ds.w 1
ship_speed_val:     ds.w 1
ship_roll_rate:     ds.w 1
yaw_acc:            ds.w 1
pitch_acc:          ds.w 1
eng_energy:         ds.w 1
ets_gun:            ds.b 1
ets_shd:            ds.b 1
ets_eng:            ds.b 1
fs2_target_speed:   ds.b 1
ab_was_held:        ds.b 1
fs2_chase_cam:      ds.b 1
fs2_tech_demo:      ds.b 1
fs2_td_stage:       ds.b 1
fs2_tgt_subsys:     ds.b 1
fs2_wing_order:     ds.b 1
        even
fs2_td_timer:       ds.w 1
fs2_chase_roll:     ds.w 1
cam_yaw_10:         ds.w 1
cam_pitch_10:       ds.w 1
fs2_shd_q0:         ds.b 1
fs2_shd_q1:         ds.b 1
fs2_shd_q2:         ds.b 1
fs2_shd_q3:         ds.b 1
        even
        section code,code
