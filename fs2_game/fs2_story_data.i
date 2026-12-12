; ============================================================================
; MODUL FABULARNY KAMPANII ASTRAL FRONTIER (10 MISJI: SM1-01 .. SM1-10)
; ============================================================================
        section code,code
        even
fs2_camp_titles:
        dc.l    fs2_m0_title,fs2_m1_title,fs2_m2_title,fs2_m3_title,fs2_m4_title,fs2_m5_title,fs2_m6_title,fs2_m7_title,fs2_m8_title,fs2_m9_title
fs2_camp_cmd_ptrs:
        dc.l    fs2_m0_cmd0,fs2_m0_cmd1,fs2_m0_cmd2,fs2_m0_cmd3,fs2_m0_cmd4
        dc.l    fs2_m1_cmd0,fs2_m1_cmd1,fs2_m1_cmd2,fs2_m1_cmd3,fs2_m1_cmd4
        dc.l    fs2_m2_cmd0,fs2_m2_cmd1,fs2_m2_cmd2,fs2_m2_cmd3,fs2_m2_cmd4
        dc.l    fs2_m3_cmd0,fs2_m3_cmd1,fs2_m3_cmd2,fs2_m3_cmd3,fs2_m3_cmd4
        dc.l    fs2_m4_cmd0,fs2_m4_cmd1,fs2_m4_cmd2,fs2_m4_cmd3,fs2_m4_cmd4
        dc.l    fs2_m5_cmd0,fs2_m5_cmd1,fs2_m5_cmd2,fs2_m5_cmd3,fs2_m5_cmd4
        dc.l    fs2_m6_cmd0,fs2_m6_cmd1,fs2_m6_cmd2,fs2_m6_cmd3,fs2_m6_cmd4
        dc.l    fs2_m7_cmd0,fs2_m7_cmd1,fs2_m7_cmd2,fs2_m7_cmd3,fs2_m7_cmd4
        dc.l    fs2_m8_cmd0,fs2_m8_cmd1,fs2_m8_cmd2,fs2_m8_cmd3,fs2_m8_cmd4
        dc.l    fs2_m9_cmd0,fs2_m9_cmd1,fs2_m9_cmd2,fs2_m9_cmd3,fs2_m9_cmd4
fs2_camp_mis_ptrs:
        dc.l    fs2_m0_mis0,fs2_m0_mis1,fs2_m0_mis2,fs2_m0_mis3,fs2_m0_mis4
        dc.l    fs2_m1_mis0,fs2_m1_mis1,fs2_m1_mis2,fs2_m1_mis3,fs2_m1_mis4
        dc.l    fs2_m2_mis0,fs2_m2_mis1,fs2_m2_mis2,fs2_m2_mis3,fs2_m2_mis4
        dc.l    fs2_m3_mis0,fs2_m3_mis1,fs2_m3_mis2,fs2_m3_mis3,fs2_m3_mis4
        dc.l    fs2_m4_mis0,fs2_m4_mis1,fs2_m4_mis2,fs2_m4_mis3,fs2_m4_mis4
        dc.l    fs2_m5_mis0,fs2_m5_mis1,fs2_m5_mis2,fs2_m5_mis3,fs2_m5_mis4
        dc.l    fs2_m6_mis0,fs2_m6_mis1,fs2_m6_mis2,fs2_m6_mis3,fs2_m6_mis4
        dc.l    fs2_m7_mis0,fs2_m7_mis1,fs2_m7_mis2,fs2_m7_mis3,fs2_m7_mis4
        dc.l    fs2_m8_mis0,fs2_m8_mis1,fs2_m8_mis2,fs2_m8_mis3,fs2_m8_mis4
        dc.l    fs2_m9_mis0,fs2_m9_mis1,fs2_m9_mis2,fs2_m9_mis3,fs2_m9_mis4
fs2_camp_obj1_ptrs:
        dc.l    fs2_m0_obj1,fs2_m1_obj1,fs2_m2_obj1,fs2_m3_obj1,fs2_m4_obj1,fs2_m5_obj1,fs2_m6_obj1,fs2_m7_obj1,fs2_m8_obj1,fs2_m9_obj1
fs2_camp_obj2_ptrs:
        dc.l    fs2_m0_obj2,fs2_m1_obj2,fs2_m2_obj2,fs2_m3_obj2,fs2_m4_obj2,fs2_m5_obj2,fs2_m6_obj2,fs2_m7_obj2,fs2_m8_obj2,fs2_m9_obj2
