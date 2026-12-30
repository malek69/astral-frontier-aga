<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: Solaris AGA v2.1.1"></p>

<p align="center">
  <strong>Astral Frontier: Solaris AGA v2.1.1</strong><br>
  <a href="https://github.com/malek69/astral-frontier-aga/releases/tag/v2.1.1"><strong>Pobierz v2.1.1 (THEA1200 / FS-UAE / WinUAE)</strong></a> &bull;
  <a href="README_EN.md">English</a> &bull;
  <a href="CHANGELOG.md">Changelog</a> &bull;
  <a href="docs/wiki/Home.md">Wiki</a> &bull;
  <a href="MODDING.md">Modding</a> &bull;
  <a href="https://github.com/malek69/aura3d-aga-engine">Silnik Aura3D v2.1.0</a>
</p>

## O projekcie

**Astral Frontier: Solaris AGA** to natywny port kosmicznej gry akcji **Solaris** (*FreeSpace 2 Open*, *0rph3u5* / *Hard Light Productions*) napisany w **czystym asemblerze Motorola M68k** (`vasmm68k_mot`) na silniku **[Aura3D AGA Engine v2.1.0](https://github.com/malek69/aura3d-aga-engine)** — bez C++/SDL — w prawdziwym trybie **`640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED (`256` kolorów AGA, zero `LACE`, `Devs:Monitors/Multiscan` + `OpenScreenTagList($00039024)` + `LoadRGB32`, `BEAMCON0 = $1b88`)**.

Wcielasz się w pilota myśliwca **Viper Defender** na pokładzie **FNS Artemis** (*Task Force 55*), walcząc z siłami *Qahtadnan Union* w kampanii **29 misji** z pełnymi odprawami VN, hangarem 3D i trybem **Techdemo AI vs AI**.

---

## Galeria (`640×480 PAL HIRES LACE`, `256` kolorów AGA)

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. Hangar 3D — *Viper Defender*** | **2. Odprawa VN — *Task Force 55*** | **3. Walka 360° — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

---

## Pobieranie (`v2.1.0`)

Wszystkie paczki znajdziesz w **[GitHub Releases](https://github.com/malek69/astral-frontier-aga/releases/tag/v2.1.0)**:

- **`AstralFrontier_Solaris_AGA_PL_THEA1200.zip`** — gotowa paczka **PL** na pendrive USB (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_EN_THEA1200.zip`** — gotowa paczka **EN** na pendrive USB (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_PL_FSUAE_WinUAE.zip`** — paczka **PL** pod **FS-UAE / WinUAE**
- **`AstralFrontier_Solaris_AGA_EN_FSUAE_WinUAE.zip`** — paczka **EN** pod **FS-UAE / WinUAE**

**Wymagania:** **THEA1200**, **Amiga 1200 / 4000 (`68020+`)**, **Emu68 / PiStorm32**, lub **Amiberry / FS-UAE / WinUAE** (`4 MB Chip + 8 MB Fast + 16 MB Z3`, AGA `640×480 @ 50 Hz`). Kod jest w 100% czysty pod JIT (`0` zapisywalnych zmiennych w `section code`, zero FPU/040).

---

## Co jest i działa w projekcie

- **Silnik 3D Aura3D (`640×480`, 256 kol., `50 Hz`):** teksturowany rasteryzer UV z 16-bitowym Z-buforem (`614 400 B`), przycinanie Sutherland–Hodgman przy `Z_NEAR = 220`, oświetlenie kierunkowe, skybox mgławicy, gwiazdy 3D i szczelne siatki `LOD0` / `LOD_MID` / `LOD1`.
- **Kampania i tryby gry:** hangar 3D (`Mainhall`), **29 misji** (`data/m00.pak .. m28.pak`), odprawy VN, zapis postępu (`data/pilot.sav`) oraz **Techdemo AI vs AI (14 statków)** z pełnym pasem opisu `Y = 384..479`.
- **Walka 360°, AI i fizyka:** zegar sprzętowy **`50 Hz` (`hw_vbl_cnt`) dla `dt`** (AI, fizyka, cooldowny), wspólny model 3D działek (`±140`), **płynne przejście kamery FPP ↔ TPP (`F2`)**, smukłe lasery myśliwców vs grube działa `CAPITAL` `4×4`, przycinanie wiązek 3D do ekranu, stożek autoaima `±96 px`, rakiety samonaprowadzające `MX-50` startujące spod dziobu statku i krótkie błyski trafień.
- **HUD i sprite'y AGA (`SPR0`–`SPR7`, `50 Hz`):** czysta konsola odcięta na `Y = 384` z ikoną taktyczną 2D (`48×32 px`), podzielony C2P (`c2p_hud_split_to_aga`), celownik (`SPR0`), hit marker (`SPR1`), `LOCK` (`SPR2`), strzałki kierunku (`SPR3`–`SPR6`) i `ALERT` (`SPR7`).
- **Audio Paula DMA (`AUD0`–`AUD3`):** strumieniowana muzyka stereo `28 kHz`, dwuczęściowy laser (*piuuu* na wciśnięcie spustu + ciągłe buczenie cewek przy trzymaniu) na `AUD2` (`64`), oraz komunikaty głosowe `16 kHz` na `AUD3` (`32`) z auto-duckingiem muzyki.
- **Narzędzia deweloperskie (`tools/`):** konwertery `.pof`/`.dds`/`.fs2`/`.ogg`, statyczny audyt `code_police.py` / `qa_solaris_audit.py`, generator Wiki (`gen_wiki.py`) oraz **Solaris 3D & Texture Workbench** (`./start_workbench.sh`).

---

## Sterowanie

### Pad THEA1200 (7 przycisków CD32)

| Przycisk | Walka 360° | Hangar / Odprawa / Menu |
| :--- | :--- | :--- |
| **D-Pad** | Lot 360° (`Pitch` / `Yaw`) | — |
| **`A` (Czerwony)** | Działka laserowe | Zatwierdzenie / Dalej / Start / Pomiń intro |
| **`B` (Niebieski)** | Rakieta `MX-50` (`LOCK`) | Start misji / Techdemo (w hangarze) / Wyjście |
| **`X` (Zielony)** | Najbliższy / kolejny cel (`E`/`T`) | Zmień misję / Broń główna |
| **`Y` (Żółty)** | Dopalacz (Afterburner) | Poligon 3D / Rakiety |
| **`L1` / `R1`** | Ciąg silników (`-` / `+`) | — |
| **`L1 + R1`** | Wyrównanie tarcz | — |
| **`X + Y`** | Powrót do hangaru | — |

### Klawiatura i mysz

| Klawisz | Akcja |
| :--- | :--- |
| **Mysz / Strzałki** | Lot 360° (`Pitch` / `Yaw`) |
| **`LPM` / `Spacja` / `Enter`** | Laser / Zatwierdzenie / Pomiń intro |
| **`PPM` / `Tab`** | Dopalacz (Afterburner) |
| **`M` / `Lewy Alt`** | Rakieta `MX-50` |
| **`E` / `T`** | Najbliższy / kolejny cel |
| **`F2`** | Przełączenie kamery: Kokpit (FPP) ↔ Widok za statkiem (TPP) |
| **`Q` / `A` / `F` / `Backspace` / `\`** | Ciąg silników (`0%–100%`) |
| **`1`–`4` / `S` / `R` / `V`** | `ETS` / Podsystemy / Tarcze / Rozkazy (`4` w hangarze = Techdemo) |
| **`Esc`** | Powrót do hangaru i zapis postępu (`data/pilot.sav`) |

---

## Budowanie ze źródeł

```bash
python3 tools/build_fs2.py
```

- Wynik ląduje w `releases/` (`.hdf` i `_FSUAE.zip` dla `PL` i `EN`).
- Więcej szczegółów: [Changelog (PL)](CHANGELOG.md) | [Wiki](docs/wiki/Home.md) | [Modding (PL)](MODDING.md) | [Roadmap (PL)](ROADMAP.md).
- Oryginalna gra *Solaris*: [FSNebula / KnossosNET](https://fsnebula.org) & *Hard Light Productions*.
