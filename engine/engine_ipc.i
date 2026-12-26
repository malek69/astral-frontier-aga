; ===========================================================================
; MODULE: engine_ipc.i | Dwukierunkowy Protokol Komunikacji Miedzysilnikowej
; Standard ABI (v2.0 - MC68040 / 640x480): a0 = wskaznik na 64B EngineIPCBlock
; Zwrot: d0.l = IPC_STATUS_OUT (0=koniec, 1=pominiecie, 2=wybor opcji, -1=blad)
; ===========================================================================

IPC_MAGIC_ID        equ $56454354   ; "VECT" - sygnatura kontrolna protokolu
IPC_ABI_VER         equ $0002       ; Wersja 2.0 (640x480 + wyrownanie 4B)

IPC_MODE_HI         equ 0           ; Planarny + 64-bitowy Blitter AA / Hi-Res
IPC_MODE_COLOR      equ 1           ; Wielokolorowy Eon C2P + Dynamiczny Copper
IPC_MODE_640X480    equ 2           ; Zunifikowany tryb 640x480 Non-Interlaced 256c

IPC_F_STANDALONE    equ 0           ; Pelne przejecie sprzetu przez silnik
IPC_F_EMBEDDED      equ 1           ; Wspoldzieli bufory Chip/Fast RAM i VBL
IPC_F_KEEP_AUDIO    equ 2           ; Nie resetuje DMA audio / kontynuuje .MOD
IPC_F_ALLOW_SKIP    equ 4           ; Zezwala na przerwanie przez Fire / LMB / ESC

IPC_ST_OK           equ 0           ; Odtworzono do konca
IPC_ST_SKIPPED      equ 1           ; Przerwane przez uzytkownika
IPC_ST_CHOICE       equ 2           ; Uzytkownik wybral opcje (IPC_CHOICE_OUT = 1 lub 2)
IPC_ST_ERR_MAGIC    equ -1          ; Nieprawidlowy naglowek "VECT"
IPC_ST_ERR_VER      equ -2          ; Niezgodna wersja ABI

; --- Struktura EngineIPCBlock (64 bajty w Fast RAM, CNOP 0,16) ---
IPC_MAGIC           equ 0           ; .l musi wynosic "VECT" ($56454354)
IPC_VERSION         equ 4           ; .w musi wynosic IPC_ABI_VER ($0002)
IPC_MODE            equ 6           ; .w IPC_MODE_HI / COLOR / 640X480
IPC_FLAGS           equ 8           ; .w maska bitowa IPC_F_*
IPC_FRAME_CNT       equ 10          ; .w liczba klatek do odtworzenia
IPC_AUDIO_TYPE      equ 12          ; .w 0=brak, 1=ProTracker .MOD, 2=Strumien PCM
IPC_ACTIVE_BUF      equ 14          ; .w indeks aktywnego bufora ekranu (0 lub 1)

; Wszystkie ponizsze wskazniki .l sa wyrownane do 4 bajtow (bezpieczne dla 68040!)
IPC_SCENE_PTR       equ 16          ; .l wskaznik na tablice klatek (0 = wbudowana)
IPC_PAL_PTR         equ 20          ; .l wskaznik na palete 24-bit AGA (0 = domyslna)
IPC_AUDIO_PTR       equ 24          ; .l wskaznik na dane .MOD lub bufor PCM (0 = brak)
IPC_SCRIPT_PTR      equ 28          ; .l wskaznik na tablice napisow/cue_table
IPC_TEXTS_PTR       equ 32          ; .l wskaznik na tablice tekstow
IPC_CHUNKY_PTR      equ 36          ; .l wspoldzielony bufor chunky 640x480 (307200 B)
IPC_BPL0_PTR        equ 40          ; .l wspoldzielony ekran Chip RAM #0 (307200 B)
IPC_BPL1_PTR        equ 44          ; .l wspoldzielony ekran Chip RAM #1 (307200 B)
IPC_SEED_IN         equ 48          ; .l 32-bitowe ziarno / kontekst swiata od gry

; --- Pola wyjsciowe (zwracane do gry po zakonczeniu sceny) ---
IPC_STATUS_OUT      equ 52          ; .w kod zakonczenia (IPC_ST_*)
IPC_CHOICE_OUT      equ 54          ; .w decyzja gracza (0=brak, 1=Opcja 1, 2=Opcja 2)
IPC_LAST_FRAME      equ 56          ; .w numer ostatniej wyswietlonej klatki
IPC_MOD_POS_OUT     equ 58          ; .w pozycja utworu .MOD przy wyjsciu
IPC_PARAM_OUT       equ 60          ; .l wynik / zaktualizowany stan zwracany do gry
IPC_BLOCK_SIZE      equ 64          ; Dokladnie 4 linie cache MC68040 (4 * 16B)

vec_ipc_validate:
    cmp.l   #IPC_MAGIC_ID,IPC_MAGIC(a0)
    bne.s   .bad_magic
    cmp.w   #IPC_ABI_VER,IPC_VERSION(a0)
    bne.s   .bad_ver
    move.l  a0,vec_ipc_active_ptr
    clr.w   IPC_STATUS_OUT(a0)
    clr.w   IPC_CHOICE_OUT(a0)
    moveq   #0,d0
    rts
.bad_magic:
    move.w  #IPC_ST_ERR_MAGIC,IPC_STATUS_OUT(a0)
    moveq   #IPC_ST_ERR_MAGIC,d0
    rts
.bad_ver:
    move.w  #IPC_ST_ERR_VER,IPC_STATUS_OUT(a0)
    moveq   #IPC_ST_ERR_VER,d0
    rts

vec_ipc_commit_out:
    move.l  a0,-(sp)
    tst.l   vec_ipc_active_ptr
    beq.s   .no_ipc
    move.l  vec_ipc_active_ptr,a0
    move.w  d0,IPC_STATUS_OUT(a0)
    move.w  d1,IPC_CHOICE_OUT(a0)
    move.w  d2,IPC_LAST_FRAME(a0)
    move.w  d3,IPC_MOD_POS_OUT(a0)
.no_ipc:
    move.l  (sp)+,a0
    ext.l   d0
    rts

    section aura_ipc_data,data_p
    cnop    0,4
vec_ipc_active_ptr: dc.l 0
    section code,code
