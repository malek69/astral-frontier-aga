**Polski** | [English](MODDING_EN.md) | [README (PL)](README.md) | [README (EN)](README_EN.md)

# Przewodnik Modowania i Architektura Silnika OpenSpace AGA

**OpenSpace AGA** to uniwersalny silnik 3D w czystym asemblerze Motorola M68k (`vasmm68k_mot`), przenoszący kampanie i modyfikacje z **FreeSpace 2 Open** na Amigę 1200 (030/060) oraz **THEA1200**.

## 1. Szybki start — import dowolnego moda

```bash
python3 tools/fetch_open_pack.py solaris              # pobiera zasoby moda z repozytorium
python3 tools/fs2_mod_builder.py --profile thea1200   # konwertuje AI, modele, audio, misje i buduje PL/EN
./run_fs2.sh                                          # uruchamia wynikowa gre w FS-UAE
```

Flagi kompilatora `tools/fs2_mod_builder.py`:
* `--skip-models` — zachowuje ręczne poprawki geometrii, szyb kabin i dysz w `fs2_game/fs2_models.i`.
* `--skip-audio` — pomija ponowną konwersję plików `.ogg` przez `ffmpeg`.
* `--profile a1200` — buduje wariant pod klasyczną Amigę 1200.

## 2. Przeglądarkowy Edytor 3D i Tekstur (`tools/solaris_workbench.py`)

Uruchomienie poleceniem `./start_workbench.sh` (lub ze skrótu na Pulpicie):
* Podgląd modeli 3D w palecie AGA 256 kolorów z szybkim wyborem kamer (`[1]–[5]`, `[F]`, `[R]`).
* Malowanie UV poszycia oraz owiewek kabin (`Bank 2`) z symetrią lustrzaną `X <-> -X` i pipetą (`Alt + klik`).
* Wizualizacja fabrycznych punktów pilota `PILOT (EYE)` oraz luf działek `GPNT` z plików `.pof`.
* Automatyczne przeliczanie światłocienia 3D, łatanie dziur w siatce, wygładzanie bryły oraz pozycjonowanie stożków silników (`Bank 3`).
* Bezpośredni import modeli `.pof` oraz tekstur z katalogów `packs/` i `assets_raw/`.

## 3. Architektura kodu źródłowego i narzędzi

* `engine/aura3d_v2.i` — rasteryzer 3D UV `640×480` (256 kolorów, tekstury `128×128`, 16-bitowy Z-Buffer).
* `engine/c2p_160x128.i` — 8-bitplanowy konwerter Chunky-to-Planar zoptymalizowany pod AGA / THEA1200.
* `engine/paula14.i` — 14-bitowy mikser dźwięku Paula na przerwaniu Audio IRQ (SFX + muzyka z dysku).
* `fs2_game/fs2_prologue.i` — przelot wprowadzający, hangar 3D, odprawy VN i zapis stanu `data/pilot.sav`.
* `fs2_game/fs2_world.i` — walka 3D eskadr, AI, rakiety samonaprowadzające, MFD i doczyt misji `data/mXX.pak`.
* `tools/fs2_mod_builder.py` — główny orkiestrator całego potoku konwersji moda.
* `tools/fs2_ai_extract.py` — parser tabel `ai.tbl` i `ai_profiles.tbl` na stałe silnika 68k.
* `tools/solaris_pof_exporter.py` + `tools/pof_reader.py` — konwerter modeli `.pof` z odczytem `FUEL`, `GPNT` i `EYE`.
* `tools/export_solaris_disk.py` + `tools/fs2_mission_parser.py` — eksporter misji `.fs2` i kampanii `.fc2` z tłumaczeniem PL/EN.
* `tools/solaris_audio_import.py` — konwerter dźwięków broni, dialogów głosowych i muzyki `.ogg` na Paulę.
* `tools/build_fs2.py` — kompilator asemblera M68k i generator paczek `.zip` oraz `.lha`.
