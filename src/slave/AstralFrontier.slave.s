; Astral Frontier: Solaris - WHDLoad Slave (Official whdload.i standard)
; Assemble: vasmm68k_mot -m68020 -Fhunkexe -kick1hunks -no-opt -nosym -o AstralFrontier.slave AstralFrontier.slave.s
INCDIR "Include:"
INCLUDE "whdload.i"
INCLUDE "whdmacros.i"
CHIPMEMSIZE = $200000 ; 2 MB Chip RAM (AGA)
EXPMEMSIZE = $200000 ; 2 MB Fast RAM (kod/dane 3D/audio)
CHIP_LOAD_BASE = $000400 ; Bezpieczny start alokacji hunkow CHIP (ponad wektorami CPU)
_base SLAVE_HEADER
dc.w 19 ; ws_Version (min. 19 dla pelnego wsparcia tagow relokacji)
dc.w WHDLF_NoError|WHDLF_EmulTrap|WHDLF_ReqAGA|WHDLF_ClearMem
dc.l CHIPMEMSIZE ; ws_BaseMemSize
dc.l 0 ; ws_ExecInstall
dc.w _Start-_base ; ws_GameLoader
dc.w _DataDir-_base ; ws_CurrentDir
dc.w 0 ; ws_DontCache
_keydebug dc.b $58 ; ws_keydebug (F9)
_keyexit dc.b $59 ; ws_keyexit (F10)
_expmem dc.l EXPMEMSIZE ; ws_ExpMem (nadpisywane przez WHDLoad adresem bazowym FastRAM)
dc.w _Name-_base ; ws_name
dc.w _Copy-_base ; ws_copy
dc.w _Info-_base ; ws_info
_DataDir dc.b "data",0
_ExeName dc.b "AstralFrontier.exe",0
_Name dc.b "Astral Frontier: Solaris",0
_Copy dc.b "2026 Astral Frontier Team",0
_Info dc.b "AGA 640x480 / Paula 28kHz",10
dc.b "F10 - Wyjscie do systemu",0
EVEN
_resload dc.l 0
_Start
lea (_resload,pc),a1
move.l a0,(a1) ; Zapisz wskaznik resload z a0
move.l a0,a2 ; a2 = baza resload dla wszystkich wywolan
; Pobierz rozmiar pliku wykonywalnego gry
lea (_ExeName,pc),a0
jsr (resload_GetFileSize,a2)
; Zaladuj HUNK_EXE do przydzielonego obszaru ExpMem (Fast RAM)
lea (_ExeName,pc),a0
move.l (_expmem,pc),a1
jsr (resload_LoadFile,a2)
; Zrelokuj plik HUNK_EXE (hunki FAST zostaja w ExpMem, hunki CHIP trafiaja do Chip RAM)
move.l (_expmem,pc),a0
lea (_RelocTags,pc),a1
jsr (resload_Relocate,a2)
; Wyczysc pamiec podreczna CPU po relokacji kodu (wymagane przez whdload.i)
jsr (resload_FlushCache,a2)
; Zainstaluj wektor przerwania poziomu 2 ($68) do obslugi ws_keyexit
lea (_Level2Int,pc),a0
move.l a0,$68.w
; Skok do punktu wejscia zrelokowanego programu w ExpMem
move.l (_expmem,pc),a0
jmp (a0)
_RelocTags
dc.l WHDLTAG_CHIPPTR,CHIP_LOAD_BASE
dc.l WHDLTAG_ALIGN,8
dc.l TAG_DONE
; Obsluga przerwania CIA-A ($68) sprawdzajaca klawisz wyjscia ws_keyexit
_Level2Int
movem.l d0-d1/a0-a2,-(sp)
lea $dff000,a0
move.w $1e(a0),d0 ; INTREQR
btst #3,d0 ; Bit 3 = PORTS (CIA-A)
beq.s .not_cia
move.b $bfed01,d0 ; CIA-A ICR (kasuje flage przerwania)
btst #3,d0 ; Bit 3 = SP (Serial Port / Klawiatura)
beq.s .ack_int
move.b $bfec01,d0 ; CIA-A SDR (surowy kod klawisza)
not.b d0
ror.b #1,d0 ; Dekodowanie RAWKEY zgodnie z Amiga HRM
or.b #40,bfee01 ; CIA-A CRA: ustaw SPMODE (handshake klawiatury)
moveq #3-1,d1
.wait_hs move.b $dff006,d0 ; Odczekaj ~85 us (3 linie rastra)
.wait_line cmp.b $dff006,d0
beq.s .wait_line
dbf d1,.wait_hs
and.b #bf,bfee01 ; Przywroc tryb wejsciowy SPMODE
; Ponowny odczyt zdekodowanego kodu i porownanie z ws_keyexit
move.b $bfec01,d0
not.b d0
ror.b #1,d0
cmp.b (_keyexit,pc),d0
beq.s _ExitWHDLoad
.ack_int move.w #$0008,$9c(a0) ; INTREQ: wyczysc bit PORTS
move.w #$0008,$9c(a0) ; Podwojny zapis dla 68040/060 (AGA)
.not_cia movem.l (sp)+,d0-d1/a0-a2
rte
_ExitWHDLoad
move.l (_resload,pc),a2
pea TDREASON_OK
jmp (resload_Abort,a2)
