; ===========================================================================
; MODULE: engine_ipc.i | Dwukierunkowy Protokol Komunikacji Miedzysilnikowej
; Standard ABI (v1.2): a0 = wskaznik na 64-bajtowy blok EngineIPCBlock
; Zwrot: d0.l = IPC_STATUS_OUT (0=koniec, 1=pominiecie, 2=wybor opcji, -1=blad)
; ===========================================================================

IPC_MAGIC_ID        equ $56454354   ; "VECT" - sygnatura kontrolna protokolu

IPC_MODE_HI         equ 0           ; Planarny + 64-bitowy Blitter AA / Hi-Res
IPC_MODE_COLOR      equ 1           ; Wielokolorowy Eon C2P + Dynamiczny Copper

IPC_F_STANDALONE    equ 0           ; Pelne przejecie sprzetu przez silnik wektorowy
IPC_F_EMBEDDED      equ 1           ; Wspoldzieli bufory Chip RAM i VBL z silnikiem nadrzednym
IPC_F_KEEP_AUDIO    equ 2           ; Nie resetuje DMA audio / kontynuuje .MOD bez przerwy
IPC_F_ALLOW_SKIP    equ 4           ; Zezwala na przerwanie przez Fire / LMB / ESC

IPC_ST_OK           equ 0           ; Odtworzono do konca
IPC_ST_SKIPPED      equ 1           ; Przerwane przez uzytkownika
IPC_ST_CHOICE       equ 2           ; Uzytkownik wybral opcje (IPC_CHOICE_OUT = 1 lub 2)
IPC_ST_ERR_MAGIC    equ -1          ; Nieprawidlowy naglowek "VECT"

; --- Struktura EngineIPCBlock (64 bajty w Fast RAM) ---
IPC_MAGIC           equ 0           ; .l musi wynosic "VECT" ($56454354)
IPC_MODE            equ 4           ; .w IPC_MODE_HI (0) lub IPC_MODE_COLOR (1)
IPC_FLAGS           equ 6           ; .w maska bitowa IPC_F_*
IPC_SCENE_PTR       equ 8           ; .l wskaznik na tablice klatek (0 = wbudowana)
IPC_FRAME_CNT       equ 12          ; .w liczba klatek do odtworzenia
IPC_PAL_PTR         equ 14          ; .l wskaznik na palete 24-bit AGA (0 = domyslna)
IPC_AUDIO_PTR       equ 18          ; .l wskaznik na dane .MOD lub bufor PCM (0 = brak)
IPC_AUDIO_TYPE      equ 22          ; .w 0=brak, 1=ProTracker .MOD, 2=Strumien PCM
IPC_SCRIPT_PTR      equ 24          ; .l wskaznik na tablice napisow/cue_table (0 = brak)
IPC_TEXTS_PTR       equ 28          ; .l wskaznik na tablice tekstow (0 = brak)
IPC_SEED_IN         equ 32          ; .l 32-bitowe ziarno / kontekst swiata od gry
IPC_PARAM_IN        equ 36          ; .l dodatkowy parametr wejsciowy od silnika nadrzednego

IPC_STATUS_OUT      equ 40          ; .w kod zakonczenia (IPC_ST_*)
IPC_CHOICE_OUT      equ 42          ; .w decyzja gracza (0=brak, 1=Opcja 1, 2=Opcja 2)
IPC_LAST_FRAME      equ 44          ; .w numer ostatniej wyswietlonej klatki
IPC_MOD_POS_OUT     equ 46          ; .w pozycja utworu .MOD przy wyjsciu (hand-off)
IPC_MOD_ROW_OUT     equ 48          ; .w wiersz patternu .MOD przy wyjsciu (hand-off)
IPC_PARAM_OUT       equ 50          ; .l wynik / zaktualizowany stan zwracany do gry
IPC_RESERVED        equ 54          ; 10 bajtow rezerwy (wyrownanie do 64 bajtow)
IPC_BLOCK_SIZE      equ 64

vec_ipc_validate:
    cmp.l   #IPC_MAGIC_ID,IPC_MAGIC(a0)
    bne.s   .bad
    move.l  a0,vec_ipc_active_ptr
    clr.w   IPC_STATUS_OUT(a0)
    clr.w   IPC_CHOICE_OUT(a0)
    moveq   #0,d0
    rts
.bad:
    move.w  #IPC_ST_ERR_MAGIC,IPC_STATUS_OUT(a0)
    moveq   #-1,d0
    rts

vec_ipc_commit_out:
    move.l  vec_ipc_active_ptr(pc),d3
    beq.s   .no_ipc
    move.l  d3,a0
    move.w  d0,IPC_STATUS_OUT(a0)
    move.w  d1,IPC_CHOICE_OUT(a0)
    move.w  d2,IPC_LAST_FRAME(a0)
.no_ipc:
    ext.l   d0
    rts

    even
vec_ipc_active_ptr: dc.l 0
