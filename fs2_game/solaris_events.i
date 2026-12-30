        section code,code
; ============================================================================
; solaris_events.i - Rezyser fabularnych faz bitwy, fal posilkow i Auto-ETS
;
;   Faza 0 -> 1 (90 kl.):   komunikat otwierajacy misje (voice_engage)
;   Faza 1 -> 2 (FALA 2):   gdy zyje <= 2 wrogow lub se_timer >= 700 ->
;                           skok posilkow wroga z nadprzestrzeni (bombowce
;                           Nephilim + mysliwce Raider) + alarm + blysk!
;   Faza 2 -> 3 (FALA 3):   gdy zyje <= 2 wrogow lub se_timer >= 1400 ->
;                           druga fala posilkow + komunikat Betty!
;   Faza 3 -> 4 (FINALE):   gdy wszyscy wrogowie padna -> komunikat zwyciestwa.
;
;   Auto-ETS (wygodna gra na samym padzie THEA1200):
;     - strzelasz          -> priorytet BRON  (ets_gun = 2)
;     - tarcze < 60%       -> priorytet TARCZ (ets_shd = 2)
;     - pelne tarcze/lot   -> priorytet SILNIK(ets_eng = 2)
; ============================================================================

solaris_events_reset:
        movem.l d0/a0,-(sp)
        clr.w   se_timer
        clr.w   se_stage_timer
        clr.w   se_alert_cd
        clr.b   se_stage
        clr.b   se_wave
        move.b  #$ff,hud_tb_lwave       ; wymus swieze narysowanie gornej belki w obu buforach!
        move.b  #$ff,hud_tb_lspk
        move.b  #2,hud_tb_cnt
        clr.b   se_wing_order
        clr.b   se_wing_said
        move.b  #1,se_speaker           ; FNS Artemis / Dowodztwo
        tst.b   fs2_is_polygon
        beq.s   .ser_camp
        lea     se_txt_poly(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #180,se_msg_timer
        bra.s   .ser_dn
.ser_camp:
        ; Pokaz od razu fabularny meldunek radiowy dla aktualnej misji Solarisa!
        move.w  fs2_campaign_mission,d0
        cmp.w   #9,d0
        ble.s   .ser_ok
        moveq   #9,d0
.ser_ok:lsl.w   #2,d0
        lea     vp_camp_radios,a0
        move.l  (a0,d0.w),se_msg_ptr
        move.w  #180,se_msg_timer
.ser_dn:movem.l (sp)+,d0/a0
        rts

solaris_events_step:
        movem.l d0-d3/d7/a0-a1,-(sp)

        ; 1. Odliczanie aktywnego komunikatu radiowego na HUD-zie i cooldownu alertu
        tst.w   se_msg_timer
        beq.s   .ae_cd
        subq.w  #1,se_msg_timer
.ae_cd: tst.w   se_alert_cd
        beq.s   .ae_chk
        subq.w  #1,se_alert_cd
.ae_chk:
        ; 2. Auto-ETS: inteligentne przelaczanie energii dla pada THEA1200
        tst.b   fire_held
        beq.s   .ae_no_fire
        move.b  #2,ets_gun
        move.b  #1,ets_shd
        move.b  #1,ets_eng
        bra.s   .ae_done
.ae_no_fire:
        cmp.w   #60,player_shield
        bge.s   .ae_cruise
        move.b  #1,ets_gun
        move.b  #2,ets_shd
        move.b  #1,ets_eng
        bra.s   .ae_done
.ae_cruise:
        move.b  #1,ets_gun
        move.b  #1,ets_shd
        move.b  #2,ets_eng
.ae_done:

        ; 2b. Co 16 klatek: realny wplyw Auto-ETS + Auto-Wingman na regeneracje tarcz i energii broni!
        move.w  se_timer,d0
        and.w   #15,d0
        bne.w   .ae_no_reg
        ; Auto-Wingman: tarcze < 50% -> skrzydlowi automatycznie "CHRON MNIE" (+1 tarcza + meldunek)
        cmp.w   #50,player_shield
        bge.s   .aw_atk
        move.b  #1,se_wing_order
        tst.b   se_wing_said
        bne.s   .aw_bonus
        move.b  #1,se_wing_said
        clr.b   se_speaker
        lea     se_txt_cover(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #130,se_msg_timer
.aw_bonus:
        addq.w  #1,player_shield
        bra.s   .aw_done
.aw_atk:clr.b   se_wing_order
        cmp.w   #75,player_shield
        blt.s   .aw_done
        clr.b   se_wing_said
.aw_done:
        cmp.b   #2,ets_shd
        bne.s   .ae_r_wpn
        cmp.w   #100,player_shield
        bge.s   .ae_r_wpn
        addq.w  #2,player_shield
        cmp.w   #100,player_shield
        ble.s   .ae_r_wpn
        move.w  #100,player_shield
.ae_r_wpn:
        tst.b   fire_held
        bne.s   .ae_no_reg
        cmp.w   #100,weapon_energy
        bge.s   .ae_no_reg
        addq.w  #3,weapon_energy
        cmp.w   #100,weapon_energy
        ble.s   .ae_no_reg
        move.w  #100,weapon_energy
.ae_no_reg:

        ; 2. Licznik czasu i ochrona poligonu (na poligonie bez fal kampanii i zwyciestwa!)
        addq.w  #1,se_timer
        tst.b   fs2_is_polygon
        bne.w   .se_dn
        ; Zywy sektor: co 64 kl., gdy radio jest ciche i minal cooldown -> sprawdz zagrozenie FNS Artemis!
        tst.w   se_msg_timer
        bne.s   .se_skip_ctx
        tst.w   se_alert_cd
        bne.s   .se_skip_ctx
        move.w  se_timer,d0
        and.w   #63,d0
        bne.s   .se_skip_ctx
        bsr.w   se_check_sector_threats
.se_skip_ctx:
        addq.w  #1,se_stage_timer
        move.w  se_stage_timer,d0
        cmp.b   #0,se_stage
        bne.s   .se_s1
        cmp.w   #110,d0
        blt.w   .se_dn
        move.b  #1,se_stage
        clr.w   se_stage_timer
        clr.b   se_speaker              ; Alpha One / skrzydlowy
        lea     se_txt_w1(pc),a0        ; unikalny rozkaz ataku (bez powtarzania vp_camp_radios!)
        move.l  a0,se_msg_ptr
        move.w  #160,se_msg_timer
        jsr     fs2_play_voice_engage
        bra.w   .se_dn

.se_s1:
        cmp.b   #1,se_stage
        bne.w   .se_s2
        bsr.w   .se_count_enemies       ; d2 = liczba zywych wrogow
        cmp.w   #2,d2
        ble.s   .se_do_w2
        cmp.w   #220,d0                 ; gwarantowany srodkowy meldunek skrzydlowego w Fali 1
        bne.s   .se_w2_t
        clr.b   se_speaker              ; Alpha Two
        lea     se_txt_m1(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #150,se_msg_timer
.se_w2_t:
        cmp.w   #680,d0
        blt.w   .se_dn
.se_do_w2:
        move.b  #2,se_stage
        move.b  #1,se_wave
        clr.w   se_stage_timer
        move.b  #2,se_speaker           ; Betty (alarm!)
        lea     se_txt_w2(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #180,se_msg_timer
        bsr.w   .se_spawn_wave          ; Fala 2: bombowce Nephilim + Raider
        jsr     fs2_play_betty_subspace ; komunikat Betty o skoku z nadprzestrzeni!
        move.b  #150,spr_alert_timer    ; SPR7: sprzetowy pulsacyjny ALERT (3 s @ 50 Hz)!
        move.b  #12,spr_shake_timer     ; Copper BPLCON1 shake przy skoku Fali 2 (0% CPU!)
        move.w  #3,a3d_flash_boost      ; blysk skoku z nadprzestrzeni!
        bra.w   .se_dn

.se_s2:
        cmp.b   #2,se_stage
        bne.w   .se_s3
        bsr.w   .se_count_enemies
        cmp.w   #2,d2
        ble.s   .se_do_w3
        cmp.w   #220,d0                 ; gwarantowany meldunek FNS Artemis w Fali 2
        bne.s   .se_w3_t
        move.b  #1,se_speaker           ; FNS Artemis
        lea     se_txt_m2(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #150,se_msg_timer
.se_w3_t:
        cmp.w   #680,d0
        blt.w   .se_dn
.se_do_w3:
        move.b  #3,se_stage
        move.b  #2,se_wave
        clr.w   se_stage_timer
        move.b  #2,se_speaker           ; alarm / Cruiser w sektorze
        lea     se_txt_w3(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #180,se_msg_timer
        bsr.w   .se_spawn_wave          ; Fala 3: finalne posilki wroga
        jsr     fs2_play_betty_comms
        move.b  #150,spr_alert_timer    ; SPR7: sprzetowy ALERT Fali 3 (3 s @ 50 Hz)!
        move.b  #16,spr_shake_timer     ; Copper BPLCON1 shake przy skoku Fali 3 (0% CPU!)
        move.w  #4,a3d_flash_boost
        bra.w   .se_dn

.se_s3:
        cmp.b   #3,se_stage
        bne.w   .se_dn
        bsr.w   .se_count_enemies
        tst.w   d2
        bne.s   .se_s3_m
        move.b  #4,se_stage
        clr.w   se_stage_timer
        move.b  #1,se_speaker           ; FNS Artemis
        lea     se_txt_vic(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #200,se_msg_timer
        jsr     fs2_play_voice_victory
        bra.w   .se_dn
.se_s3_m:
        cmp.w   #220,d0                 ; gwarantowany meldunek dowodztwa w finalnej Fali 3
        bne.w   .se_dn
        move.b  #1,se_speaker           ; FNS Artemis
        lea     se_txt_m3(pc),a0
        move.l  a0,se_msg_ptr
        move.w  #160,se_msg_timer

.se_dn: movem.l (sp)+,d0-d3/d7/a0-a1
        rts

; ----------------------------------------------------------------------------
; .se_count_enemies -> d2.w = liczba zywych wrogow (team == 1)
; ----------------------------------------------------------------------------
.se_count_enemies:
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d1
        moveq   #0,d2
.sce_lp:
        tst.w   24(a0)
        ble.s   .sce_nx
        cmp.b   #1,29(a0)
        bne.s   .sce_nx
        addq.w  #1,d2
.sce_nx:
        lea     FS2_SHIP_SIZE(a0),a0
        dbf     d1,.sce_lp
        rts

; ----------------------------------------------------------------------------
; .se_spawn_wave: respawnuje do 4 wrogow w martwych slotach (bombowiec + mysliwce)
;   Pozycje rozrzucone przed flota w Z = 4400..5600 (<< 14)
; ----------------------------------------------------------------------------
.se_spawn_wave:
        lea     fs2_ships,a0
        lea     .se_wave_tbl(pc),a1
        cmp.b   #2,se_wave
        blt.s   .ssw_go
        lea     .se_wave3_tbl(pc),a1    ; Fala 3: nowe jednostki shp_6.msh i shp_7.msh!
.ssw_go:
        moveq   #FS2_MAX_SHIPS-1,d1
        moveq   #0,d3                   ; liczba odrodzonych wrogow (max 4)
.ssw_lp:
        cmp.w   #4,d3
        bge.w   .ssw_sync
        tst.w   24(a0)
        bgt.w   .ssw_nx                 ; slot nadal zywy -> zostaw!
        ; Tylko sloty wroga lub wolne (nie nadpisuj sojuszniczego okretu liniowego)
        cmp.b   #1,29(a0)
        bne.w   .ssw_nx
        move.w  (a1)+,d0                ; x (wzgledem pozycji gracza, z klamra do sektora!)
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   cam_x,d0
        cmp.l   #10000<<14,d0
        ble.s   .sw_xh
        move.l  #10000<<14,d0
.sw_xh: cmp.l   #-10000<<14,d0
        bge.s   .sw_xl
        move.l  #-10000<<14,d0
.sw_xl: move.l  d0,(a0)
        move.w  (a1)+,d0                ; y
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   cam_y,d0
        cmp.l   #4000<<14,d0
        ble.s   .sw_yh
        move.l  #4000<<14,d0
.sw_yh: cmp.l   #-4000<<14,d0
        bge.s   .sw_yl
        move.l  #-4000<<14,d0
.sw_yl: move.l  d0,4(a0)
        move.w  (a1)+,d0                ; z
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   cam_z,d0
        cmp.l   #10000<<14,d0
        ble.s   .sw_zh
        move.l  #10000<<14,d0
.sw_zh: cmp.l   #-10000<<14,d0
        bge.s   .sw_zl
        move.l  #-10000<<14,d0
.sw_zl: move.l  d0,8(a0)
        clr.w   12(a0)
        clr.w   14(a0)
        clr.w   16(a0)
        move.w  #128,18(a0)             ; yaw skierowany w strone floty
        clr.w   20(a0)
        clr.w   22(a0)
        move.w  (a1)+,24(a0)            ; hull
        move.b  (a1)+,28(a0)            ; type (1=Raider, 4=Nephilim)
        move.b  (a1)+,29(a0)            ; team (1=wrog)
        clr.b   30(a0)
        move.b  d3,31(a0)
        addq.w  #1,d3
.ssw_nx:
        lea     FS2_SHIP_SIZE(a0),a0
        dbf     d1,.ssw_lp
.ssw_sync:
        tst.w   d3
        beq.s   .ssw_r
        jsr     solaris_sync_from_legacy
.ssw_r: rts

; Fala 2: posilki wroga [x.w, y.w, z.w, hull.w, type.b, team.b]
.se_wave_tbl:
        dc.w -1800,  260, 4600, 240     ; Bombowiec Nephilim #1
        dc.b 4,1
        dc.w  1800,  180, 4800, 240     ; Bombowiec Nephilim #2
        dc.b 4,1
        dc.w  -900, -140, 5200, 260     ; Nowy szturmowiec wroga (shp_7.msh)
        dc.b 7,1
        dc.w   900,  340, 5400, 180     ; Eskorta Raider #2
        dc.b 1,1

; Fala 3: finalny szturm [x.w, y.w, z.w, hull.w, type.b, team.b]
.se_wave3_tbl:
        dc.w     0,  220, 4800, 420     ; Nowy ciezki okret wroga (shp_6.msh)
        dc.b 6,1
        dc.w -1600,  -80, 5000, 260     ; Nowy szturmowiec wroga (shp_7.msh)
        dc.b 7,1
        dc.w  1600,  260, 5100, 240     ; Bombowiec Nephilim
        dc.b 4,1
        dc.w   600, -160, 5400, 180     ; Eskorta Raider
        dc.b 1,1

se_txt_w1:      dc.b "ALPHA ONE  SZYK BOJOWY  RUSZAMY",0
se_txt_m1:      dc.b "ALPHA TWO  OSLANIAM FLANKE  OGNIA",0
se_txt_w2:      dc.b "BETTY  SKOK WROGA  NEPHILIM I STRIKER",0
se_txt_m2:      dc.b "ARTEMIS  PRZECHWYCIC BOMBOWCE WROGA",0
se_txt_w3:      dc.b "ARTEMIS  QAHTADNAN CRUISER W SEKTORZE",0
se_txt_m3:      dc.b "DOWODZTWO  DOBIC KRAZOWNIK QAHTADNAN",0
se_txt_vic:     dc.b "FNS ARTEMIS  SEKTOR CZYSTY  WRACAJCIE",0
se_txt_cover:   dc.b "ALPHA TWO  OSLANIAM CIE  TARCZE NISKO",0
se_txt_poly:    dc.b "POLIGON BOJOWY  TEST UZBROJENIA I TARCZ",0
se_txt_cap_al:  dc.b "ARTEMIS  WROG PRZY BURCIE  OSLANIAC OKRET",0
se_txt_far:     dc.b "ALPHA TWO  ODLEGLE SYGNATURY  ZWIEKSZ CIAG",0
        even

; ----------------------------------------------------------------------------
; se_check_sector_threats: dynamiczne meldunki narratora o stanie sektora
;   - jesli zywy wrog < 3500 jedn. od FNS Artemis (team=0, type=2/3) -> alarm!
;   - inaczej jesli najblizszy wrog > 8500 jedn. od gracza -> wskazowka dystansu
; ----------------------------------------------------------------------------
se_check_sector_threats:
        movem.l d0-d3/a0-a2,-(sp)
        ; Znajdz sojuszniczy okret liniowy (team==0, type==2 lub 3)
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d1
        suba.l  a2,a2
.sct_cap:
        tst.w   24(a0)
        ble.s   .sct_cn
        tst.b   29(a0)
        bne.s   .sct_cn
        cmp.b   #2,28(a0)
        blt.s   .sct_cn
        move.l  a0,a2
        bra.s   .sct_ene
.sct_cn:lea     FS2_SHIP_SIZE(a0),a0
        dbf     d1,.sct_cap
.sct_ene:
        ; Przejdz po wrogach (team==1, hull>0) i sprawdz odleglosc do Artemis i gracza
        lea     fs2_ships,a0
        moveq   #FS2_MAX_SHIPS-1,d1
        move.w  #32767,d3               ; min dystans do gracza (Manhattan >> 14)
.sct_lp:tst.w   24(a0)
        ble.w   .sct_nx
        cmp.b   #1,29(a0)
        bne.w   .sct_nx
        ; 1) Dystans do FNS Artemis (jesli zyje)
        move.l  a2,d0
        beq.s   .sct_pl
        move.l  (a0),d0
        sub.l   (a2),d0
        bpl.s   .s1x
        neg.l   d0
.s1x:   move.l  8(a0),d2
        sub.l   8(a2),d2
        bpl.s   .s1z
        neg.l   d2
.s1z:   add.l   d2,d0
        asr.l   #8,d0
        asr.l   #6,d0
        cmp.l   #3500,d0
        bge.s   .sct_pl
        move.b  #1,se_speaker           ; FNS Artemis
        lea     se_txt_cap_al(pc),a1
        move.l  a1,se_msg_ptr
        move.w  #150,se_msg_timer
        move.w  #600,se_alert_cd
        bra.s   .sct_dn
.sct_pl:
        ; 2) Najblizszy wrog do gracza (Manhattan)
        move.l  (a0),d0
        sub.l   cam_x,d0
        bpl.s   .s2x
        neg.l   d0
.s2x:   move.l  8(a0),d2
        sub.l   cam_z,d2
        bpl.s   .s2z
        neg.l   d2
.s2z:   add.l   d2,d0
        asr.l   #8,d0
        asr.l   #6,d0
        cmp.l   #32767,d0
        ble.s   .s2c
        move.w  #32767,d0
.s2c:   cmp.w   d3,d0
        bge.s   .sct_nx
        move.w  d0,d3
.sct_nx:lea     FS2_SHIP_SIZE(a0),a0
        dbf     d1,.sct_lp

        cmp.w   #32767,d3
        beq.s   .sct_dn
        cmp.w   #8500,d3
        ble.s   .sct_dn
        clr.b   se_speaker              ; Alpha Two
        lea     se_txt_far(pc),a1
        move.l  a1,se_msg_ptr
        move.w  #130,se_msg_timer
        move.w  #500,se_alert_cd
.sct_dn:movem.l (sp)+,d0-d3/a0-a2
        rts

        section fs2_bss,bss_p
        even
se_timer:       ds.w 1
se_stage_timer: ds.w 1
se_alert_cd:    ds.w 1
se_msg_timer:   ds.w 1
se_msg_ptr:     ds.l 1
se_stage:       ds.b 1
se_wave:        ds.b 1
se_speaker:     ds.b 1
se_wing_order:  ds.b 1
se_wing_said:   ds.b 1
        even
        section code,code
