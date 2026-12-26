# ROADMAP: Astral Frontier: Solaris AGA (THEA1200 Bare-Metal)

> [English (EN)](ROADMAP_EN.md) | [README (PL)](README.md) | [Changelog (PL)](CHANGELOG.md) | [Wiki](docs/wiki/Home.md)

## Architektura Docelowa (`v2.0.5`)
- **Platforma:** **THEA1200** (Amiga AGA + `MC68040` + Fast RAM) oraz **Amiberry / WinUAE / FS-UAE**.
- **Dystrybucja:** bezpośrednie uruchamianie z bootowalnego dysku RDB **`.hdf` + `.cfg`** (oraz archiwum `_FSUAE.zip` pod emulator).
- **WHDLoad `.lha`:** **wstrzymane** do czasu ukończenia optymalizacji FPS na fizycznym THEA1200 i zamknięcia kampanii.

## Etapy Przebudowy (Stan faktyczny `v2.0.5`)
- [x] **Etap 1 — Fundament Bare-Metal (`freespace2.s`, `engine/gfx_engine.i`, `engine/copper_sky.i`):** własna copperlista `bm_copper` `640×480` AGA 256 kolorów (24-bit `BPLCON3`, `0× LoadRGB32`, `DIWSTOP=$1cc1`, `LOF` w VBL, boot RDB `.hdf`).
- [x] **Etap 2 — Podsystem Audio Paula (`engine/paula_hal.i`, `engine/paula_mixer.i`):** bezprzerwaniowe DMA `AUD0–AUD3`, muzyka `28 150 Hz` (`32 768 B` w `MEMF_CHIP`), 2-głosowy mikser addytywny SFX z saturacją `[-127..+127]`, głosy `16 kHz` (EQ/kompresor) i auto-ducking muzyki (`18 → 10`).
- [x] **Etap 3 — Konwersja C2P i Bufory (`engine/c2p_chunky.i`, `engine/fast_clear.i`):** 1-przebiegowy 32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`, `7.0×` szybciej) i `clear_zbuffer_v2` (`614 400 B`).
- [x] **Etap 4 — Modularny rdzeń Aura3D v2.0.5 (`engine/aura3d_*.i`):** wydzielenie `aura3d_scene.i`, `aura3d_physics.i`, `aura3d_ai.i`, `aura3d_camera.i`, `aura3d_clip.i` (Sutherland–Hodgman `Z_NEAR=220`), `aura3d_beams.i` i cienkich adapterów `solaris_*.i`.
- [x] **Etap 5 — Techdemo AI vs AI 14 statków (`solaris_techdemo.i`):** 2 klucze eskadr, 3 ujęcia reżyserskie kamery, Line of Sight 3D, 3 sylwetki broni (laser, plazma, rakieta) i screen-space culling.
- [ ] **Etap 6 — Optymalizacja FPS na fizycznym THEA1200 (PRIORYTET):** obecny wynik na sprzęcie to **`~5 FPS` (title) / `~1 FPS` (techdemo)**. Planowane: optymalizacja `fs2_render_space_skybox`, usunięcie zbędnego czyszczenia w `fs2_title.i`, trzymanie liczników/wskaźników C2P w rejestrach, obniżenie progu `LOD1` (`7500 → ~3500–4000`) i weryfikacja `manhattan.cpu_speed` w `.cfg`.
- [ ] **Etap 7 — Grywalność walki i kampania (`fs2_weapons.i`, `solaris_events.i`, `data/m00..m28.pak`):** powiększenie hitboxów myśliwców/bombowców (`140 → ~240–280`) i poprawa wyczucia celowania laserami, geometria dużych stacji `.pof` (`data/shp_6.msh`), pełne testy wszystkich 29 misji.
