; ============================================================================
; src/disk_loader.i - Bezpieczny strumieniowy loader/zapis dyskowy (AmigaDOS)
; Dziala zarowno przed, jak i w trakcie przejecia sprzetu (Permit/INTENA/Forbid)
; ============================================================================
        section code,code

; Wejscie: a0 -> sciezka ASCIIZ, a1 -> bufor RAM, d2.l = max_bytes
; Wyjscie: d0.l = liczba wczytanych bajtow (0 = blad/brak pliku)
load_file_from_disk:
        movem.l d1-d7/a0-a6,-(sp)
        move.l  a0,d6                   ; path
        move.l  a1,d7                   ; dest buf
        move.l  d2,d5                   ; max len
        moveq   #0,d4                   ; bytes read

        move.l  4.w,a6
        jsr     -138(a6)                ; Permit()
        move.w  #$c038,$dff09a          ; Wlacz przerwania dla kontrolera dysku
        lea     ds_dos_lib(pc),a1
        moveq   #0,d0
        jsr     -552(a6)                ; OpenLibrary("dos.library", 0)
        move.l  d0,a6
        tst.l   d0
        beq.s   .dl_sys

        move.l  d6,d1
        move.l  #1005,d2                ; MODE_OLDFILE
        jsr     -30(a6)                 ; Open()
        move.l  d0,d3
        bne.s   .dl_opened
        lea     disk_mesh_fb(pc),a1
        move.l  a1,d1
        move.l  #1005,d2
        jsr     -30(a6)
        move.l  d0,d7
        beq.s   .dl_cls_lib
.dl_opened:

        move.l  d3,d1
        move.l  d7,d2
        move.l  d5,d3
        move.l  d0,-(sp)
        jsr     -42(a6)                 ; Read()
        move.l  d0,d4
        move.l  (sp)+,d1
        jsr     -36(a6)                 ; Close()

.dl_cls_lib:
        move.l  a6,a1
        move.l  4.w,a6
        jsr     -414(a6)                ; CloseLibrary()

.dl_sys:
        move.w  #$3fdf,$dff09a          ; Przywroc wylaczne przejecie sprzetu poza VERTB
        move.w  #$8020,$dff09a
        move.l  4.w,a6
        jsr     -132(a6)                ; Forbid()
        move.l  d4,d0
        movem.l (sp)+,d1-d7/a0-a6
        rts

        even
ds_dos_lib: dc.b "dos.library",0
        even
