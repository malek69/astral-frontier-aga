# Architektura Modułowa i Dziennik Zmian Silnika (Aura 3D + Vector + Paula)

## Aktualna mapa wspólnych modułów (`engine/` — 5 podsystemów, 15 modułów)
1. **Potok 3D AGA (`Aura 3D`):**
   - `engine/aura3d_math.i` — macierze 3×3, transformacje do układu kamery i rzutowanie `640×480`.
   - `engine/aura3d_mesh.i` — potok siatek 3D, *Guard-Band Culling* oraz pole 128 gwiazd/pyłu 3D z testem Z-Buffera (`aura3d_draw_starfield`).
   - `engine/aura3d_raster.i` — superskalarny rasteryzer skanlinii UV z 16-bitowym Z-Bufferem (`614 400 B`).
   - `engine/aura3d_envmap.i` — *Environment Mapping* i stan `aura_bss` wyrównany pod cache MC68040/060.
   - `engine/aura3d_v2.i` — lekki plik zbiorczy (`include` powyższych 4 modułów).
2. **Podsystem Audio (`Paula Engine`):**
   - `engine/paula_hal.i` — sprzętowy HAL Amiga Paula (4 kanały DMA `28 kHz`, sprzętowe podwójne buforowanie `AUDxLC` bez konfliktów Level 4 IRQ).
   - `engine/paula_mixer.i` — strumieniowanie muzyki z synchronizacją `INTREQR` (`8192 B` na półbufor) + mikser SFX i priorytetowy kanał głosowy *Betty* (`AUD2/3`).
   - `engine/paula14_dsp.i` & `engine/pt_player.i` — interfejs zbiorczy DSP oraz odtwarzacz `.MOD`.
3. **Silnik Wektorowy (`Vector Engine`):**
   - `engine/vector_engine_unified.i`, `engine/vec3d_engine.i`, `engine/vec_cutscene_module.i`, `engine/hp_meshes.i`.
4. **Warstwa Sprzętowa AGA & C2P (`HAL`):**
   - `engine/gfx_engine.i`, `engine/c2p_chunky.i`, `engine/fast_clear.i`, `engine/thea1200_hw.i`.
5. **Komunikacja & I/O (`IPC / Loader`):**
   - `engine/engine_ipc.i` (`ABI v2.0`), `engine/disk_loader.i`.

## Ostatnio zweryfikowane poprawki
- Rozdzielono `aura3d_v2.i` na 4 moduły i `paula14_dsp.i` na 2 moduły bez zależności od symboli gry (`fs2_*`).
- Dodano pole 128 gwiazd/pyłu 3D w przestrzeni kamery (`aura3d_draw_starfield`).
- Wdrożono bezprzerwaniowe audio Paula (muzyka na `AUD0/1`, strzały i głos pilota/Betty na `AUD2/3`).
- Wdrożono 4-kwadrantowe tarcze (`Przód / Tył / Lewa / Prawa`) oraz ujednolicono osie sterowania lotem (`fs2_flight.i`).

## Aktualizacja 2026-12-15 (Wieczór)
- Rozbudowano potok 3D o hierarchiczne pod-obiekty (`draw_subobject_v2` — obracające się wieżyczki działowe i pierścienie radarowe) oraz iskry cząsteczkowe 3D przy trafieniach (`aura3d_spawn_particles`).
- Oczyszczono `engine/vector_engine_unified.i` do 0 symboli gry, przenosząc przerywniki i siatki fabularne do `fs2_game/fs2_intro.i`.
- Rozbito edytor `Solaris 3D & Texture Workbench` na 4 moduły w `tools/workbench/` (`wb_io.py`, `wb_importers.py`, `wb_subobjects.py`, `wb_server.py`) z generatorem i eksportem pod-obiektów 3D.
- Zaktualizowano 3-aktowe Intro 3D (`fs2_game/fs2_prologue.i`) oraz przywrócono pełny kokpit/HUD w Tech Demo.
