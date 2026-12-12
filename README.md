# Astral Frontier: OpenSpace AGA (THEA1200 / Amiga 1200 M68040/060)

Natywny, napisany w czystym asemblerze M68k (VASM) silnik kosmicznej gry akcji 3D dla układów **Amiga AGA (640x480 non-interlaced, 256 kolorów)** oraz konsoli **THEA1200**, wyposażony w automatyczny łańcuch importu otwartych kampanii, modeli `.pof`, misji `.fs2` i ścieżek audio `.ogg` z repozytorium FSNebula / KnossosNET (m.in. *Solaris*).

## Główne cechy silnika i narzędzi

* **Silnik 3D Aura3D AGA (`engine/aura3d_v2.i`, `engine/c2p_chunky.i`)**:
  * Pełnoekranowy tryb **640x480x8 (256 kolorów)** ze sprzętowym C2P (Chunky-to-Planar) oraz 16-bitowym buforem głębokości **Z-Buffer**.
  * Teksturowanie UV `128x128` z dynamicznym cieniowaniem kierunkowym oraz obsługą zamkniętych brył 3D (`1000–1150` trójkątów na model dzięki spawaniu wierzchołków w `tools/fs2_pof_extract.py`).
  * Fraktalna mgławica kosmiczna fBm (`256x256`) z obrotem panoramicznym 360°.
* **Sprzętowy silnik audio Paula 28 kHz (`engine/paula14_dsp.i`)**:
  * Podwójne buforowanie w fizycznym ChipRAM sterowane sprzętowym przerwaniem **Audio Level 4 IRQ** (`28 000 Hz`, wyłączony filtr dolnoprzepustowy CIA).
  * Dedykowana para kanałów dla ścieżki muzycznej oraz 6-kanałowy mikser programowy dla broni, rakiet i eksplozji.
* **Pełna rozgrywka i kampania (`fs2_game/`)**:
  * Przelot 3D wokół okrętu flagowego (*FNS Artemis*), hangar z obrotnicą 3D, terminal komunikacji floty (*Fleet Communique*) oraz 10-misjowa kampania operacyjna.
  * Sterowanie lotem 360° (mysz delta, pad USB THEA1200, klawiatura), system zarządzania energią `ETS`, celownik z ramką namierzania i wskaźnikiem wyprzedzenia ognia, rakiety samonaprowadzające oraz zapis postępu pilota (`data/pilot.sav`) przez `dos.library`.
* **Automatyczny potok konwersji i wydań (`tools/`)**:
  * `tools/fetch_open_pack.py` — pobieranie otwartych paczek modów, modeli i audio z FSNebula.
  * `tools/import_mod_pack.py` — automatyczna konwersja `.pof` (vertex welding), `.fs2` i `.ogg`/`.mp3` -> asembler M68k.
  * `tools/build_fs2.py` — kompilacja i pakowanie gotowych wydań pod THEA1200 / WHDLoad (`.lha`) oraz FS-UAE (`.zip`).

## Uruchamianie

* **THEA1200 (USB FAT32/exFAT):** skopiuj `releases/AstralFrontier_OpenSpace_AGA.lha` na pendrive USB i uruchom bezpośrednio z karuzeli THEA1200.
* **Linux / FS-UAE:** uruchom `./run_fs2.sh` lub skrót **Astral Frontier: OpenSpace AGA** z menu aplikacji / Pulpitu.

## Sterowanie w walce

* **Mysz / Pad USB / Strzałki:** sterowanie lotem 360°
* **LPM / Spacja:** ogień z działek głównych (*Maxim Cannon / Vulcan Gattler*)
* **PPM / M:** odpalenie rakiety samonaprowadzającej (*Rapier MSL / Phalanx Torp*)
* **E / T:** namierzenie najbliższego wroga / przełączenie celu
* **C:** wycentrowanie kursu na eskadrę
* **Q / A / F / Backspace / \:** regulacja ciągu silników (`0%–100%`)
* **1–4:** rozdział energii `ETS` (Broń / Tarcze / Silniki / Reset)
* **ESC:** powrót do hangaru i zapis postępu pilota
