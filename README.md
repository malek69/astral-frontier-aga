**Polski** | [English](README_EN.md) | [Changelog (PL)](CHANGELOG.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (PL)](MODDING.md) | [Modding (EN)](MODDING_EN.md)

<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: OpenSpace AGA v2.0.3"></p>


## O projekcie — Konwersja gry *Solaris* na THEA1200 / Amiga AGA

**Astral Frontier: OpenSpace AGA** to dedykowany silnik 3D oraz konwersja pełnometrażowej gry kosmicznej **Solaris** napisana od podstaw w **czystym asemblerze Motorola M68k** (`vasmm68k_mot`) — bez warstw pośrednich C++/SDL — z myślą o konsoli **THEA1200 (Retro Games Ltd)** oraz rozbudowanych komputerach **Amiga AGA (MC68040/060 + Fast RAM)** w pełnej rozdzielczości **`640×480` (256 kolorów, Non-Interlaced)**.

### Czym jest *Solaris* i skąd pochodzą zasoby?
- **Co to jest *Solaris*:** *Solaris* (autorstwa *0rph3u5* i społeczności *Hard Light Productions*) to uznana, darmowa produkcja typu *total conversion / standalone mod* zbudowana na otwartym silniku **FreeSpace 2 Open (SCP)**. Gra przenosi gracza do **XXV wieku**, w sam środek konfliktu między Federacją (*Commonwealth / Federation*) a *Qahtadnan Union*. Wcielasz się w porucznika Rossa, pilota myśliwca **Viper Defender** stacjonującego na pokładzie krążownika lotniskowca **FNS Artemis** (*Task Force 55*) w układzie Durius.
- **Gdzie znajduje się oryginalny *Solaris*:** Oficjalna wersja PC gry *Solaris* jest dystrybuowana za darmo poprzez platformę **FSNebula / KnossosNET** (`fsnebula.org` — pakiet `solaris`) oraz społeczność **Hard Light Productions** (`hard-light.net`).
- **Jak działa konwersja na Amigę:** Repo zawiera w 100% autorski kod silnika M68k oraz narzędzia konwertujące (`tools/fetch_open_pack.py`, `tools/import_mod_pack.py`), które automatycznie pobierają oryginalne paczki z repozytorium **FSNebula**, ekstrahują modele `.pof`, tekstury `.dds`, 29 misji `.fs2`, dialogi Visual Novel oraz ścieżkę dźwiękową `.ogg` i kompilują je do natywnych plików Amiga AGA.

### Na jakim etapie jesteśmy (`v2.0.3` — Grywalna wersja rozwojowa / Engine & Fleet Milestone)

Projekt posiada w pełni grywalną pętlę rozgrywki od przelotu wprowadzającego i hangaru *FNS Artemis*, przez odprawę taktyczną, aż po bitwy 3D w przestrzeni kosmicznej i zapis postępów pilota.

#### Co już działa i zostało przeniesione z *Solaris* / *FreeSpace 2 Open*:
- **Natywny silnik 3D w czystym M68k ASM (`640×480` AGA):** pełny potok macierzowy `vm_angles_2_matrix` + `g3_start_instance_matrix`, teksturowanie UV `128×128`, 16-bitowy Z-Buffer (`614 400 B`), pełny `guard-band` ekranowy X/Y oraz 8-bitplanowy konwerter Chunky-to-Planar.
- **Fizyka lotu 6DoF i mechanika walki:** bezwładnościowy wektor pędu (`ship_vx/vy/vz`) z naturalnym poślizgiem w zakrętach (*drift*), dopalacz (`Tab` / `PPM`), sprężysta sferyczna kolizja statek–statek ($d^2 < R^2$) zapobiegająca przenikaniu kadłubów, 4-kwadrantowe tarcze kierunkowe, zarządzanie energią `ETS`, rakiety samonaprowadzające, kamera zewnętrzna **3D Chase Cam (`F2`)** oraz obracający się **holoprojektor 3D celu** w lewym MFD.
- **Autentyczne jednostki i tekstury *Solaris*:** 6 oryginalnych modeli `.pof` z paczki `slrs-assets` (*Viper Defender* `cwfighter.pof`, lotniskowiec flagowy *FNS Artemis* `cwcarrier.pof`, fregata *Sinarus* `cwfrigate.pof`, myśliwiec *Qahtadnan Raider* `hunter.pof`, bombowiec `bomber3.pof`, korweta `corvette2.pof`) z wielowarstwowym poszyciem pancernym i podziałem barw stron konfliktu.
- **29 misji kampanii *Solaris* i interfejs PL/EN:** wyekstrahowany komplet 29 operacji (`data/m00.pak`..`m28.pak`) z celami `#Goals`, odprawą Visual Novel (*Cavill / Ramly*), wyborem uzbrojenia oraz zapisem stanu `data/pilot.sav` przez `dos.library`.
- **Sprzętowe audio Paula 28 kHz:** mikser 6 kanałów SFX + strumieniowanie muzyki `.ogg` z dysku na przerwaniu Level 4 IRQ.

