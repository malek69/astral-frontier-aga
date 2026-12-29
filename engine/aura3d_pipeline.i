        section code,code
; ============================================================================
; aura3d_pipeline.i - Modularny potok budowy sceny (Render Pass / "Robaczki")
;
; ZASADA ARCHITEKTURY:
;   - 0% zaleznosci od gry (zadnych fs2_*, zadnych solaris_*)
;   - Scena = tabela niezaleznych modulow (8 B/wpis):
;       +0.l  func_ptr (procedura warstwy; parametr d0.w z +6)
;       +4.w  mask_bit (bit 0..15; AND z a3d_pass_mask — 0 = wylaczony!)
;       +6.w  param_w  (opcjonalny parametr dla modulu)
;       Koniec tabeli: func_ptr == 0.
;   - Kolejnosc, laczenie 3D + wektorow N-gon + tla + FX + HUD = sama tabela!
;   - 100% JIT-clean (a3d_pass_mask w aura_bss)
; ============================================================================

A3D_PM_VIEW     equ 1<<0                ; viewport / przygotowanie okna
A3D_PM_SKY      equ 1<<1                ; tlo / mglawica / niebo
A3D_PM_CLEARZ   equ 1<<2                ; czyszczenie Z-bufora
A3D_PM_STARS    equ 1<<3                ; pole gwiazd 3D
A3D_PM_WORLD3D  equ 1<<4                ; obiekty 3D UV (LOD0/LODM/LOD1)
A3D_PM_VECTOR   equ 1<<5                ; warstwa wektorowa N-gon (EON)
A3D_PM_FX       equ 1<<6                ; wiazki, pociski, wybuchy, czasteczki
A3D_PM_HUD      equ 1<<7                ; belki, portret, celownik, napisy
A3D_PM_PRESENT  equ 1<<8                ; C2P -> AGA
A3D_PM_EVEN     equ 1<<14               ; tylko w klatkach parzystych (temporalne!)
A3D_PM_ODD      equ 1<<15               ; tylko w klatkach nieparzystych (temporalne!)
A3D_PM_ALL      equ $3fff               ; kazda klatka (ignoruje parzystosc)

; ----------------------------------------------------------------------------
; a3d_pipeline_run: wykonuje kolejne aktywne moduly z listy warstw sceny
;   Obsluguje maske modyfikatorow a3d_pass_mask ORAZ parzystosc klatek
;   (A3D_PM_EVEN / A3D_PM_ODD = temporalne rozdzielenie ciezkich warstw!).
; Wejscie: a0 = wskaznik na tablice wpisow A3D_PASS (koniec = 0.l)
; ----------------------------------------------------------------------------
a3d_pipeline_run:
        movem.l d0-d2/a0-a1,-(sp)
        move.w  a3d_pass_mask,d1
        move.w  a3d_frame_parity,d2     ; 0 = EVEN, 1 = ODD
.ap_lp:
        move.l  (a0)+,a1                ; func_ptr
        move.l  a1,d0
        beq.s   .ap_dn                  ; 0.l = koniec listy warstw!
        move.w  (a0)+,d0                ; mask_bit
        btst    #14,d0                  ; A3D_PM_EVEN?
        beq.s   .ap_c_odd
        tst.w   d2
        bne.s   .ap_skip
.ap_c_odd:
        btst    #15,d0                  ; A3D_PM_ODD?
        beq.s   .ap_c_msk
        tst.w   d2
        beq.s   .ap_skip
.ap_c_msk:
        and.w   d1,d0
        beq.s   .ap_skip                ; warstwa wylaczona modyfikatorem
        move.w  (a0)+,d0                ; param_w -> d0.w
        movem.l d1-d2/a0,-(sp)
        jsr     (a1)
        movem.l (sp)+,d1-d2/a0
        bra.s   .ap_lp
.ap_skip:
        addq.l  #2,a0                   ; pomin param_w
        bra.s   .ap_lp
.ap_dn:
        movem.l (sp)+,d0-d2/a0-a1
        rts

; ----------------------------------------------------------------------------
; a3d_dlss_update: "Amiga FSR" — adaptacyjna jakosc 2x2 + wektory ruchu kamery
;   * Mierzy czas klatki (hw_vbl_cnt 50 Hz):
;       dt >= 4 VBL (<=12.5 FPS) -> przybliz a3d_2x2_dist (wiecej 2x2, wyzszy FPS!)
;       dt <= 2 VBL (>=25 FPS)   -> oddal a3d_2x2_dist (wiecej 1x1, ostrzejszy obraz!)
;   * Liczy globalny wektor ruchu kamery (a3d_mv_x, a3d_mv_y)
;   * Przelacza parzystosc klatki (a3d_frame_parity: 0 <-> 1)
; ----------------------------------------------------------------------------
a3d_dlss_update:
        movem.l d0-d1,-(sp)
        eor.w   #1,a3d_frame_parity
        addq.l  #1,a3d_frame_cnt

        ; Wektory ruchu ekranu + predykcja nastepnej klatki (yaw/pitch)
        move.w  cam_yaw,d0
        move.w  d0,d1
        sub.w   a3d_prev_yaw,d1
        move.w  d1,a3d_mv_x
        move.w  d0,a3d_prev_yaw
        add.w   d0,d1
        move.w  d1,a3d_pred_yaw

        move.w  cam_pitch,d0
        move.w  d0,d1
        sub.w   a3d_prev_pitch,d1
        move.w  d1,a3d_mv_y
        move.w  d0,a3d_prev_pitch
        add.w   d0,d1
        move.w  d1,a3d_pred_pitch

        ; Czas ostatniej klatki w tikach 50 Hz VBL
        move.w  hw_vbl_cnt+2,d0
        move.w  d0,d1
        sub.w   a3d_dlss_lvbl,d1
        move.w  d0,a3d_dlss_lvbl

        cmp.w   #4,d1
        blt.s   .dl_fast
        ; Ciezkie starcie (<= 12.5 FPS): przyspiesz dalekie obiekty blokami 2x2!
        sub.w   #1000,a3d_2x2_dist
        cmp.w   #4000,a3d_2x2_dist
        bge.s   .dl_dn
        move.w  #4000,a3d_2x2_dist
        bra.s   .dl_dn
.dl_fast:
        cmp.w   #2,d1
        bgt.s   .dl_dn
        ; Lekka scena (>= 25 FPS): podnies ostrosc 1x1!
        add.w   #1000,a3d_2x2_dist
        cmp.w   #18000,a3d_2x2_dist
        ble.s   .dl_dn
        move.w  #18000,a3d_2x2_dist
.dl_dn:
        movem.l (sp)+,d0-d1
        rts

; ----------------------------------------------------------------------------
; a3d_pipeline_enable / a3d_pipeline_disable: wlacz/wylacz modyfikator warstwy
; Wejscie: d0.w = maska bitowa A3D_PM_*
; ----------------------------------------------------------------------------
a3d_pipeline_enable:
        or.w    d0,a3d_pass_mask
        rts

a3d_pipeline_disable:
        not.w   d0
        and.w   d0,a3d_pass_mask
        rts

        section aura_bss,data_p
        even
a3d_pass_mask:    dc.w A3D_PM_ALL
a3d_frame_parity: dc.w 0
a3d_frame_cnt:    dc.l 0
a3d_dlss_lvbl:    dc.w 0
a3d_prev_yaw:     dc.w 0
a3d_prev_pitch:   dc.w 0
a3d_mv_x:         dc.w 0
a3d_mv_y:         dc.w 0
a3d_pred_yaw:     dc.w 0
a3d_pred_pitch:   dc.w 0
        section code,code
