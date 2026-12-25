; KAMPANIA SOLARIS (10 UNIKALNYCH MISJI: FORMACJE, HP, ODPRAWY, RADIO)
        section fs2_vp_camp,data_p
        even
; --- MISJA 0: EYES IN THE DARK (zwiad w mglawicy, lekka eskorta) ---
vp_m0_title: dc.b "EYES IN THE DARK",0
vp_m0_brief: dc.b "PATROL MGLAWICY DURIUS  WYKRYJ ZWIADOWCOW",0
vp_m0_radio: dc.b "ARTEMIS  BRAK SYGNALOW NA RADARZE  OSTROZNIE",0
        even
vp_m0_ships:
        dc.w -2200,-120,1800,0,0,900
        dc.w -1800,100,2100,0,0,900
        dc.w -800,140,2600,1,1,420
        dc.w -200,-140,2900,1,1,420
        dc.w 400,80,3200,1,1,460
        dc.w 900,-100,3500,1,1,460
        dc.w -1200,200,3800,1,1,500
        dc.w 1200,180,4100,4,1,600
        dc.w -400,-220,4400,1,1,480
        dc.w 600,220,4700,1,1,480
        dc.w -1600,0,5000,1,1,520
        dc.w 1600,0,5300,1,1,520
        dc.w 0,160,5700,2,1,780
        dc.w 0,-120,6200,4,1,640

; --- MISJA 1: FORCE YOUR WAY (przelamanie blokady) ---
vp_m1_title: dc.b "FORCE YOUR WAY",0
vp_m1_brief: dc.b "PRZELAM BLOKADE MYSLIWCOW I OSLON ARTEMIS",0
vp_m1_radio: dc.b "ALPHA ONE  BLOKADA PRZED NAMI  PELNY CIAG",0
        even
vp_m1_ships:
        dc.w -2400,-160,1900,0,0,920
        dc.w -2000,120,2200,0,0,920
        dc.w -1400,160,2500,1,1,520
        dc.w -700,-160,2750,2,1,760
        dc.w 0,120,3000,1,1,540
        dc.w 700,-120,3250,2,1,760
        dc.w 1400,180,3500,1,1,540
        dc.w -1000,240,3900,4,1,680
        dc.w 1000,-220,4200,4,1,680
        dc.w -300,0,4600,3,1,920
        dc.w 300,140,4900,1,1,580
        dc.w -1600,-140,5200,1,1,580
        dc.w 1600,140,5600,2,1,820
        dc.w 0,-100,6100,5,1,980

; --- MISJA 2: RED REVOLUTION (zasadzka rebeliantow) ---
vp_m2_title: dc.b "RED REVOLUTION",0
vp_m2_brief: dc.b "ODEPRZYJ ATAK BUNTOWNIKOW NA KONWOJ FLOTY",0
vp_m2_radio: dc.b "DOWODZTWO  ZDRADA W SEKTORZE  CHRON KONWOJ",0
        even
vp_m2_ships:
        dc.w -2600,-200,2000,0,0,940
        dc.w -2200,40,2250,0,0,940
        dc.w -1800,180,2500,4,1,700
        dc.w -1200,-180,2750,4,1,700
        dc.w -600,100,3000,1,1,600
        dc.w 0,-120,3250,2,1,860
        dc.w 600,180,3500,1,1,600
        dc.w 1200,-180,3750,4,1,740
        dc.w 1800,120,4000,1,1,620
        dc.w -900,220,4400,3,1,980
        dc.w 900,-220,4800,3,1,980
        dc.w -1500,0,5200,2,1,880
        dc.w 1500,0,5600,2,1,880
        dc.w 0,160,6200,5,1,1100

; --- MISJA 3: PROSCHEMATA (udzielenie wsparcia skrzydlu Beta) ---
vp_m3_title: dc.b "PROSCHEMATA",0
vp_m3_brief: dc.b "ZNISZCZ BOMBOWCE I KRAZOWNIK UDERZENIOWY",0
vp_m3_radio: dc.b "BETA LEAD  BOMBOWCE NA KURSIE  POTRZEBNY OGNIEN",0
        even
