# Kontekst wznowienia sesji — Astral Frontier: Solaris (THEA1200 / Amiga 1200 AGA)

## 1. Stan projektu po ostatniej sesji (2026-12-25)
- **Kompilacja i paczkowanie `.hdf` RDB (`PL` i `EN`)**: Działa w 100%, generuje bootowalne obrazy `releases/AstralFrontier_Solaris_AGA_PL.hdf` oraz `releases/AstralFrontier_Solaris_AGA_EN.hdf` (`RDSK` + `DOS\1` FFS, `MaxTransfer = 0x0001FE00`, `S/startup-sequence`).
- **Rozmiar pliku wykonywalnego `AstralFrontier`**: Zoptymalizowany z `3.95 MB` do **`1.52 MB` (`1 527 800` B)** dzięki poprawnym sekcjom `bss_p` (`HUNK_BSS`) dla `fastram_bss` (`1.72 MB`) oraz `fastram_zbuf` (`654 KB`).
- **Uruchamianie na ekranie**: Gra bootuje z `.hdf` RDB w Amiberry (`uaehf0=hdf,rw,DH0:...,0,0,0,512,0,,uae`), przechodzi przez `fs2_load_file_dos`, `sys_takeover`, inicjalizację AGA 256 kolorów i wyświetla ekran tytułowy / prolog.
- **Poprawki wprowadzone w tej sesji**:
  1. `fs2_game/fs2_boot.i` (`fs2_load_file_dos`): usunięto przedwczesny `Forbid()` (`jsr -132(a6)`) i wyłączanie `PORTS IRQ` (`$dff09a`), co wcześniej blokowało kolejne odczyty `dos.library`.
  2. `tools/build_fs2.py`: usunięto `pad_hunk_bodies(exe)` oraz skrypt linkera `-T` (czysty `vlink -bamigahunk -s`), ustawiono `max_transfer=0x1fe00` w `rdbtool`, usunięto duplikat `makedir S` oraz tymczasowo wyłączono `-DFULL_RES` dla profilu `thea1200` (tryb `-DFULL_RES` wymaga osobnej weryfikacji buforów 640x480 w `gfx_engine.i`).
  3. `engine/gfx_engine.i` (`wait_vbl`), `engine/paula_hal.i`, `engine/paula_mixer.i`: podpięto `jsr paula14_mix_frame` bezpośrednio pod `wait_vbl` (z ochroną rejestru `d0` na stosie) oraz dodano synchronizację 1 linii rastera przy starcie kanałów DMA `AUD0`/`AUD1`.
  4. `~/AuraStudio-IDE/modules/emu_matrix.py` i `modules/emu_audit.py`: zaktualizowano konfigurację `.uae` na pojedynczy `uaehf0=...,,uae` oraz limit hunków `<= 32` w audycie `.hdf` (`STATUS: OK - 100% ZGODNE Z THEA1200!`).

## 2. Co należy dokończyć w nowej sesji (priorytety)
1. **Dźwięk i streaming muzyki Paula 28 kHz (`engine/paula_hal.i`, `engine/paula_mixer.i`)**:
   - Zweryfikować odtwarzanie muzyki `data/mus_intro.adp` (surowy `signed 8-bit PCM` 28150 Hz z 4-bajtowym nagłówkiem długości `1 540 000` B).
   - Sprawdzić dlaczego `btst #7,d0` na `INTREQR` (`$dff01e`) nie przełączał półbuforów `p14_mus_b0` / `p14_mus_b1` (upewnić się, czy `WaitTOF()` / `graphics.library` lub `INTENA` nie resetuje `INTREQR`, albo przełączać półbufory licznikiem ramek VBL: przy `8192 B` i `28150 Hz` jeden półbufor trwa `291 ms` = ~14.5 klatki PAL, albo czytać aktualny wskaźnik DMA / użyć licznika ramek!).
   - Rozszerzyć `fs2_disk_mus_buf` powyżej `1250000` B tylko jeśli zostanie podzielony na osobny hunk `HUNK_BSS` (aby `LoadSeg()` nie wymagał jednego ciągłego bloku > 2 MB w Fast RAM).
2. **Tryb 640x480 (`-DFULL_RES`) oraz pełny test rozgrywki**:
   - Przetestować przejście przez cały prolog (`fs2_prologue.i`), ekran tytułowy (`fs2_title.i`), odprawę (`fs2_rules.i`) aż do lotu 3D w kokpicie i strzelania SFX (`p14_trigger_sfx`).

## 3. Ekspresowy zestaw narzędzi diagnostycznych (0.2s iteracja)
- **Błyskawiczny test bez pakowania `.hdf`**:
  - Montowanie katalogu roboczego w Amiberry: `filesystem2=rw,DH0:AstralFrontier:/tmp/_fs2_test_dh0,0` (ładuje EXE w 0.1 s zamiast 5 s).
- **Sprzętowy znacznik kroku M68k (`SERPER` -> log Amiberry)**:
  - Wstaw `move.w #$0101,$dff032` w dowolnym miejscu kodu M68k — Amiberry natychmiast wypisze w `--log` linię `SERIAL: period=257/..., PC=...`, co pozwala namierzyć zawieszenie w 3 sekundy.
- **Zamykanie Amiberry z konsoli**:
  - `pkill -9 -f amiberry`
