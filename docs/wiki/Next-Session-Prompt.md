# Prompt Startowy do Nowego Okna Czatu — Astral Frontier: Solaris AGA (640x480 Non-Interlace)

Kontynuujemy prace nad projektem **Astral Frontier: Solaris AGA** (`~/freespace2-thea1200`, Amiga 1200 / THEA1200, WHDLoad, 640x480 non-interlace 256 kolorow).

## Stan zweryfikowany w audycie offline:
1. **Binarki & HUNK (`tools/build_fs2.py`):**
   - `AstralFrontier`: jednohunkowy plik EXE (`vlink -bamigahunk -mall -s`, `hunks=1`, `3 939 052 B`) z wyzerowana flaga `MEMF_CHIP` (`hdr = 0x000f06bb`), ladowany w calosci do `ExpMem` (`ws_exp = $00600000` = 6.00 MB).
   - `AstralFrontier_OpenSpace_AGA.slave`: skompilowany z `-pic` (`1940 B`), `hunks=1` (`0x3e9`), `0x3ec=0` (brak relokacji `HUNK_RELOC32`), zakonczony `0x000003f2`.
   - Wszystkie wywolania biblioteczne LVO (`EXEC_B`, `GFX_B`, `INT_B`, `DOS_B`) sa zmapowane w `engine/whdload_slave.s`.
2. **Tryb wideo AGA Multiscan 640x480 Non-Interlace (`engine/whdload_slave.s` -> `COP_B`):**
   - `BPLCON0 = $0211`, `BEAMCON0 = $0B88`, `HTOTAL = $0071`, `VTOTAL = $020C`, `DDFSTRT/DDFSTOP = $0018/$0060`, `DIWSTRT/DIWSTOP = $1A41/$FA91`, `DIWHIGH = $0100`, `BPL1MOD/2MOD = $0000`, `FMODE = $0003`, `BPLCON3 = $0C00`, `COLOR01 = $0FFF`.
   - Wskazniki bitplanow `BPL1PTH..8PTL` sa aktualizowane przez `s_csb` pod `COP_B + 100`.
3. **Wiki projektu (`docs/wiki/`):** Zaktualizowane (`Hardware-AGA-Paula.md`, `Memory-Map.md`, `WHDLoad-HAL.md`, `API-Reference.md`).

## Zadanie do wykonania w nowej sesji:
1. Namierzyc przyczyne wyjatku CPU w Amiberry po załadowaniu `COP_B` (`06-009: BEAMCON0 = 0B88, PC=003EFFD6` -> `06-020: PC=004173bc` -> `06-495: PC=00fc0106`), sprawdzajac kolejność wywolan w `fs2_game/freespace2.s` oraz obsluge przerwan `vbl_irq` / `s_vbl` i wywolan `LoadFileOffset` (`s_dread`).
2. Doprowadzic do stabilnego wyswietlania ekranu tytulowego, prologu 3D i rozgrywki w 640x480 non-interlace w Amiberry.
