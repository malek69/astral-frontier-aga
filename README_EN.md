<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: Solaris AGA v2.0.8"></p>

<p align="center">
  <strong>Astral Frontier: Solaris AGA v2.0.8</strong><br>
  <a href="https://github.com/malek69/astral-frontier-aga/releases/tag/v2.0.8"><strong>Download v2.0.8 (THEA1200 / FS-UAE / WinUAE)</strong></a> &bull;
  <a href="README.md">Polski</a> &bull;
  <a href="CHANGELOG_EN.md">Changelog</a> &bull;
  <a href="docs/wiki/Home.md">Wiki</a> &bull;
  <a href="MODDING_EN.md">Modding</a> &bull;
  <a href="https://github.com/malek69/aura3d-aga-engine">Aura3D Engine v2.0.8</a>
</p>

## About

**Astral Frontier: Solaris AGA** is a native port of the standalone space combat game **Solaris** (*FreeSpace 2 Open*, *0rph3u5* / *Hard Light Productions*) written in **pure Motorola M68k assembly** (`vasmm68k_mot`) on top of **[Aura3D AGA Engine v2.0.8](https://github.com/malek69/aura3d-aga-engine)** — zero C++/SDL — targeting **`640×480`, 256-color AGA, Non-Interlaced, `50 Hz` PAL**.

Fly the **Viper Defender** starfighter from the carrier **FNS Artemis** (*Task Force 55*) against the *Qahtadnan Union* across a **29-mission campaign** with VN briefings, a 3D hangar, and an **AI vs AI techdemo**.

---

## Downloads (`v2.0.8`)

All packages are available in **[GitHub Releases](https://github.com/malek69/astral-frontier-aga/releases/tag/v2.0.8)**:

- **`AstralFrontier_Solaris_AGA_PL_THEA1200.zip`** — ready-to-use **PL** USB package (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_EN_THEA1200.zip`** — ready-to-use **EN** USB package (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_PL_FSUAE_WinUAE.zip`** — **PL** package for **FS-UAE / WinUAE**
- **`AstralFrontier_Solaris_AGA_EN_FSUAE_WinUAE.zip`** — **EN** package for **FS-UAE / WinUAE**

**Requirements:** **THEA1200**, **Amiga 1200 / 4000 (`68020+`)**, **Emu68 / PiStorm32**, or **Amiberry / FS-UAE / WinUAE** (`4 MB Chip + 8 MB Fast + 16 MB Z3`, AGA `640×480 @ 50 Hz`). The code is 100% JIT-clean (`0` writable variables in `section code`, zero FPU/040).

---

## What's New in `v2.0.8`

- **`Y = 384` HUD console + 2D tactical icon (`48×32 px`):** removed the 3D mini-render from the MFD, faster nebula skybox (`-20%`), shorter Z-buffer clear (`-122,880 B`/frame), and split C2P (`c2p_hud_split_to_aga`).
- **Hardware `50 Hz` clock (`hw_vbl_cnt`) for `dt`:** consistent AI, physics, and weapon cooldown timing on THEA1200.
- **Smooth FPP ↔ TPP (`F2`):** smooth camera fly-out/in (`tpp_cam_dist` `0 ↔ 1700`, height `420`, stern facing camera), `MX-50` missiles launch from the ship's nose in both views.
- **Beams & effects:** unified 3D gun model (`±140`), thin fighter lasers vs thick `4×4` `CAPITAL` salvos, screen-space beam clipping (no dotted lines), `±96 px` auto-aim cone, short hit flashes.
- **Paula Audio (`AUD0`–`AUD3`):** two-part laser (*pew* on trigger press + continuous coil hum while held) and lowered voice channel `AUD3` (`32`) so radio comms never drown out lasers (`AUD2 = 64`).
- **In-game techdemo:** full `Y = 384..479` banner strip, mutual fighter fire, and bomber torpedo.

---

## Gallery (640×480 Non-Interlaced AGA)

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. 3D Hangar — *Viper Defender*** | **2. VN Briefing — *Task Force 55*** | **3. 360° Combat — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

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
