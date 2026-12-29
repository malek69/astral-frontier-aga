        section code,code
; ============================================================================
; solaris_vec_cutscene.i - Przebudowany silnik wektorowy N-gon (640x480 AGA)
;   * Natywny port eon_poly_player.i (Another World / Delphine Software)
;   * Skalowanie 2x (320x256 -> 640x480), clipping kinowy Y = 44..395 (2.35:1)
;   * 16.16 fixed-point + recip_table_32 + zapis 32-bit move.l (4 px naraz)
;   * Odtwarza zakodowane klatki z engine/cutscene_export.i (575 klatek!)
;   * 100% JIT-clean (wszystkie zmienne w fs2_bss)
; ============================================================================

; Wejscie: d0.w = indeks poczatkowy klatki (0..574), d1.w = liczba klatek
;          a1 = wskaznik napisu linia 1 (0 = brak), a2 = wskaznik napisu linia 2
solaris_play_vec_cutscene:
        movem.l d0-d7/a0-a5,-(sp)
        move.w  d0,sv_frame_idx
        move.w  d1,sv_frames_left
        move.l  a1,sv_line1_ptr
        move.l  a2,sv_line2_ptr
        moveq   #A3D_VIEW_LETTERBOX,d0
        jsr     a3d_scene_set_viewport
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw

.svc_lp:
        jsr     wait_vbl
        jsr     input_update_controls
        jsr     thea1200_read_peripherals
        jsr     fs2_audio_tick

        ; Wyczysc ekran (0) pod klatke wektorowa
        lea     chunky_buf,a0
        move.w  #(480*640/16)-1,d0
        moveq   #0,d1
.svc_cl:move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        move.l  d1,(a0)+
        dbf     d0,.svc_cl

        ; Pobierz wskaznik do zakodowanej klatki z fluke_frame_table
        move.w  sv_frame_idx,d0
        cmp.w   fluke_frame_count,d0
        blt.s   .svc_ok
        clr.w   sv_frame_idx
        moveq   #0,d0
.svc_ok:
        lea     fluke_frame_table,a0
        move.l  (a0,d0.w*4),a2
        bsr.w   sv_play_frame_640

        ; Kinowe pasy letterbox 2.35:1 (Y=0..43 i Y=396..479) + ramka #146
        lea     chunky_buf,a0
        move.w  #(44*640/4)-1,d0
        moveq   #0,d1
.svc_lt:move.l  d1,(a0)+
        dbf     d0,.svc_lt
        lea     chunky_buf+43*640,a0
        move.w  #159,d0
        move.l  #$92929292,d1
.svc_tl:move.l  d1,(a0)+
        dbf     d0,.svc_tl
        lea     chunky_buf+396*640,a0
        move.w  #(84*640/4)-1,d0
        moveq   #0,d1
.svc_lb:move.l  d1,(a0)+
        dbf     d0,.svc_lb
        lea     chunky_buf+396*640,a0
        move.w  #159,d0
        move.l  #$92929292,d1
.svc_bl:move.l  d1,(a0)+
        dbf     d0,.svc_bl

        ; Naglowek gorny + napisy fabularne + przycisk pominiecia
        lea     sv_hdr_l(pc),a2
        lea     chunky_buf+16*640+24,a3
        jsr     fs2_draw_mini_text
        lea     sv_hdr_r(pc),a2
        lea     chunky_buf+16*640+420,a3
        jsr     fs2_draw_mini_text

        move.l  sv_line1_ptr,d0
        beq.s   .svc_n1
        move.l  d0,a2
        lea     chunky_buf+410*640+36,a3
        jsr     fs2_draw_mini_text
.svc_n1:
        move.l  sv_line2_ptr,d0
        beq.s   .svc_n2
        move.l  d0,a2
        lea     chunky_buf+428*640+36,a3
        jsr     fs2_draw_mini_text
