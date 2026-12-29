; KAMPANIA SOLARIS v2.1.0 — PRZEBUDOWANA MAPA MISJI M0..M9
;   * Wieksza przestrzen (X: -4400..+4400, Y: -420..+420, Z: 1700..11200)
;   * Nowe jednostki: type=6 QAHTADNAN CRUISER (shp_6.msh), type=7 STRIKER (shp_7.msh)
;   * Wolne sloty (team=1, hull=0) rezerwowane pod Fale 2 i 3 w solaris_events.i!
        section fs2_vp_camp,data_p
        even
; --- MISJA 0 (EYES IN THE DARK) ---
vp_m0_title: dc.b "EYES IN THE DARK",0
vp_m0_brief: dc.b "PATROL MGLAWICY DURIUS  PRZECHWYC ZWIADOWCOW WROGA",0
vp_m0_radio: dc.b "ALPHA ONE  WYKRYTO ZWIAD I STRIKERA  DO ATAKU",0
        even
vp_m0_ships:
        dc.w -3200,-240,5200,2,0,1800     ; FNS Artemis w oddali (wielka wojna!)
        dc.w  3100, 260,8800,5,1,900      ; Qahtadnan w oddali
        dc.w -1500,-100,1900,0,0,900      ; Alpha 2 (szeroki szyk V)
        dc.w  1550, 120,2050,0,0,900      ; Alpha 3
        dc.w  -650, 220,2550,0,0,900      ; Alpha 4
        dc.w   700,-180,2650,0,0,900      ; Alpha 5
        dc.w -2100, 180,5800,1,1,360      ; Zwiad Raider 1 (prawdziwy dystans kosmosu!)
        dc.w  2150,-160,6200,1,1,360      ; Zwiad Raider 2
        dc.w   180, 280,7200,7,1,420      ; dowodca zwiadu: STRIKER (shp_7.msh)
        dc.w -2600, 320,6400,8,0,3200     ; Stacja orbitalna ERSKINE ORBITAL (SL3D!)
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 1 (FORCE YOUR WAY) ---
vp_m1_title: dc.b "FORCE YOUR WAY",0
vp_m1_brief: dc.b "ROZBIJ BLOKADE WROGA  OCHRON FNS ARTEMIS",0
vp_m1_radio: dc.b "ALPHA LEAD  PRZELAMAC LINIE  STRIKERY NA PRZODZIE",0
        even
vp_m1_ships:
        dc.w -3200,-240,4800,2,0,1900     ; FNS Artemis majestatycznie na lewej flance
        dc.w -1550, -80,1850,0,0,920      ; Alpha 2
        dc.w  1600, 110,1950,0,0,920      ; Alpha 3
        dc.w  -680,-190,2450,0,0,920      ; Alpha 4
        dc.w   720, 190,2550,0,0,920      ; Alpha 5
        dc.w -2350, 200,5800,1,1,380      ; Raider 1
        dc.w  2300,-180,6200,1,1,380      ; Raider 2
        dc.w  -650, 310,7100,7,1,460      ; STRIKER (shp_7.msh)
        dc.w  1250,-250,7600,1,1,380      ; Raider 3
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 2 (RED REVOLUTION) ---
vp_m2_title: dc.b "RED REVOLUTION",0
vp_m2_brief: dc.b "OSLANIAJ ARTEMIS  ZESTRZEL MYSLIWCE I BOMBOWCE",0
vp_m2_radio: dc.b "ARTEMIS  BOMBOWCE NA NASZEJ BURCIE  POTRZEBNA OSLONA",0
        even
vp_m2_ships:
        dc.w -2800,-280,4100,2,0,1900
        dc.w -1700,  90,1820,0,0,900
        dc.w  2000,-110,1920,0,0,900
        dc.w   180, 210,2950,0,0,900
        dc.w  2900, 260,9200,5,1,720
        dc.w -2300, 200,5650,7,1,460      ; STRIKER (shp_7.msh)
        dc.w  2250,-200,5900,1,1,400
        dc.w  -780, 380,7000,4,1,480
        dc.w  1220,-340,7600,4,1,480
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 3 (PROSCHEMATA) ---
vp_m3_title: dc.b "PROSCHEMATA",0
vp_m3_brief: dc.b "PRZECHWYC BOMBOWCE ATAKUJACE NASZ OKRET",0
vp_m3_radio: dc.b "BETA LEAD  WYELIMINUJ NEPHILIM ZANIM ZRZUCA TORPEDY",0
        even
