; ORYGINALNE STALE Z ships.tbl I weapons.tbl (Root_fs2.vp)
TBL_HERC_MAX_VEL    equ 14
TBL_HERC_HULL       equ 112
TBL_MARA_MAX_VEL    equ 14
TBL_MARA_HULL       equ 214
TBL_VALKYRIE_HULL     equ 1000
TBL_SUBACH_WAIT     equ 12
TBL_SUBACH_DMG  equ 28

; --- AI PARAMETERS EXTRACTED FROM MOD TABLES (tools/fs2_ai_extract.py) ---
TBL_AI_ACCURACY_SPREAD  equ 6
TBL_AI_EVASION_DIST     equ 855
TBL_AI_FRIENDLY_MASK    equ 63
TBL_AI_HOSTILE_MASK     equ 63
TBL_AI_STRAFE_AMP       equ 22
TBL_AI_MISSILE_CHANCE   equ 2

; --- SOLARIS v3.0.2 ai_profiles.tbl ---
TBL_SLRS_STALEMATE_DIST     equ 800
TBL_SLRS_CIRCLE_STRAFE_PCT  equ 30
TBL_SLRS_GLIDE_STRAFE_PCT   equ 20
TBL_SLRS_MAX_PLAYER_ATK     equ 3
TBL_SLRS_MAX_MSL_LOCK       equ 2
TBL_SLRS_KILL_PCT           equ 30
TBL_SLRS_AFTERBURN_RECH_X10 equ 15

; --- SOLARIS v3.0.2 iff_defs.tbl / armor.tbl / mflash.tbl (TM-068) ---
TBL_IFF_FRIENDLY_COL        equ 159     ; niebieski (Commonwealth / sojusznik)
TBL_IFF_HOSTILE_COL         equ 190     ; czerwony (Qahtadnan / wrog)
TBL_IFF_NEUTRAL_COL         equ 255     ; bialy (cel / neutralny)
TBL_IFF_LEAD_COL            equ 154     ; cyjan (Lead Indicator FSO)
TBL_ARMOR_LASER_VS_CAP_PCT  equ 45      ; lasery slabiej bija pancerz okretow liniowych
TBL_ARMOR_MSL_VS_CAP_PCT    equ 135     ; rakiety MX-50 silniejsze na okrety liniowe
TBL_MFLASH_SPARK_COUNT      equ 4       ; blysk wylotowy mflash na lufach
