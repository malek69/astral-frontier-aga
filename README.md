<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a></p>

# Astral Frontier AGA v1.0.0

- **Download WHDLoad (.LHA):** https://github.com
- **Download FS-UAE / WinUAE (.ZIP):** https://github.com

```text
================================================================================
  ASTRAL FRONTIER / FREESPACE 2 — EDYCJA AGA DLA THEA1200 (AMIGA 1200 AGA)
================================================================================

1. WYMAGANIA SPRZETOWE
----------------------
- Konsola THEA1200 (tryb A1200 AGA, 2 MB Chip RAM + Fast RAM)
- Lub Amiga 1200 / 4000 z ukladem AGA, CPU 68030/68040/68060 i min. 4 MB Fast RAM
- Emulatory: FS-UAE, WinUAE, Amiberry, RetroArch (PUAE)

2. INSTALACJA I URUCHOMIENIE
----------------------------
A) KONSOLA THEA1200 (paczka .lha):
   1. Skopiuj plik .lha na pendrive USB / karte SD do katalogu gier THEA1200.
   2. Uruchom gre bezposrednio z menu THEA1200 (paczka zawiera zarowno plik
      WHDLoad .slave/.info, jak i katalog S/startup-sequence do auto-bootu).
   3. Postep kampanii, ranga pilota oraz wybrane uzbrojenie zapisuja sie
      automatycznie w pliku 'fs2_save.dat' w katalogu gry.

B) EMULATOR FS-UAE / WINUAE (paczka _FSUAE.zip):
   1. Rozpakuj archiwum _FSUAE.zip do wybranego folderu na dysku PC/Linux.
   2. W ustawieniach emulatora wybierz model: Amiga 1200 (68020/68060, AGA,
      2 MB Chip RAM + 8 MB Fast RAM, Kickstart 3.1).
   3. Podmontuj rozpakowany folder jako twardy dysk DH0: (w srodku znajduje sie
      katalog S/startup-sequence, ktory automatycznie uruchomi gre).

3. STEROWANIE W KOKPICIE I MENU
-------------------------------
[MENU / HALA GLOWNA / ODPRAWA]
  Lewy przycisk myszy / Spacja / Enter : Zatwierdz / Start misji
  3 / 4 lub Strzalki Lewo / Prawo      : Wybor misji (1..10) w Hali Glownej
  2 (w Hali Glownej)                   : Powtorz intro filmowe
  1 / 2 (w Odprawie Misji)             : Wybor dzialek (1) i rakiet (2)

[LOT I WALKA 3D]
  Mysz / Joystick (Port 2)             : Sterowanie dziobem mysliwca (Pitch/Yaw)
  Lewy przycisk myszy / Spacja         : Ogien z dzialek pokladowych
  Prawy przycisk myszy / Tab           : Dopalacz (Afterburner)
  Lewy Alt / Return                    : Odpalenie rakiety kierowanej
  Q / A                                : Zwieksz / Zmniejsz ciag (0..100%)
  F                                    : Dopasuj predkosc bojowa (75%)
  Backspace / \                        : Stop (0%) / Pelna moc (100%)
  E                                    : Namierz najblizszego wroga
  T                                    : Przelacz kolejny cel na radarze
  S                                    : Namierz podsystem celu (Kadlub /
                                         Silniki / Wiezyczki / Gen Tarcz)
  R                                    : Wyrownaj energie 4 kwadrantow tarcz
  1 / 2 / 3 / 4                        : Rozdzial energii ETS (Bron / Tarcze /
                                         Silniki / Rownowaga)
  V                                    : Rozkaz dla skrzydlowych eskadry
  M                                    : Wlacz / Wycisz muzyke w tle
  ESC                                  : Zapisz stan kampanii i wyjdz do OS

4. INFORMACJE O WERSJACH
------------------------
- *_CLEANROOM.lha / *_CLEANROOM_FSUAE.zip:
  Wersja 100% wolna od praw autorskich i znakow towarowych (autorski kod M68k,
  proceduralne modele 3D, autorskie tła AGA, syntetyczne audio Paula i muzyka).
- FreeSpace2_AGA_THEA1200.lha / _FSUAE.zip:
  Wariant z zasobami wyekstrahowanymi z lokalnie posiadanych plikow .vp gry.
================================================================================
```

## Budowanie wersji z oryginalnymi plikami FreeSpace 2 (.vp)

Jesli posiadasz legalna kopie gry **FreeSpace 2** (GOG / Steam / CD), mozesz zbudowac prywatna wersje z oryginalnymi modelami 3D (`.POF`), teksturami (`.PCX`), glosami pilotow i efektami dzwiekowymi:

```bash
./build_original_fs2.sh "/sciezka/do/katalogu/Freespace 2"
```

Skrypt automatycznie wyekstrahuje zasoby z archiwow `.vp` i utworzy gotowe paczki `releases/FreeSpace2_AGA_THEA1200.lha` oraz `releases/FreeSpace2_AGA_THEA1200_FSUAE.zip`.

## Zrzuty ekranu (wersja Clean-room — Astral Frontier AGA)

| Intro i przestrzen 3D | Hala Glowna Solaris |
| :---: | :---: |
| ![Intro 3D](docs/screen_1.png) | ![Hala Glowna](docs/screen_2.png) |
| **Odprawa Taktyczna 3D** | **Walka 3D i kokpit AGA** |
| ![Odprawa 3D](docs/screen_3.png) | ![Walka 3D](docs/screen_4.png) |

## Zrzuty ekranu (wersja z oryginalnymi zasobami .vp — FreeSpace 2 AGA)

| Ekran 1 | Ekran 2 |
| :---: | :---: |
| ![FS2 Screen 1](docs/fs2_screen_1.png) | ![FS2 Screen 2](docs/fs2_screen_2.png) |
| **Ekran 3** | **Ekran 4** |
| ![FS2 Screen 3](docs/fs2_screen_3.png) | ![FS2 Screen 4](docs/fs2_screen_4.png) |

## Budowanie wersji z oryginalnymi plikami FreeSpace 2 (.vp)
`./build_original_fs2.sh "/sciezka/do/Freespace 2"`

## Zrzuty ekranu (Clean-room oraz wersja z oryginalnymi .vp)
![Clean-room 1](docs/screen_1.png) ![FS2 1](docs/fs2_screen_1.png)
![Clean-room 2](docs/screen_2.png) ![FS2 2](docs/fs2_screen_2.png)
![Clean-room 3](docs/screen_3.png) ![FS2 3](docs/fs2_screen_3.png)
![Clean-room 4](docs/screen_4.png) ![FS2 4](docs/fs2_screen_4.png)