#### Co jest w planach (Kolejne kamienie milowe):
- Precyzyjna detekcja trafień pocisków metodą promień–sfera (`fvi_ray_sphere` z `fs2_open`).
- Zaawansowane AI pościgu i stożka ognia myśliwców wroga (`ai_turn_towards_vector` z iloczynem skalarnym `rvec/uvec/fvec`) oraz stabilizacja kursu okrętów liniowych.
- Gładkie obcinanie trójkątów przecinających płaszczyznę bliską kamery (`3D Near-Plane Frustum Clipping`).

---

## Pobieranie — Wersja Polska (`PL`) (v2.0.3 — THEA1200 / Amiga AGA)

| Platforma | Paczka (`PL` — Wersja Polska) | Opis |
| :--- | :--- | :--- |
| **THEA1200 / WHDLoad** | [`AstralFrontier_Solaris_AGA_PL.lha`](https://github.com/AstralFrontier_Solaris_AGA_PL.lha) | **Polska wersja (`PL`)** na pendrive USB (FAT32/exFAT) do karuzeli THEA1200 / AmigaOS |
| **FS-UAE / WinUAE** | [`AstralFrontier_Solaris_AGA_PL_THEA1200.zip`](https://github.com/AstralFrontier_Solaris_AGA_PL_THEA1200.zip) | **Polska wersja (`PL`)** — gotowy dysk twardy `DH0:` pod emulator (MC68040 + AGA) |

> Szukasz wersji angielskiej (`EN`)? Przejdź do [README_EN.md](README_EN.md).  
> 📖 **Tworzenie własnych konwersji modów:** zobacz [Przewodnik Modowania (PL)](MODDING.md) | [Modding Guide (EN)](MODDING_EN.md) oraz uruchom `./start_workbench.sh` (**Solaris 3D & Texture Workbench**).

## Galeria v2.0.3 ( 640×480 Non-Interlaced AGA — *Solaris Edition* )

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. Hangar 3D — *Viper Defender*** | **2. Odprawa VN — *Task Force 55*** | **3. Walka 360° — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

## Autorski Silnik 3D OpenSpace AGA & Narzędzia

**Astral Frontier: OpenSpace AGA** powstał w 100% od zera w czystym asemblerze **Motorola M68k (`vasmm68k_mot`)** na bazie naszych własnych, autorskich podsystemów napisanych bez żadnych zewnętrznych bibliotek ani narzutu C/C++:

* **Autorski Rasteryzer 3D Aura3D (`640×480` AGA, 256 kolorów):** pełny potok macierzowy 3D, mapowanie tekstur UV `128×128` z obsługą przezroczystości, 16-bitowy Z-Buffer (`614 KB`) eliminujący błędy sortowania brył, pełne przycinanie ekranowe *guard-band* oraz superszybki 8-bitplanowy konwerter **Chunky-to-Planar (C2P)** zoptymalizowany pod THEA1200 i procesory 030/060.
* **Autorski Silnik Dźwięku Paula 14-bit (`28 kHz`):** wielokanałowy mikser programowy w czasie rzeczywistym na przerwaniu Audio IRQ z podwójnym buforowaniem w ChipRAM — odtwarza jednocześnie efekty broni, komunikaty głosowe pilotów oraz strumieniowaną z dysku ścieżkę muzyczną `.ogg` / `.adp`.
* **Zaawansowana Fizyka Lotu 6DoF i Walka Kosmiczna:** bezwładnościowy model lotu z dryfem w zakrętach, dopalaczem, sprężystymi kolizjami sferycznymi statek–statek, 4-kwadrantowymi tarczami, systemem zarządzania energią **ETS**, rakietami samonaprowadzającymi, kamerą zewnętrzną **3D Chase Cam (`F2`)** oraz obracającym się **holoprojektorem 3D celu** w kokpicie MFD.
* **Uniwersalna Platforma pod Mody FreeSpace 2 Open:** silnik dynamicznie doczytuje z dysku kampanie `.fc2`, misje `.fs2` (`data/m00.pak .. m28.pak`), tabele AI (`ai.tbl`), geometrię `.pof` wraz z dyszami silników i punktami działek oraz udostępnia własny przeglądarkowy edytor **Solaris 3D & Texture Workbench**.

📖 **Szczegółowa specyfikacja techniczna, szybki start i opis wszystkich narzędzi (`tools/`):** zobacz [Przewodnik Modowania (PL)](MODDING.md) | [Modding Guide (EN)](MODDING_EN.md).

## Sterowanie

| Klawisz / Kontroler | Akcja |
| :--- | :--- |
| **Mysz / Pad USB / Strzałki** | Lot 360° (Pitch / Yaw) |
| **`LPM` / `Spacja`** | Działka główne / Zatwierdzenie |
| **`PPM` / `Tab`** | Dopalacz (Afterburner) |
| **`M` / `Lewy Alt`** | Rakieta samonaprowadzająca |
| **`E` / `T`** | Najbliższy / kolejny cel |
| **`F2`** | Przełączenie kamery 3D: Kokpit ↔ Widok zewnętrzny (Chase Cam) |
| **`C`** | Wycentrowanie kursu na eskadrę |
| **`Q` / `A` / `F` / `Backspace` / `\`** | Ciąg silników (`0%–100%`) |
| **`1`–`4` / `S` / `R` / `V`** | Energia `ETS` / Podsystemy / Wyrównanie tarcz / Rozkazy eskadry |
| **`Esc`** | Powrót do hangaru i zapis postępu (`data/pilot.sav`) |
