        section code,code
; ============================================================================
; aura3d_particles.i - Modularny System Czasteczek 3D z Testem Z-Buffera
; (Wspolny rdzen dla Aura 3D AGA Engine, Astral Frontier / Solaris, Aether Falcon)
; ============================================================================
A3D_MAX_PART    equ 64
A3D_PART_SIZE   equ 24              ; x.l(0), y.l(4), z.l(8), vx.w(12), vy.w(14), vz.w(16), life.w(18), col.b(20), pad.b(21)

aura3d_particles_init:
        movem.l d0/a0,-(sp)
        lea     a3d_part_pool,a0
        move.w  #(A3D_MAX_PART*A3D_PART_SIZE)/4-1,d0
.clr_p: clr.l   (a0)+
        dbf     d0,.clr_p
        move.w  #$5a3c,a3d_part_seed
        movem.l (sp)+,d0/a0
        rts

; ----------------------------------------------------------------------------
; aura3d_spawn_particles
; Input: d0.l = x (16.16), d1.l = y (16.16), d2.l = z (16.16)
;        d7.w = liczba czasteczek do wygenerowania (np. 10 = iskry, 28 = wybuch)
;        d6.b = kolor bazowy (np. 191 = zolto-pomaranczowy, 159 = cyjan tarczy)
; ----------------------------------------------------------------------------
aura3d_spawn_particles:
        movem.l d0-d7/a0,-(sp)
        subq.w  #1,d7
        bmi.w   .sp_done
        lea     a3d_part_pool,a0
        move.w  #A3D_MAX_PART-1,d5
.sp_find:
        tst.w   18(a0)
        bgt.s   .sp_next
        move.l  d0,(a0)
        move.l  d1,4(a0)
        move.l  d2,8(a0)

        ; Szybki generator PRNG (LFRS) dla predkosci vx, vy, vz
        move.w  a3d_part_seed,d3
        rol.w   #3,d3
        eor.w   #$9e37,d3
        move.w  d3,a3d_part_seed
        ext.w   d3
        asr.w   #3,d3
        move.w  d3,12(a0)               ; vx (krotki rozbryzg w miejscu trafienia!)

        rol.w   #5,d3
        eor.w   #$3c6e,d3
        move.w  d3,a3d_part_seed
        ext.w   d3
        asr.w   #3,d3
        move.w  d3,14(a0)               ; vy

        rol.w   #7,d3
        eor.w   #$71d5,d3
        move.w  d3,a3d_part_seed
        ext.w   d3
        asr.w   #3,d3
        move.w  d3,16(a0)               ; vz

        move.w  #6,18(a0)               ; czas zycia = 6 klatek (krotki blysk trafienia!)
        move.b  d6,20(a0)
        subq.w  #1,d7
        bmi.s   .sp_done
.sp_next:
        lea     A3D_PART_SIZE(a0),a0
        dbf     d5,.sp_find
.sp_done:
        movem.l (sp)+,d0-d7/a0
        rts

; ----------------------------------------------------------------------------
; aura3d_update_draw_particles - Aktualizuje fizyke i rysuje czasteczki 3D
; ----------------------------------------------------------------------------
aura3d_update_draw_particles:
        movem.l d0-d7/a0-a4,-(sp)
        lea     a3d_part_pool,a0
        lea     cam_m00,a1
        lea     chunky_buf,a2
        lea     zbuf_3d,a3
        move.w  #A3D_MAX_PART-1,d7
