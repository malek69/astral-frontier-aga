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
<p align="right"><a href="README.md">Polski</a> | <strong>English</strong></p>

# Astral Frontier AGA v1.0.0

Bare-metal 3D Space Combat Simulator for **Commodore Amiga 1200 (MC68020+ / AGA / 256 Colors)** & **THEA1200**.

- **Download WHDLoad (.LHA):** https://github.com
- **Download FS-UAE / WinUAE (.ZIP):** https://github.com

---

## 1. Hardware Requirements

- **THEA1200** console (A1200 AGA mode, 2 MB Chip RAM + Fast RAM)
- **Commodore Amiga 1200 / 4000** with **AGA** chipset, **MC68030 / 68040 / 68060** accelerator, and at least **4 MB Fast RAM**
- **Emulators:** FS-UAE, WinUAE, Amiberry, RetroArch (PUAE)

## 2. Installation & Running

### A) THEA1200 Console (.lha package)
1. Copy `AstralFrontier_AGA_THEA1200.lha` to your USB stick / SD card in the THEA1200 games directory.
2. Launch the game directly from the THEA1200 menu (includes both WHDLoad `.slave`/`.info` files and `S/startup-sequence`).
3. Campaign progress, pilot rank, and weapon loadout are automatically saved to `fs2_save.dat`.

### B) FS-UAE / WinUAE (_FSUAE.zip package)
1. Extract `AstralFrontier_AGA_THEA1200_FSUAE.zip` to a folder on your PC/Linux drive.
2. Configure the emulator as **Amiga 1200** (`68020`/`68060`, **AGA**, **2 MB Chip RAM + 8 MB Fast RAM**, **Kickstart 3.1**).
3. Mount the extracted folder as hard drive `DH0:` (`S/startup-sequence` boots the game automatically).

## 3. Controls

| Key / Input | Action |
| :--- | :--- |
| **Mouse / Joystick (Port 2)** | Pitch / Yaw Flight Control |
| **Left Mouse Button / Space** | Fire Primary Cannons / Menu Confirm |
| **Right Mouse Button / Tab** | Engage Afterburner |
| **Left Alt / Return** | Launch Homing Missile |
| **Q / A** | Increase / Decrease Throttle (0–100%) |
| **F** | Match Combat Speed (75%) |
| **Backspace / \\** | Full Stop (0%) / Full Throttle (100%) |
| **E / T** | Target Nearest Enemy / Cycle Radar Targets |
| **S** | Cycle Target Subsystem (Hull / Engines / Turrets / Shield Gen) |
| **R** | Equalize 4-Quadrant Directional Shields |
| **1 / 2 / 3 / 4** | Energy Transfer System — ETS (Weapons / Shields / Engines / Balanced) |
| **V** | Cycle Wingman Squadron Orders |
| **M** | Toggle Background Music |
| **ESC** | Save Campaign Progress (`fs2_save.dat`) and Exit to OS |

## 4. Building with Original FreeSpace 2 (.vp) Assets

```bash
./build_original_fs2.sh "/path/to/Freespace 2"

cd ~/freespace2-thea1200 && cat << 'EOF' > README_EN.md
# Astral Frontier AGA v1.0.0

Bare-metal 3D Space Combat Simulator for Commodore Amiga 1200 (AGA) & THEA1200.

- Download WHDLoad (.LHA): https://github.com
- Download FS-UAE (.ZIP): https://github.com

## Requirements & Installation
- THEA1200 (A1200 AGA mode) or Amiga 1200/4000 (AGA, 68030/040/060, min. 4 MB Fast RAM).
- Copy the .lha archive to THEA1200 or mount the extracted _FSUAE.zip folder as DH0:.

## Controls
- Mouse / Joystick (Port 2): Pitch / Yaw
- LMB / Space: Fire Cannons | RMB / Tab: Afterburner | Left Alt / Return: Missile
- Q / A: Throttle +/- | F: Match Speed (75%) | Backspace / \: 0% / 100%
- E / T: Nearest / Next Target | S: Cycle Subsystem | R: Equalize Shields
- 1 / 2 / 3 / 4: ETS (Guns / Shields / Engines / Reset) | V: Wingman Orders | M: Music | ESC: Save & Exit

## Building with Original FreeSpace 2 (.vp) Assets
`./build_original_fs2.sh "/path/to/Freespace 2"`

## Screenshots
![Clean-room 1](docs/screen_1.png) ![FS2 1](docs/fs2_screen_1.png)
![Clean-room 2](docs/screen_2.png) ![FS2 2](docs/fs2_screen_2.png)
![Clean-room 3](docs/screen_3.png) ![FS2 3](docs/fs2_screen_3.png)
![Clean-room 4](docs/screen_4.png) ![FS2 4](docs/fs2_screen_4.png)
