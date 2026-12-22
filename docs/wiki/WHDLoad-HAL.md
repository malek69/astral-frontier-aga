**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)

---

# WHDLoad Slave & HAL (`whdload.i`)

## 1. Oficjalny Standard Nagłówka i Kompilacji
* **Makro `SLAVE_HEADER` (`engine/whdload.i`):**
  * `ws_Version = 17` (z wymaganym polem `RPTR ws_config` na końcu przed stringami) lub `ws_Version = 16` (kończy się na `ws_kickcrc`).
  * `ws_Flags = WHDLF_NoError|WHDLF_EmulTrap|WHDLF_ReqAGA|WHDLF_ClearMem`.
  * `ws_BaseMemSize = $00200000` (2 MB Chip RAM).
  * `ws_ExpMem = $00780000` (7.5 MB — maksymalny ciągły blok Z2 Fast RAM w THEA1200 v1.0.5 i Amiberry 8 MB).
* **Kompilacja `.slave` (`vasmm68k_mot`):**
  `vasmm68k_mot -m68020 -Fhunkexe -kick1hunks -no-opt -nosym -I. whdload_slave.s -o AstralFrontier_OpenSpace_AGA.slave`
  Flaga `-no-opt` zapobiega generowaniu hunku relokacji `HUNK_RELOC32` (`$03EC`) w pliku `.slave`.
* **Zakazy sprzętowe:** brak ręcznych parserów hunków oraz brak instrukcji uprzywilejowanych `movec` na `VBR`, `CACR`, `MMU`.

## 2. Ładowanie i Relokacja `HUNK_EXE` (`resload`)
* Używane wyłącznie oficjalne wektory z `whdload.i`: `(resload_GetFileSize,a2)`, `(resload_LoadFile,a2)`, `(resload_Relocate,a2)`, `(resload_FlushCache,a2)` oraz `(resload_Abort,a2)` z `TDREASON_OK`.
* **Ograniczenie `resload_Relocate` (`WHDLTAG_CHIPPTR`):** funkcja relokacji w miejscu nie obsługuje wielosekcyjnych plików `HUNK_EXE` z dużymi sekcjami `HUNK_BSS` (`> 256 KB`).
  * **Ścieżka KickEmu 3.1 (dla binarnego `AstralFrontier` z `HUNK_BSS` i wywołaniami OS):** `ws_KickSize = $00080000`, `ws_KickName = "40068.A1200"`, `ws_KickCRC = $ffff` (Kickstart 3.1 ładuje plik przez `dos.library/LoadSeg()`).
  * **Ścieżka Bare-Metal (bez Kickstartu):** plik wykonywalny ograniczony do 2 hunków (`CODE` w `ExpMem` + `DATA_C` w Chip RAM) bez `HUNK_BSS`.

## 3. Struktura Paczek Dystrybucyjnych (`tools/build_fs2.py`)
* **WHDLoad (`.lha`):** brak `S/startup-sequence`; podwójna ikona `WBPROJECT` (`SLAVE=AstralFrontier_OpenSpace_AGA.slave`) w katalogu głównym i podkatalogu gry.
* **AmigaOS / FS-UAE (`*_FSUAE.zip`):** zawiera `S/startup-sequence` oraz pełny plik wykonywalny HUNK.
