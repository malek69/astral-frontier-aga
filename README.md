<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a></p>

# Astral Frontier AGA v1.0.0

Kosmiczny symulator akcji 3D w asemblerze M68k dla **Amiga 1200 (AGA)** oraz **THEA1200**.

- **WHDLoad (.LHA):** https://github.com/releases/download/v1.0.0/AstralFrontier_AGA_THEA1200.lha
- **FS-UAE (.ZIP):** https://github.com/releases/download/v1.0.0/AstralFrontier_AGA_THEA1200_FSUAE.zip

- **Pliki w repozytorium:** [build_original_fs2.sh](build_original_fs2.sh) | [README.txt](README.txt) | [LICENSE](LICENSE)

## Wymagania i instalacja
- THEA1200 lub Amiga 1200/4000 (AGA, 68030/040/060, min. 4 MB Fast RAM).
- Skopiuj `.lha` na THEA1200 lub zamontuj rozpakowany folder `_FSUAE.zip` jako `DH0:`.

## Sterowanie
- **Mysz / Joystick (Port 2):** sterowanie mysliwcem (Pitch / Yaw)
- **LPM / Spacja:** dzialka / zatwierdzenie | **PPM / Tab:** dopalacz | **Lewy Alt / Return:** rakieta
- **Q / A:** ciag +/- | **F:** predkosc bojowa (75%) | **Backspace / `\\`:** 0% / 100%
- **E / T:** najblizszy / kolejny cel | **S:** podsystem celu | **R:** wyrownanie tarcz
- **1 / 2 / 3 / 4:** energia ETS (Bron / Tarcze / Silniki / Reset) | **V:** rozkazy eskadry | **M:** muzyka | **ESC:** zapis i wyjscie

## Budowanie z oryginalnych plikow FreeSpace 2 (.vp)

    ./build_original_fs2.sh "/sciezka/do/Freespace 2"

## Zrzuty ekranu
| Clean-room | Wersja .vp |
| :---: | :---: |
| ![](docs/screen_1.png) | ![](docs/fs2_screen_1.png) |
| ![](docs/screen_2.png) | ![](docs/fs2_screen_2.png) |
| ![](docs/screen_3.png) | ![](docs/fs2_screen_3.png) |
| ![](docs/screen_4.png) | ![](docs/fs2_screen_4.png) |
