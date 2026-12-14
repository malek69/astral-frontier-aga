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

## Pobieranie (v2.0.3 — THEA1200 / Amiga AGA)

> **Wersja językowa tego dokumentu: Polski (`PL`)** — pełne tłumaczenie odpraw VN, celów misji, HUD oraz komunikatów radiowych. Jeśli szukasz wersji angielskiej (`EN`), zobacz [README_EN.md](README_EN.md) lub pobierz paczki oznaczone jako `EN` poniżej.

| Platforma | Wersja | Paczka do pobrania (`v2.0.3`) | Opis |
| :--- | :---: | :--- | :--- |
| **THEA1200 / WHDLoad** | **PL** | [`AstralFrontier_Solaris_AGA_PL.lha`](https://github.com) | **Polska wersja** na pendrive USB (FAT32/exFAT) do karuzeli THEA1200 / AmigaOS |
| **FS-UAE / WinUAE** | **PL** | [`AstralFrontier_Solaris_AGA_PL_THEA1200.zip`](https://github.com) | **Polska wersja** — gotowy dysk twardy `DH0:` pod emulator (MC68040 + AGA) |
| **THEA1200 / WHDLoad** | **EN** | [`AstralFrontier_Solaris_AGA_EN.lha`](https://github.com) | **Wersja angielska (EN)** na pendrive USB / AmigaOS |
| **FS-UAE / WinUAE** | **EN** | [`AstralFrontier_Solaris_AGA_EN_THEA1200.zip`](https://github.com) | **Wersja angielska (EN)** — gotowy dysk `DH0:` pod emulator |

📖 **Tworzenie własnych konwersji modów:** zobacz [Przewodnik Modowania (PL)](MODDING.md) | [Modding Guide (EN)](MODDING_EN.md) oraz uruchom `./start_workbench.sh` (**Solaris 3D & Texture Workbench**).

## Szybki start (Import dowolnego moda z FSNebula)

```bash
python3 tools/fetch_open_pack.py solaris   # pobiera kampanie, modele .pof i audio .ogg z FSNebula
python3 tools/import_mod_pack.py           # konwertuje zasoby i buduje paczki .lha oraz .zip
./run_fs2.sh                               # uruchamia gre w FS-UAE (profil THEA1200)
```

---

## Galeria `v2.0.3` (`640×480` Non-Interlaced AGA — *Solaris Edition*)

<table>
  <tr>
    <td align="center"><img src="docs/v201_shot1.png" width="210"><br><b>1. Przelot 3D — <i>FNS Artemis</i></b></td>
    <td align="center"><img src="docs/v201_shot2.png" width="210"><br><b>2. Hangar 3D — <i>Viper Defender</i></b></td>
    <td align="center"><img src="docs/v201_shot3.png" width="210"><br><b>3. Odprawa VN — <i>Task Force 55</i></b></td>
    <td align="center"><img src="docs/v201_shot4.png" width="210"><br><b>4. Walka 360° &amp; Holoprojektor MFD</b></td>
  </tr>
</table>

---

## Architektura silnika i narzędzi

| Plik | Rola | Szczegóły techniczne |
| :--- | :--- | :--- |
| `engine/aura3d_v2.i` | Rasteryzer 3D UV | `640×480` (256 kolorów), tekstury `128×128`, rzutowanie `divs.l`, 16-bitowy Z-Buffer (`614 400 B`) |
| `engine/c2p_chunky.i` | Konwerter C2P AGA | 8-bitplanowy potok Chunky-to-Planar zoptymalizowany pod 720p HDMI w THEA1200 |
| `engine/paula14_dsp.i` | Silnik audio Paula | `28 kHz`, podwójne buforowanie w ChipRAM na przerwaniu **Audio Level 4 IRQ**, 6 kanałów SFX + muzyka |
| `fs2_game/fs2_prologue.i` | Prolog i zapis stanu | Przelot 3D nad *FNS Artemis*, hangar 3D, *Fleet Communique*, zapis `data/pilot.sav` (`dos.library`) |
| `fs2_game/fs2_world.i` | Bitwa kosmiczna 360° | Eskadry 14 okrętów, AI, ramka namierzania celu + wskaźnik wyprzedzenia, rakiety samonaprowadzające |
| `tools/fetch_open_pack.py` | Importer FSNebula | Automatyczne pobieranie otwartych paczek kampanii, modeli `.pof` i dźwięku `.ogg` |
| `tools/fs2_pof_extract.py` | Konwerter `.pof` | Spawanie wierzchołków (*vertex welding*) dające zamknięte, lite bryły 3D (`1000–1150` trójkątów) |
| `tools/import_mod_pack.py` | Główny konwerter modów | Skanuje paczki `.7z`/`.vp`, dopasowuje statki `.pof`, konwertuje audio `.ogg` przez `ffmpeg` i buduje grę |
| `tools/fs2_vp_convert.py` | Parser `.vp` / `.fc2` / `.fs2` | Wyciąga strukturę kampanii, pozycje eskadr, typy jednostek oraz odprawy tekstowe misji |
| `tools/build_fs2.py` | Skrypt budujący i pakujący | Kompiluje asembler M68k (`vasmm68k_mot`) i tworzy paczki `.lha` (THEA1200 / WHDLoad) oraz `.zip` (FS-UAE) |
| `tools/fs2_gfx_extract.py` | Konwerter grafiki AGA | Konwertuje obrazy i palety do 256-kolorowego formatu planarnego / chunky AGA |
| `tools/blender_obj2vec.py` | Eksporter Blender -> 68k | Eksportuje modele `.obj` z Blendera do wektorowych przerywników filmowych (`cutscenes_vec3d/`) |

---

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