vp_m3_ships:
        dc.w -2500,-140,1850,0,0,960
        dc.w -2100,140,2150,0,0,960
        dc.w -1600,0,2550,2,1,920
        dc.w -800,200,2850,4,1,780
        dc.w 0,-200,3150,4,1,780
        dc.w 800,160,3450,4,1,780
        dc.w 1600,-160,3750,2,1,920
        dc.w -1200,120,4150,1,1,680
        dc.w 1200,-120,4450,1,1,680
        dc.w -400,240,4850,3,1,1100
        dc.w 400,-240,5150,3,1,1100
        dc.w -1900,80,5550,5,1,1180
        dc.w 1900,-80,5850,5,1,1180
        dc.w 0,0,6350,6,1,1450

; --- MISJA 4: POST TENEBRUS (walka w ciemnej mglawicy) ---
vp_m4_title: dc.b "POST TENEBRUS",0
vp_m4_brief: dc.b "PRZECHWYC ESKADRE CIENI PRZED SKOKIEM",0
vp_m4_radio: dc.b "ARTEMIS  ZAKLOCENIA MGLAWICY  STRZELAC NA WIDOK",0
        even
vp_m4_ships:
        dc.w -2300,-180,1900,0,0,960
        dc.w -1900,180,2200,0,0,960
        dc.w -1500,240,2450,1,1,720
        dc.w -900,-240,2700,1,1,720
        dc.w -300,240,2950,2,1,960
        dc.w 300,-240,3200,2,1,960
        dc.w 900,240,3450,4,1,840
        dc.w 1500,-240,3700,4,1,840
        dc.w -1700,0,4150,3,1,1160
        dc.w 1700,0,4550,3,1,1160
        dc.w -800,180,5050,5,1,1240
        dc.w 800,-180,5350,5,1,1240
        dc.w -400,-120,5850,2,1,1000
        dc.w 400,120,6250,6,1,1550

; --- MISJA 5: FALL OF ANGELS (obrona wezla skokowego) ---
vp_m5_title: dc.b "FALL OF ANGELS",0
vp_m5_brief: dc.b "BRON WEZLA NADPRZESTRZENNEGO PRZED FALA",0
vp_m5_radio: dc.b "KONTROLA  NOWE SYGNALY Z PODPRZESTRZENI",0
        even
vp_m5_ships:
        dc.w -2600,-160,1950,0,0,980
        dc.w -2200,160,2250,0,0,980
        dc.w -1800,-200,2550,4,1,880
        dc.w -1200,200,2800,4,1,880
        dc.w -600,-200,3050,4,1,880
        dc.w 0,200,3300,1,1,780
        dc.w 600,-200,3550,1,1,780
        dc.w 1200,200,3800,2,1,1020
        dc.w 1800,-200,4050,2,1,1020
        dc.w -1000,0,4550,3,1,1240
        dc.w 1000,0,4850,3,1,1240
        dc.w -1600,160,5350,5,1,1320
        dc.w 1600,-160,5750,5,1,1320
        dc.w 0,0,6350,6,1,1680

; --- MISJA 6: BLOOD AND ASH (bitwa ciezka) ---
vp_m6_title: dc.b "BLOOD AND ASH",0
vp_m6_brief: dc.b "ZNISZCZ ELITARNE ESKADRY I NISZCZYCIELE",0
vp_m6_radio: dc.b "ARTEMIS  TARCZE POD OGNIE  NIE COFAC SIE",0
        even
vp_m6_ships:
        dc.w -2600,-220,2000,0,0,1000
        dc.w -2200,180,2300,0,0,1000
        dc.w -1700,180,2600,2,1,1080
        dc.w -1100,-180,2850,2,1,1080
        dc.w -500,140,3100,4,1,920
        dc.w 100,-140,3350,4,1,920
        dc.w 700,180,3600,3,1,1300
        dc.w 1300,-180,3850,3,1,1300
        dc.w -1500,0,4350,1,1,840
        dc.w 1500,0,4650,1,1,840
        dc.w -900,240,5150,5,1,1400
        dc.w 900,-240,5550,5,1,1400
        dc.w -300,0,6050,6,1,1750
        dc.w 300,120,6450,6,1,1750

; --- MISJA 7: ESCALATION (uderzenie wyprzedzajace) ---
vp_m7_title: dc.b "ESCALATION",0
vp_m7_brief: dc.b "ROZBIJ FLOTE INWAZYJNA QAHTADNAN",0
vp_m7_radio: dc.b "FLOTA  WSZYSTKIE ESKADRY DO ATAKU  OGNIA",0
        even
