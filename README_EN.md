<p align="right"><a href="README.md">Polski</a> | <strong>English</strong></p>

# Astral Frontier: OpenSpace AGA v1.1.0

Bare-metal M68k Assembly 3D Space Combat Simulator for **Amiga 1200 (AGA)** & **THEA1200**, featuring an automated conversion pipeline for open-source FSNebula / KnossosNET campaigns (such as *Solaris*).

- **THEA1200 / WHDLoad (.LHA):** `releases/AstralFrontier_OpenSpace_AGA.lha`
- **FS-UAE (.ZIP):** `releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip`
- **Repository files:** [tools/fetch_open_pack.py](tools/fetch_open_pack.py) | [tools/import_mod_pack.py](tools/import_mod_pack.py) | [tools/build_fs2.py](tools/build_fs2.py) | [LICENSE](LICENSE)

## Engine Architecture (M68040/060 + AGA + Paula)

| Module | System Role | Technical Specification |
| :--- | :--- | :--- |
| `engine/aura3d_v2.i` | 3D UV Rasterizer | `640x480` 256 colors, `128x128` UV textures, 16-bit depth Z-Buffer |
| `engine/c2p_chunky.i` | Chunky-to-Planar | Native 8-bitplane non-interlaced AGA output tuned for THEA1200 720p HDMI |
| `engine/paula14_dsp.i` | Hardware Audio Engine | ChipRAM double-buffering driven by **Audio Level 4 IRQ** (`28 kHz`, 6 SFX channels + music) |
| `fs2_game/fs2_world.i` | 360° Space Combat | 14-ship squadrons, AI, target lock brackets with lead reticle, homing missiles |
| `fs2_game/fs2_prologue.i` | Campaign & Save System | *FNS Artemis* flyby, 3D hangar, *Fleet Communique*, and `data/pilot.sav` via `dos.library` |
| `tools/fs2_pof_extract.py` | `.pof` Mesh Converter | Vertex welding producing solid, gap-free closed hulls (`1000–1150` triangles per ship) |

## Requirements & Installation
- THEA1200 (USB FAT32/exFAT) or Amiga 1200/4000 (AGA, 68030/040/060, min. 4 MB Fast RAM).
- Copy `AstralFrontier_OpenSpace_AGA.lha` onto a USB drive for the THEA1200 carousel or run `./run_fs2.sh` in FS-UAE.

## Controls
- **Mouse / USB Joypad / Arrow Keys:** 360° Pitch / Yaw flight control
- **LMB / Space:** Primary cannons / Confirm | **RMB / Tab:** Afterburner | **M / Left Alt:** Homing missile
- **Q / A:** Throttle +/- | **F:** Match combat speed (75%) | **Backspace / `\`:** 0% / 100% | **C:** Center heading
- **E / T:** Nearest / Next target | **S:** Cycle subsystem | **R:** Equalize shields
- **1 / 2 / 3 / 4:** ETS (Weapons / Shields / Engines / Reset) | **V:** Wingman orders | **ESC:** Hangar & save progress

## Fetching & Building Open Campaigns (e.g. Solaris)

    python3 tools/fetch_open_pack.py solaris
    python3 tools/import_mod_pack.py

## Screenshots

| 3D Engine & Hangar | AGA Space Combat |
| :---: | :---: |
| ![](docs/screen_1.png) | ![](docs/fs2_screen_1.png) |
| ![](docs/screen_2.png) | ![](docs/fs2_screen_2.png) |
| ![](docs/screen_3.png) | ![](docs/fs2_screen_3.png) |
| ![](docs/screen_4.png) | ![](docs/fs2_screen_4.png) |