.svc_n2:
        lea     chunky_buf+452*640+420,a3
        moveq   #'A',d0
        lea     sv_skip_txt(pc),a2
        jsr     fs2_draw_pad_hint

        jsr     c2p_160x128_to_aga

        ; Pominiecie: LPM / SPACJA / ENTER / ESC / Pad A / B
        tst.b   lmb_latched
        bne.s   .svc_end
        btst    #6,CIAAPRA
        beq.s   .svc_end
        move.l  cd32_pad_pressed,d0
        btst    #CD32B_RED,d0
        bne.s   .svc_end
        btst    #CD32B_BLUE,d0
        bne.s   .svc_end
        cmp.b   #$40,kbd_latched_raw
        beq.s   .svc_end
        cmp.b   #$44,kbd_latched_raw
        beq.s   .svc_end
        cmp.b   #$45,kbd_latched_raw
        beq.s   .svc_end

        addq.w  #1,sv_frame_idx
        subq.w  #1,sv_frames_left
        bgt.w   .svc_lp
.svc_end:
        clr.b   lmb_latched
        move.b  #$ff,kbd_latched_raw
        movem.l (sp)+,d0-d7/a0-a5
        rts

; ----------------------------------------------------------------------------
; sv_play_frame_640: dekoduje liste wielokatow [col.w, N.w, x0.w, y0.w, ...]
;   Skalowanie 2x: x' = x << 1, y' = (y << 1) - 16 (idealne 640x480!)
; ----------------------------------------------------------------------------
        cnop    0,4
sv_play_frame_640:
        movem.l d0-d7/a0-a3,-(sp)
        lea     sv_pal_map(pc),a3
.spf_lp:
        move.w  (a2)+,d6                ; kolor 0..15 (-1 = koniec klatki)
        bmi.s   .spf_dn
        and.w   #15,d6
        move.b  (a3,d6.w),d6            ; mapowanie na aktywna palete aga_pal256!
        move.w  (a2)+,d7                ; liczba wierzcholkow N
        cmp.w   #3,d7
        blt.s   .spf_skip
        cmp.w   #16,d7
        ble.s   .spf_nok
        move.w  #16,d7
.spf_nok:
        lea     sv_dyn_poly,a0
        move.w  d7,(a0)+
        subq.w  #1,d7
.spf_v:
        move.w  (a2)+,d0
        add.w   d0,d0                   ; x * 2
        move.w  d0,(a0)+
        move.w  (a2)+,d1
        add.w   d1,d1                   ; y * 2
        sub.w   #16,d1                  ; wycentrowanie w oknie 44..395
        move.w  d1,(a0)+
        dbf     d7,.spf_v
        lea     sv_dyn_poly,a0
        bsr.s   sv_fill_ngon
        bra.s   .spf_lp
.spf_skip:
        add.w   d7,d7
        add.w   d7,d7
        add.w   d7,a2
        bra.s   .spf_lp
.spf_dn:
        movem.l (sp)+,d0-d7/a0-a3
        rts

; ----------------------------------------------------------------------------
; sv_fill_ngon: wypelnia wypukly wielokat N-gon wachlarzem trojkatow (640x480)
; ----------------------------------------------------------------------------
        cnop    0,4
sv_fill_ngon:
        movem.l d0-d7/a0-a1,-(sp)
        move.w  (a0)+,d7
        subq.w  #3,d7
        blt.s   .ng_dn
        move.w  (a0)+,d0
        move.w  (a0)+,d1
        move.l  a0,a1
.ng_lp:
        move.w  (a1),d2
        move.w  2(a1),d3
        move.w  4(a1),d4
        move.w  6(a1),d5
        bsr.s   sv_fill_tri
        addq.l  #4,a1
        dbf     d7,.ng_lp
.ng_dn:
        movem.l (sp)+,d0-d7/a0-a1
        rts

; ----------------------------------------------------------------------------
; sv_fill_tri: szybki rasteryzer trojkatow 16.16 + move.l (640x480, Y=44..395)
; ----------------------------------------------------------------------------
        cnop    0,4
sv_fill_tri:
        movem.l d0-d7/a0-a4,-(sp)
        cmp.w   d1,d3
        bge.s   .s01
        exg     d0,d2
        exg     d1,d3
.s01:   cmp.w   d3,d5
        bge.s   .s12
        exg     d2,d4
        exg     d3,d5
        cmp.w   d1,d3
        bge.s   .s12
        exg     d0,d2
        exg     d1,d3