.up_lp:
        tst.w   18(a0)
        ble.w   .up_nx
        subq.w  #1,18(a0)

        ; Ruch w przestrzeni 3D (x += vx<<14, y += vy<<14, z += vz<<14)
        move.w  12(a0),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,(a0)

        move.w  14(a0),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,4(a0)

        move.w  16(a0),d0
        ext.l   d0
        asl.l   #8,d0
        asl.l   #6,d0
        add.l   d0,8(a0)

        ; Wzgledna pozycja do kamery (w jednostkach calkowitych)
        move.l  (a0),d0
        sub.l   cam_x,d0
        asr.l   #8,d0
        asr.l   #6,d0
        move.l  4(a0),d1
        sub.l   cam_y,d1
        asr.l   #8,d1
        asr.l   #6,d1
        move.l  8(a0),d2
        sub.l   cam_z,d2
        asr.l   #8,d2
        asr.l   #6,d2

        ; Sprawdz zakres odleglosci
        cmp.l   #-4096,d0
        blt.w   .up_nx
        cmp.l   #4096,d0
        bgt.w   .up_nx
        cmp.l   #-4096,d1
        blt.w   .up_nx
        cmp.l   #4096,d1
        bgt.w   .up_nx
        cmp.l   #-4096,d2
        blt.w   .up_nx
        cmp.l   #4096,d2
        bgt.w   .up_nx

        ; Transformacja do przestrzeni kamery (cz)
        move.w  d0,d3
        muls.w  12(a1),d3
        move.w  d1,-(sp)
        muls.w  14(a1),d1
        add.l   d1,d3
        move.w  (sp)+,d1
        move.w  d2,-(sp)
        muls.w  16(a1),d2
        add.l   d2,d3
        move.w  (sp)+,d2
        asr.l   #8,d3                   ; cz
        cmp.w   #140,d3
        blt.w   .up_nx
        cmp.w   #3800,d3
        bgt.w   .up_nx

        move.w  d3,-(sp)                ; zachowaj cz
        ; cx
        move.w  d0,d3
        muls.w  (a1),d3
        move.w  d1,-(sp)
        muls.w  2(a1),d1
        add.l   d1,d3
        move.w  (sp)+,d1
        move.w  d2,-(sp)
        muls.w  4(a1),d2
        add.l   d2,d3
        move.w  (sp)+,d2
        asr.l   #8,d3                   ; cx
        ; cy
        muls.w  6(a1),d0
        muls.w  8(a1),d1
        add.l   d1,d0
        muls.w  10(a1),d2
        add.l   d2,d0
        asr.l   #8,d0                   ; cy

        move.w  (sp)+,d2                ; cz
        ; Projekcja przez recip_table_32 dla cz <= 2048 (zero divs.l na 64 czasteczkach!)
        cmp.w   #2048,d2
        bgt.s   .up_div
        move.l  a4,-(sp)
        lea     recip_table_32,a4
        move.l  (a4,d2.w*4),d1          ; 65536 / cz
        move.l  (sp)+,a4
        ext.l   d3
        muls.l  d1,d3
        asr.l   #8,d3
        ext.l   d0
        muls.l  d1,d0
        asr.l   #8,d0
        bra.s   .up_scr
.up_div:
        ext.l   d3
        asl.l   #8,d3
        ext.l   d2
        divs.l  d2,d3
        ext.l   d0
        asl.l   #8,d0
        divs.l  d2,d0
.up_scr:
        asl.l   #1,d3
        add.w   #320,d3
        cmp.w   #2,d3
        blt.w   .up_nx
        cmp.w   #637,d3
        bgt.w   .up_nx

        asl.l   #1,d0
        neg.w   d0
        add.w   #240,d0
        move.w  a3d_clip_ymin,d1
        addq.w  #2,d1
        cmp.w   d1,d0
        blt.w   .up_nx
        move.w  a3d_clip_ymax,d1
        subq.w  #2,d1
        cmp.w   d1,d0
        bgt.w   .up_nx

        ; Test Z-Buffera i rysowanie iskry 2x2 px (zero mulu.w #640!)
        and.l   #$ffff,d0
        lsl.l   #7,d0
        move.l  d0,d1
        lsl.l   #2,d1
        add.l   d1,d0
        add.l   d3,d0
        move.l  d0,d1
        add.l   d1,d1
        lsl.w   #2,d2
        cmp.w   (a3,d1.l),d2
        bge.s   .up_nx
        move.b  20(a0),d3
        move.b  d3,(a2,d0.l)
        move.b  d3,1(a2,d0.l)
        move.b  d3,640(a2,d0.l)
        move.b  d3,641(a2,d0.l)

.up_nx: lea     A3D_PART_SIZE(a0),a0
        dbf     d7,.up_lp
        movem.l (sp)+,d0-d7/a0-a4
        rts

        section aura_bss,data_p
        even
a3d_part_seed:  ds.w 1
a3d_part_pool:  ds.b A3D_MAX_PART*A3D_PART_SIZE
        section code,code