vp_m7_ships:
        dc.w -2500,-180,1900,0,0,1020
        dc.w -2100,180,2200,0,0,1020
        dc.w -1900,220,2550,4,1,960
        dc.w -1200,-220,2800,4,1,960
        dc.w -500,220,3050,2,1,1140
        dc.w 200,-220,3300,2,1,1140
        dc.w 900,220,3550,3,1,1380
        dc.w 1600,-220,3800,3,1,1380
        dc.w -1400,0,4300,5,1,1480
        dc.w 1400,0,4650,5,1,1480
        dc.w -800,160,5150,5,1,1480
        dc.w 800,-160,5500,5,1,1480
        dc.w -400,0,6000,6,1,1850
        dc.w 400,140,6450,6,1,1850

; --- MISJA 8: SHADOW WAR (nocny rajd na flagowca) ---
vp_m8_title: dc.b "SHADOW WAR",0
vp_m8_brief: dc.b "ELIMINACJA JEDNOSTKI DOWODZENIA WROGA",0
vp_m8_radio: dc.b "WYWIAD  OKRET FLAGOWY ZIDENTYFIKOWANY",0
        even
vp_m8_ships:
        dc.w -2600,-200,2000,0,0,1040
        dc.w -2200,120,2300,0,0,1040
        dc.w -1800,-160,2600,1,1,920
        dc.w -1200,160,2850,1,1,920
        dc.w -600,-160,3100,4,1,1020
        dc.w 0,160,3350,4,1,1020
        dc.w 600,-160,3600,2,1,1200
        dc.w 1200,160,3850,2,1,1200
        dc.w -1600,240,4350,3,1,1460
        dc.w 1600,-240,4700,3,1,1460
        dc.w -900,0,5200,5,1,1580
        dc.w 900,0,5550,5,1,1580
        dc.w -250,-140,6100,6,1,1950
        dc.w 250,140,6500,6,1,1950

; --- MISJA 9: SURVIVAL (final kampanii Solaris) ---
vp_m9_title: dc.b "SURVIVAL",0
vp_m9_brief: dc.b "OSTATECZNE STARCIE O PRZETRWANIE SOLARIS",0
vp_m9_radio: dc.b "ARTEMIS  CALA FLOTA NA POZYCJACH  POWODZENIA",0
        even
vp_m9_ships:
        dc.w -2600,-180,2000,0,0,1100
        dc.w -2200,140,2300,0,0,1100
        dc.w -1900,200,2600,2,1,1260
        dc.w -1300,-200,2850,2,1,1260
        dc.w -700,200,3100,4,1,1080
        dc.w -100,-200,3350,4,1,1080
        dc.w 500,200,3600,3,1,1540
        dc.w 1100,-200,3850,3,1,1540
        dc.w -1500,0,4350,5,1,1680
        dc.w 1500,0,4700,5,1,1680
        dc.w -900,220,5200,5,1,1680
        dc.w 900,-220,5600,5,1,1680
        dc.w -350,-100,6100,6,1,2150
        dc.w 350,100,6550,6,1,2150
        even
vp_camp_titles: dc.l vp_m0_title,vp_m1_title,vp_m2_title,vp_m3_title,vp_m4_title,vp_m5_title,vp_m6_title,vp_m7_title,vp_m8_title,vp_m9_title
vp_camp_briefs: dc.l vp_m0_brief,vp_m1_brief,vp_m2_brief,vp_m3_brief,vp_m4_brief,vp_m5_brief,vp_m6_brief,vp_m7_brief,vp_m8_brief,vp_m9_brief
vp_camp_radios: dc.l vp_m0_radio,vp_m1_radio,vp_m2_radio,vp_m3_radio,vp_m4_radio,vp_m5_radio,vp_m6_radio,vp_m7_radio,vp_m8_radio,vp_m9_radio
vp_camp_ships: dc.l vp_m0_ships,vp_m1_ships,vp_m2_ships,vp_m3_ships,vp_m4_ships,vp_m5_ships,vp_m6_ships,vp_m7_ships,vp_m8_ships,vp_m9_ships
        section code,code