.s12:   move.w  d5,d7
        sub.w   d1,d7
        ble.w   .t_dn

        move.w  d5,-(sp)
        move.w  d4,-(sp)
        move.w  d3,-(sp)
        move.w  d2,-(sp)
        move.w  d1,-(sp)
        move.w  d0,-(sp)

        and.l   #$ff,d6
        move.l  d6,d0
        lsl.w   #8,d0
        or.w    d0,d6
        move.w  d6,d0
        swap    d6
        move.w  d0,d6
        move.l  d6,a4                   ; 4x kolor

        lea     recip_table_32,a3
        cmp.w   #512,d7
        ble.s   .dy1
        move.w  #512,d7
.dy1:   move.l  (a3,d7.w*4),d0
        move.w  8(sp),d6
        sub.w   (sp),d6
        ext.l   d6
        muls.l  d0,d6

        move.w  (sp),d4
        swap    d4
        move.w  #$8000,d4

        move.w  2(sp),d1
        lea     chunky_buf,a0
        move.w  d1,d7
        muls.w  #640,d7
        add.l   d7,a0

        move.w  6(sp),d7
        sub.w   2(sp),d7
        ble.s   .do_b
        cmp.w   #512,d7
        ble.s   .dy2
        move.w  #512,d7
.dy2:   move.l  (a3,d7.w*4),d2
        move.w  4(sp),d0
        sub.w   (sp),d0
        ext.l   d0
        muls.l  d2,d0
        move.w  (sp),d2
        swap    d2
        move.w  #$8000,d2
        subq.w  #1,d7
.tp_lp:
        bsr.s   .sp_drw
        add.l   d6,d4
        add.l   d0,d2
        lea     640(a0),a0
        addq.w  #1,d1
        dbf     d7,.tp_lp

.do_b:
        move.w  10(sp),d7
        sub.w   6(sp),d7
        ble.s   .t_pop
        cmp.w   #512,d7
        ble.s   .dy3
        move.w  #512,d7
.dy3:   move.l  (a3,d7.w*4),d2
        move.w  8(sp),d0
        sub.w   4(sp),d0
        ext.l   d0
        muls.l  d2,d0
        move.w  4(sp),d2
        swap    d2
        move.w  #$8000,d2
        subq.w  #1,d7
.bt_lp:
        bsr.s   .sp_drw
        add.l   d6,d4
        add.l   d0,d2
        lea     640(a0),a0
        addq.w  #1,d1
        dbf     d7,.bt_lp

.t_pop: lea     12(sp),sp
.t_dn:  movem.l (sp)+,d0-d7/a0-a4
        rts

.sp_drw:
        cmp.w   a3d_clip_ymin,d1        ; zunifikowany viewport dla 3D i wektorow N-gon!
        blt.s   .sp_r
        cmp.w   a3d_clip_ymax,d1
        bgt.s   .sp_r
        move.l  d4,d3
        swap    d3
        move.l  d2,d5
        swap    d5
        cmp.w   d3,d5
        bge.s   .sp_o
        exg     d3,d5
.sp_o:  tst.w   d5
        blt.s   .sp_r
        cmp.w   #639,d3
        bgt.s   .sp_r
        tst.w   d3
        bge.s   .sp_cl
        moveq   #0,d3
.sp_cl: cmp.w   #639,d5
        ble.s   .sp_cr
        move.w  #639,d5
.sp_cr: lea     (a0,d3.w),a1
        sub.w   d3,d5
        move.l  a4,d3
        move.w  d5,a2
        lsr.w   #2,d5
        beq.s   .sp_rm
        subq.w  #1,d5
.sp_l4: move.l  d3,(a1)+
        dbf     d5,.sp_l4
.sp_rm: move.w  a2,d5
        and.w   #3,d5
.sp_l1: move.b  d3,(a1)+
        dbf     d5,.sp_l1
.sp_r:  rts

; Mapowanie 16 kolorow z fluke_pal256 na aktywna palete aga_pal256 Solarisa
sv_pal_map:
        dc.b 128,111,150,154,255,184,186,188,190,144,148,152,158,110,146,255
        even
sv_hdr_l:    dc.b "SOLARIS   AKT I   TASK FORCE 55",0
sv_hdr_r:    dc.b "FNS ARTEMIS   SEKTOR DURIUS",0
sv_skip_txt: dc.b "POMIN   SPACJA   LPM",0
        even

        section fs2_bss,bss_p
        even
sv_frame_idx:   ds.w 1
sv_frames_left: ds.w 1
sv_line1_ptr:   ds.l 1
sv_line2_ptr:   ds.l 1
sv_dyn_poly:    ds.w 40
        section code,code
