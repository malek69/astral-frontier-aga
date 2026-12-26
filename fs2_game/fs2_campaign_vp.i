; KAMPANIA SOLARIS v3.0.2 (WYEKSTRAHOWANA Z ORYGINALNYCH 1.fs2 .. 10.fs2)
        section fs2_vp_camp,data_p
        even
; --- MISJA 0 (1.fs2, 45 obiektow zrodlowych) ---
vp_m0_title: dc.b "EYES IN THE DARK",0
vp_m0_brief: dc.b "PATROL MGLAWICY DURIUS  WYKRYJ ZWIADOWCOW",0
vp_m0_radio: dc.b "ARTEMIS  BRAK SYGNALOW NA RADARZE  OSTROZNIE",0
        even
vp_m0_ships:
        ; 2 skrzydlowych w eskorcie + wrogie eskadry w pelnym pierscieniu 360 stopni na radarze!
        dc.w -720,-60,1100,0,0,780
        dc.w 720,-50,1250,0,0,780
        dc.w -1100,180,3200,1,1,420      ; przod lewo
        dc.w 1150,-140,3500,1,1,420      ; przod prawo
        dc.w 3800,320,1600,1,1,460       ; prawa flanka
        dc.w -3900,-240,1800,1,1,440     ; lewa flanka
        dc.w 4200,-180,-1400,1,1,440     ; prawy tyl
        dc.w -4100,260,-1700,1,1,460     ; lewy tyl
        dc.w 900,380,-3600,1,1,460       ; tyl prawo
        dc.w -1100,-320,-3900,4,1,580    ; tyl lewo
        dc.w 2900,520,5200,4,1,580       ; daleki przod prawo
        dc.w -3100,-360,5600,2,1,720     ; daleki przod lewo
        dc.w 2400,-260,-5400,2,1,720     ; daleki tyl
        dc.w 0,240,6800,3,1,860          ; korweta front

; --- MISJA 1 (2.fs2, 47 obiektow zrodlowych) ---
vp_m1_title: dc.b "FORCE YOUR WAY",0
vp_m1_brief: dc.b "PRZELAM BLOKADE MYSLIWCOW I OSLON ARTEMIS",0
vp_m1_radio: dc.b "ALPHA ONE  BLOKADA PRZED NAMI  PELNY CIAG",0
        even
vp_m1_ships:
        dc.w -2400,4,4417,0,0,855
        dc.w -1366,149,1900,0,0,855
        dc.w 90,-106,5932,6,1,1534
        dc.w 165,105,5917,1,1,483
        dc.w 195,106,5915,1,1,483
        dc.w 1054,240,6101,1,1,483
        dc.w 1121,-240,6154,6,1,1534
        dc.w 1368,105,6177,1,1,483
        dc.w 1569,240,6213,1,1,483
        dc.w 1637,-240,6266,6,1,1534
        dc.w 1884,105,6288,1,1,483
        dc.w 2085,240,6324,1,1,483
        dc.w 2152,-240,6377,6,1,1534
        dc.w 2400,105,6400,1,1,483

; --- MISJA 2 (3.fs2, 67 obiektow zrodlowych) ---
vp_m2_title: dc.b "RED REVOLUTION",0
vp_m2_brief: dc.b "ODEPRZYJ ATAK BUNTOWNIKOW NA KONWOJ FLOTY",0
vp_m2_radio: dc.b "DOWODZTWO  ZDRADA W SEKTORZE  CHRON KONWOJ",0
        even
vp_m2_ships:
        dc.w 300,31,5065,4,0,727
        dc.w 2400,240,1900,0,0,929
        dc.w -2378,23,5836,1,1,525
        dc.w -33,-240,6285,6,1,1666
        dc.w -198,162,6400,1,1,525
        dc.w -112,162,6381,1,1,525
        dc.w -296,162,6378,1,1,525
        dc.w -2376,162,5818,4,1,727
        dc.w -2361,162,5815,4,1,727
        dc.w -2400,162,5815,4,1,727
        dc.w 549,162,5577,4,1,727
        dc.w 455,162,5593,4,1,727
        dc.w 513,162,5527,1,1,525
        dc.w 532,162,5533,1,1,525

; --- MISJA 3 (4.fs2, 23 obiektow zrodlowych) ---
vp_m3_title: dc.b "PROSCHEMATA",0
vp_m3_brief: dc.b "ZNISZCZ BOMBOWCE I KRAZOWNIK UDERZENIOWY",0
vp_m3_radio: dc.b "BETA LEAD  BOMBOWCE NA KURSIE  POTRZEBNY OGIEN",0
        even
