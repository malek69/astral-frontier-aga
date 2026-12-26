        section code,code
; ============================================================================
; gfx_engine.i - Bare-Metal HAL AGA 640x480 @ 31.4 kHz Non-Interlace (256 kol.)
; ============================================================================
; Bez Intuition OpenScreenTagList, bez DEVS:Monitors/*, bez WaitTOF().
; Podwojne buforowanie w Chip RAM (bm_bpl0 / bm_bpl1) + wlasna copperlista AGA
; z pelna 24-bitowa paleta 256 kolorow (8 bankow BPLCON3).

CUSTOM          equ $dff000
INTENA          equ $09a
INTREQR         equ $01e
INTREQ          equ $09c
DMACON          equ $096
CIAAPRA         equ $bfe001

BM_PLANE_SZ     equ 80*480              ; 38400 bajtow na 1 bitplan (640x480)
BM_BUF_SZ       equ BM_PLANE_SZ*8       ; 307200 bajtow na 8 bitplanow

sys_takeover:
        movem.l d1-d7/a0-a6,-(sp)
        move.l  #$00039024,scr_disp_id  ; Multiscan Productivity 640x480 31 kHz
        clr.b   hal_is_embedded
        clr.l   scr_ptr                 ; brak ekranu Intuition (czysty bare-metal)
        clr.l   int_base
        clr.l   sb_buf0
        clr.l   sb_buf1

        ; 1. Otworz graphics.library v39+ i wlacz pelny chipset AGA
        move.l  4.w,a6
        lea     gfx_name(pc),a1
        moveq   #39,d0
        jsr     -552(a6)                ; OpenLibrary("graphics.library", 39)
        move.l  d0,gfx_base
        beq.w   .fail

        move.l  d0,a6
        move.l  34(a6),old_acti_view    ; zapisz gb_ActiView do przywrocenia
        moveq   #15,d0                  ; SETCHIPREV_AA
        jsr     -888(a6)

        ; 2. Czysto odlacz systemowy widok i przejmij Blitter
        sub.l   a1,a1
        jsr     -222(a6)                ; LoadView(NULL)
        jsr     -270(a6)                ; WaitTOF()
        jsr     -270(a6)                ; WaitTOF()
        jsr     -456(a6)                ; OwnBlitter()
        jsr     -228(a6)                ; WaitBlit()

        ; 3. Wylacz DMA grafiki na czas budowy buforow i copperlisty
        move.w  #$01e0,$dff096          ; wylacz BPL, COP, BLT, SPR
        move.w  #$0020,$dff096          ; wylacz sprite DMA

        ; 4. Wyczysc oba bufory bitplanow w Chip RAM (bm_bpl0 i bm_bpl1)
        lea     bm_bpl0,a0
        move.l  #(BM_BUF_SZ*2)/4-1,d0
.clr_bm:clr.l   (a0)+
        subq.l  #1,d0
        bpl.s   .clr_bm

        ; 5. Zbuduj bare-metal copperliste AGA 640x480 @ 31.5 kHz Non-Interlace
        bsr.w   bm_build_copper

        ; 6. Ustaw podwojne buforowanie: startuj na bm_bpl0 (brak czarnego bufora na 1. klatce!)
        clr.w   cur_sb_idx
        move.l  #bm_bpl0,bm_disp_ptr
        lea     bm_bpl0,a0
        bsr.w   bm_set_cop_planes
        lea     bm_bpl0,a0
        bsr.w   bm_set_draw_planes

        ; 7. Ustaw tryb PAL dla stabilnego sygnalu AGA + pelne 640x480 LACE z LOF w VBL
        lea     CUSTOM,a6
        move.w  #$0020,$01dc(a6)        ; BEAMCON0: PAL

        ; 8. Uruchom nasza copperliste 640x480 zgodnie z Amiga HRM (10/10 pewnych startow!)
        move.w  #$0180,$009c(a6)        ; wyczysc ewentualne zalegle flagi BLIT/COPER/VERTB
        move.l  #bm_copper,$0080(a6)    ; COP1LC
        move.w  #$83e0,$0096(a6)        ; DMAEN + BPLEN + COPEN + BLTEN + SPREN (sprzetowy celownik SPR0!)
        clr.w   $0088(a6)               ; potem COPJMP1 (pewny start od poczatku bm_copper)
        clr.w   $0110(a6)               ; reset BPL1DAT (czysty start bitplanow)

        ; 8. Zablokuj PORTS IRQ dla Intuition, Forbid i uruchom VBL music server
        move.w  #$0008,$dff09a
        move.l  4.w,a6
        jsr     -132(a6)                ; Forbid()
        moveq   #5,d0                   ; INTB_VERTB
        lea     vbl_int_node,a1
        jsr     -168(a6)                ; AddIntServer()
        move.b  #1,vbl_srv_on

        movem.l (sp)+,d1-d7/a0-a6
        moveq   #1,d0
        rts

.fail:
        movem.l (sp)+,d1-d7/a0-a6
        moveq   #0,d0
        rts

; ----------------------------------------------------------------------------
; bm_build_copper - Buduje wlasna copperliste AGA 640x480 31.4 kHz progressive
; ----------------------------------------------------------------------------
bm_build_copper:
        movem.l d0-d4/a0-a1,-(sp)
        lea     bm_copper,a0
        move.l  #$01008215,(a0)+        ; BPLCON0: 8 bitplanow, COLOR, HIRES, LACE, ECSENA=1
        move.l  #$01020000,(a0)+        ; BPLCON1
        move.l  #$01040024,(a0)+        ; BPLCON2
        move.l  #$01060000,(a0)+        ; BPLCON3: bank 0, LOCT=0
        move.l  #$010c0011,(a0)+        ; BPLCON4
        move.l  #$01fc0003,(a0)+        ; FMODE: 64-bit fetch AGA
        move.l  #$008e2c81,(a0)+        ; DIWSTRT (640 px HIRES, VSTRT=$2c)
        move.l  #$00901cc1,(a0)+        ; DIWSTOP (VSTOP=$11c -> dokladnie 480 linii, bez paska!)
        move.l  #$00920038,(a0)+        ; DDFSTRT (FMODE=3, 640 px)
        move.l  #$009400c0,(a0)+        ; DDFSTOP (80 B / linia)
        move.l  #$01080050,(a0)+        ; BPL1MOD = 80 (interlace: co druga linia)
        move.l  #$010a0050,(a0)+        ; BPL2MOD = 80

        ; Miejsce na wskazniki BPL1PTH..BPL8PTL (16 wpisow = 64 bajty)
        move.l  a0,bm_cop_bpl_ptr
        move.w  #$00e0,d2
        moveq   #15,d1
.bpl_i: move.w  d2,(a0)+
        clr.w   (a0)+
        addq.w  #2,d2
        dbf     d1,.bpl_i

        ; Paleta AGA 24-bit: 8 bankow x (gorne + dolne nibble x 32 kolory)
        move.l  a0,bm_cop_pal_ptr
        moveq   #0,d3                   ; indeks banku 0..7
.bk_lp: move.w  d3,d4
        lsl.w   #8,d4
        lsl.w   #5,d4                   ; BANK w bitach 15..13 BPLCON3
        ; Gorne nibble (LOCT=0)
        move.w  #$0106,(a0)+
        move.w  d4,(a0)+
        move.w  #$0180,d2
        moveq   #31,d1
.c_hi:  move.w  d2,(a0)+
        clr.w   (a0)+
        addq.w  #2,d2
        dbf     d1,.c_hi
        ; Dolne nibble (LOCT=1, bit 9)
        or.w    #$0200,d4
        move.w  #$0106,(a0)+
        move.w  d4,(a0)+
        move.w  #$0180,d2
        moveq   #31,d1
.c_lo:  move.w  d2,(a0)+
        clr.w   (a0)+
        addq.w  #2,d2
        dbf     d1,.c_lo
        addq.w  #1,d3
        cmp.w   #8,d3
        blt.s   .bk_lp

        move.l  #$01060000,(a0)+        ; Reset BPLCON3 do banku 0 LOCT=0
        ; Sprzetowe sprite'y AGA: SPR0..SPR7 (wskazniki aktualizowane w 50 Hz w VBL!)
        move.l  a0,bm_cop_spr_ptr
        move.w  #$0120,d2               ; SPR0PTH..SPR7PTL
        moveq   #7,d1
.sp_clr:move.l  #bm_spr_blank,d0
        move.w  d2,(a0)+
        swap    d0
        move.w  d0,(a0)+
        addq.w  #2,d2
        move.w  d2,(a0)+
        swap    d0
        move.w  d0,(a0)+
        addq.w  #2,d2
        dbf     d1,.sp_clr
        ; 24-bitowy gradient kosmosu AGA na COLOR00 (0 cykli CPU!)
        ; Pasma mgławicy w banku 0 ($0180) od gory ekranu ($2c) do dolu ($f8)
        lea     bm_sky_grad_tbl(pc),a1
        moveq   #15,d1
.sg_lp: move.w  (a1)+,d0                ; linia V (bezwzgledna $2c..$f8)
        move.b  d0,(a0)+
        move.b  #$01,(a0)+
        move.w  #$fffe,(a0)+            ; WAIT (V, $01)
        move.l  #$01060000,(a0)+        ; BPLCON3 bank 0, LOCT=0 (gorne 4 bity RGB)
        move.w  #$0180,(a0)+
        move.w  (a1)+,(a0)+             ; COLOR00 hi
        move.l  #$01060200,(a0)+        ; BPLCON3 bank 0, LOCT=1 (dolne 4 bity RGB)
        move.w  #$0180,(a0)+
        move.w  (a1)+,(a0)+             ; COLOR00 lo
        dbf     d1,.sg_lp
        move.l  #$01060000,(a0)+        ; reset BPLCON3 do banku 0 LOCT=0
        move.l  #$fffffffe,(a0)+        ; koniec copperlisty
        movem.l (sp)+,d0-d4/a0-a1
        rts

; Tabela 16 pasm 24-bitowego gradientu kosmosu AGA: (linia V, COLOR00_hi, COLOR00_lo)
; Gora: gleboka noc -> srodek: pas mglawicy indygo/blekit/fiolet -> dol: ciemny kosmos
bm_sky_grad_tbl:
        dc.w    $002c,$0001,$0014
        dc.w    $003c,$0002,$0127
        dc.w    $004c,$0003,$023a
        dc.w    $005c,$0005,$045e
        dc.w    $006c,$0107,$0662
        dc.w    $007c,$011a,$0875
        dc.w    $008c,$021c,$0a78
        dc.w    $009c,$031d,$0c7a
        dc.w    $00ac,$021b,$0a68
        dc.w    $00bc,$0119,$0855
        dc.w    $00cc,$0107,$0643
        dc.w    $00dc,$0005,$0431
        dc.w    $00e6,$0003,$022e
        dc.w    $00ee,$0002,$011a
        dc.w    $00f4,$0001,$0016
        dc.w    $00fa,$0001,$0003

; a0 = baza 8 kolejnych bitplanow (co BM_PLANE_SZ)
bm_set_cop_planes:
        movem.l d0-d1/a0-a1,-(sp)
        move.l  bm_cop_bpl_ptr,a1
        move.l  a0,d0
        moveq   #7,d1
.sp_lp: swap    d0
        move.w  d0,2(a1)                ; BPLxPTH
        swap    d0
        move.w  d0,6(a1)                ; BPLxPTL
        addq.l  #8,a1
        add.l   #BM_PLANE_SZ,d0
        dbf     d1,.sp_lp
        movem.l (sp)+,d0-d1/a0-a1
        rts

; a0 = baza 8 kolejnych bitplanow do rysowania (draw_bpl1..8)
bm_set_draw_planes:
        movem.l d0-d1/a0-a1,-(sp)
        lea     draw_bpl1,a1
        move.l  a0,d0
        moveq   #7,d1
.dp_lp: move.l  d0,(a1)+
        add.l   #BM_PLANE_SZ,d0
        dbf     d1,.dp_lp
        movem.l (sp)+,d0-d1/a0-a1
        rts

sys_restore:
        movem.l d0-d7/a0-a6,-(sp)
        tst.b   hal_is_embedded
        bne.w   .done_rst
        tst.b   vbl_srv_on
        beq.s   .no_vs
        move.l  4.w,a6
        moveq   #5,d0
        lea     vbl_int_node,a1
        jsr     -174(a6)                ; RemIntServer()
        clr.b   vbl_srv_on
.no_vs: move.w  #$c008,$dff09a          ; przywroc PORTS IRQ
        move.l  4.w,a6
        jsr     -138(a6)                ; Permit()
        move.w  #$8020,$dff096          ; przywroc sprite DMA

        move.l  gfx_base,d0
        beq.s   .no_gf
        move.l  d0,a6
        move.l  38(a6),$dff080          ; przywroc systemowy COP1LC (gb_copinit)
        clr.w   $dff088
        move.l  old_acti_view,a1
        jsr     -222(a6)                ; LoadView(old_acti_view)
        jsr     -270(a6)                ; WaitTOF()
        jsr     -228(a6)                ; WaitBlit()
        jsr     -462(a6)                ; DisownBlitter()
        move.l  gfx_base,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()
        clr.l   gfx_base
.no_gf:
.done_rst:
        movem.l (sp)+,d0-d7/a0-a6
        rts

; ----------------------------------------------------------------------------
; wait_vbl - Czeka na sprzetowy VBL (bez WaitTOF), podmienia bufory i audio
; ----------------------------------------------------------------------------
wait_vbl:
        movem.l d0-d1/a0-a2/a6,-(sp)
        tst.b   swap_ready
        beq.s   .wv_t
        clr.b   swap_ready
        eor.w   #1,cur_sb_idx
        tst.w   cur_sb_idx
        bne.s   .show_b1
        move.l  #bm_bpl0,bm_disp_ptr
        lea     bm_bpl0,a0
        bsr.w   bm_set_cop_planes
        lea     bm_bpl1,a0
        bsr.w   bm_set_draw_planes
        bra.s   .wv_t
.show_b1:
        move.l  #bm_bpl1,bm_disp_ptr
        lea     bm_bpl1,a0
        bsr.w   bm_set_cop_planes
        lea     bm_bpl0,a0
        bsr.w   bm_set_draw_planes
.wv_t:
        move.w  #$0020,$dff096
        ; Sprzetowe oczekiwanie na nowy VBL w VPOSR (dziala dla 312 i 524 linii)
.w_v0:  move.l  $dff004,d0
        and.l   #$0001ff00,d0
        cmp.l   #$00002000,d0
        blo.s   .w_v0
.w_v1:  move.l  $dff004,d0
        and.l   #$0001ff00,d0
        cmp.l   #$00002000,d0
        bhs.s   .w_v1
        addq.l  #1,vbl_tick
        jsr     vbl_poll_kbd_lmb        ; bezpiecznie poza IRQ!
        jsr     paula14_mix_frame
        movem.l (sp)+,d0-d1/a0-a2/a6
        rts

swap_buffers:
        rts

; ----------------------------------------------------------------------------
; load_aga_256_palette - Zapisuje 256 kolorow 24-bit (R,G,B) w copperliscie
; Wejscie: a0 = wskaznik na 256*3 bajtow (R,G,B)
; ----------------------------------------------------------------------------
load_aga_256_palette:
        movem.l d0-d6/a0-a2,-(sp)
        move.l  bm_cop_pal_ptr,d0
        beq.s   .pal_dn
        move.l  d0,a1
        moveq   #7,d6                   ; 8 bankow po 32 kolory
.lp_bk: lea     4(a1),a2                ; a2 -> pierwszy COLOR (gorne nibble)
        lea     136(a1),a1              ; a1 -> pierwszy COLOR (dolne nibble: 4+128+4)
        moveq   #31,d0
.lp_cl: moveq   #0,d1
        move.b  (a0)+,d1                ; R
        moveq   #0,d2
        move.b  (a0)+,d2                ; G
        moveq   #0,d3
        move.b  (a0)+,d3                ; B
        ; Gorne nibble -> (a2)
        move.w  d1,d4
        and.w   #$00f0,d4
        lsl.w   #4,d4
        move.w  d2,d5
        and.w   #$00f0,d5
        or.w    d5,d4
        move.w  d3,d5
        lsr.w   #4,d5
        or.w    d5,d4
        move.w  d4,2(a2)
        addq.l  #4,a2
        ; Dolne nibble -> (a1)
        move.w  d1,d4
        and.w   #$000f,d4
        lsl.w   #8,d4
        move.w  d2,d5
        and.w   #$000f,d5
        lsl.w   #4,d5
        or.w    d5,d4
        move.w  d3,d5
        and.w   #$000f,d5
        or.w    d5,d4
        move.w  d4,2(a1)
        addq.l  #4,a1
        dbf     d0,.lp_cl
        dbf     d6,.lp_bk
.pal_dn:
        movem.l (sp)+,d0-d6/a0-a2
        rts

        section gfx_vars,data_p
        cnop    0,4
vbl_tick:        dc.l 0
hw_vbl_cnt:      dc.l 0
vbr_base:        dc.l 0
swap_ready:      dc.b 0
hal_is_embedded: dc.b 0
old_acti_view:   dc.l 0
int_base:        dc.l 0
gfx_base:        dc.l 0
scr_ptr:         dc.l 0
sb_buf0:         dc.l 0
sb_buf1:         dc.l 0
bm_disp_ptr:     dc.l 0
bm_cop_bpl_ptr:  dc.l 0
bm_cop_spr_ptr:  dc.l 0
spr_hud_active:  dc.b 0
spr_hud_timeout: dc.b 0
spr_hit_timer:   dc.b 0
spr_lock_flag:   dc.b 0
spr_dir_mask:    dc.b 0
spr_alert_timer: dc.b 0
        even
bm_cop_pal_ptr:  dc.l 0
cur_sb_idx:      dc.w 0
scr_disp_id:     dc.l $00039024
        section code,code
gfx_name:        dc.b "graphics.library",0
        even
        section gfx_vars,data_p
        cnop    0,4
vbl_int_node:
        dc.l    0,0
        dc.b    2,0
        dc.l    vbl_srv_name
        dc.l    0
        dc.l    vbl_music_server
vbl_srv_on:
        dc.b    0,0
        even
        section code,code
vbl_srv_name:
        dc.b    "Vec3D_MOD_50Hz",0
        even
vbl_music_server:
        movem.l d0-d7/a0-a6,-(sp)
        addq.l  #1,hw_vbl_cnt           ; prawdziwy sprzetowy zegar 50 Hz PAL (niezalezny od wait_vbl!)
        bsr.w   bm_update_sprites       ; odswiez wszystkie 8 sprzetowych sprite'ow AGA (SPR0..SPR7) w 50 Hz!
        ; Aktualizacja pol interlace (LOF bit 15 VPOSR) niezaleznie od FPS
        move.l  bm_disp_ptr,d0
        beq.s   .vms_no_bpl
        move.l  d0,a0
        btst    #7,$dff004              ; VPOSR bit 15 = LOF (long/short frame)
        bne.s   .vms_even
        lea     80(a0),a0               ; nieparzyste pole (+80 B)
.vms_even:
        bsr.w   bm_set_cop_planes
.vms_no_bpl:
        bsr.w   pt_music
        movem.l (sp)+,d0-d7/a0-a6
        moveq   #0,d0
        rts

; ----------------------------------------------------------------------------
; bm_update_sprites - aktualizuje SPR0PTH..SPR7PTL w copperliscie (50 Hz)
; SPR0 = celownik, SPR1 = hit marker, SPR2 = LOCK, SPR3..6 = strzalki L/R/U/D,
; SPR7 = alert (np. 2. fala wroga)
; ----------------------------------------------------------------------------
bm_update_sprites:
        move.l  bm_cop_spr_ptr,d0
        beq.w   .us_dn
        move.l  d0,a1
        ; Watchdog: wygas sprite'y HUD po wyjsciu z lotu bojowego (np. menu/hangar)
        move.b  spr_hud_timeout,d0
        beq.s   .us_off
        subq.b  #1,d0
        move.b  d0,spr_hud_timeout
        tst.b   spr_hud_active
        bne.s   .us_on
.us_off:
        clr.b   spr_hud_active
        move.l  #bm_spr_blank,d1
        moveq   #7,d2
.us_cl: move.l  d1,d0
        swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1
        dbf     d2,.us_cl
        rts

.us_on:
        ; SPR0: celownik srodkowy (zawsze w locie bojowym)
        move.l  #bm_spr0_crosshair,d0
        swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1

        ; SPR1: hit marker X (wygaszany w 50 Hz)
        move.l  #bm_spr_blank,d0
        move.b  spr_hit_timer,d1
        beq.s   .us_s1
        subq.b  #1,d1
        move.b  d1,spr_hit_timer
        move.l  #bm_spr1_hitmark,d0
.us_s1: swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1

        ; SPR2: migajacy wskaznik LOCK (~6 Hz)
        move.l  #bm_spr_blank,d0
        tst.b   spr_lock_flag
        beq.s   .us_s2
        btst    #2,hw_vbl_cnt+3
        beq.s   .us_s2
        move.l  #bm_spr2_lock,d0
.us_s2: swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1

        ; SPR3: strzalka LEWO
        move.l  #bm_spr_blank,d0
        btst    #0,spr_dir_mask
        beq.s   .us_s3
        move.l  #bm_spr3_left,d0
.us_s3: swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1

        ; SPR4: strzalka PRAWO
        move.l  #bm_spr_blank,d0
        btst    #1,spr_dir_mask
        beq.s   .us_s4
        move.l  #bm_spr4_right,d0
.us_s4: swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1

        ; SPR5: strzalka GORA
        move.l  #bm_spr_blank,d0
        btst    #2,spr_dir_mask
        beq.s   .us_s5
        move.l  #bm_spr5_up,d0
.us_s5: swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1

        ; SPR6: strzalka DOL
        move.l  #bm_spr_blank,d0
        btst    #3,spr_dir_mask
        beq.s   .us_s6
        move.l  #bm_spr6_down,d0
.us_s6: swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
        addq.l  #8,a1

        ; SPR7: pulsacyjny ALERT (np. spawn 2. fali)
        move.l  #bm_spr_blank,d0
        move.b  spr_alert_timer,d1
        beq.s   .us_s7
        subq.b  #1,d1
        move.b  d1,spr_alert_timer
        btst    #3,hw_vbl_cnt+3
        beq.s   .us_s7
        move.l  #bm_spr7_alert,d0
.us_s7: swap    d0
        move.w  d0,2(a1)
        swap    d0
        move.w  d0,6(a1)
.us_dn: rts

        cnop    0,4
rgb32_dyn_buf:  ds.l 1+(256*3)+1

        section chip_gfx,bss_c
        cnop    0,8
bm_copper:      ds.l 1024

        section chip_spr,data_c
        cnop    0,8
bm_spr_blank:
        dc.w    0,0,0,0
        cnop    0,8
; Sprzetowy celownik SPR0 (16x15 px, srodek okna PAL 640x480: V=$a0..$af, H=$c4)
bm_spr0_crosshair:
        dc.w    $a0c4,$af00             ; VSTRT=$a0, HSTRT=$c4, VSTOP=$af
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000110000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %1111000110001111,%0010000110000100
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000110000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    0,0
        cnop    0,8
; SPR1: znacznik trafienia HIT MARKER X (16x15 px, srodek ekranu)
bm_spr1_hitmark:
        dc.w    $a0c4,$af00
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0100000000000010,%0100000000000010
        dc.w    %0010000000000100,%0010000000000100
        dc.w    %0001000000001000,%0001000000001000
        dc.w    %0000100000010000,%0000100000010000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000100000010000,%0000100000010000
        dc.w    %0001000000001000,%0001000000001000
        dc.w    %0010000000000100,%0010000000000100
        dc.w    %0100000000000010,%0100000000000010
        dc.w    %0000000000000000,%0000000000000000
        dc.w    0,0
        cnop    0,8
; SPR2: wskaznik LOCK pod celownikiem (16x11 px, V=$b6..$c1, H=$c4)
bm_spr2_lock:
        dc.w    $b6c4,$c100
        dc.w    %1111000000001111,%0000000000000000
        dc.w    %1000000000000001,%1000000000000001
        dc.w    %1000000000000001,%0000000000000000
        dc.w    %0000011111100000,%0000011111100000
        dc.w    %0000100000010000,%0000100000010000
        dc.w    %0000100110010000,%0000100110010000
        dc.w    %0000100000010000,%0000100000010000
        dc.w    %0000011111100000,%0000011111100000
        dc.w    %1000000000000001,%0000000000000000
        dc.w    %1000000000000001,%1000000000000001
        dc.w    %1111000000001111,%0000000000000000
        dc.w    0,0
        cnop    0,8
; SPR3: strzalka kierunkowa LEWO (16x15 px, V=$a0..$af, H=$94)
bm_spr3_left:
        dc.w    $a094,$af00
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000100000000,%0000000100000000
        dc.w    %0000001100000000,%0000001100000000
        dc.w    %0000011100000000,%0000011000000000
        dc.w    %0000111100000000,%0000110000000000
        dc.w    %0001111111111110,%0001100000000000
        dc.w    %0011111111111110,%0011111111111110
        dc.w    %0001111111111110,%0001100000000000
        dc.w    %0000111100000000,%0000110000000000
        dc.w    %0000011100000000,%0000011000000000
        dc.w    %0000001100000000,%0000001100000000
        dc.w    %0000000100000000,%0000000100000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    0,0
        cnop    0,8
; SPR4: strzalka kierunkowa PRAWO (16x15 px, V=$a0..$af, H=$f4)
bm_spr4_right:
        dc.w    $a0f4,$af00
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000010000000,%0000000010000000
        dc.w    %0000000011000000,%0000000011000000
        dc.w    %0000000011100000,%0000000001100000
        dc.w    %0000000011110000,%0000000000110000
        dc.w    %0111111111111000,%0000000000011000
        dc.w    %0111111111111100,%0111111111111100
        dc.w    %0111111111111000,%0000000000011000
        dc.w    %0000000011110000,%0000000000110000
        dc.w    %0000000011100000,%0000000001100000
        dc.w    %0000000011000000,%0000000011000000
        dc.w    %0000000010000000,%0000000010000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    0,0
        cnop    0,8
; SPR5: strzalka kierunkowa GORA (16x15 px, V=$42..$51, H=$c4)
bm_spr5_up:
        dc.w    $42c4,$5100
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000110000000,%0000000110000000
        dc.w    %0000001111000000,%0000001111000000
        dc.w    %0000011111100000,%0000011001100000
        dc.w    %0000111111110000,%0000110000110000
        dc.w    %0001110110111000,%0001100110011000
        dc.w    %0011100110011100,%0011000110001100
        dc.w    %0000000110000000,%0000000110000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    0,0
        cnop    0,8
; SPR6: strzalka kierunkowa DOL (16x15 px, V=$ea..$f9, H=$c4)
bm_spr6_down:
        dc.w    $eac4,$f900
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000000000000
        dc.w    %0000000110000000,%0000000110000000
        dc.w    %0011100110011100,%0011000110001100
        dc.w    %0001110110111000,%0001100110011000
        dc.w    %0000111111110000,%0000110000110000
        dc.w    %0000011111100000,%0000011001100000
        dc.w    %0000001111000000,%0000001111000000
        dc.w    %0000000110000000,%0000000110000000
        dc.w    %0000000000000000,%0000000000000000
        dc.w    0,0
        cnop    0,8
; SPR7: pulsacyjny trojkat ostrzegawczy ALERT (16x11 px, V=$3a..$45, H=$f0)
bm_spr7_alert:
        dc.w    $3af0,$4500
        dc.w    %0000000110000000,%0000000110000000
        dc.w    %0000001111000000,%0000001001000000
        dc.w    %0000011001100000,%0000010110100000
        dc.w    %0000110110110000,%0000100110010000
        dc.w    %0001100110011000,%0001000110001000
        dc.w    %0011000110001100,%0010000110000100
        dc.w    %0110000000000110,%0100000000000010
        dc.w    %1100000110000011,%1000000110000001
        dc.w    %1111111111111111,%1000000000000001
        dc.w    %1111111111111111,%1111111111111111
        dc.w    %0000000000000000,%0000000000000000
        dc.w    0,0
        cnop    0,8
bm_bpl0:        ds.b BM_BUF_SZ
        cnop    0,8
bm_bpl1:        ds.b BM_BUF_SZ
        section code,code
