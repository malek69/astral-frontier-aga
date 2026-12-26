**Polski** | [English](MODDING_EN.md) | [README (PL)](README.md) | [Roadmap (PL)](ROADMAP.md) | [Wiki](docs/wiki/Home.md)

# Przewodnik Modowania i Architektura Silnika (v2.0.5)

**Astral Frontier: Solaris AGA** wykorzystuje modularny silnik **[Aura3D AGA Engine v2.0.5](https://github.com/malek69/aura3d-aga-engine)** w czystym asemblerze Motorola M68k (`vasmm68k_mot`), przenoszący kampanie i mody z **FreeSpace 2 Open** na Amigę 1200 (040/060) oraz **THEA1200**.

> **Ważne:** budowanie paczek **WHDLoad `.lha` jest obecnie wstrzymane** — aktywnym formatem dystrybucji są bootowalne obrazy **`.hdf` + `.cfg`** dla THEA1200 oraz archiwa **`_FSUAE.zip`** dla emulatorów.

## 1. Szybki start — import i kompilacja moda

```bash
python3 tools/fetch_open_pack.py solaris              # pobiera zasoby moda (np. solaris) do packs/
python3 tools/fs2_mod_builder.py --profile thea1200   # konwertuje AI, modele, audio, misje i buduje PL/EN
python3 tools/code_police.py                          # statyczna kontrola kodu M68k
python3 tools/qa_solaris_audit.py                     # audyt jakości (0 bledow / 0 ostrzezen)
python3 tools/gen_wiki.py                             # regeneracja dokumentacji docs/wiki/
```

Flagi `tools/fs2_mod_builder.py`:
- `--skip-models` — zachowuje ręczne poprawki geometrii, szyb kabin i dysz w `fs2_game/fs2_models.i`.
- `--skip-audio` — pomija ponowną konwersję plików `.ogg` przez `ffmpeg`.
- `--profile a1200` — buduje wariant pod klasyczną Amigę 1200.

## 2. Przeglądarkowy Edytor 3D i Tekstur (`tools/solaris_workbench.py` + `tools/workbench/`)

Uruchomienie: `./start_workbench.sh`. Edytor jest podzielony na 4 moduły w `tools/workbench/`: `wb_io.py`, `wb_importers.py`, `wb_subobjects.py`, `wb_server.py`.
- Podgląd modeli 3D w palecie AGA 256 kolorów z kamerami (`[1]–[5]`, `[F]`, `[R]`).
- Malowanie UV poszycia oraz owiewek kabin (`Bank 2`) z symetrią lustrzaną `X ↔ -X` i pipetą (`Alt + klik`).
- Podgląd fabrycznych punktów pilota `PILOT (EYE)` oraz luf działek `GPNT` z plików `.pof`.
- Generator wieżyczek i radarów 3D (`wb_subobjects.py`), automatyczne światłocienie, łatanie dziur i stożki silników (`Bank 3`).

## 3. Aktualna architektura kodu źródłowego (`v2.0.5`)

### Silnik `engine/` (`46` modułów `.i`)
- `engine/aura3d_v2.i` — główny integracyjny potok 3D (`640×480`, 256 kolorów, 16-bit Z-Buffer `614 400 B`).
- `engine/aura3d_scene.i`, `aura3d_physics.i`, `aura3d_ai.i` — scena `16` encji, fizyka `X/Y/Z` (3-sferowa kolizja `CAPITAL`) i generyczne AI (0% zależności od kamery).
- `engine/aura3d_camera.i`, `aura3d_math.i`, `aura3d_clip.i`, `aura3d_beams.i` — kamera `LookAt` (`Ry=0`), macierze `3×3`, clipping Sutherland–Hodgman (`Z_NEAR=220`), wiązki 3D ze *screen-space cullingiem*.
- `engine/aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i`, `aura3d_envmap.i` — rasteryzer UV, oświetlenie kierunkowe, cząsteczki i `LOD1`.
- `engine/gfx_engine.i` & `engine/copper_sky.i` — bare-metal AGA `640×480`, copperlista `bm_copper`, 8 banków `BPLCON3`.
- `engine/c2p_chunky.i` & `engine/fast_clear.i` — 1-przebiegowy 32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`) i szybkie czyszczenie buforów.
- `engine/paula_hal.i` & `engine/paula_mixer.i` — bezprzerwaniowe DMA `AUD0–AUD3` (`28 150 Hz` muzyka, 2-głosowy mikser addytywny SFX, głosy `16 kHz` z auto-duckingiem).

### Gra `fs2_game/` (`34` moduły `.i`)
- `solaris_obj.i`, `solaris_physics.i`, `solaris_ai.i` — cienkie adaptery na `engine/aura3d_*`.
- `fs2_weapons.i` — pełna rotacja `3×3` luf działek, `fso_fvi_ray_sphere`, 3 sylwetki broni (laser, plazma, rakieta).
- `solaris_events.i` — interpreter zdarzeń `#Events` dla misji `M0..M9`.
- `solaris_tpp.i` — kamera zewnętrzna `F2` (*Chase Cam*).
- `solaris_techdemo.i` — bitwa AI vs AI `14` statków z 3 ujęciami kamery.
- `fs2_prologue.i`, `fs2_world.i`, `fs2_hud.i`, `fs2_flight.i`, `fs2_title.i` — hangar, odprawy VN, lot 6DoF, HUD/MFD, ekran tytułowy.

### Narzędzia `tools/`
- `tools/fs2_mod_builder.py` — główny orkiestrator konwersji moda.
- `tools/fs2_ai_extract.py` — parser tabel `ai.tbl` i `ai_profiles.tbl` na stałe 68k.
- `tools/solaris_pof_exporter.py` + `tools/pof_reader.py` — konwerter modeli `.pof` (`FUEL`, `GPNT`, `EYE`).
- `tools/export_solaris_disk.py` + `tools/fs2_mission_parser.py` — eksporter misji `.fs2` i kampanii `.fc2` (PL/EN).
- `tools/solaris_audio_import.py` — konwerter SFX, głosów `16 kHz` i muzyki `.ogg` na Paulę.
- `tools/build_fs2.py` — kompilator M68k i builder obrazów `.hdf` + `_FSUAE.zip` (budowanie `.lha` wstrzymane).
- `tools/code_police.py`, `tools/qa_solaris_audit.py`, `tools/gen_wiki.py` — kontrola jakości i generator Wiki.