vp_m3_ships:
        dc.w -3200,-300,4300,2,0,2000
        dc.w -1850, 120,1950,0,0,920
        dc.w  1850,-120,2050,0,0,920
        dc.w     0, 240,3050,0,0,920
        dc.w  3100, 280,9500,5,1,740
        dc.w -2750, 240,6100,4,1,480
        dc.w  2700,-220,5950,4,1,480
        dc.w  -800,-350,6750,7,1,480      ; STRIKER (shp_7.msh)
        dc.w  1250, 340,7300,1,1,420
        dc.w  -150,-160,8700,1,1,420
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 4 (POST TENEBRUS) ---
vp_m4_title: dc.b "POST TENEBRUS",0
vp_m4_brief: dc.b "ZASADZKA W MGLAWICY  ZETNIJ KRAZOWNIK WROGA",0
vp_m4_radio: dc.b "ARTEMIS  WYKRYTO QAHTADNAN CRUISER  OGNIA",0
        even
vp_m4_ships:
        dc.w -3600,-300,4600,2,0,2100
        dc.w -1950, 140,2000,0,0,940
        dc.w  2150,-140,2100,0,0,940
        dc.w   240, 230,3000,0,0,940
        dc.w  3400, 300,9800,6,1,820      ; CRUISER (shp_6.msh)
        dc.w -2800, 280,6250,7,1,500      ; STRIKER (shp_7.msh)
        dc.w  2900,-280,6300,1,1,440
        dc.w  -920,-360,7100,4,1,500
        dc.w  1200, 360,7400,4,1,500
        dc.w  -180, 180,8900,1,1,440
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 5 (CLASH OF TITANS) ---
vp_m5_title: dc.b "CLASH OF TITANS",0
vp_m5_brief: dc.b "BITWA FLAGOWCOW  WYCZYSC PRZESTRZEN Z MYSLIWCOW",0
vp_m5_radio: dc.b "DOWODZTWO  OKRETY LINIOWE W POJEDYNKU  OSLONA",0
        even
vp_m5_ships:
        dc.w -3800,-320,4800,3,0,2300
        dc.w -2550, 160,1750,0,0,960
        dc.w  2300,-160,1950,0,0,960
        dc.w  -720, 240,2750,0,0,960
        dc.w  1100,-240,3650,0,0,960
        dc.w  3600, 320,10000,5,1,780
        dc.w -2950, 300,6450,4,1,500
        dc.w  3050,-300,6550,4,1,500
        dc.w -1050,-360,7200,7,1,500      ; STRIKER (shp_7.msh)
        dc.w  1250, 360,7500,6,1,680      ; CRUISER (shp_6.msh)
        dc.w   -40,-180,9000,1,1,440
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 6 (IRON VEIL) ---
vp_m6_title: dc.b "IRON VEIL",0
vp_m6_brief: dc.b "PRZELAM ZELAZNA OSLONE KRAZOWNIKOW WROGA",0
vp_m6_radio: dc.b "ALPHA LEAD  TRZYMAC SZYK ESKADRY  BEZ ROZPRASZANIA",0
        even
vp_m6_ships:
        dc.w -3950,-320,5000,3,0,2300
        dc.w -2650, 180,1850,0,0,980
        dc.w  2450,-180,2000,0,0,980
        dc.w  -900, 270,2950,0,0,980
        dc.w  1100,-270,3550,0,0,980
        dc.w  3800, 340,10200,6,1,860     ; CRUISER (shp_6.msh)
        dc.w -3050, 310,6700,7,1,520      ; STRIKER (shp_7.msh)
        dc.w  3150,-310,6800,7,1,520      ; STRIKER (shp_7.msh)
        dc.w -1200,-370,7450,4,1,520
        dc.w  1400, 370,7800,4,1,520
        dc.w  -160, 220,9100,1,1,460
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 7 (DEEP STRIKE) ---
vp_m7_title: dc.b "DEEP STRIKE",0
vp_m7_brief: dc.b "ZAMKNIJ ESKADRE WROGA W KLESZCZACH",0
vp_m7_radio: dc.b "ARTEMIS  OBIE FLOTY W ZASIEGU  WYCZYSC NIEBO",0
        even
vp_m7_ships:
        dc.w -4050,-330,5150,3,0,2400
        dc.w -2750, 190,1900,0,0,1000
        dc.w  2650,-190,2150,0,0,1000
        dc.w  -980, 290,2950,0,0,1000
        dc.w  1050,-290,3450,0,0,1000
        dc.w  4000, 360,10500,5,1,820
        dc.w -3300, 330,6850,4,1,520
        dc.w  3350,-330,7050,4,1,520
        dc.w -1450,-390,7600,7,1,540      ; STRIKER (shp_7.msh)
        dc.w  1550, 390,8000,6,1,720      ; CRUISER (shp_6.msh)
        dc.w   -50,-200,9200,1,1,460
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 8 (SOLARIS FALL) ---
vp_m8_title: dc.b "SOLARIS FALL",0
vp_m8_brief: dc.b "OSLONA KONWOJU W CZASIE EWAKUACJI",0
vp_m8_radio: dc.b "DOWODZTWO  WSZYSTKIE MYSLIWCE NA POZYCJE BOJOWE",0
        even
