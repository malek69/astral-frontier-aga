> **Dokumentacja techniczna Wiki:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architektura](docs/wiki/Architecture.md) | [Moduły](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md) | [Wiki silnika Aura3D](https://github.com/malek69/aura3d-aga-engine/tree/main/docs/wiki)

| Wersja językowa | Opis projektu | Historia zmian | Modowanie | Mapa drogowa |
| :---: | :---: | :---: | :---: | :---: |
| **Polski (PL)** | **README (PL)** | [Changelog (PL)](CHANGELOG.md) | [Modding (PL)](MODDING.md) | [Roadmap (PL)](ROADMAP.md) |
| **English (EN)** | [README (EN)](README_EN.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (EN)](MODDING_EN.md) | [Roadmap (EN)](ROADMAP_EN.md) |

<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: Solaris AGA v2.0.8"></p>

## O projekcie — Konwersja gry *Solaris* na THEA1200 / Amiga AGA

**Astral Frontier: Solaris AGA** to port gry kosmicznej **Solaris** (*FreeSpace 2 Open*) napisany w **czystym asemblerze Motorola M68k** (`vasmm68k_mot`) na bazie modułowego silnika **[Aura3D AGA Engine v2.0.8](https://github.com/malek69/aura3d-aga-engine)** — bez warstw C++/SDL — w natywnej rozdzielczości **`640×480` (256 kolorów AGA, Non-Interlaced, `50 Hz`)**.

### Czym jest *Solaris* i skąd pochodzą zasoby?
- **Co to jest *Solaris*:** darmowa gra typu *standalone total conversion* (*0rph3u5* / *Hard Light Productions*) na silniku **FreeSpace 2 Open (SCP)**, osadzona w **XXV wieku** w konflikcie między *Commonwealth / Federation* a *Qahtadnan Union*. Wcielasz się w pilota myśliwca **Viper Defender** na pokładzie **FNS Artemis** (*Task Force 55*).
- **Źródło oryginału:** **FSNebula / KnossosNET** (`fsnebula.org`, pakiet `solaris`) oraz społeczność **Hard Light Productions** (`hard-light.net`).
- **Potok konwersji:** narzędzia w `tools/` (`fetch_open_pack.py`, `import_mod_pack.py`) pobierają i konwertują oryginalne modele `.pof`, tekstury `.dds`, 29 misji `.fs2`, skrypty VN oraz audio `.ogg` do formatów Amiga AGA (w repo nie ma binarnych paczek `packs/` ani `.hdf`/`.zip`/`.lha`).

## Aktualny stan projektu (`v2.0.8` — stan faktyczny)

Repozytorium obejmuje **`46` modułów silnika `engine/*.i`** oraz **`34` moduły gry `fs2_game/*.i`**.

#### Zaimplementowane (`[x]`):
- [x] **Modularny silnik Aura3D (`engine/aura3d_*.i`):**
  - `aura3d_scene.i` — scena 3D niezależna od kamery (`16` encji × `64 B`), transformacja `local→world`.
  - `aura3d_physics.i` — 3-osiowa fizyka `X/Y/Z`, masa okrętów `CAPITAL`, 3-sferowa kolizja kadłuba.
  - `aura3d_ai.i` — generyczne AI walki niezależne od kamery (adaptery `solaris_ai.i`, `solaris_physics.i`, `solaris_obj.i`).
  - `aura3d_camera.i` & `aura3d_math.i` — kamera `LookAt` z płaskim horyzontem (`Ry=0`), `a3d_cam_follow_entity`, macierze `3×3`, `Z_NEAR = 220`, sentinel `$7fff7fff`.
  - `aura3d_clip.i` — przycinanie Sutherland–Hodgman przy `Z_NEAR = 220`.
  - `aura3d_beams.i` — wiązki energetyczne 3D z szybkim odrzucaniem poza ekranem.
  - `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i` — rasteryzer UV `64×64`/`128×128`, 16-bitowy Z-Buffer (`614 400 B`), oświetlenie kierunkowe, cząsteczki 3D, `LOD1` od `7500`.
- [x] **Bezprzerwaniowy podsystem audio Paula DMA (`engine/paula_hal.i`, `engine/paula_mixer.i`):**
  - `AUD0`/`AUD1` — strumieniowana muzyka stereo `28 kHz` z podwójnym buforowaniem w Chip RAM.
  - `AUD2` — **2-głosowy mikser addytywny SFX** z saturacją `[-127..+127]` i znormalizowanymi próbkami z *Solaris* (`packs/slrs-audio/`).
  - `AUD3` — priorytetowy kanał głosowy `16 kHz` (`s16be`, korekcja EQ/kompresor) z **auto-duckingiem muzyki** (`18 → 10`) podczas komunikatów.
  - Zabezpieczenie przed podwójnym tickiem miksera (`p14_last_vbl`) i 2-liniowy odstęp rastra `VHPOSR` przed restartem DMA.
- [x] **Rozgrywka, AI, broń i kampania (`fs2_game/`):**
  - 6 modeli floty *Solaris* (*Viper Defender*, *FNS Artemis*, *Sinarus*, *Qahtadnan Raider*, bombowiec, korweta).
  - Test trafień promień–sfera (`fso_fvi_ray_sphere`), pełna rotacja `3×3` luf działek (`fs2_weapons.i`), znormalizowana prędkość pocisków AI, blokada strzelania przez własne okręty liniowe, test **Line of Sight 3D** oraz 3 sylwetki broni (laser, plazma, rakieta).
  - Hangar (`Mainhall`), 29 misji (`data/m00.pak .. m28.pak`), odprawy VN, zapis `data/pilot.sav`, kamera zewnętrzna `F2` (`solaris_tpp.i`) i **Techdemo AI vs AI 14 statków** (`solaris_techdemo.i`).
- [x] **Audyt jakości i dokumentacja:** statyczny policjant kodu (`tools/code_police.py`), `tools/qa_solaris_audit.py` (`0` błędów, `0` ostrzeżeń) oraz automatyczne Wiki (`tools/gen_wiki.py`).

#### Zmiany i wyniki wydajnościowe w `v2.0.6`:
- [x] **100% czyste `section code` pod JIT (`WRITABLE labels in code section: 0 []`):** wszystkie zapisywalne zmienne przeniesione do `data_p`/`bss_p`, zero instrukcji `68040` i FPU — pełna zgodność z Amiberry JIT oraz przyszłym **`Emu68` / `AGAStorm`**.
- [x] **Prawdziwy sprzętowy licznik FPS (`hw_vbl_cnt`, `50 Hz INTB_VERTB`)** w techdemo.
- [x] **Szybszy rasteryzator i silnik:** `flat-shaded textured` + `unroll 4×` (`A3D_FLAT_PX`) w `draw_uv_gouraud_z_tri`, `scan_gouraud_edge` bez `mulu.w #40` i clippingu w pętli, `draw_mesh_v2` bez `3× mulu.w #6`, usunięte `divs.w #3` / `mulu.w #640`, `12-reg movem.l` w `fast_clear.i`, `fs2_dup4_lut` w skyboxie.
- [x] **Wyważony `LOD`:** pełne **`LOD0`** (`4027`/`3633`/`2804` tris) w intro i prologu, **`LOD_MID` (`1 100` tris)** w walce i techdemo (`rz = 2200..7499`), **`LOD1` (`220` tris)** od `rz >= 7500`.
- [x] **Konfiguracja THEA1200 `1.0.5`:** `cpu_model=68020`, `cpu_speed=max`, `cachesize=16384`, `force_jit=true`, `comp_trustbyte=indirect`, `chip=4`, `fast=8`, `z3=16`, bypass `manhattan`, `use_gui=no`.
- [x] **Potwierdzona wydajność (`640×480`, 256 kol., `50 Hz`):**
  - **PC (Amiberry x86-64, identyczny `.cfg` `68020`):** **`25 FPS`** na starcie przy burcie *Artemis*, potem pełne **`50 FPS`**.
  - **Fizyczny THEA1200 (Allwinner H6 + Linux + Amiberry):** **`2–5 FPS`** w pełnej bitwie (z `LOD_MID`), do **`12 FPS`** przy samych myśliwcach.

#### Plan na `v2.0.7`:
- [ ] **Uszczelnione `LOD`-y (*edge-collapse* decimation)** w `tools/solaris_pof_exporter.py` — szczelne siatki pośrednie bez dziur przy mniejszej liczbie trójkątów.
- [ ] **Geometria dużych stacji `.pof` (`data/shp_6.msh`)** oraz pełny przegląd odsłuchowy/fabularny 29 misji.
- [ ] **Osobny profil `Emu68` / `AGAStorm` / `PiStorm32`** w `releases/`.

## Wymagania i wydajność (stan realny `v2.0.6` / `v2.0.7-dev`)

| Środowisko | Konfiguracja | Zmierzony wynik |
| :--- | :--- | :--- |
| **PC (Amiberry / WinUAE / FS-UAE)** | `MC68020` + **JIT `16384 KB`**, `4 MB Chip`, `8 MB Fast`, `16 MB Z3`, AGA `640×480 @ 50 Hz` | **`25 FPS`** na starcie przy burcie *Artemis*, potem pełne **`50 FPS`**. |
| **Fizyczny THEA1200 (USB)** | `AstralFrontier_Solaris_AGA_PL.hdf` + `.cfg` (`68020`, `cpu_speed=max`, `cachesize=16384`, `comp_trustbyte=indirect`, `chip=4`, `fast=8`, `z3=16`) | **`2–5 FPS`** w pełnej bitwie (z `LOD_MID`), do **`12 FPS`** przy samych myśliwcach. |
| **Emu68 / PiStorm32 / AGAStorm** | `releases/AstralFrontier_Solaris_AGA_PL_Emu68.uae` (`68020` integer, zero FPU/040) | Pełna gotowość (`WRITABLE labels in code section: 0 []`). |

## Paczki lokalne (`releases/`) i pobieranie

Gotowe obrazy bootowalne `.hdf` (**`9 MB` RDB**, partycja `8 MB` FFS) oraz paczki `.zip` budowane są lokalnie przez narzędzia w `tools/` (pliki binarne nie są przechowywane w repozytorium Git; paczki `.lha` są wstrzymane):
- **Wersja PL:** `releases/AstralFrontier_Solaris_AGA_PL.hdf`, `AstralFrontier_Solaris_AGA_PL.cfg`, `releases/AstralFrontier_Solaris_AGA_PL_FSUAE.zip`, `releases/AstralFrontier_Solaris_AGA_PL_Emu68.uae`
- **Wersja EN:** `releases/AstralFrontier_Solaris_AGA_EN.hdf`, `releases/AstralFrontier_Solaris_AGA_EN.cfg`, `releases/AstralFrontier_Solaris_AGA_EN_FSUAE.zip`, `releases/AstralFrontier_Solaris_AGA_EN_Emu68.uae`
- **Opublikowane wydania GitHub:** [github.com/malek69/astral-frontier-aga/releases](https://github.com/malek69/astral-frontier-aga/releases)

> 📖 **Tworzenie własnych konwersji modów:** zobacz [Przewodnik Modowania (PL)](MODDING.md) | [Modding Guide (EN)](MODDING_EN.md) oraz `./start_workbench.sh` (**Solaris 3D & Texture Workbench**).

## Galeria (640×480 Non-Interlaced AGA)

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. Hangar 3D — *Viper Defender*** | **2. Odprawa VN — *Task Force 55*** | **3. Walka 360° — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

## Sterowanie (100% grywalne padem THEA1200 + klawiatura / mysz)

### Pad THEA1200 (7 przycisków CD32 — bez klawiatury i myszy)

| Przycisk pada | Walka 360° | Hangar / Odprawa VN / Menu |
| :--- | :--- | :--- |
| **D-Pad** | Lot 360° (`Pitch` / `Yaw`) | — |
| **`A` (Czerwony)** | Działka główne | Zatwierdzenie / Dalej / Start misji / Pomiń intro |
| **`B` (Niebieski)** | Rakieta samonaprowadzająca (`LOCK`) | Start misji / Techdemo (w hangarze) / Wyjście |
| **`X` (Zielony)** | Najbliższy / kolejny cel (`E`/`T`) | Zmień misję (hangar) / Broń główna (odprawa VN) |
| **`Y` (Żółty)** | Dopalacz (Afterburner) | Poligon 3D (hangar) / Rakiety (odprawa VN) |
| **`L1`** | Zmniejsz ciąg silników | — |
| **`R1`** | Zwiększ ciąg silników | — |
| **`L1 + R1`** | Wyrównanie tarcz (4 kwadranty) | — |
| **`X + Y`** | Wyjście z walki / powrót | — |

### Klawiatura i mysz

| Klawisz / Kontroler | Akcja |
| :--- | :--- |
| **Mysz / Strzałki** | Lot 360° (`Pitch` / `Yaw`) |
| **`LPM` / `Spacja` / `Enter`** | Działka główne / Zatwierdzenie / Pomiń intro |
| **`PPM` / `Tab`** | Dopalacz (Afterburner) |
| **`M` / `Lewy Alt`** | Rakieta samonaprowadzająca |
| **`E` / `T`** | Najbliższy / kolejny cel |
| **`F2`** | Przełączenie kamery 3D: Kokpit ↔ Widok zewnętrzny (Chase Cam) |
| **`C`** | Wycentrowanie kursu na eskadrę |
| **`Q` / `A` / `F` / `Backspace` / `\`** | Ciąg silników (`0%–100%`) |
| **`1`–`4` / `S` / `R` / `V`** | Energia `ETS` / Podsystemy / Wyrównanie tarcz / Rozkazy eskadry (`4` w hangarze = Techdemo) |
| **`Esc`** | Powrót do hangaru i zapis postępu (`data/pilot.sav`) |
