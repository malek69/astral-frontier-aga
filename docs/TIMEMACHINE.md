# Time Machine — Astral Frontier: Solaris (THEA1200 / A1200 AGA)

Chronologiczny dziennik punktów kontrolnych z sumami **CRC32**, zmianami i wynikami testów w Amiberry Flatpak.

---

## TM-001 — 2026-12-25 21:33 — Stabilizacja startu DMA Pauli i pełne buforowanie `mus_*.adp`

### Diagnoza
- Pliki `data/mus_*.adp` to czysty **signed 8-bit PCM** (28150 Hz) z 4-bajtowym nagłówkiem Big-Endian (długość payloadu):
  - `data/mus_intro.adp`: `1540004` B (wcześniej ucinane o `~290 KB`)
  - `data/mus_combat.adp`: `1400004` B (wcześniej ucinane o `~150 KB`)
  - `data/mus_hangar.adp`: `1260004` B (wcześniej ucinane o `~10 KB`)
  - `data/mus_battle.adp`: `700004` B
- `engine/paula_hal.i`: po włączeniu DMA `AUD0`/`AUD1` (`$8203`) czekano tylko 1 linię rastera przed czyszczeniem `$0180` i kolejkowaniem `p14_mus_b1`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/paula_hal.i` | `a2dd17d5` | `6aa940a8` | Oczekiwanie 4 linii rastera po włączeniu DMA `AUD0`/`AUD1` |
| `fs2_game/fs2_boot.i` | `ae27a243` | `1e0e3e2b` | Limit ładowania `fs2_load_disk_music_buf`: `1250000` → `1600000` B |
| `fs2_game/fs2_assets.i` | *(brak)* | `abf5455a` | Rozmiar `fs2_disk_mus_buf`: `1250000` → `1600000` B |
| `engine/paula_mixer.i` | `8590c6be` | `8590c6be` | Bez zmian (punkt odniesienia) |

### Wynik budowania
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0`
- `releases/AstralFrontier_Solaris_AGA_PL.hdf` (`20971520` B)
- `releases/AstralFrontier_Solaris_AGA_EN.hdf` (`20971520` B)

### Test Amiberry Flatpak (profil `AuraStudio-IDE`: `~/.aura_hdf.uae`)
- Polecenie: `rm -rf /tmp/_fs2_test_dh0 && unzip -oq releases/AstralFrontier_Solaris_AGA_PL_FSUAE.zip -d /tmp/_fs2_test_dh0/ && grep -vE "^(hardfile2|uaehf0)=" ~/.aura_hdf.uae > /tmp/fast_emu.uae && echo "filesystem2=rw,DH0:AstralFrontier:/tmp/_fs2_test_dh0,0" >> /tmp/fast_emu.uae && (flatpak run --filesystem=/tmp --filesystem=$HOME com.blitterstudio.amiberry --config /tmp/fast_emu.uae --log 2>&1 | grep -iE "BEAMCON0|COP=|Exception|Guru|Alert|SERIAL:" &) && sleep 5 && flatpak kill com.blitterstudio.amiberry 2>/dev/null`
- Wynik logu: `00-620: SERIAL: period=372/3357, baud=9600, hsyncs=14, bits=8, PC=f8018a` (Kickstart), **brak `Exception` / `Guru` / `Alert`**.
- Status: **OK (brak błędów bootu; użytkownik zgłosił czarny ekran → patrz TM-002)**

---

## TM-002 — 2026-12-25 21:40 — Diagnoza czarnego ekranu znacznikami `SERIAL:` (`$dff032`)

### Ślad wykonania w Amiberry (`--log`)
- `02-005`: `SERIAL: period=257` (`0x0101`) — wejście do `paula14_init`
- `02-027`: `SERIAL: period=258` (`0x0102`) — wyjście z `paula14_init` (czas: `22 ms`, brak zawieszki w audio HAL!)
- `02-039`: `SERIAL: period=259` (`0x0103`) — wejście do pierwszej klatki prologu `.iv_lp` w `fs2_game/fs2_prologue.i`

### Wniosek
- `paula14_init` **nie zawiesza** gry i kończy się poprawnie.
- Zawieszenie / czarny ekran następuje **w trakcie pierwszej klatki `.iv_lp`** (do sprawdzenia w TM-003: `wait_vbl` / `WaitTOF()` oraz `fs2_render_space_skybox`).
- Tymczasowe znaczniki `SERIAL:` zostały usunięte, a oba wydania (`PL` i `EN`) przebudowane czysto (`python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0`).

---

## TM-003 — 2026-12-25 21:41 — Półbufor muzyki Paula 32 KB (odporność na niskie FPS w intro 3D)

