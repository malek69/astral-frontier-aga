**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Architektura Silnika 3D i Gry (`v2.0.8`)

Projekt dzieli się na trzy warstwy przeznaczone dla **THEA1200**, **Amigi 1200 / 4000 (`MC68020+`)** oraz **Emu68 / PiStorm32**, uruchamiane z bootowalnego obrazu **`.hdf` RDB FFS (`9 MB`)**:

1. **`engine/` (`Aura3D v2.0.8`)** — w pełni **bare-metal** silnik sprzętowy AGA (`640×480`, 256 kol., `50 Hz`, własna copperlista `bm_copper` + 8 sprite'ów `SPR0`–`SPR7`), **32-bitowy C2P Miki Kalmsa** (`c2p_chunky.i`, w tym `c2p_hud_split_to_aga`), rasteryzator trójkątów UV/Z-buffer (`aura3d_raster.i`), przycinane wiązki 3D (`aura3d_beams.i`), krótkie błyski cząsteczek (`aura3d_particles.i`), szybkie czyszczenie buforów (`fast_clear.i`, `clear_zbuffer_hud`) oraz mikser audio Paula DMA (`paula_hal.i`, `paula_mixer.i`).
2. **`fs2_game/`** — logika gry, kampania (`29` misji `m00.pak .. m28.pak`, `10` głównych `M0`–`M9` w `fs2_campaign_vp.i`), prolog VN, ekran tytułowy, AI myśliwców i krążowników (`solaris_ai.i`), fizyka (`solaris_physics.i`), płynne TPP (`solaris_tpp.i`), uzbrojenie i lasery (`fs2_weapons.i`), techdemo (`solaris_techdemo.i`) oraz konsola HUD `Y = 384` z ikoną taktyczną 2D (`fs2_hud.i`).
3. **`tools/`** — narzędzia Python do konwersji modeli `.pof`, tekstur, audio, budowania obrazów `.hdf` i paczek `_FSUAE.zip` (`build_fs2.py`), generowania Wiki (`gen_wiki.py`) oraz audytu kodu (`code_police.py`, `qa_solaris_audit.py`).

## Główna pętla klatki (`fs2_game/freespace2.s` + `fs2_game/fs2_world.i`)
1. `wait_vbl` — synchronizacja z VBL i zamiana podwójnego bufora bitplanów.
2. `input_update_controls` / `thea1200_read_peripherals` — odczyt klawiatury CIA-A, myszy i pada CD32.
3. `fs2_flight_update_360` — fizyka lotu `6DoF` i aktualizacja macierzy kamery.
4. `fs2_render_space_skybox` — panoramiczna mgławica (`y = 0..383` w trybie gry, `-20%`).
5. `fs2_update_and_draw_world`:
   - `clear_zbuffer_hud` (`y = 0..383`, `-122 880 B`/klatkę),
   - realny krok czasowy **`fs2_dt` (`1..5`)** ze sprzętowego zegara **`hw_vbl_cnt` (`50 Hz`)**,
   - podkroki `solaris_ai_step` + `solaris_physics_step` (stałe tempo walki na `5 FPS` i `50 FPS`),
   - płynna kamera FPP ↔ TPP (`solaris_tpp_enter`),
   - render statków z `LOD0`/`LOD_MID`/`LOD1`, wiązek `a3d_draw_beam_3d`, laserów gracza (`fs2_draw_pbeam_seg`), rakiet `MX-50` i krótkich błysków trafień.
6. `fs2_draw_cockpit_hud` — konsola `Y = 384..479` z ikoną taktyczną 2D (`48×32 px`).
7. `fs2_audio_tick` — mikser Paula DMA (`AUD0`–`AUD3`: muzyka `28 kHz`, dwuczęściowy laser `AUD2 = 64`, głos `AUD3 = 32`).
8. `c2p_hud_split_to_aga` — okno 3D (`y = 0..383`) co klatkę, pas HUD-a (`y = 384..479`) co drugą parę klatek.