vp_m3_ships:
        dc.w -311,-99,4555,4,0,784
        dc.w -336,-99,4581,4,0,784
        dc.w 144,-240,3093,5,1,1395
        dc.w 69,240,2476,1,1,566
        dc.w 100,239,2455,1,1,566
        dc.w 5,240,2391,4,1,784
        dc.w 36,239,2370,4,1,784
        dc.w 2400,75,1900,5,1,1395
        dc.w 487,93,2139,5,1,1395
        dc.w -499,74,2487,4,1,784
        dc.w -459,74,2518,4,1,784
        dc.w -1981,60,6368,6,1,1798
        dc.w -2378,-68,6400,6,1,1798
        dc.w -2400,6,6110,6,1,1798

; --- MISJA 4 (5.fs2, 86 obiektow zrodlowych) ---
vp_m4_title: dc.b "POST TENEBRUS",0
vp_m4_brief: dc.b "PRZECHWYC ESKADRE CIENI PRZED SKOKIEM",0
vp_m4_radio: dc.b "ARTEMIS  ZAKLOCENIA MGLAWICY  STRZELAC NA WIDOK",0
        even
vp_m4_ships:
        dc.w -2085,-162,4349,0,0,1076
        dc.w -2400,-119,6112,0,0,1076
        dc.w 2400,-163,6400,6,1,1930
        dc.w 826,-240,6110,4,1,842
        dc.w 852,-239,6049,4,1,842
        dc.w 850,-239,6176,4,1,842
        dc.w 869,-239,6114,4,1,842
        dc.w 1916,-234,6227,1,1,608
        dc.w 1886,-234,6174,1,1,608
        dc.w 1943,-234,6180,1,1,608
        dc.w 1917,-234,6137,1,1,608
        dc.w -657,43,1900,6,1,1930
        dc.w -1123,137,3604,6,1,1930
        dc.w -1010,240,5361,1,1,608

; --- MISJA 5 (6.fs2, 34 obiektow zrodlowych) ---
vp_m5_title: dc.b "FALL OF ANGELS",0
vp_m5_brief: dc.b "BRON WEZLA NADPRZESTRZENNEGO PRZED FALA",0
vp_m5_radio: dc.b "KONTROLA  NOWE SYGNALY Z PODPRZESTRZENI",0
        even
vp_m5_ships:
        dc.w 1721,-226,6059,0,0,1150
        dc.w -546,-191,5964,5,0,1600
        dc.w -831,239,5517,1,1,650
        dc.w -816,240,5449,1,1,650
        dc.w 1840,-225,5252,5,1,1600
        dc.w 983,-229,5025,1,1,650
        dc.w 1000,-229,5087,1,1,650
        dc.w 1011,-229,4936,1,1,650
        dc.w 1714,62,4465,5,1,1600
        dc.w -2400,-229,1900,6,1,2062
        dc.w 2400,-225,6345,5,1,1600
        dc.w 1599,-218,6227,1,1,650
        dc.w 1672,-240,6400,1,1,650
        dc.w 1739,-229,6358,1,1,650

; --- MISJA 6 (7.fs2, 108 obiektow zrodlowych) ---
vp_m6_title: dc.b "BLOOD AND ASH",0
vp_m6_brief: dc.b "ZNISZCZ ELITARNE ESKADRY I NISZCZYCIELE",0
vp_m6_radio: dc.b "ARTEMIS  TARCZE POD OGNIEM  NIE COFAC SIE",0
        even
vp_m6_ships:
        dc.w 1424,240,4897,0,0,1223
        dc.w -2400,-185,4120,2,0,1090
        dc.w 2298,-240,5225,5,1,1702
        dc.w -1463,-41,6145,1,1,691
        dc.w -1424,-41,6205,1,1,691
        dc.w -1494,-41,6188,1,1,691
        dc.w 371,-183,2186,1,1,691
        dc.w 404,-183,2099,1,1,691
        dc.w 2400,-194,4950,5,1,1702
        dc.w -1557,-41,6340,1,1,691
        dc.w -1517,-41,6400,1,1,691
        dc.w -1577,-41,6386,1,1,691
        dc.w 124,-41,1958,4,1,957
        dc.w 84,-41,1900,4,1,957

