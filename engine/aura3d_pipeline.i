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
A3D_PM_ALL      equ $ffff

; ----------------------------------------------------------------------------
; a3d_pipeline_run: wykonuje kolejne aktywne moduly z listy warstw sceny
; Wejscie: a0 = wskaznik na tablice wpisow A3D_PASS (koniec = 0.l)
; ----------------------------------------------------------------------------
a3d_pipeline_run:
        movem.l d0-d1/a0-a1,-(sp)
        move.w  a3d_pass_mask,d1
.ap_lp:
        move.l  (a0)+,a1                ; func_ptr
        move.l  a1,d0
        beq.s   .ap_dn                  ; 0.l = koniec listy warstw!
        move.w  (a0)+,d0                ; mask_bit
        and.w   d1,d0
        beq.s   .ap_skip                ; warstwa wylaczona modyfikatorem
        move.w  (a0)+,d0                ; param_w -> d0.w
        movem.l d1/a0,-(sp)
        jsr     (a1)
        movem.l (sp)+,d1/a0
        bra.s   .ap_lp
.ap_skip:
        addq.l  #2,a0                   ; pomin param_w
        bra.s   .ap_lp
.ap_dn:
        movem.l (sp)+,d0-d1/a0-a1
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
a3d_pass_mask:  dc.w A3D_PM_ALL
        section code,code
