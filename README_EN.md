<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: Solaris AGA v2.1.0"></p>

<p align="center">
  <strong>Astral Frontier: Solaris AGA v2.1.0</strong><br>
  <a href="https://github.com/malek69/astral-frontier-aga/releases/tag/v2.1.0"><strong>Download v2.1.0 (THEA1200 / FS-UAE / WinUAE)</strong></a> &bull;
  <a href="README.md">Polski</a> &bull;
  <a href="CHANGELOG_EN.md">Changelog</a> &bull;
  <a href="docs/wiki/Home.md">Wiki</a> &bull;
  <a href="MODDING_EN.md">Modding</a> &bull;
  <a href="https://github.com/malek69/aura3d-aga-engine">Aura3D Engine v2.1.0</a>
</p>

## About

**Astral Frontier: Solaris AGA** is a native port of the standalone space combat game **Solaris** (*FreeSpace 2 Open*, *0rph3u5* / *Hard Light Productions*) written in **pure Motorola M68k assembly** (`vasmm68k_mot`) on top of **[Aura3D AGA Engine v2.1.0](https://github.com/malek69/aura3d-aga-engine)** — zero C++/SDL — running in **`640×480 PAL HIRES LACE` (`256`-color AGA, `50 Hz`, `BEAMCON0 = $0020`, `LOF` in VBL)**.

Fly the **Viper Defender** starfighter from the carrier **FNS Artemis** (*Task Force 55*) against the *Qahtadnan Union* across a **29-mission campaign** with VN briefings, a 3D hangar, and an **AI vs AI techdemo**.

---

## Gallery (`640×480 PAL HIRES LACE`, `256`-color AGA)

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. 3D Hangar — *Viper Defender*** | **2. VN Briefing — *Task Force 55*** | **3. 360° Combat — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

---

## Downloads (`v2.1.0`)

All packages are available in **[GitHub Releases](https://github.com/malek69/astral-frontier-aga/releases/tag/v2.1.0)**:

- **`AstralFrontier_Solaris_AGA_PL_THEA1200.zip`** — ready-to-use **PL** USB package (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_EN_THEA1200.zip`** — ready-to-use **EN** USB package (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_PL_FSUAE_WinUAE.zip`** — **PL** package for **FS-UAE / WinUAE**
- **`AstralFrontier_Solaris_AGA_EN_FSUAE_WinUAE.zip`** — **EN** package for **FS-UAE / WinUAE**

**Requirements:** **THEA1200**, **Amiga 1200 / 4000 (`68020+`)**, **Emu68 / PiStorm32**, or **Amiberry / FS-UAE / WinUAE** (`4 MB Chip + 8 MB Fast + 16 MB Z3`, AGA `640×480 @ 50 Hz`). The code is 100% JIT-clean (`0` writable variables in `section code`, zero FPU/040).

---

## What Works in the Project

- **Aura3D 3D Engine (`640×480`, 256 colors, `50 Hz`):** UV-textured rasterizer with 16-bit Z-buffer (`614,400 B`), Sutherland–Hodgman clipping at `Z_NEAR = 220`, directional lighting, nebula skybox, 3D starfield, and watertight `LOD0` / `LOD_MID` / `LOD1` meshes.
- **Campaign & Modes:** 3D hangar (`Mainhall`), **29 missions** (`data/m00.pak .. m28.pak`), VN briefings, savegame (`data/pilot.sav`), and a **14-ship AI vs AI techdemo** with a clean `Y = 384..479` info bar.
- **360° Combat, AI & Physics:** hardware **`50 Hz` clock (`hw_vbl_cnt`) for `dt`** (AI, physics, cooldowns), unified 3D gun model (`±140`), **smooth FPP ↔ TPP camera (`F2`)**, thin fighter lasers vs thick `4×4` `CAPITAL` salvos, screen-space beam clipping, `±96 px` auto-aim cone, homing `MX-50` missiles launched from the ship's nose, and short hit flashes.
- **HUD & AGA Sprites (`SPR0`–`SPR7`, `50 Hz`):** clean `Y = 384` console with a 2D tactical icon (`48×32 px`), split C2P (`c2p_hud_split_to_aga`), crosshair (`SPR0`), hit marker (`SPR1`), `LOCK` (`SPR2`), direction arrows (`SPR3`–`SPR6`), and `ALERT` (`SPR7`).
- **Paula DMA Audio (`AUD0`–`AUD3`):** `28 kHz` stereo streamed music, two-part laser (*pew* on trigger press + continuous coil hum while held) on `AUD2` (`64`), and `16 kHz` voice comms on `AUD3` (`32`) with music auto-ducking.
- **Developer Tools (`tools/`):** `.pof`/`.dds`/`.fs2`/`.ogg` converters, static QA checks (`code_police.py`, `qa_solaris_audit.py`), Wiki generator (`gen_wiki.py`), and **Solaris 3D & Texture Workbench** (`./start_workbench.sh`).

---

## Controls

### THEA1200 Joypad (7-button CD32)

| Button | 360° Combat | Hangar / Briefing / Menus |
| :--- | :--- | :--- |
| **D-Pad** | 360° flight (`Pitch` / `Yaw`) | — |
| **`A` (Red)** | Laser cannons | Confirm / Next / Launch / Skip intro |
| **`B` (Blue)** | `MX-50` missile (`LOCK`) | Launch mission / Techdemo (hangar) / Exit |
| **`X` (Green)** | Nearest / Next target (`E`/`T`) | Cycle mission / Primary weapon |
| **`Y` (Yellow)** | Afterburner | 3D Gauntlet / Missiles |
| **`L1` / `R1`** | Throttle (`-` / `+`) | — |
| **`L1 + R1`** | Equalize shields | — |
| **`X + Y`** | Return to hangar | — |

### Keyboard & Mouse

| Key | Action |
| :--- | :--- |
| **Mouse / Arrows** | 360° flight (`Pitch` / `Yaw`) |
| **`LMB` / `Space` / `Enter`** | Laser / Confirm / Skip intro |
| **`RMB` / `Tab`** | Afterburner |
| **`M` / `Left Alt`** | `MX-50` missile |
| **`E` / `T`** | Nearest / Next target |
| **`F2`** | Toggle camera: Cockpit (FPP) ↔ Chase Cam (TPP) |
| **`Q` / `A` / `F` / `Backspace` / `\`** | Throttle (`0%–100%`) |
| **`1`–`4` / `S` / `R` / `V`** | `ETS` / Subsystems / Shields / Orders (`4` in hangar = Techdemo) |
| **`Esc`** | Return to hangar & save progress (`data/pilot.sav`) |

---

## Building from Source

```bash
python3 tools/build_fs2.py
```

- Outputs bootable `.hdf` and `_FSUAE.zip` builds for `PL` and `EN` into `releases/`.
- More docs: [Changelog (EN)](CHANGELOG_EN.md) | [Wiki](docs/wiki/Home.md) | [Modding (EN)](MODDING_EN.md) | [Roadmap (EN)](ROADMAP_EN.md).
- Original *Solaris*: [FSNebula / KnossosNET](https://fsnebula.org) & *Hard Light Productions*.