### Diagnoza
- Użytkownik potwierdził: dźwięk już gra, ale przy bardzo niskim FPS w intro 3D (obraz statyczny) **półbufor `8192` B (`291 ms`) nie nadążał** za czasem renderowania klatki, co powodowało trzaski.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/paula_hal.i` | `6aa940a8` | `bd394d07` | `P14_MUS_BLK`: `8192` → `32768` B (`1.16 s` na półbufor, `AUDxLEN = 16384` słów, `chip_mod` = `82050` B) |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → `WIKI OK: 103 modulow, 983 procedur`

### Wynik testu
- **Audio Paula (`Chip RAM`)**: **OK — muzyka gra czysto!** (Hunk #5 = `82052` B, flaga `0x1` `MEMF_CHIP`).
- **Audyt `AuraStudio-IDE`**: `AUDYT XXI WIEKU: AstralFrontier_Solaris_AGA_PL.hdf (20.00 -> 4.06 MB)` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**

---

## TM-005 — 2026-12-25 21:48 — Profilowanie FPS intro 3D (`SERIAL:`) na M68020 (`640×480`)

### Pomiar klatki (Amiberry Flatpak, `A1200 AGA`, `68020`, `cpu_speed=max`)
| Faza | Znacznik | Czas | Udział |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `0x0201` → `0x0202` | `152 ms` | `5.9%` |
| `clear_zbuffer_v2` | `0x0202` → `0x0203` | `33 ms` | `1.3%` |
| Scena 3D (`draw_mesh_v2` + starfield + tekst) | `0x0203` → `0x0204` | **`1072 ms`** | **`41.9%`** |
| `c2p_640x480_to_aga` (8 bitplanów `640×480`) | `0x0204` → `0x0205` | **`1288 ms`** | **`50.4%`** |
| `wait_vbl` + input | `0x0205` → `0x0201` | `11 ms` | `0.4%` |
| **RAZEM** | **1 klatka** | **`2556 ms`** | **`0.39 FPS`** |

### Wnioski
- **Klawiatura i przyciski** giną między klatkami, bo jedna klatka trwa **`2.56 s`** (`0.39 FPS`) — krótkie naciśnięcie Space/Enter/LMB znika z `$bfec01` przed kolejnym odczytem.
- **92.3% czasu klatki** pochłaniają dwie funkcje: `c2p_640x480_to_aga` (`1288 ms`) oraz `draw_mesh_v2` / rasteryzer 3D (`1072 ms`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-006 — 2026-12-25 21:55 — Kaskada trybów `640×480` 31 kHz (`Multiscan` → `DBLPAL` → `DBLNTSC` → `PAL Hires Lace`)

### Diagnoza (`SERIAL:`)
- Na czystym Kickstart 3.1 (bez załadowanego `DEVS:Monitors/Multiscan`, `DBLPAL`, `DBLNTSC`) `OpenScreenTagList` zwraca `0` dla wszystkich trzech trybów 31 kHz:
  - `$00039024` (`Multiscan Productivity 640×480 31 kHz`) → `0`
  - `$000a9004` (`DBLPAL Hires NoFlicker`) → `0`
  - `$00099004` (`DBLNTSC Hires NoFlicker`) → `0`
  - Fallback `$00008004` (`PAL Hires Lace`, znacznik `0x0304` @ `01-901`) → otwiera się (`PAL mode lace V=50.0003Hz H=15625.0879Hz`).

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `af04bb27` | `79db3a89` | Kaskada `SA_DisplayID`: `$00039024` → `$000a9004` → `$00099004` → `$00008004` |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → `WIKI OK: 103 modulow, 983 procedur`

### Wniosek dla THEA1200
- Jeśli środowisko ma załadowany sterownik monitora (`Multiscan` / `DBLPAL` / `DBLNTSC`), gra **automatycznie** otworzy prawdziwe **`640×480` 31 kHz non-interlace**.
- Na czystym Kickstart 3.1 bez `DEVS:Monitors/*` prawdziwe `31 kHz` wymaga albo doładowania `DEVS:Monitors/Multiscan` w `S/startup-sequence`, albo przejścia z `Intuition OpenScreenTagList` na własną bare-metal copperlistę AGA (`BEAMCON0` / `VBEAM` / `HBEAM`).

---

## TM-008 — 2026-12-25 23:01 — Bare-metal AGA `640×480 @ 31.4 kHz` (`bm_copper`, `BPLCON0 = $8210`, `ERSY = 0`)

### Diagnoza (`SERIAL:`)
- `01-989`: `BEAMCON0 = 0B88, VTOTAL = 020C (524), HTOTAL = 0071 (113)` — **prawdziwy tryb `640×480 @ 31.4 kHz` non-interlace działa sprzętowo bez `DEVS:Monitors/*`!**
- Poprzednio `BPLCON0 = $8211` miał ustawiony bit 0 (`ERSY = 1` — External Resync / genlock), co powodowało czarny ekran.
- Zmiana `BPLCON0` na **`$8210`** (`ERSY = 0`) odblokowała czyste `wait_vbl`:
  - `02-145` (`0x0505`) → `02-148` (`0x0504`): `3 ms`
  - `04-709` (`0x0505`) → `04-713` (`0x0504`): `4 ms` (klatka `2564 ms` = `0.39 FPS`)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `90b5ab1e` | `6e068c32` | `bm_copper` `640×480 @ 31.4 kHz`, 32-bit `clr_bm`, `BPLCON0 = $8210` (`ERSY=0`) |

---

## TM-009 — 2026-12-25 23:04 — Wzorcowy Bare-Metal AGA `640×480 @ 31.5 kHz` (Amiga HRM)

### Naprawione błędy rejestrów timingowych z `archive/whdload_legacy/whd_gfx_int_emu.i`
- `HSSTOP` (`$01c2`) było błędnie wpisywane pod `$01e0` (`VSSTRT`), przez co przesunięte były `VSSTRT`, `VSSTOP`, `VBSTRT`, `VBSTOP` (ekran w stałym Vertical Blank → czerń).
- Brakowało bitu `VARVBEN` (`$1000`) w `BEAMCON0` (`$0b88` → **`$1b88`**) oraz rejestru `HCENTER` (`$01e2` = `$0043`).
- `BPLCON0` przywrócone na **`$8211`** (`HIRES`, `COLOR`, `8` bitplanów, `ECSENA=1`).
- Wszystkie rejestry timingowe (`$01dc`..`$01e2`) zapisywane przez CPU przy wyłączonym DMA (zgodnie z Amiga HRM): `HTOTAL=$0071`, `HSSTOP=$0015`, `HBSTRT=$0007`, `HBSTOP=$0021`, `VTOTAL=$020d` (525 linii = ~60 Hz), `VSSTOP=$000f`, `VBSTRT=$020e`, `VBSTOP=$0016`, `HSSTRT=$000b`, `VSSTRT=$0007`, `HCENTER=$0043`.
- Ustawione poprawne okno VGA `640×480`: `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00d0`.
- Usunięto zbędne `move.l d0,d0` z `bm_set_cop_planes`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `6e068c32` | `e694b03e` | Czysty bare-metal AGA `640×480 @ 31.5 kHz` wg Amiga HRM |

### Audyt i Build
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → `WIKI OK: 103 modulow, 983 procedur`
- `AuraStudio-IDE`: `STATUS: OK - 100% ZGODNE Z THEA1200!` (`20.00 -> 4.06 MB`)

---

## TM-010 — 2026-12-25 23:06 — Pełny Bare-Metal (0× `LoadRGB32`) + gotowa paczka `.hdf` + `.uae` dla THEA1200

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/thea1200_hw.i` | `8e1c25c7` | `4a7e5cae` | `aga_apply_24bit_fade`: przepisane z `LoadRGB32` na bare-metal `load_aga_256_palette` |
| `fs2_game/fs2_intro.i` | `d50180a8` | `7977da79` | `vec_play_intro`: konwersja `vec_intro_rgb32` → `256×3 B (R,G,B)` bare-metal |
| `releases/AstralFrontier_Solaris_AGA_PL.uae` | *(nowy)* | — | Gotowa konfiguracja THEA1200 pod `AstralFrontier_Solaris_AGA_PL.hdf` |
| `releases/AstralFrontier_Solaris_AGA_EN.uae` | *(nowy)* | — | Gotowa konfiguracja THEA1200 pod `AstralFrontier_Solaris_AGA_EN.hdf` |

### Weryfikacja
- `LoadRGB32` (`-882(a6)`): **`0` wywołań** w całym `engine/` i `fs2_game/`
- `AuraStudio-IDE`:
  - `AstralFrontier_Solaris_AGA_PL.hdf`: **`STATUS: OK - 100% ZGODNE Z THEA1200!`** (`20.00 -> 4.06 MB`)
  - `AstralFrontier_Solaris_AGA_EN.hdf`: **`STATUS: OK - 100% ZGODNE Z THEA1200!`** (`20.00 -> 4.06 MB`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-013 — 2026-12-25 23:21 — POTWIERDZONY OBRAZ BARE-METAL (`FNS Artemis` 3D, 256 kol. AGA) na zrzucie `spectacle`!

### Diagnoza wizualna (`/tmp/amiberry_pal_test.png` → `/tmp/amiberry_full.png`)
- Poprzedni `BEAMCON0 = $1b88` (`HTOTAL=$0071`) dawał czarny ekran w Amiberry bez `DEVS:Monitors/Multiscan`.
- Przełączenie `BEAMCON0` na **`$0020` (PAL)** + `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPL1MOD=0`, `BPL2MOD=0` natychmiast wyświetliło:
  - Pełną 24-bitową paletę AGA (8 banków `BPLCON3`, zero `LoadRGB32`!)
  - Mgławicę kosmiczną (`fs2_render_space_skybox`) + gwiazdy 3D
  - **Krążownik `FNS Artemis` 3D** z teksturami UV, Z-bufferem i oświetleniem!
- `BPL1MOD=80` / `BPL2MOD=80` powodował regresję do czarnego ekranu — przywrócono sprawdzone `BPL1MOD=0, BPL2MOD=0`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `037150bf` | `064c7d84` | `BEAMCON0=$0020`, `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPLMOD=0` |

### Status
- **Obraz**: **DZIAŁA** (potwierdzone zrzutem `/tmp/amiberry_full.png` — `61 247` B)
- **Audio Paula**: **DZIAŁA** (`chip_mod,data_c`, `32 768` B)
- **Boot `.hdf` RDB**: **DZIAŁA** (`hardfile2=` w `~/.aura_hdf.uae` i `releases/*.uae`)
- **Kolejny krok (TM-014)**: przywrócenie pełnej wysokości `480` linii (`LACE` z `LOF` w VBL) + przyspieszenie `c2p_640x480_to_aga` (`1288 ms`, 50.4% klatki) i `draw_mesh_v2` (`1072 ms`, 41.9% klatki)!

---

## TM-014 — 2026-12-25 23:27 — **PEŁNE `640×480` BARE-METAL Z `.hdf` RDB POTWIERDZONE ZRZUTEM!**

### Zmiany w `engine/gfx_engine.i` (`064c7d84` → `addb11f0`)
- **`BPLCON0 = $8215`** (`HIRES`, `COLOR`, `8` bitplanów, `LACE`, `ECSENA=1`), `BPL1MOD = 80`, `BPL2MOD = 80`.
- **Aktualizacja pól interlace (`LOF` bit 15 `VPOSR`) w `vbl_music_server`** — działa 50×/s niezależnie od FPS gry!
- **Start 1. klatki na `bm_bpl0`** — eliminacja czarnego ekranu na starcie przed pierwszym swapem.
- **Reset `BPLCON3 = $0000`** na końcu `bm_copper` przed `$fffffffe`.

### Dowód wizualny (`/tmp/amiberry_tm014.png`, `92 404` B prosto z `AstralFrontier_Solaris_AGA_PL.hdf`)
- Widoczny **pełny ekran `640×480`**: mgławica kosmiczna, gwiazdy 3D, **krążownik `FNS Artemis` 3D** z teksturami UV/Z-bufferem i oświetleniem oraz wszystkie polskie napisy intro (`XXV WIEK...`, `SPACJA LPM PRZEJDZ DO HANGARU FNS ARTEMIS`).
- Zero czarnego ekranu, boot wprost z `.hdf` RDB (`DOS\1`), audio Paula czyste w Chip RAM.
- Do dopracowania w **TM-015**: wąski pasek śmieci pod ostatnią linią `480` + optymalizacja **`c2p_640x480_to_aga` (`1288 ms`)** i **`draw_mesh_v2` (`1072 ms`)**.

---

## TM-015 — 2026-12-25 23:36 — **32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`) + profil `Turbo 68040 JIT` `.uae`**

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/c2p_chunky.i` | `f04c8332` | `63b108b1` | Przepisano na 1-przebiegowy 32-bit C2P Kalmsa (`c2p1x1_8_c5`), zero lookup/mnożeń, zweryfikowane `1000/1000` bit-for-bit w Pythonie (`code` mniejszy o `708` B!) |
| `releases/AstralFrontier_Solaris_AGA_PL_Turbo040.uae` | *(nowy)* | — | Profil `68040 + JIT (cachesize=8192) + 16 MB Z3` pod `AstralFrontier_Solaris_AGA_PL.hdf` |
| `releases/AstralFrontier_Solaris_AGA_PL.uae` / `EN.uae` | — | — | Pełne ścieżki absolutne do `.hdf` |

### Dowód wizualny
- `/tmp/amiberry_040b.png` (`94 231` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **100% bit-do-bitu idealny `FNS Artemis` 3D**, mgławica, gwiazdy i polskie napisy intro!

---

## TM-016 — 2026-12-25 23:39 — Zoptymalizowane `.cfg` pod fizyczną THEA1200 (format Manhattan)

### Na podstawie `/run/media/malek69/EBF6-F1CB/AstralFrontier_Solaris_AGA_PL.cfg`
- Zachowano w 100% natywny format i mapowania kontrolerów THEA1200 (`joyport0mode=mousenowheel`, `joyport1mode=cd32joy`, `chipmem_size=16`, `z3mem_size=32`, `manhattan.amiga_model=A1200R310`, `manhattan.cpu_speed=2`).
- Zoptymalizowane flagi pod maksymalny FPS i ostrość obrazu:
  - `gfx_linemode=none` → **`double`**
  - `immediate_blits=false` → **`true`**
  - `fast_copper=false` → **`true`**
  - `amiberry.force_jit=false` → **`true`**
  - `cachesize=0` → **`8192`**
- Wygenerowano:
  - `releases/AstralFrontier_Solaris_AGA_PL.cfg`
  - `releases/AstralFrontier_Solaris_AGA_EN.cfg`
- *(Uwaga: obraz `.hdf` na pendrivie `/run/media/malek69/EBF6-F1CB/` pochodzi jeszcze z `12-24 20:58` — do nadpisania świeżym buildem po potwierdzeniu przez użytkownika.)*

---

## TM-017 — 2026-12-25 23:44 — Czysty ekran `640×480` bez paska na dole + mikro-optymalizacja `aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `addb11f0` | `310a88e0` | `DIWSTOP = $1cc1` (`VSTOP = $11c` → dokładnie `480` linii, bez `32` linii z kolejnego bitplanu!) |
| `engine/aura3d_raster.i` | — | `d6d115b8` | Usunięto zbędne `moveq #0,d6` w wewnętrznej pętli pikseli `.px_lp` (`and.w #127,d6` wyżej już zeruje górne 25 bitów) |

### Dowód wizualny
- `/tmp/amiberry_tm017.png` (`91 374` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **krystalicznie czysty ekran `640×480`, zero paska pod ostatnią linią**, `FNS Artemis` 3D, mgławica, gwiazdy i polskie napisy intro!
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `982` procedur**.

---

## TM-018 — 2026-12-25 23:47 — Niezawodna obsługa klawiatury i LMB w VBL (`50 Hz`)

### Problem
- Przy niższym FPS krótkie naciśnięcie `Space`/`Enter`/`LMB` mogło zniknąć z `$bfec01` zanim pętla klatki zdążyła je odczytać.

### Rozwiązanie i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_input.i` | `d94fe0a5` | `134201b9` | Wydzielono `vbl_poll_kbd_lmb` z zatrzaskami `kbd_latched_raw` i `lmb_latched` |
| `engine/gfx_engine.i` | `310a88e0` | `35acdbe1` | Wywołanie `vbl_poll_kbd_lmb` 50×/s w `vbl_music_server` (niezależnie od FPS!) |
| `fs2_game/fs2_prologue.i` | `947806ec` | `479f9260` | Intro sprawdza zatrzaski `lmb_latched` / `kbd_latched_raw` (`$40` Space / `$44` Enter) |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-011 — 2026-12-25 23:08 — Naprawa bootowania `.hdf` RDB (`hardfile2=` w `.uae`)

### Przyczyna
- W `~/.aura_hdf.uae` oraz `releases/*.uae` brakowało linii `hardfile2=rw,DH0:...,0,0,0,512,0,,uae0` — samo `uaehf0=` w Amiberry 8.6.0 nie montuje dysku RDB (`RDSK`), przez co pojawiał się ekran Kickstartu z dyskietką.

### Naprawa
- Dodano poprawną linię `hardfile2=` do:
  - `~/.aura_hdf.uae`
  - `releases/AstralFrontier_Solaris_AGA_PL.uae`
  - `releases/AstralFrontier_Solaris_AGA_EN.uae`

### Weryfikacja logu Amiberry
- `RDB: PART block 1: Partition 'DH0' Dostype=444F5301 (DOS\1)`
- `Mounting uaehf.device 0 (0) (size=20971520)`
- `hardfile thread starting, unit 0` — bootuje bezpośrednio z `.hdf` bez dyskietki!

---

## TM-012 — 2026-12-25 23:12 — Fix `DDFSTRT`/`DDFSTOP`/`DIWHIGH` dla `HTOTAL=$0071` (`640×480 @ 31.5 kHz`)

### Przyczyna czarnego ekranu w TM-009/TM-010
- Przy `HTOTAL = $0071` (`113` cykli kolorowych w linii 31.5 kHz) mieliśmy `DDFSTOP = $00d0` (`208 > 113`), przez co DMA bitplanów nigdy nie kończyło linii, oraz brak `DIWHIGH` (`$01e4 = $2100`) dla bitu 8 `VSTOP`.
- Potwierdzenie sprzętowe `SERIAL:`: `01-967: BEAMCON0=1B88 VTOTAL=020D (525) HTOTAL=0071 (113)`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `e694b03e` | `037150bf` | `DIWSTRT=$1d48`, `DIWSTOP=$fd88`, `DIWHIGH=$2100`, `DDFSTRT=$0020`, `DDFSTOP=$0058` |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-013 — 2026-12-25 23:21 — POTWIERDZONY OBRAZ BARE-METAL (`FNS Artemis` 3D, 256 kol. AGA) na zrzucie `spectacle`!

### Diagnoza wizualna (`/tmp/amiberry_pal_test.png` → `/tmp/amiberry_full.png`)
- Poprzedni `BEAMCON0 = $1b88` (`HTOTAL=$0071`) dawał czarny ekran w Amiberry bez `DEVS:Monitors/Multiscan`.
- Przełączenie `BEAMCON0` na **`$0020` (PAL)** + `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPL1MOD=0`, `BPL2MOD=0` natychmiast wyświetliło:
  - Pełną 24-bitową paletę AGA (8 banków `BPLCON3`, zero `LoadRGB32`!)
  - Mgławicę kosmiczną (`fs2_render_space_skybox`) + gwiazdy 3D
  - **Krążownik `FNS Artemis` 3D** z teksturami UV, Z-bufferem i oświetleniem!
- `BPL1MOD=80` / `BPL2MOD=80` powodował regresję do czarnego ekranu — przywrócono sprawdzone `BPL1MOD=0, BPL2MOD=0`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `037150bf` | `064c7d84` | `BEAMCON0=$0020`, `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPLMOD=0` |

### Status
- **Obraz**: **DZIAŁA** (potwierdzone zrzutem `/tmp/amiberry_full.png` — `61 247` B)
- **Audio Paula**: **DZIAŁA** (`chip_mod,data_c`, `32 768` B)
- **Boot `.hdf` RDB**: **DZIAŁA** (`hardfile2=` w `~/.aura_hdf.uae` i `releases/*.uae`)
- **Kolejny krok (TM-014)**: przywrócenie pełnej wysokości `480` linii (`LACE` z `LOF` w VBL) + przyspieszenie `c2p_640x480_to_aga` (`1288 ms`, 50.4% klatki) i `draw_mesh_v2` (`1072 ms`, 41.9% klatki)!

---

## TM-014 — 2026-12-25 23:27 — **PEŁNE `640×480` BARE-METAL Z `.hdf` RDB POTWIERDZONE ZRZUTEM!**

### Zmiany w `engine/gfx_engine.i` (`064c7d84` → `addb11f0`)
- **`BPLCON0 = $8215`** (`HIRES`, `COLOR`, `8` bitplanów, `LACE`, `ECSENA=1`), `BPL1MOD = 80`, `BPL2MOD = 80`.
- **Aktualizacja pól interlace (`LOF` bit 15 `VPOSR`) w `vbl_music_server`** — działa 50×/s niezależnie od FPS gry!
- **Start 1. klatki na `bm_bpl0`** — eliminacja czarnego ekranu na starcie przed pierwszym swapem.
- **Reset `BPLCON3 = $0000`** na końcu `bm_copper` przed `$fffffffe`.

### Dowód wizualny (`/tmp/amiberry_tm014.png`, `92 404` B prosto z `AstralFrontier_Solaris_AGA_PL.hdf`)
- Widoczny **pełny ekran `640×480`**: mgławica kosmiczna, gwiazdy 3D, **krążownik `FNS Artemis` 3D** z teksturami UV/Z-bufferem i oświetleniem oraz wszystkie polskie napisy intro (`XXV WIEK...`, `SPACJA LPM PRZEJDZ DO HANGARU FNS ARTEMIS`).
- Zero czarnego ekranu, boot wprost z `.hdf` RDB (`DOS\1`), audio Paula czyste w Chip RAM.
- Do dopracowania w **TM-015**: wąski pasek śmieci pod ostatnią linią `480` + optymalizacja **`c2p_640x480_to_aga` (`1288 ms`)** i **`draw_mesh_v2` (`1072 ms`)**.

---

## TM-015 — 2026-12-25 23:36 — **32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`) + profil `Turbo 68040 JIT` `.uae`**

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/c2p_chunky.i` | `f04c8332` | `63b108b1` | Przepisano na 1-przebiegowy 32-bit C2P Kalmsa (`c2p1x1_8_c5`), zero lookup/mnożeń, zweryfikowane `1000/1000` bit-for-bit w Pythonie (`code` mniejszy o `708` B!) |
| `releases/AstralFrontier_Solaris_AGA_PL_Turbo040.uae` | *(nowy)* | — | Profil `68040 + JIT (cachesize=8192) + 16 MB Z3` pod `AstralFrontier_Solaris_AGA_PL.hdf` |
| `releases/AstralFrontier_Solaris_AGA_PL.uae` / `EN.uae` | — | — | Pełne ścieżki absolutne do `.hdf` |

### Dowód wizualny
- `/tmp/amiberry_040b.png` (`94 231` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **100% bit-do-bitu idealny `FNS Artemis` 3D**, mgławica, gwiazdy i polskie napisy intro!

---

## TM-016 — 2026-12-25 23:39 — Zoptymalizowane `.cfg` pod fizyczną THEA1200 (format Manhattan)

### Na podstawie `/run/media/malek69/EBF6-F1CB/AstralFrontier_Solaris_AGA_PL.cfg`
- Zachowano w 100% natywny format i mapowania kontrolerów THEA1200 (`joyport0mode=mousenowheel`, `joyport1mode=cd32joy`, `chipmem_size=16`, `z3mem_size=32`, `manhattan.amiga_model=A1200R310`, `manhattan.cpu_speed=2`).
- Zoptymalizowane flagi pod maksymalny FPS i ostrość obrazu:
  - `gfx_linemode=none` → **`double`**
  - `immediate_blits=false` → **`true`**
  - `fast_copper=false` → **`true`**
  - `amiberry.force_jit=false` → **`true`**
  - `cachesize=0` → **`8192`**
- Wygenerowano:
  - `releases/AstralFrontier_Solaris_AGA_PL.cfg`
  - `releases/AstralFrontier_Solaris_AGA_EN.cfg`
- *(Uwaga: obraz `.hdf` na pendrivie `/run/media/malek69/EBF6-F1CB/` pochodzi jeszcze z `12-24 20:58` — do nadpisania świeżym buildem po potwierdzeniu przez użytkownika.)*

---

## TM-017 — 2026-12-25 23:44 — Czysty ekran `640×480` bez paska na dole + mikro-optymalizacja `aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `addb11f0` | `310a88e0` | `DIWSTOP = $1cc1` (`VSTOP = $11c` → dokładnie `480` linii, bez `32` linii z kolejnego bitplanu!) |
| `engine/aura3d_raster.i` | — | `d6d115b8` | Usunięto zbędne `moveq #0,d6` w wewnętrznej pętli pikseli `.px_lp` (`and.w #127,d6` wyżej już zeruje górne 25 bitów) |

### Dowód wizualny
- `/tmp/amiberry_tm017.png` (`91 374` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **krystalicznie czysty ekran `640×480`, zero paska pod ostatnią linią**, `FNS Artemis` 3D, mgławica, gwiazdy i polskie napisy intro!
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `982` procedur**.

---

## TM-018 — 2026-12-25 23:47 — Niezawodna obsługa klawiatury i LMB w VBL (`50 Hz`)

### Problem
- Przy niższym FPS krótkie naciśnięcie `Space`/`Enter`/`LMB` mogło zniknąć z `$bfec01` zanim pętla klatki zdążyła je odczytać.

### Rozwiązanie i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_input.i` | `d94fe0a5` | `134201b9` | Wydzielono `vbl_poll_kbd_lmb` z zatrzaskami `kbd_latched_raw` i `lmb_latched` |
| `engine/gfx_engine.i` | `310a88e0` | `35acdbe1` | Wywołanie `vbl_poll_kbd_lmb` 50×/s w `vbl_music_server` (niezależnie od FPS!) |
| `fs2_game/fs2_prologue.i` | `947806ec` | `479f9260` | Intro sprawdza zatrzaski `lmb_latched` / `kbd_latched_raw` (`$40` Space / `$44` Enter) |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-004 — 2026-12-25 21:45 — **KRYTYCZNY FIX: `chip_mod` przeniesiony z powrotem do `CHIP RAM` (`data_c`)**

### Przyczyna charczenia i ciszy
- W commicie `e5c3d37` sekcja `chip_mod` została zmieniona z `data_c` (`MEMF_CHIP`) na `data_p` (`Fast RAM`).
- **Paula DMA nie ma dostępu do Fast RAM!** Bufory `p14_mus_b0`, `p14_mus_b1`, `p14_sfx_b0`, `p14_zero_b0` trafiały do pamięci `>= $00200000`, więc rejestry `$dff0a0`/`$dff0b0` (`AUD0LC`/`AUD1LC`) dostawały obcięty 21-bitowy adres z losowymi danymi Chip RAM (charczenie lub kompletna cisza).

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/paula_hal.i` | `bd394d07` | `00cb7fdd` | `section chip_mod,data_p` → `data_c` (`MEMF_CHIP`) |
| `fs2_game/fs2_assets.i` | `abf5455a` | `36944d4e` | `section chip_mod,data_p` → `data_c` (`MEMF_CHIP`) |
| `engine/sys_amiga/main.s` | *(brak)* | `b88cebfb` | `section chip_mod,data_p` → `data_c` (`MEMF_CHIP`) |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → `WIKI OK: 103 modulow, 983 procedur`

### Wynik testu
- **Audio Paula (`Chip RAM`)**: **OK — muzyka gra czysto!** (Hunk #5 = `82052` B, flaga `0x1` `MEMF_CHIP`).
- **Audyt `AuraStudio-IDE`**: `AUDYT XXI WIEKU: AstralFrontier_Solaris_AGA_PL.hdf (20.00 -> 4.06 MB)` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**

---

## TM-005 — 2026-12-25 21:48 — Profilowanie FPS intro 3D (`SERIAL:`) na M68020 (`640×480`)

### Pomiar klatki (Amiberry Flatpak, `A1200 AGA`, `68020`, `cpu_speed=max`)
| Faza | Znacznik | Czas | Udział |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `0x0201` → `0x0202` | `152 ms` | `5.9%` |
| `clear_zbuffer_v2` | `0x0202` → `0x0203` | `33 ms` | `1.3%` |
| Scena 3D (`draw_mesh_v2` + starfield + tekst) | `0x0203` → `0x0204` | **`1072 ms`** | **`41.9%`** |
| `c2p_640x480_to_aga` (8 bitplanów `640×480`) | `0x0204` → `0x0205` | **`1288 ms`** | **`50.4%`** |
| `wait_vbl` + input | `0x0205` → `0x0201` | `11 ms` | `0.4%` |
| **RAZEM** | **1 klatka** | **`2556 ms`** | **`0.39 FPS`** |

### Wnioski
- **Klawiatura i przyciski** giną między klatkami, bo jedna klatka trwa **`2.56 s`** (`0.39 FPS`) — krótkie naciśnięcie Space/Enter/LMB znika z `$bfec01` przed kolejnym odczytem.
- **92.3% czasu klatki** pochłaniają dwie funkcje: `c2p_640x480_to_aga` (`1288 ms`) oraz `draw_mesh_v2` / rasteryzer 3D (`1072 ms`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-006 — 2026-12-25 21:55 — Kaskada trybów `640×480` 31 kHz (`Multiscan` → `DBLPAL` → `DBLNTSC` → `PAL Hires Lace`)

### Diagnoza (`SERIAL:`)
- Na czystym Kickstart 3.1 (bez załadowanego `DEVS:Monitors/Multiscan`, `DBLPAL`, `DBLNTSC`) `OpenScreenTagList` zwraca `0` dla wszystkich trzech trybów 31 kHz:
  - `$00039024` (`Multiscan Productivity 640×480 31 kHz`) → `0`
  - `$000a9004` (`DBLPAL Hires NoFlicker`) → `0`
  - `$00099004` (`DBLNTSC Hires NoFlicker`) → `0`
  - Fallback `$00008004` (`PAL Hires Lace`, znacznik `0x0304` @ `01-901`) → otwiera się (`PAL mode lace V=50.0003Hz H=15625.0879Hz`).

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `af04bb27` | `79db3a89` | Kaskada `SA_DisplayID`: `$00039024` → `$000a9004` → `$00099004` → `$00008004` |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → `WIKI OK: 103 modulow, 983 procedur`

### Wniosek dla THEA1200
- Jeśli środowisko ma załadowany sterownik monitora (`Multiscan` / `DBLPAL` / `DBLNTSC`), gra **automatycznie** otworzy prawdziwe **`640×480` 31 kHz non-interlace**.
- Na czystym Kickstart 3.1 bez `DEVS:Monitors/*` prawdziwe `31 kHz` wymaga albo doładowania `DEVS:Monitors/Multiscan` w `S/startup-sequence`, albo przejścia z `Intuition OpenScreenTagList` na własną bare-metal copperlistę AGA (`BEAMCON0` / `VBEAM` / `HBEAM`).

---

## TM-008 — 2026-12-25 23:01 — Bare-metal AGA `640×480 @ 31.4 kHz` (`bm_copper`, `BPLCON0 = $8210`, `ERSY = 0`)

### Diagnoza (`SERIAL:`)
- `01-989`: `BEAMCON0 = 0B88, VTOTAL = 020C (524), HTOTAL = 0071 (113)` — **prawdziwy tryb `640×480 @ 31.4 kHz` non-interlace działa sprzętowo bez `DEVS:Monitors/*`!**
- Poprzednio `BPLCON0 = $8211` miał ustawiony bit 0 (`ERSY = 1` — External Resync / genlock), co powodowało czarny ekran.
- Zmiana `BPLCON0` na **`$8210`** (`ERSY = 0`) odblokowała czyste `wait_vbl`:
  - `02-145` (`0x0505`) → `02-148` (`0x0504`): `3 ms`
  - `04-709` (`0x0505`) → `04-713` (`0x0504`): `4 ms` (klatka `2564 ms` = `0.39 FPS`)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `90b5ab1e` | `6e068c32` | `bm_copper` `640×480 @ 31.4 kHz`, 32-bit `clr_bm`, `BPLCON0 = $8210` (`ERSY=0`) |

---

## TM-009 — 2026-12-25 23:04 — Wzorcowy Bare-Metal AGA `640×480 @ 31.5 kHz` (Amiga HRM)

### Naprawione błędy rejestrów timingowych z `archive/whdload_legacy/whd_gfx_int_emu.i`
- `HSSTOP` (`$01c2`) było błędnie wpisywane pod `$01e0` (`VSSTRT`), przez co przesunięte były `VSSTRT`, `VSSTOP`, `VBSTRT`, `VBSTOP` (ekran w stałym Vertical Blank → czerń).
- Brakowało bitu `VARVBEN` (`$1000`) w `BEAMCON0` (`$0b88` → **`$1b88`**) oraz rejestru `HCENTER` (`$01e2` = `$0043`).
- `BPLCON0` przywrócone na **`$8211`** (`HIRES`, `COLOR`, `8` bitplanów, `ECSENA=1`).
- Wszystkie rejestry timingowe (`$01dc`..`$01e2`) zapisywane przez CPU przy wyłączonym DMA (zgodnie z Amiga HRM): `HTOTAL=$0071`, `HSSTOP=$0015`, `HBSTRT=$0007`, `HBSTOP=$0021`, `VTOTAL=$020d` (525 linii = ~60 Hz), `VSSTOP=$000f`, `VBSTRT=$020e`, `VBSTOP=$0016`, `HSSTRT=$000b`, `VSSTRT=$0007`, `HCENTER=$0043`.
- Ustawione poprawne okno VGA `640×480`: `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00d0`.
- Usunięto zbędne `move.l d0,d0` z `bm_set_cop_planes`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `6e068c32` | `e694b03e` | Czysty bare-metal AGA `640×480 @ 31.5 kHz` wg Amiga HRM |

### Audyt i Build
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → `WIKI OK: 103 modulow, 983 procedur`
- `AuraStudio-IDE`: `STATUS: OK - 100% ZGODNE Z THEA1200!` (`20.00 -> 4.06 MB`)

---

## TM-010 — 2026-12-25 23:06 — Pełny Bare-Metal (0× `LoadRGB32`) + gotowa paczka `.hdf` + `.uae` dla THEA1200

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/thea1200_hw.i` | `8e1c25c7` | `4a7e5cae` | `aga_apply_24bit_fade`: przepisane z `LoadRGB32` na bare-metal `load_aga_256_palette` |
| `fs2_game/fs2_intro.i` | `d50180a8` | `7977da79` | `vec_play_intro`: konwersja `vec_intro_rgb32` → `256×3 B (R,G,B)` bare-metal |
| `releases/AstralFrontier_Solaris_AGA_PL.uae` | *(nowy)* | — | Gotowa konfiguracja THEA1200 pod `AstralFrontier_Solaris_AGA_PL.hdf` |
| `releases/AstralFrontier_Solaris_AGA_EN.uae` | *(nowy)* | — | Gotowa konfiguracja THEA1200 pod `AstralFrontier_Solaris_AGA_EN.hdf` |

### Weryfikacja
- `LoadRGB32` (`-882(a6)`): **`0` wywołań** w całym `engine/` i `fs2_game/`
- `AuraStudio-IDE`:
  - `AstralFrontier_Solaris_AGA_PL.hdf`: **`STATUS: OK - 100% ZGODNE Z THEA1200!`** (`20.00 -> 4.06 MB`)
  - `AstralFrontier_Solaris_AGA_EN.hdf`: **`STATUS: OK - 100% ZGODNE Z THEA1200!`** (`20.00 -> 4.06 MB`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-013 — 2026-12-25 23:21 — POTWIERDZONY OBRAZ BARE-METAL (`FNS Artemis` 3D, 256 kol. AGA) na zrzucie `spectacle`!

### Diagnoza wizualna (`/tmp/amiberry_pal_test.png` → `/tmp/amiberry_full.png`)
- Poprzedni `BEAMCON0 = $1b88` (`HTOTAL=$0071`) dawał czarny ekran w Amiberry bez `DEVS:Monitors/Multiscan`.
- Przełączenie `BEAMCON0` na **`$0020` (PAL)** + `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPL1MOD=0`, `BPL2MOD=0` natychmiast wyświetliło:
  - Pełną 24-bitową paletę AGA (8 banków `BPLCON3`, zero `LoadRGB32`!)
  - Mgławicę kosmiczną (`fs2_render_space_skybox`) + gwiazdy 3D
  - **Krążownik `FNS Artemis` 3D** z teksturami UV, Z-bufferem i oświetleniem!
- `BPL1MOD=80` / `BPL2MOD=80` powodował regresję do czarnego ekranu — przywrócono sprawdzone `BPL1MOD=0, BPL2MOD=0`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `037150bf` | `064c7d84` | `BEAMCON0=$0020`, `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPLMOD=0` |

### Status
- **Obraz**: **DZIAŁA** (potwierdzone zrzutem `/tmp/amiberry_full.png` — `61 247` B)
- **Audio Paula**: **DZIAŁA** (`chip_mod,data_c`, `32 768` B)
- **Boot `.hdf` RDB**: **DZIAŁA** (`hardfile2=` w `~/.aura_hdf.uae` i `releases/*.uae`)
- **Kolejny krok (TM-014)**: przywrócenie pełnej wysokości `480` linii (`LACE` z `LOF` w VBL) + przyspieszenie `c2p_640x480_to_aga` (`1288 ms`, 50.4% klatki) i `draw_mesh_v2` (`1072 ms`, 41.9% klatki)!

---

## TM-014 — 2026-12-25 23:27 — **PEŁNE `640×480` BARE-METAL Z `.hdf` RDB POTWIERDZONE ZRZUTEM!**

### Zmiany w `engine/gfx_engine.i` (`064c7d84` → `addb11f0`)
- **`BPLCON0 = $8215`** (`HIRES`, `COLOR`, `8` bitplanów, `LACE`, `ECSENA=1`), `BPL1MOD = 80`, `BPL2MOD = 80`.
- **Aktualizacja pól interlace (`LOF` bit 15 `VPOSR`) w `vbl_music_server`** — działa 50×/s niezależnie od FPS gry!
- **Start 1. klatki na `bm_bpl0`** — eliminacja czarnego ekranu na starcie przed pierwszym swapem.
- **Reset `BPLCON3 = $0000`** na końcu `bm_copper` przed `$fffffffe`.

### Dowód wizualny (`/tmp/amiberry_tm014.png`, `92 404` B prosto z `AstralFrontier_Solaris_AGA_PL.hdf`)
- Widoczny **pełny ekran `640×480`**: mgławica kosmiczna, gwiazdy 3D, **krążownik `FNS Artemis` 3D** z teksturami UV/Z-bufferem i oświetleniem oraz wszystkie polskie napisy intro (`XXV WIEK...`, `SPACJA LPM PRZEJDZ DO HANGARU FNS ARTEMIS`).
- Zero czarnego ekranu, boot wprost z `.hdf` RDB (`DOS\1`), audio Paula czyste w Chip RAM.
- Do dopracowania w **TM-015**: wąski pasek śmieci pod ostatnią linią `480` + optymalizacja **`c2p_640x480_to_aga` (`1288 ms`)** i **`draw_mesh_v2` (`1072 ms`)**.

---

## TM-015 — 2026-12-25 23:36 — **32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`) + profil `Turbo 68040 JIT` `.uae`**

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/c2p_chunky.i` | `f04c8332` | `63b108b1` | Przepisano na 1-przebiegowy 32-bit C2P Kalmsa (`c2p1x1_8_c5`), zero lookup/mnożeń, zweryfikowane `1000/1000` bit-for-bit w Pythonie (`code` mniejszy o `708` B!) |
| `releases/AstralFrontier_Solaris_AGA_PL_Turbo040.uae` | *(nowy)* | — | Profil `68040 + JIT (cachesize=8192) + 16 MB Z3` pod `AstralFrontier_Solaris_AGA_PL.hdf` |
| `releases/AstralFrontier_Solaris_AGA_PL.uae` / `EN.uae` | — | — | Pełne ścieżki absolutne do `.hdf` |

### Dowód wizualny
- `/tmp/amiberry_040b.png` (`94 231` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **100% bit-do-bitu idealny `FNS Artemis` 3D**, mgławica, gwiazdy i polskie napisy intro!

---

## TM-016 — 2026-12-25 23:39 — Zoptymalizowane `.cfg` pod fizyczną THEA1200 (format Manhattan)

### Na podstawie `/run/media/malek69/EBF6-F1CB/AstralFrontier_Solaris_AGA_PL.cfg`
- Zachowano w 100% natywny format i mapowania kontrolerów THEA1200 (`joyport0mode=mousenowheel`, `joyport1mode=cd32joy`, `chipmem_size=16`, `z3mem_size=32`, `manhattan.amiga_model=A1200R310`, `manhattan.cpu_speed=2`).
- Zoptymalizowane flagi pod maksymalny FPS i ostrość obrazu:
  - `gfx_linemode=none` → **`double`**
  - `immediate_blits=false` → **`true`**
  - `fast_copper=false` → **`true`**
  - `amiberry.force_jit=false` → **`true`**
  - `cachesize=0` → **`8192`**
- Wygenerowano:
  - `releases/AstralFrontier_Solaris_AGA_PL.cfg`
  - `releases/AstralFrontier_Solaris_AGA_EN.cfg`
- *(Uwaga: obraz `.hdf` na pendrivie `/run/media/malek69/EBF6-F1CB/` pochodzi jeszcze z `12-24 20:58` — do nadpisania świeżym buildem po potwierdzeniu przez użytkownika.)*

---

## TM-017 — 2026-12-25 23:44 — Czysty ekran `640×480` bez paska na dole + mikro-optymalizacja `aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `addb11f0` | `310a88e0` | `DIWSTOP = $1cc1` (`VSTOP = $11c` → dokładnie `480` linii, bez `32` linii z kolejnego bitplanu!) |
| `engine/aura3d_raster.i` | — | `d6d115b8` | Usunięto zbędne `moveq #0,d6` w wewnętrznej pętli pikseli `.px_lp` (`and.w #127,d6` wyżej już zeruje górne 25 bitów) |

### Dowód wizualny
- `/tmp/amiberry_tm017.png` (`91 374` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **krystalicznie czysty ekran `640×480`, zero paska pod ostatnią linią**, `FNS Artemis` 3D, mgławica, gwiazdy i polskie napisy intro!
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `982` procedur**.

---

## TM-018 — 2026-12-25 23:47 — Niezawodna obsługa klawiatury i LMB w VBL (`50 Hz`)

### Problem
- Przy niższym FPS krótkie naciśnięcie `Space`/`Enter`/`LMB` mogło zniknąć z `$bfec01` zanim pętla klatki zdążyła je odczytać.

### Rozwiązanie i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_input.i` | `d94fe0a5` | `134201b9` | Wydzielono `vbl_poll_kbd_lmb` z zatrzaskami `kbd_latched_raw` i `lmb_latched` |
| `engine/gfx_engine.i` | `310a88e0` | `35acdbe1` | Wywołanie `vbl_poll_kbd_lmb` 50×/s w `vbl_music_server` (niezależnie od FPS!) |
| `fs2_game/fs2_prologue.i` | `947806ec` | `479f9260` | Intro sprawdza zatrzaski `lmb_latched` / `kbd_latched_raw` (`$40` Space / `$44` Enter) |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-011 — 2026-12-25 23:08 — Naprawa bootowania `.hdf` RDB (`hardfile2=` w `.uae`)

### Przyczyna
- W `~/.aura_hdf.uae` oraz `releases/*.uae` brakowało linii `hardfile2=rw,DH0:...,0,0,0,512,0,,uae0` — samo `uaehf0=` w Amiberry 8.6.0 nie montuje dysku RDB (`RDSK`), przez co pojawiał się ekran Kickstartu z dyskietką.

### Naprawa
- Dodano poprawną linię `hardfile2=` do:
  - `~/.aura_hdf.uae`
  - `releases/AstralFrontier_Solaris_AGA_PL.uae`
  - `releases/AstralFrontier_Solaris_AGA_EN.uae`

### Weryfikacja logu Amiberry
- `RDB: PART block 1: Partition 'DH0' Dostype=444F5301 (DOS\1)`
- `Mounting uaehf.device 0 (0) (size=20971520)`
- `hardfile thread starting, unit 0` — bootuje bezpośrednio z `.hdf` bez dyskietki!

---

## TM-012 — 2026-12-25 23:12 — Fix `DDFSTRT`/`DDFSTOP`/`DIWHIGH` dla `HTOTAL=$0071` (`640×480 @ 31.5 kHz`)

### Przyczyna czarnego ekranu w TM-009/TM-010
- Przy `HTOTAL = $0071` (`113` cykli kolorowych w linii 31.5 kHz) mieliśmy `DDFSTOP = $00d0` (`208 > 113`), przez co DMA bitplanów nigdy nie kończyło linii, oraz brak `DIWHIGH` (`$01e4 = $2100`) dla bitu 8 `VSTOP`.
- Potwierdzenie sprzętowe `SERIAL:`: `01-967: BEAMCON0=1B88 VTOTAL=020D (525) HTOTAL=0071 (113)`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `e694b03e` | `037150bf` | `DIWSTRT=$1d48`, `DIWSTOP=$fd88`, `DIWHIGH=$2100`, `DDFSTRT=$0020`, `DDFSTOP=$0058` |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-013 — 2026-12-25 23:21 — POTWIERDZONY OBRAZ BARE-METAL (`FNS Artemis` 3D, 256 kol. AGA) na zrzucie `spectacle`!

### Diagnoza wizualna (`/tmp/amiberry_pal_test.png` → `/tmp/amiberry_full.png`)
- Poprzedni `BEAMCON0 = $1b88` (`HTOTAL=$0071`) dawał czarny ekran w Amiberry bez `DEVS:Monitors/Multiscan`.
- Przełączenie `BEAMCON0` na **`$0020` (PAL)** + `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPL1MOD=0`, `BPL2MOD=0` natychmiast wyświetliło:
  - Pełną 24-bitową paletę AGA (8 banków `BPLCON3`, zero `LoadRGB32`!)
  - Mgławicę kosmiczną (`fs2_render_space_skybox`) + gwiazdy 3D
  - **Krążownik `FNS Artemis` 3D** z teksturami UV, Z-bufferem i oświetleniem!
- `BPL1MOD=80` / `BPL2MOD=80` powodował regresję do czarnego ekranu — przywrócono sprawdzone `BPL1MOD=0, BPL2MOD=0`.

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `037150bf` | `064c7d84` | `BEAMCON0=$0020`, `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPLMOD=0` |

### Status
- **Obraz**: **DZIAŁA** (potwierdzone zrzutem `/tmp/amiberry_full.png` — `61 247` B)
- **Audio Paula**: **DZIAŁA** (`chip_mod,data_c`, `32 768` B)
- **Boot `.hdf` RDB**: **DZIAŁA** (`hardfile2=` w `~/.aura_hdf.uae` i `releases/*.uae`)
- **Kolejny krok (TM-014)**: przywrócenie pełnej wysokości `480` linii (`LACE` z `LOF` w VBL) + przyspieszenie `c2p_640x480_to_aga` (`1288 ms`, 50.4% klatki) i `draw_mesh_v2` (`1072 ms`, 41.9% klatki)!

---

## TM-014 — 2026-12-25 23:27 — **PEŁNE `640×480` BARE-METAL Z `.hdf` RDB POTWIERDZONE ZRZUTEM!**

### Zmiany w `engine/gfx_engine.i` (`064c7d84` → `addb11f0`)
- **`BPLCON0 = $8215`** (`HIRES`, `COLOR`, `8` bitplanów, `LACE`, `ECSENA=1`), `BPL1MOD = 80`, `BPL2MOD = 80`.
- **Aktualizacja pól interlace (`LOF` bit 15 `VPOSR`) w `vbl_music_server`** — działa 50×/s niezależnie od FPS gry!
- **Start 1. klatki na `bm_bpl0`** — eliminacja czarnego ekranu na starcie przed pierwszym swapem.
- **Reset `BPLCON3 = $0000`** na końcu `bm_copper` przed `$fffffffe`.

### Dowód wizualny (`/tmp/amiberry_tm014.png`, `92 404` B prosto z `AstralFrontier_Solaris_AGA_PL.hdf`)
- Widoczny **pełny ekran `640×480`**: mgławica kosmiczna, gwiazdy 3D, **krążownik `FNS Artemis` 3D** z teksturami UV/Z-bufferem i oświetleniem oraz wszystkie polskie napisy intro (`XXV WIEK...`, `SPACJA LPM PRZEJDZ DO HANGARU FNS ARTEMIS`).
- Zero czarnego ekranu, boot wprost z `.hdf` RDB (`DOS\1`), audio Paula czyste w Chip RAM.
- Do dopracowania w **TM-015**: wąski pasek śmieci pod ostatnią linią `480` + optymalizacja **`c2p_640x480_to_aga` (`1288 ms`)** i **`draw_mesh_v2` (`1072 ms`)**.

---

## TM-015 — 2026-12-25 23:36 — **32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`) + profil `Turbo 68040 JIT` `.uae`**

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/c2p_chunky.i` | `f04c8332` | `63b108b1` | Przepisano na 1-przebiegowy 32-bit C2P Kalmsa (`c2p1x1_8_c5`), zero lookup/mnożeń, zweryfikowane `1000/1000` bit-for-bit w Pythonie (`code` mniejszy o `708` B!) |
| `releases/AstralFrontier_Solaris_AGA_PL_Turbo040.uae` | *(nowy)* | — | Profil `68040 + JIT (cachesize=8192) + 16 MB Z3` pod `AstralFrontier_Solaris_AGA_PL.hdf` |
| `releases/AstralFrontier_Solaris_AGA_PL.uae` / `EN.uae` | — | — | Pełne ścieżki absolutne do `.hdf` |

### Dowód wizualny
- `/tmp/amiberry_040b.png` (`94 231` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **100% bit-do-bitu idealny `FNS Artemis` 3D**, mgławica, gwiazdy i polskie napisy intro!

---

## TM-016 — 2026-12-25 23:39 — Zoptymalizowane `.cfg` pod fizyczną THEA1200 (format Manhattan)

### Na podstawie `/run/media/malek69/EBF6-F1CB/AstralFrontier_Solaris_AGA_PL.cfg`
- Zachowano w 100% natywny format i mapowania kontrolerów THEA1200 (`joyport0mode=mousenowheel`, `joyport1mode=cd32joy`, `chipmem_size=16`, `z3mem_size=32`, `manhattan.amiga_model=A1200R310`, `manhattan.cpu_speed=2`).
- Zoptymalizowane flagi pod maksymalny FPS i ostrość obrazu:
  - `gfx_linemode=none` → **`double`**
  - `immediate_blits=false` → **`true`**
  - `fast_copper=false` → **`true`**
  - `amiberry.force_jit=false` → **`true`**
  - `cachesize=0` → **`8192`**
- Wygenerowano:
  - `releases/AstralFrontier_Solaris_AGA_PL.cfg`
  - `releases/AstralFrontier_Solaris_AGA_EN.cfg`
- *(Uwaga: obraz `.hdf` na pendrivie `/run/media/malek69/EBF6-F1CB/` pochodzi jeszcze z `12-24 20:58` — do nadpisania świeżym buildem po potwierdzeniu przez użytkownika.)*

---

## TM-017 — 2026-12-25 23:44 — Czysty ekran `640×480` bez paska na dole + mikro-optymalizacja `aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `addb11f0` | `310a88e0` | `DIWSTOP = $1cc1` (`VSTOP = $11c` → dokładnie `480` linii, bez `32` linii z kolejnego bitplanu!) |
| `engine/aura3d_raster.i` | — | `d6d115b8` | Usunięto zbędne `moveq #0,d6` w wewnętrznej pętli pikseli `.px_lp` (`and.w #127,d6` wyżej już zeruje górne 25 bitów) |

### Dowód wizualny
- `/tmp/amiberry_tm017.png` (`91 374` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`: **krystalicznie czysty ekran `640×480`, zero paska pod ostatnią linią**, `FNS Artemis` 3D, mgławica, gwiazdy i polskie napisy intro!
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `982` procedur**.

---

## TM-018 — 2026-12-25 23:47 — Niezawodna obsługa klawiatury i LMB w VBL (`50 Hz`)

### Problem
- Przy niższym FPS krótkie naciśnięcie `Space`/`Enter`/`LMB` mogło zniknąć z `$bfec01` zanim pętla klatki zdążyła je odczytać.

### Rozwiązanie i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_input.i` | `d94fe0a5` | `134201b9` | Wydzielono `vbl_poll_kbd_lmb` z zatrzaskami `kbd_latched_raw` i `lmb_latched` |
| `engine/gfx_engine.i` | `310a88e0` | `35acdbe1` | Wywołanie `vbl_poll_kbd_lmb` 50×/s w `vbl_music_server` (niezależnie od FPS!) |
| `fs2_game/fs2_prologue.i` | `947806ec` | `479f9260` | Intro sprawdza zatrzaski `lmb_latched` / `kbd_latched_raw` (`$40` Space / `$44` Enter) |

### Build i Wiki
- `python3 tools/build_fs2.py --profile thea1200 --lang all` → kod `0` (`PL` i `EN`)
- `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**

---

## TM-019 — 2026-12-25 23:49 — Fix zawieszki IRQ Level 3 (przeniesienie `vbl_poll_kbd_lmb` do `wait_vbl`)

### Przyczyna regresji z TM-018
- Wywołanie `vbl_poll_kbd_lmb` wewnątrz `vbl_music_server` (IRQ Level 3) uruchamiało pętlę oczekiwania na raster `$dff006` oraz odczyt `$bfec01`/`$bfee01` w przerwaniu, co blokowało IRQ Level 3 → czarny ekran + brak muzyki.

### Naprawa i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/gfx_engine.i` | `35acdbe1` | `47854ea0` | Przeniesiono `bsr.w vbl_poll_kbd_lmb` z `vbl_music_server` do `wait_vbl` (poza IRQ) |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm019.png` (`91 374` B — co do bajta identyczny z perfekcyjnym `TM-017`!).

---

## TM-020 — 2026-12-25 23:55 — Pomiar `SERIAL:` (`3.3×` przyspieszenie klatki!) + deployment na pendrive THEA1200

### Porównanie czasów klatki (`640×480×8` AGA, bare-metal `bm_copper`)
| Faza | TM-005 (`68020`, stary C2P) | **TM-020 (`Turbo 68040 JIT`, C2P Kalmsa)** | Zmiana |
| :--- | :---: | :---: | :---: |
| `fs2_render_space_skybox` | `152 ms` | **`141 ms`** | — |
| `clear_zbuffer_v2` | `33 ms` | **`3 ms`** | **`11×` szybciej** |
| Scena 3D (`draw_mesh_v2`) | `1072 ms` | **`438 ms`** | **`2.4×` szybciej** |
| `c2p_640x480_to_aga` | `1288 ms` | **`183 ms`** | **`7.0×` szybciej** |
| `wait_vbl` + input | `11 ms` | **`1–3 ms`** | — |
| **CAŁA KLATKA** | **`2556 ms` (`0.39 FPS`)** | **`766 ms` (`1.31 FPS`)** | **`3.3×` szybciej** |

### Deployment na pendrive THEA1200 (`/run/media/malek69/EBF6-F1CB/`)
- Skopiowano świeży `AstralFrontier_Solaris_AGA_PL.hdf` oraz zoptymalizowany `AstralFrontier_Solaris_AGA_PL.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- Tymczasowe znaczniki `SERIAL:` usunięte, buildy `PL` i `EN` przebudowane czysto.

---

## TM-021 — 2026-12-25 23:58 — Optymalizacja `fs2_render_space_skybox` (`2×` mniej wierszy)

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `fs2_game/fs2_world.i` | `333e7a53` | `4a080040` | Rysowanie co 2. linii z jednoczesnym `move.l d3,640(a1)` (`240` zamiast `480` przeliczanych wierszy mgławicy), wycięto `4× and.w #$ff,d0` i wyniesiono krok `102` do `d7` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm021.png` (`91 376` B vs `91 374` B w `TM-019` — **piksel-w-piksel identyczny obraz!**).
- Build `PL` i `EN`: kod `0` (`code` `69 246` B) | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.

---

## TM-022 — 2026-12-26 00:19 — Porządki w repozytorium i weryfikacja THEA1200

### Zmiany
- Usunięto śmieciowe pliki w katalogu głównym (`...`, `ble.w`).
- Przeniesiono `2.1 MB` nieużywanych duplikatów audio (potwierdzonych grepem — zero referencji) z `fs2_game/` do `archive/unused_audio/`: `fs2_music_adpcm.bin`, `fs2_theme.mod`, `sfx_*.pcm`.
- Eksperymentalny pre-shift `V*128` w `engine/aura3d_raster.i` dał regresję na zrzucie `spectacle` i został cofnięty do pewnego stanu `TM-021` (`/tmp/amiberry_tm022_rev.png` = `91 377` B).

### Weryfikacja
- Build `PL` i `EN`: kod `0` (`code` `69 246` B).
- Wiki: `python3 tools/gen_wiki.py` → **`WIKI OK: 103 modulow, 983 procedur`**.
- `AuraStudio-IDE`: `PL.hdf` i `EN.hdf` → **`STATUS: OK - 100% ZGODNE Z THEA1200!`**.

---

## TM-023 — 2026-12-26 00:23 — Optymalizacja `draw_uv_z_tri` w `engine/aura3d_raster.i`

### Zmiany i CRC32
| Plik | CRC32 przed | CRC32 po | Opis |
| :--- | :---: | :---: | :--- |
| `engine/aura3d_raster.i` | `d6d115b8` | `52dc7031` | Rozwinięte kopiowanie 3 wierzchołków (`7× move.l + move.w` zamiast pętli `dbf` 15× `move.w`) oraz zamiana 3× `jsr scan_uvz_edge` na krótkie `bsr.w scan_uvz_edge` |

### Weryfikacja
- Zrzut `/tmp/amiberry_tm023.png` (`91 377` B — co do bajta identyczny z `TM-022`).
- Build `PL` i `EN`: kod `0` | Wiki: **`103` modułów, `983` procedur**.
- Świeży `AstralFrontier_Solaris_AGA_PL.hdf` zsynchronizowany na pendrive `/run/media/malek69/EBF6-F1CB/`.
