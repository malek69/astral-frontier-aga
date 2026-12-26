> **Dokumentacja techniczna Wiki:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architektura](docs/wiki/Architecture.md) | [Moduły](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md) | [Wiki silnika Aura3D](https://github.com/malek69/aura3d-aga-engine/tree/main/docs/wiki)

| Wersja językowa | Opis projektu | Historia zmian | Modowanie | Mapa drogowa |
| :---: | :---: | :---: | :---: | :---: |
| **Polski (PL)** | **README (PL)** | [Changelog (PL)](CHANGELOG.md) | [Modding (PL)](MODDING.md) | [Roadmap (PL)](ROADMAP.md) |
| **English (EN)** | [README (EN)](README_EN.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (EN)](MODDING_EN.md) | [Roadmap (EN)](ROADMAP_EN.md) |

<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: Solaris AGA v2.0.5"></p>

## O projekcie — Konwersja gry *Solaris* na THEA1200 / Amiga AGA

**Astral Frontier: Solaris AGA** to port gry kosmicznej **Solaris** (*FreeSpace 2 Open*) napisany w **czystym asemblerze Motorola M68k** (`vasmm68k_mot`) na bazie modułowego silnika **[Aura3D AGA Engine v2.0.5](https://github.com/malek69/aura3d-aga-engine)** — bez warstw C++/SDL — w natywnej rozdzielczości **`640×480` (256 kolorów AGA, Non-Interlaced)**.

### Czym jest *Solaris* i skąd pochodzą zasoby?
- **Co to jest *Solaris*:** darmowa gra typu *standalone total conversion* (*0rph3u5* / *Hard Light Productions*) na silniku **FreeSpace 2 Open (SCP)**, osadzona w **XXV wieku** w konflikcie między *Commonwealth / Federation* a *Qahtadnan Union*. Wcielasz się w pilota myśliwca **Viper Defender** na pokładzie **FNS Artemis** (*Task Force 55*).
- **Źródło oryginału:** **FSNebula / KnossosNET** (`fsnebula.org`, pakiet `solaris`) oraz społeczność **Hard Light Productions** (`hard-light.net`).
- **Potok konwersji:** narzędzia w `tools/` (`fetch_open_pack.py`, `import_mod_pack.py`) pobierają i konwertują oryginalne modele `.pof`, tekstury `.dds`, 29 misji `.fs2`, skrypty VN oraz audio `.ogg` do formatów Amiga AGA (w repo nie ma binarnych paczek `packs/` ani `.hdf`/`.zip`/`.lha`).

## Aktualny stan projektu (`v2.0.5` — stan faktyczny)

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

#### Wymaga optymalizacji i dopracowania (`[?]`):
- [?] **Wydajność na fizycznym THEA1200 (priorytet):** obecny build `640×480` 256 kol. (Z-Buffer `614 KB` + per-pikselowe tło `skybox` `307 KB` + C2P `307 KB` + `LOD1 = 7500`) działa na sprzęcie **THEA1200** w **`~5 FPS` na planszy tytułowej i `~1 FPS` w techdemie 14 statków**. Wymaga optymalizacji `fs2_render_space_skybox`, pętli `c2p_640x480_to_aga`, obniżenia progu `LOD1` oraz weryfikacji parametru `manhattan.cpu_speed` w `.cfg`.
- [?] **Wyważenie celowania laserami w locie:** przy niskim FPS oraz małym promieniu trafienia myśliwców/bombowców (`140` w `fso_fvi_ray_sphere`, brak *aim assist*) trudno trafiać cele w ruchu.
- [?] **Geometria dużych stacji `.pof` (`data/shp_6.msh`):** automatyczny parser wymaga poprawy łączenia wielokątów.
- [?] **Pełne testy odsłuchowe i przejścia wszystkich 29 misji** oraz weryfikacja balansu zdarzeń `#Events` (`solaris_events.i`).

## Wymagania i wydajność (stan realny `v2.0.5`)

| Środowisko | Konfiguracja | Zachowanie `v2.0.5` |
| :--- | :--- | :--- |
| **PC (Amiberry / WinUAE / FS-UAE)** | `MC68040` + **JIT `8192 KB`**, `4 MB Chip`, `8 MB Fast`, `16 MB Z3`, AGA `640×480` | Działa płynnie (testowany profil `releases/AstralFrontier_Solaris_AGA_PL_Turbo040.uae`). |
| **Fizyczny THEA1200 (USB)** | `AstralFrontier_Solaris_AGA_PL.hdf` + `.cfg` (`68040`, `cpu_speed=max`, `chipmem=4`, `fastmem=8`, `z3mem=16`) | **~5 FPS** na planszy tytułowej, **~1 FPS** w techdemie 14 statków (wymaga optymalizacji). Uwaga: tryb obrazu *„dynamiczny”* w TV/monitorze może wycinać ciemne odcienie fioletowej mgławicy. |

## Paczki lokalne (`releases/`) i pobieranie

Gotowe obrazy bootowalne `.hdf` (20 MB RDB) oraz paczki `.zip` budowane są lokalnie przez narzędzia w `tools/` (pliki binarne nie są przechowywane w repozytorium Git):
- **Wersja PL:** `releases/AstralFrontier_Solaris_AGA_PL.hdf`, `AstralFrontier_Solaris_AGA_PL.cfg`, `AstralFrontier_Solaris_AGA_PL_FSUAE.zip`, `AstralFrontier_Solaris_AGA_PL_Turbo040.uae`
- **Wersja EN:** `releases/AstralFrontier_Solaris_AGA_EN.hdf`, `AstralFrontier_Solaris_AGA_EN.cfg`, `AstralFrontier_Solaris_AGA_EN_FSUAE.zip`, `AstralFrontier_Solaris_AGA_EN.uae`
- **Opublikowane wydania GitHub:** [github.com/malek69/astral-frontier-aga/releases](https://github.com/malek69/astral-frontier-aga/releases)

> 📖 **Tworzenie własnych konwersji modów:** zobacz [Przewodnik Modowania (PL)](MODDING.md) | [Modding Guide (EN)](MODDING_EN.md) oraz `./start_workbench.sh` (**Solaris 3D & Texture Workbench**).

## Galeria (640×480 Non-Interlaced AGA)

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. Hangar 3D — *Viper Defender*** | **2. Odprawa VN — *Task Force 55*** | **3. Walka 360° — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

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
