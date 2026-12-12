<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a></p>

# Astral Frontier: OpenSpace AGA v1.1.0

Kosmiczny symulator akcji 3D w czystym asemblerze M68k dla **Amiga 1200 (AGA)** oraz **THEA1200**, z automatycznym potokiem konwersji otwartych kampanii FSNebula / KnossosNET (m.in. *Solaris*).

- **THEA1200 / WHDLoad (.LHA):** `releases/AstralFrontier_OpenSpace_AGA.lha`
- **FS-UAE (.ZIP):** `releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip`
- **Pliki w repozytorium:** [tools/fetch_open_pack.py](tools/fetch_open_pack.py) | [tools/import_mod_pack.py](tools/import_mod_pack.py) | [tools/build_fs2.py](tools/build_fs2.py) | [LICENSE](LICENSE)

## Architektura silnika (M68040/060 + AGA + Paula)

| Moduł | Rola w systemie | Specyfikacja techniczna |
| :--- | :--- | :--- |
| `engine/aura3d_v2.i` | Rasteryzer 3D UV | `640x480` 256 kolorów, tekstury `128x128`, 16-bitowy bufor głębokości Z-Buffer |
| `engine/c2p_chunky.i` | Konwersja Chunky-to-Planar | Natywny 8-bitplanowy tryb AGA non-interlaced pod 720p HDMI THEA1200 |
| `engine/paula14_dsp.i` | Sprzętowy silnik audio | Double-buffering w ChipRAM na przerwaniu **Audio Level 4 IRQ** (`28 kHz`, 6 kanałów SFX + muzyka) |
| `fs2_game/fs2_world.i` | Symulacja bitwy 360° | Eskadry 14 okrętów, AI, celownik z ramką i wskaźnikiem wyprzedzenia, rakiety samonaprowadzające |
| `fs2_game/fs2_prologue.i` | Kampania i zapis stanu | Przelot *FNS Artemis*, hangar 3D, *Fleet Communique* oraz zapis `data/pilot.sav` przez `dos.library` |
| `tools/fs2_pof_extract.py` | Konwerter modeli `.pof` | Spawanie wierzchołków (vertex welding) zapewniające zamknięte, lite bryły (`1000–1150` trójkątów) |

## Wymagania i instalacja
- THEA1200 (USB FAT32/exFAT) lub Amiga 1200/4000 (AGA, 68030/040/060, min. 4 MB Fast RAM).
- Skopiuj `AstralFrontier_OpenSpace_AGA.lha` na pendrive USB do karuzeli THEA1200 lub uruchom `./run_fs2.sh` w FS-UAE.

## Sterowanie
- **Mysz / Pad USB / Strzałki:** sterowanie myśliwcem 360° (Pitch / Yaw)
- **LPM / Spacja:** działka główne / zatwierdzenie | **PPM / Tab:** dopalacz | **M / Lewy Alt:** rakieta samonaprowadzająca
- **Q / A:** ciąg +/- | **F:** prędkość bojowa (75%) | **Backspace / `\`:** 0% / 100% | **C:** wycentrowanie kursu
- **E / T:** najbliższy / kolejny cel | **S:** podsystem celu | **R:** wyrównanie tarcz
- **1 / 2 / 3 / 4:** energia ETS (Broń / Tarcze / Silniki / Reset) | **V:** rozkazy eskadry | **ESC:** hangar i zapis postępu

## Pobieranie i budowanie otwartych paczek (np. Solaris)

    python3 tools/fetch_open_pack.py solaris
    python3 tools/import_mod_pack.py

## Zrzuty ekranu

| Silnik i Hangar 3D | Bitwa kosmiczna AGA |
| :---: | :---: |
| ![](docs/screen_1.png) | ![](docs/fs2_screen_1.png) |
| ![](docs/screen_2.png) | ![](docs/fs2_screen_2.png) |
| ![](docs/screen_3.png) | ![](docs/fs2_screen_3.png) |
| ![](docs/screen_4.png) | ![](docs/fs2_screen_4.png) |