vp_m8_ships:
        dc.w -4200,-350,5350,3,0,2500
        dc.w -2700, 210,1900,0,0,1020
        dc.w  2650,-210,2150,0,0,1020
        dc.w -1000, 290,3100,0,0,1020
        dc.w  1050,-290,3500,0,0,1020
        dc.w  4200, 380,10800,6,1,900     ; CRUISER (shp_6.msh)
        dc.w -3400, 350,7050,7,1,540      ; STRIKER (shp_7.msh)
        dc.w  3450,-350,7300,7,1,540      ; STRIKER (shp_7.msh)
        dc.w -1550,-390,7800,4,1,540
        dc.w  1700, 390,8250,4,1,540
        dc.w  -140, 240,9300,4,1,540
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

; --- MISJA 9 (ENDGAME) ---
vp_m9_title: dc.b "ENDGAME",0
vp_m9_brief: dc.b "FINALOWA BITWA O SEKTOR CAPELLA",0
vp_m9_radio: dc.b "FLOTA GTVA  OSTATNIA FALA WROGA  TO KONIEC",0
        even
vp_m9_ships:
        dc.w -4350,-360,5450,3,0,2600
        dc.w -2800, 220,1950,0,0,1080
        dc.w  2780,-220,2200,0,0,1080
        dc.w -1020, 310,3050,0,0,1080
        dc.w  1040,-310,3350,0,0,1080
        dc.w  4350, 400,11000,5,1,920
        dc.w -3650, 380,7150,4,1,560
        dc.w  3680,-380,7450,4,1,560
        dc.w -1800,-410,7700,6,1,780      ; CRUISER (shp_6.msh)
        dc.w  1850, 410,8200,7,1,560      ; STRIKER (shp_7.msh)
        dc.w  -950, 270,9400,1,1,480
        dc.w  1050,-270,9950,4,1,560
        dc.w     0,   0,15000,1,1,0
        dc.w     0,   0,15000,1,1,0

vp_camp_titles: dc.l vp_m0_title,vp_m1_title,vp_m2_title,vp_m3_title,vp_m4_title,vp_m5_title,vp_m6_title,vp_m7_title,vp_m8_title,vp_m9_title
vp_camp_briefs: dc.l vp_m0_brief,vp_m1_brief,vp_m2_brief,vp_m3_brief,vp_m4_brief,vp_m5_brief,vp_m6_brief,vp_m7_brief,vp_m8_brief,vp_m9_brief
vp_camp_radios: dc.l vp_m0_radio,vp_m1_radio,vp_m2_radio,vp_m3_radio,vp_m4_radio,vp_m5_radio,vp_m6_radio,vp_m7_radio,vp_m8_radio,vp_m9_radio
vp_camp_ships:  dc.l vp_m0_ships,vp_m1_ships,vp_m2_ships,vp_m3_ships,vp_m4_ships,vp_m5_ships,vp_m6_ships,vp_m7_ships,vp_m8_ships,vp_m9_ships

; --- POLIGON TESTOWY: 3D GAUNTLET (uruchamiany klawiszem 2 / Y z hangaru) ---
; Zwarta arena przed dziobem gracza: eskorta Viper + cele Raider, Nephilim, STRIKER, CRUISER
vp_polygon_ships:
        dc.w  -650,  -40,1250,0,0,1200    ; skrzydlowy Viper #1
        dc.w   650,   40,1300,0,0,1200    ; skrzydlowy Viper #2
        dc.w  -900,   60,2450,1,1,240     ; cel 1: Mara Raider
        dc.w   900,  -60,2550,1,1,240     ; cel 2: Mara Raider
        dc.w  -300,  160,3100,4,1,320     ; cel 3: Bombowiec Nephilim
        dc.w   380, -140,3350,7,1,380     ; cel 4: STRIKER (shp_7.msh)
        dc.w     0,  220,4400,6,1,620     ; cel 5: CRUISER (shp_6.msh)
        dc.w     0,    0,15000,1,1,0
        dc.w     0,    0,15000,1,1,0
        dc.w     0,    0,15000,1,1,0
        dc.w     0,    0,15000,1,1,0
        dc.w     0,    0,15000,1,1,0
        dc.w     0,    0,15000,1,1,0
        dc.w     0,    0,15000,1,1,0
        section code,code
