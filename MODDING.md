# OpenSpace AGA Engine — Przewodnik Modowania (FS2 Open -> Amiga AGA)

Silnik **OpenSpace AGA** (`engine/` + `fs2_game/`) został zaprojektowany jako uniwersalna platforma zdolna uruchamiać konwersje i kampanie z **FreeSpace 2 Open** na Amidze 1200 (030/060) oraz **TheA1200**.

## 1. Struktura katalogów
* `engine/` — 16-bitowy rasteryzer teksturowany Z-Buffer 3D (`aura3d_v2.i`), konwersja C2P (`c2p_160x128.i`) oraz 14-bitowy mikser dźwięku Paula (`paula14.i`).
* `fs2_game/` — logika lotu, AI 3D, HUD, MFD, odprawy VN oraz wczytane z dysku dane kampanii (`data/m00.pak` .. `m28.pak`, `data/mus_*.adp`).
* `packs/` — miejsce na oryginalne zasoby moda FS2 Open (`data/models/*.pof`, `data/tables/*.tbl`, `data/missions/*.fs2`, `data/music/*.ogg`, `data/sounds/*.ogg`, `data/voice/*.ogg`).
* `tools/` — zestaw konwerterów i narzędzi edycyjnych.

## 2. Automatyczna kompilacja moda (`tools/fs2_mod_builder.py`)
Aby skompilować pełną kampanię (PL + EN, archiwa `.zip` oraz `.lha`) z plików w `packs/`:
```bash
python3 tools/fs2_mod_builder.py --profile thea1200
```
Opcje dodatkowe:
* `--skip-models` — zachowuje ręczne poprawki modeli, tekstur i dysz zapisane w `fs2_game/fs2_models.i`.
* `--skip-audio` — pomija ponowną konwersję plików `.ogg` za pomocą `ffmpeg`.
* `--profile a1200` — buduje wersję pod klasyczną Amigę 1200.

## 3. Edytor 3D i Tekstur w przeglądarce (`tools/solaris_workbench.py`)
Uruchomienie (lub skrót na Pulpicie **Solaris 3D & Texture Workbench**):
```bash
python3 tools/solaris_workbench.py
```
Umożliwia obracanie modeli 3D w palecie AGA 256 kolorów, malowanie owiewek kabin (`Bank 2`) i poszycia z symetrią lustrzaną `X <-> -X`, przeliczanie światłocienia 3D, łatanie dziur w siatce, pozycjonowanie stożków silników (`Bank 3`) oraz bezpośredni import plików `.pof` z `packs/`.
