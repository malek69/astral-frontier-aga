# ROADMAP: Astral Frontier: Solaris AGA (`v2.1.1`)

> [English (EN)](ROADMAP_EN.md) | [README (PL)](README.md) | [Changelog (PL)](CHANGELOG.md) | [Wiki](docs/wiki/Home.md)

## Architektura Docelowa (`v2.1.1`)
- **Platforma:** **THEA1200**, **Amiga 1200 / 4000 (`MC68020+`)**, **Emu68 / PiStorm32** oraz **Amiberry / WinUAE / FS-UAE**.
- **Tryb wideo:** prawdziwe **`640×480` AGA `MULTISCAN:Productivity`, 256 kolorów, NON-INTERLACED (zero `LACE`)** poprzez `Devs:Monitors/Multiscan` + `OpenScreenTagList($00039024)` + `LoadRGB32`.
- **Dystrybucja:** czyste paczki `PL`/`EN` (bootowalny HDF `9 MB` z `Devs/Monitors/Multiscan` oraz `*_FSUAE.zip`).

## Etapy Realizacji (Stan faktyczny `v2.1.1`)
- [x] **Etap 6 — `640×480` NON-INTERLACED + Jakość (`v2.1.1`):** `Devs/Monitors/Multiscan` w HDF/ZIP, `OpenScreenTagList($00039024)` + `LoadRGB32` (zero `LACE`), naprawiony dekoder `delta-RLE` głów + `LZ4` (`55.6%`), naprawa 16-bit overflow gwiazd i `c2p_hud_now`, tłumienie SFX 3D (`p14_trigger_sfx_dist`), robaczki `UMF_WORM` w tunelu skoku, `7/7` guardów w `qa_guards.py` (w tym kotwica trybu graficznego `[7]`).
- [x] **Etap 1 — Fundament Bare-Metal (`freespace2.s`, `engine/gfx_engine.i`, `engine/copper_sky.i`):** własna copperlista `bm_copper` `640×480` AGA 256 kolorów (24-bit `BPLCON3`), 8 sprzętowych sprite'ów `SPR0`–`SPR7` (`50 Hz`) i bootowalny dysk RDB `.hdf` (`9 MB`).
- [x] **Etap 2 — Podsystem Audio Paula (`engine/paula_hal.i`, `engine/paula_mixer.i`):** bezprzerwaniowe DMA `AUD0–AUD3`, muzyka stereo `28 kHz`, dwuczęściowy laser (*piuuu* + ciągłe buczenie cewek) na `AUD2` (`64`), głosy `16 kHz` na `AUD3` (`32`) z auto-duckingiem muzyki.
- [x] **Etap 3 — Konwersja C2P, HUD `Y = 384` i Bufory (`engine/c2p_chunky.i`, `engine/fast_clear.i`, `fs2_game/fs2_hud.i`):** 1-przebiegowy 32-bitowy C2P Miki Kalmsa, **odcięta konsola HUD na `Y = 384` z ikoną taktyczną 2D (`48×32 px`)**, `clear_zbuffer_hud` (`-122 880 B`/klatkę), krótszy skybox mgławicy (`-20%`) i `c2p_hud_split_to_aga`.
- [x] **Etap 4 — Modularny rdzeń Aura3D v2.0.9 (`engine/aura3d_*.i`):** scena 3D (`16` encji), 3-osiowa fizyka z 3-sferową kolizją `CAPITAL`, AI z płynnym przechyłem `~45°`, kamera `LookAt`, Sutherland–Hodgman `Z_NEAR = 220`, przycinanie wiązek 3D, smukłe lasery myśliwców vs grube działa `CAPITAL` `4×4`, krótkie błyski trafień.
- [x] **Etap 5 — Zegar `50 Hz` (`hw_vbl_cnt`), TPP & Walka (`fs2_world.i`, `solaris_tpp.i`, `fs2_weapons.i`):** realny krok czasowy `fs2_dt` (`1..5`) dla AI/fizyki/broni i cooldownu SFX, płynny odlot FPP ↔ TPP (`F2`), rakiety `MX-50` spod dziobu statku, stożek autoaima `±96 px`.
- [x] **Etap 6 — Techdemo AI vs AI 14 statków (`solaris_techdemo.i`):** pełny pas rozpiski `Y = 384..479` (zero śmieci), wzajemny ogień myśliwców, torpeda bombowca i salwy burtowe obu okrętów liniowych.
- [x] **Etap 7 — 100% JIT-Clean i dokumentacja (`v2.0.9`):** `0` zapisywalnych zmiennych w `section code`, `0` błędów / `0` ostrzeżeń w `vasm`, aktualne README/CHANGELOG/Wiki.

## Kolejne cele (`v2.0.9+`)
- [ ] **Pełne testy i balans misji `M10`–`M28`** (obecnie `M0`–`M9` mają pełne tytuły/odprawy w `fs2_campaign_vp.i`, a `data/m00.pak .. m28.pak` zawierają wszystkie 29 misji).
- [ ] **Geometria dużych stacji `.pof` (`data/shp_6.msh`)** oraz usunięcie nieużywanego `data/m29.pak`.
- [ ] **Dalsza optymalizacja CPU na fizycznym THEA1200** (redukcja pozostałych `mulu`/`muls` w `fs2_hud.i` i `fs2_world.i`, opcjonalny lekki tryb tła).
- [ ] **Paczki WHDLoad `.lha`** po pełnym domknięciu kampanii.
