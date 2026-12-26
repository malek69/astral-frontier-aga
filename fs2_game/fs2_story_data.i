; ============================================================================
; MODUL FABULARNY KAMPANII FREESPACE 2 (KOMUNIKATY ZWYCIESTWA SM1-01 .. SM1-10)
; Odprawy i tytuly misji ladowane sa z dysku (m00.pak .. m28.pak)
; oraz z tablicy vp_camp_titles w fs2_campaign_vp.i.
; ============================================================================
        section code,code
        even
fs2_camp_vic_ptrs:
        dc.l    fs2_m0_vic,fs2_m1_vic,fs2_m2_vic,fs2_m3_vic,fs2_m4_vic
        dc.l    fs2_m5_vic,fs2_m6_vic,fs2_m7_vic,fs2_m8_vic,fs2_m9_vic
fs2_m0_vic:    dc.b "SEKTOR CAPELLA ZABEZPIECZONY",0
fs2_m1_vic:    dc.b "KONWOJ OMEGA DOTARL DO CELU",0
fs2_m2_vic:    dc.b "FLOTA SHIVAN ROZBITA ZWYCIESTWO",0
fs2_m3_vic:    dc.b "MGLAWICA OCZYSZCZONA Z SIL WROGA",0
fs2_m4_vic:    dc.b "WEZEL SKOKU OBRONIONY PRZEZ GTVA",0
fs2_m5_vic:    dc.b "BRAMA CAPELLA OCALONA CHWALA GTVA",0
fs2_m6_vic:    dc.b "KONWOJ SHIVAN ROZBITY PRZEZ GTVA",0
fs2_m7_vic:    dc.b "PAS ASTEROID OCZYSZCZONY",0
fs2_m8_vic:    dc.b "KORWETA DEIMOS OCALONA",0
fs2_m9_vic:    dc.b "KAMPANIA UKONCZONA POKOJ W GTVA",0
        even
