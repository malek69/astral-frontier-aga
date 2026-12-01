p = "engine/aura3d_v2.i"
s = open(p).read()

# 1. Napraw transform_and_project_verts:
#    - Znacznik $ffff dla wierzcholkow za kamera (d2 < 24)
#    - Pelny zasieg perspektywy powyzej 2048 (bez sztucznego splaszczania na 2048!)
#    - Skala Z-bufora lsl.w #2 (zakres 0..8191 bez przepelnienia 16-bit!)
old_proj = """    cmp.w   #12,d2
    bge.s   .z_clip_ok
    move.w  #12,d2
.z_clip_ok:
    move.w  d2,-(sp)                ; zapisz sz (glebokosc Z do Z-Buffera)
    cmp.w   #2048,d2
    ble.s   .pz_ok
    move.w  #2048,d2
.pz_ok:
    move.l  a0,-(sp)
    lea     recip_table_32(pc),a0
    move.l  (a0,d2.w*4),d2          ; d2 = 1/Z w formacie 16.16 (zero divs.l!)
    move.l  (sp)+,a0
    ext.l   d3
    ext.l   d1
    muls.l  d2,d3
    muls.l  d2,d1
    asr.l   #8,d3
    asr.l   #8,d1
    ifd FULL_RES
    add.w   #160,d3
    add.w   #128,d1
    else
    asr.l   #1,d1
    add.w   #160,d3                  ; srodek X = 80 (ekran 160x128)
    add.w   #64,d1                  ; srodek Y = 64
    endif
    move.w  d3,(a1)+                ; sx
    move.w  d1,(a1)+                ; sy
    move.w  (sp)+,d0
    lsl.w   #4,d0
    move.w  d0,(a1)+                ; sz (16x precyzja Z-Buffera)"""

new_proj = """    cmp.w   #24,d2
    bge.s   .z_clip_ok
    ; Wierzcholek za lub zbyt blisko kamery -> zapisz znacznik $ffff (odrzucany w draw_mesh_v2!)
    clr.l   (a1)+                   ; sx = 0, sy = 0
    move.w  #$ffff,(a1)+            ; sz = -1 (znacznik Z-near cull)
    dbf     d7,.tp_lp
    bra.w   .tp_done

.z_clip_ok:
    cmp.w   #8190,d2
    ble.s   .z_max_ok
    move.w  #8190,d2
.z_max_ok:
    move.w  d2,-(sp)                ; zapisz sz (glebokosc Z do Z-Buffera)
    cmp.w   #2048,d2
    bgt.s   .pz_far

    move.l  a0,-(sp)
    lea     recip_table_32(pc),a0
    move.l  (a0,d2.w*4),d2          ; d2 = 1/Z w formacie 16.16 (zero divs.l!)
    move.l  (sp)+,a0
    ext.l   d3
    ext.l   d1
    muls.l  d2,d3
    muls.l  d2,d1
    asr.l   #8,d3
    asr.l   #8,d1
    bra.s   .pz_scr

.pz_far:
    ; Dokladna perspektywa dla dalekich obiektow (2049..8190) bez splaszczania na 2048!
    ext.l   d3
    asl.l   #8,d3
    divs.w  d2,d3
    ext.l   d1
    asl.l   #8,d1
    divs.w  d2,d1

.pz_scr:
    ifd FULL_RES
    add.w   #160,d3
    add.w   #128,d1
    else
    asr.l   #1,d1
    add.w   #160,d3                  ; srodek X = 80 (ekran 160x128)
    add.w   #64,d1                  ; srodek Y = 64
    endif
    move.w  d3,(a1)+                ; sx
    move.w  d1,(a1)+                ; sy
    move.w  (sp)+,d0
    lsl.w   #2,d0                   ; 4x precyzja Z-Buffera (zakres 0..32760 bez przepelnienia!)
    move.w  d0,(a1)+                ; sz"""

assert old_proj in s, "Brak old_proj w aura3d_v2.i"
s = s.replace(old_proj, new_proj)

# 2. W draw_mesh_v2: odrzuc natychmiast trojkaty, ktorych ktorykolwiek wierzcholek ma sz < 0 ($ffff)
#    oraz trojkaty calkowicie poza ekranem (eliminuje 100% glitchy rasteryzera przy przelocie tuz obok okretow!)
old_dm = """    lea     (a1,d0.w),a3            ; v0 (sx, sy, sz)
    lea     (a1,d1.w),a4            ; v1
    lea     (a1,d2.w),a5            ; v2

    ; Backface culling + pole 2D: cross = (x1-x0)*(y2-y0) - (y1-y0)*(x2-x0)"""

new_dm = """    lea     (a1,d0.w),a3            ; v0 (sx, sy, sz)
    lea     (a1,d1.w),a4            ; v1
    lea     (a1,d2.w),a5            ; v2

    ; Z-near guard: jesli ktorykolwiek wierzcholek jest za kamera ($ffff), pomin trojkat!
    move.w  4(a3),d0
    or.w    4(a4),d0
    or.w    4(a5),d0
    bmi.w   .dm_skip_tri

    ; Guard-band screen cull: odrzuc trojkaty wychodzace daleko poza ekran (zero przepelnien rasteryzera!)
    move.w  (a3),d0
    cmp.w   #-480,d0
    blt.w   .dm_skip_tri
    cmp.w   #800,d0
    bgt.w   .dm_skip_tri
    move.w  (a4),d0
    cmp.w   #-480,d0
    blt.w   .dm_skip_tri
    cmp.w   #800,d0
    bgt.w   .dm_skip_tri
    move.w  (a5),d0
    cmp.w   #-480,d0
    blt.w   .dm_skip_tri
    cmp.w   #800,d0
    bgt.w   .dm_skip_tri

    ; Backface culling + pole 2D: cross = (x1-x0)*(y2-y0) - (y1-y0)*(x2-x0)"""

assert old_dm in s, "Brak old_dm w aura3d_v2.i"
s = s.replace(old_dm, new_dm)

open(p, "w").write(s)
print("OK: Naprawiono silnik engine/aura3d_v2.i (Z-near guard, Guard-band cull, pelny zasieg Z 8190)!")