fs2_camp_vic_ptrs:
        dc.l    fs2_m0_vic,fs2_m1_vic,fs2_m2_vic,fs2_m3_vic,fs2_m4_vic,fs2_m5_vic,fs2_m6_vic,fs2_m7_vic,fs2_m8_vic,fs2_m9_vic
fs2_m0_title:  dc.b "BELISARIUS PODDAJ SIE",0
fs2_m0_cmd0:   dc.b "DOWODZTWO SOLARIS SEKTOR VEGA",0
fs2_m0_cmd1:   dc.b "WYKRYTO OBECNOSC ESKADR QAHTADNAN W",0
fs2_m0_cmd2:   dc.b "POBLIZU KRAZOWNIKA SCV VALKYRIE",0
fs2_m0_cmd3:   dc.b " ",0
fs2_m0_cmd4:   dc.b " ",0
fs2_m0_mis0:   dc.b "TWOIM ZADANIEM JEST PRZECHWYCENIE",0
fs2_m0_mis1:   dc.b "ZWIADOWCOW KF4 VIPER I OBRONA",0
fs2_m0_mis2:   dc.b "JEDNOSTEK SOJUSZNICZYCH",0
fs2_m0_mis3:   dc.b " ",0
fs2_m0_mis4:   dc.b " ",0
fs2_m0_obj1:   dc.b "CEL ZNISZCZ ZWIADOWCOW QAHTADNAN",0
fs2_m0_obj2:   dc.b "CEL ZNISZCZ OKRET KDN LEVIATHAN",0
fs2_m0_vic:    dc.b "SEKTOR VEGA ZABEZPIECZONY",0
fs2_m1_title:  dc.b "MIEJSCE RYDWANOW",0
fs2_m1_cmd0:   dc.b "WYWIAD SOLARIS ALARMUJE ZE GRUPA",0
fs2_m1_cmd1:   dc.b "UDERZENIOWA QAHTADNAN ZBLIZA SIE DO",0
fs2_m1_cmd2:   dc.b "WEZLA PODPRZESTRZENNEGO",0
fs2_m1_cmd3:   dc.b " ",0
fs2_m1_cmd4:   dc.b " ",0
fs2_m1_mis0:   dc.b "OCHRONA KRAZOWNIKA VALKYRIE PRZED",0
fs2_m1_mis1:   dc.b "FALA BOMBOWCOW ORAZ KRAZOWNIKIEM",0
fs2_m1_mis2:   dc.b "SZTURMOWYM QAHTADNAN",0
fs2_m1_mis3:   dc.b " ",0
fs2_m1_mis4:   dc.b " ",0
fs2_m1_obj1:   dc.b "CEL ODPARCIE FALI UDERZENIOWEJ",0
fs2_m1_obj2:   dc.b "CEL ZNISZCZ KRAZOWNIKI QAHTADNAN",0
fs2_m1_vic:    dc.b "KONWOJ OMEGA DOTARL DO CELU",0
fs2_m2_title:  dc.b "RZYMSKA GAFA",0
fs2_m2_cmd0:   dc.b "GLOWNE SILY QAHTADNAN PRZEKROCZYLY",0
fs2_m2_cmd1:   dc.b "BRAME NADPRZESTRZENNA CZAS NA",0
fs2_m2_cmd2:   dc.b "DECYDUJACE UDERZENIE SOLARIS",0
fs2_m2_cmd3:   dc.b " ",0
fs2_m2_cmd4:   dc.b " ",0
fs2_m2_mis0:   dc.b "ZMASOWANY ATAK NA FLOTE WROGA",0
fs2_m2_mis1:   dc.b "ZNISZCZ ESKADRY OSLONY ORAZ DWA",0
fs2_m2_mis2:   dc.b "NISZCZYCIELE QAHTADNAN",0
fs2_m2_mis3:   dc.b " ",0
fs2_m2_mis4:   dc.b " ",0
fs2_m2_obj1:   dc.b "CEL PRZELAM OBRONE MYSLIWCOW",0
fs2_m2_obj2:   dc.b "CEL ZNISZCZ FLOTE NISZCZYCIELI",0
fs2_m2_vic:    dc.b "FLOTA QAHTADNAN ROZBITA ZWYCIESTWO",0
fs2_m3_title:  dc.b "LEW U DRZWI",0
fs2_m3_cmd0:   dc.b "ROZDZIAL DRUGI ROZPOCZETY ELITARNE",0
fs2_m3_cmd1:   dc.b "ESKADRY QAHTADNAN ZATAKOWALY Z GLEBI",0
fs2_m3_cmd2:   dc.b "MGLAWICY",0
fs2_m3_cmd3:   dc.b " ",0
fs2_m3_cmd4:   dc.b " ",0
fs2_m3_mis0:   dc.b "WSPIERAJ ESKADRE ALFA W OCHRONIE",0
fs2_m3_mis1:   dc.b "KRAZOWNIKA VALKYRIE I PRZECHWYC",0
fs2_m3_mis2:   dc.b "JEDNOSTKE DOWODZENIA WROGA",0
fs2_m3_mis3:   dc.b " ",0
fs2_m3_mis4:   dc.b " ",0
fs2_m3_obj1:   dc.b "CEL ZNISZCZ ESKADRE ZASADZKI",0
fs2_m3_obj2:   dc.b "CEL ZNISZCZ OKRET DOWODZENIA",0
fs2_m3_vic:    dc.b "MGLAWICA OCZYSZCZONA Z SIL WROGA",0
fs2_m4_title:  dc.b "TAJEMNICA TRINITY",0
fs2_m4_cmd0:   dc.b "FLOTA QAHTADNAN PRZEPROWADZA KONTRATAK",0
fs2_m4_cmd1:   dc.b "NA KLUCZOWY WEZEL PODPRZESTRZENNY",0
fs2_m4_cmd2:   dc.b "SOLARIS",0
fs2_m4_cmd3:   dc.b " ",0
fs2_m4_cmd4:   dc.b " ",0
fs2_m4_mis0:   dc.b "UTRZYMAJ POZYCJE WOKOL KRAZOWNIKA",0
fs2_m4_mis1:   dc.b "VALKYRIE I ZNISZCZ CIEZKIE KRAZOWNIKI",0
fs2_m4_mis2:   dc.b "SZTURMOWE QAHTADNAN",0
fs2_m4_mis3:   dc.b " ",0
fs2_m4_mis4:   dc.b " ",0
fs2_m4_obj1:   dc.b "CEL POWSTRZYMAJ BOMBOWCE QAHTADNAN",0
fs2_m4_obj2:   dc.b "CEL ZNISZCZ KRAZOWNIKI SZTURMOWE",0
fs2_m4_vic:    dc.b "WEZEL SKOKU OBRONIONY PRZEZ SOLARIS",0
fs2_m5_title:  dc.b "WIELKIE POLOWANIE",0
fs2_m5_cmd0:   dc.b "OSTATECZNE STARCIE O PRZETRWANIE",0
fs2_m5_cmd1:   dc.b "SOJUSZU SOLARIS CALA FLOTA WCHODZI DO",0
fs2_m5_cmd2:   dc.b "WALKI",0
fs2_m5_cmd3:   dc.b " ",0
fs2_m5_cmd4:   dc.b " ",0
fs2_m5_mis0:   dc.b "ZNISZCZ ELITARNE MYSLIWCE OSLONY",0
fs2_m5_mis1:   dc.b "ORAZ DWA SUPERNISZCZYCIELE QAHTADNAN",0
fs2_m5_mis2:   dc.b "ZANIM DOJDZIE DO SKOKU",0
fs2_m5_mis3:   dc.b " ",0
fs2_m5_mis4:   dc.b " ",0
fs2_m5_obj1:   dc.b "CEL ZNISZCZ ELITE MYSLIWCOW",0
fs2_m5_obj2:   dc.b "CEL ZNISZCZ SUPERNISZCZYCIELE",0
fs2_m5_vic:    dc.b "BRAMA VEGA OCALONA CHWALA SOLARIS",0
fs2_m6_title:  dc.b "NISZCZAC RAVANE",0
fs2_m6_cmd0:   dc.b "ROZDZIAL TRZECI KONTROFENSYWA SOLARIS",0
fs2_m6_cmd1:   dc.b "KORWETA KCV TITAN I KRAZOWNIK VALKYRIE",0
fs2_m6_cmd2:   dc.b "RUSZAJA DO ATAKU",0
fs2_m6_cmd3:   dc.b " ",0
fs2_m6_cmd4:   dc.b " ",0
fs2_m6_mis0:   dc.b "OSLANIAJ KORWETE GTCV KCV TITAN PRZED",0
fs2_m6_mis1:   dc.b "BOMBOWCAMI KB9 HORNET I ZNISZCZ",0
fs2_m6_mis2:   dc.b "NISZCZYCIEL QAHTADNAN",0
fs2_m6_mis3:   dc.b " ",0
fs2_m6_mis4:   dc.b " ",0
fs2_m6_obj1:   dc.b "CEL ZNISZCZ BOMBOWCE KB9 HORNET",0
fs2_m6_obj2:   dc.b "CEL ZNISZCZ NISZCZYCIEL WROGA",0
fs2_m6_vic:    dc.b "KONWOJ QAHTADNAN ROZBITY PRZEZ SOLARIS",0
fs2_m7_title:  dc.b "SZOSTY WSPANIALY",0
fs2_m7_cmd0:   dc.b "WYKRYTO TAJNA BAZE WYPADOWA QAHTADNAN",0
fs2_m7_cmd1:   dc.b "NA SKRAJU SYSTEMU PRZEPROWADZ ZWIAD",0
fs2_m7_cmd2:   dc.b "BOJOWY",0
fs2_m7_cmd3:   dc.b " ",0
fs2_m7_cmd4:   dc.b " ",0
fs2_m7_mis0:   dc.b "PRZECHWYC ESKADRE SZTURMOWA",0
fs2_m7_mis1:   dc.b "KB9 HORNET I ZNISZCZ DWA KRAZOWNIKI",0
fs2_m7_mis2:   dc.b "LINIOWE WROGA",0
fs2_m7_mis3:   dc.b " ",0
fs2_m7_mis4:   dc.b " ",0
fs2_m7_obj1:   dc.b "CEL ZNISZCZ ESKADRE SZTURMOWA",0
fs2_m7_obj2:   dc.b "CEL ZNISZCZ KRAZOWNIKI LINIOWE",0
fs2_m7_vic:    dc.b "PAS ASTEROID OCZYSZCZONY",0
fs2_m8_title:  dc.b "W WIR",0
fs2_m8_cmd0:   dc.b "KORWETA GTCV KCV TITAN ZOSTALA",0
fs2_m8_cmd1:   dc.b "OTOCZONA PRZEZ CIEZKIE BOMBOWCE",0
fs2_m8_cmd2:   dc.b "QAHTADNAN NATYCHMIASTOWA ODSIECZ",0
fs2_m8_cmd3:   dc.b " ",0
fs2_m8_cmd4:   dc.b " ",0
fs2_m8_mis0:   dc.b "ODPARCIE ZMASOWANEGO NALOTU",0
fs2_m8_mis1:   dc.b "KB9 HORNET ORAZ ZNISZCZENIE DWOCH",0
fs2_m8_mis2:   dc.b "OKRETOW FLAGOWYCH QAHTADNAN",0
fs2_m8_mis3:   dc.b " ",0
fs2_m8_mis4:   dc.b " ",0
fs2_m8_obj1:   dc.b "CEL OCHRONA KORWETY KCV TITAN",0
fs2_m8_obj2:   dc.b "CEL ZNISZCZ OKRETY FLAGOWE",0
fs2_m8_vic:    dc.b "KORWETA KCV TITAN OCALONA",0
fs2_m9_title:  dc.b "FINTA PAROWANIE RIPOSTA",0
fs2_m9_cmd0:   dc.b "DECYDUJACA BITWA KAMPANII WSZYSTKIE",0
fs2_m9_cmd1:   dc.b "JEDNOSTKI SOLARIS WCHODZA DO",0
fs2_m9_cmd2:   dc.b "OSTATECZNEGO NATARCIA",0
fs2_m9_cmd3:   dc.b " ",0
fs2_m9_cmd4:   dc.b " ",0
fs2_m9_mis0:   dc.b "ZNISZCZ ELITARNA GARDE QAHTADNAN ORAZ",0
fs2_m9_mis1:   dc.b "OBA SUPERNISZCZYCIELE ZANIM ZAMKNA",0
fs2_m9_mis2:   dc.b "BRAME VEGA",0
fs2_m9_mis3:   dc.b " ",0
fs2_m9_mis4:   dc.b " ",0
fs2_m9_obj1:   dc.b "CEL PRZELAM GARDE QAHTADNAN",0
fs2_m9_obj2:   dc.b "CEL ZNISZCZ SUPERNISZCZYCIELE",0
fs2_m9_vic:    dc.b "KAMPANIA UKONCZONA POKOJ W SOLARIS",0
        even