; --- MISJA 7 (8.fs2, 41 obiektow zrodlowych) ---
vp_m7_title: dc.b "ESCALATION",0
vp_m7_brief: dc.b "ROZBIJ FLOTE INWAZYJNA QAHTADNAN",0
vp_m7_radio: dc.b "FLOTA  WSZYSTKIE ESKADRY DO ATAKU  OGNIA",0
        even
vp_m7_ships:
        dc.w -37,-91,2180,0,0,1297
        dc.w -464,-93,1900,0,0,1297
        dc.w 2400,-86,5562,6,1,2326
        dc.w -2400,240,5085,5,1,1804
        dc.w -1204,-231,5546,4,1,1015
        dc.w -1213,-240,5610,4,1,1015
        dc.w -1225,-232,5506,4,1,1015
        dc.w -1232,-239,5569,4,1,1015
        dc.w -1496,-127,5725,1,1,733
        dc.w -1515,-127,5686,1,1,733
        dc.w -1481,-127,5666,1,1,733
        dc.w -1500,-127,5635,1,1,733
        dc.w 1533,-5,6400,4,1,1015
        dc.w 1551,-5,6346,4,1,1015

; --- MISJA 8 (9.fs2, 70 obiektow zrodlowych) ---
vp_m8_title: dc.b "SHADOW WAR",0
vp_m8_brief: dc.b "ELIMINACJA JEDNOSTKI DOWODZENIA WROGA",0
vp_m8_radio: dc.b "WYWIAD  OKRET FLAGOWY ZIDENTYFIKOWANY",0
        even
vp_m8_ships:
        dc.w 2099,-240,6091,0,0,1370
        dc.w 2000,-103,6400,0,0,1370
        dc.w 2309,-19,3076,4,1,1072
        dc.w 2202,-19,3055,4,1,1072
        dc.w 2400,-19,3037,4,1,1072
        dc.w 1596,-19,3068,4,1,1072
        dc.w 1490,-19,3047,4,1,1072
        dc.w 1687,-19,3029,4,1,1072
        dc.w -2400,8,2618,6,1,2458
        dc.w 2106,240,1900,5,1,1907
        dc.w -894,-21,2837,1,1,774
        dc.w -1026,-21,2820,1,1,774
        dc.w -785,-21,2812,1,1,774
        dc.w -959,-21,2785,1,1,774

; --- MISJA 9 (10.fs2, 25 obiektow zrodlowych) ---
vp_m9_title: dc.b "SURVIVAL",0
vp_m9_brief: dc.b "OSTATECZNE STARCIE O PRZETRWANIE SOLARIS",0
vp_m9_radio: dc.b "ARTEMIS  CALA FLOTA NA POZYCJACH  POWODZENIA",0
        even
vp_m9_ships:
        dc.w 2400,237,1900,3,0,1538
        dc.w 2400,240,1900,0,0,1444
        dc.w -155,204,5894,1,1,816
        dc.w -1638,-91,6400,5,1,2009
        dc.w -1154,-240,6249,1,1,816
        dc.w -1249,-240,6269,1,1,816
        dc.w -1197,-240,6234,1,1,816
        dc.w -710,-207,6336,4,1,1130
        dc.w -850,-207,6355,4,1,1130
        dc.w -798,-207,6320,4,1,1130
        dc.w -875,-207,6340,4,1,1130
        dc.w -2305,220,6215,1,1,816
        dc.w -2400,220,6235,1,1,816
        dc.w -2392,220,6199,1,1,816

        even
vp_camp_titles: dc.l vp_m0_title,vp_m1_title,vp_m2_title,vp_m3_title,vp_m4_title,vp_m5_title,vp_m6_title,vp_m7_title,vp_m8_title,vp_m9_title
vp_camp_briefs: dc.l vp_m0_brief,vp_m1_brief,vp_m2_brief,vp_m3_brief,vp_m4_brief,vp_m5_brief,vp_m6_brief,vp_m7_brief,vp_m8_brief,vp_m9_brief
vp_camp_radios: dc.l vp_m0_radio,vp_m1_radio,vp_m2_radio,vp_m3_radio,vp_m4_radio,vp_m5_radio,vp_m6_radio,vp_m7_radio,vp_m8_radio,vp_m9_radio
vp_camp_ships: dc.l vp_m0_ships,vp_m1_ships,vp_m2_ships,vp_m3_ships,vp_m4_ships,vp_m5_ships,vp_m6_ships,vp_m7_ships,vp_m8_ships,vp_m9_ships
        section code,code
