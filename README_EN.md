> **Technical Wiki Documentation:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architecture](docs/wiki/Architecture.md) | [Modules](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md) | [Aura3D Engine Wiki](https://github.com/malek69/aura3d-aga-engine/tree/main/docs/wiki)

| Language | Project Overview | Changelog | Modding Guide | Roadmap & Status |
| :---: | :---: | :---: | :---: | :---: |
| **English (EN)** | **README (EN)** | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (EN)](MODDING_EN.md) | [Roadmap (EN)](ROADMAP_EN.md) |
| **Polski (PL)** | [README (PL)](README.md) | [Changelog (PL)](CHANGELOG.md) | [Modding (PL)](MODDING.md) | [Roadmap (PL)](ROADMAP.md) |

<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: Solaris AGA v2.0.7"></p>

## About the Project — *Solaris* Port for THEA1200 / Amiga AGA

**Astral Frontier: Solaris AGA** is a native port of the standalone space combat game **Solaris** (*FreeSpace 2 Open*) written in **pure Motorola M68k assembly** (`vasmm68k_mot`) on top of the modular **[Aura3D AGA Engine v2.0.6](https://github.com/malek69/aura3d-aga-engine)** — with zero C++/SDL overhead — targeting **`640×480` (256 colors AGA, Non-Interlaced, `50 Hz`)**.

### What Is *Solaris* and Where Is It Hosted?
- **What *Solaris* Is:** a free standalone total-conversion game (*0rph3u5* / *Hard Light Productions*) built on **FreeSpace 2 Open (SCP)**, set in the **25th century** during the conflict between the *Commonwealth / Federation* and the *Qahtadnan Union*. You fly a **Viper Defender** starfighter from the carrier **FNS Artemis** (*Task Force 55*).
- **Original Source:** **FSNebula / KnossosNET** (`fsnebula.org`, package `solaris`) and **Hard Light Productions** (`hard-light.net`).
- **Conversion Pipeline:** tools in `tools/` (`fetch_open_pack.py`, `import_mod_pack.py`) download and convert `.pof` meshes, `.dds` textures, 29 `.fs2` missions, Visual Novel scripts, and `.ogg` audio into native Amiga AGA formats (binary `packs/` and `.hdf`/`.zip`/`.lha` artifacts are excluded from Git).

## Current Status (`v2.0.7` — Actual State)

The repository currently contains **`46` engine modules (`engine/*.i`)** and **`34` game modules (`fs2_game/*.i`)**.

#### Implemented (`[x]`):
- [x] **Modular Aura3D Core (`engine/aura3d_*.i`):**
  - `aura3d_scene.i` — camera-independent 3D scene (`16` entities × `64 B`), `local→world` transforms.
  - `aura3d_physics.i` — 3-axis `X/Y/Z` physics, `CAPITAL` mass handling, 3-sphere hull collision.
  - `aura3d_ai.i` — generic camera-independent combat AI (wrapped by `solaris_ai.i`, `solaris_physics.i`, `solaris_obj.i`).
  - `aura3d_camera.i` & `aura3d_math.i` — level-horizon `LookAt` camera (`Ry=0`), `a3d_cam_follow_entity`, `3×3` matrices, `Z_NEAR = 220`, sentinel `$7fff7fff`.
  - `aura3d_clip.i` — Sutherland–Hodgman clipping at `Z_NEAR = 220`.
  - `aura3d_beams.i` — 3D energy beams with screen-space rejection.
  - `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i` — `64×64`/`128×128` UV rasterizer, 16-bit Z-Buffer (`614,400 B`), directional lighting, 3D particles, `LOD1` threshold at `7500`.
- [x] **Non-IRQ Paula DMA Audio (`engine/paula_hal.i`, `engine/paula_mixer.i`):**
  - `AUD0`/`AUD1` — double-buffered `28 kHz` stereo music streaming in Chip RAM.
  - `AUD2` — **2-voice additive SFX mixer** with `[-127..+127]` saturation using normalized *Solaris* SFX (`packs/slrs-audio/`).
  - `AUD3` — priority `16 kHz` voice channel (`s16be`, EQ/compressor processed) with **music auto-ducking** (`18 → 10`) during speech.
  - Double-tick deduplication (`p14_last_vbl`) and 2-raster-line `VHPOSR` delay before DMA restart.
- [x] **Gameplay, AI, Weapons & Campaign (`fs2_game/`):**
  - 6 *Solaris* ship models (*Viper Defender*, *FNS Artemis*, *Sinarus*, *Qahtadnan Raider*, bomber, corvette).
  - Ray-sphere hit detection (`fso_fvi_ray_sphere`), full `3×3` gun hardpoint rotation (`fs2_weapons.i`), normalized AI projectile speed, friendly capital-ship blocking, **3D Line of Sight** check, and 3 distinct weapon silhouettes (laser, plasma, missile).
  - Hangar (`Mainhall`), 29 missions (`data/m00.pak .. m28.pak`), VN briefings, `data/pilot.sav` save state, external chase cam `F2` (`solaris_tpp.i`), and **14-ship AI vs AI Techdemo** (`solaris_techdemo.i`).
- [x] **QA & Documentation:** static M68k checker (`tools/code_police.py`), `tools/qa_solaris_audit.py` (`0` errors, `0` warnings), and automated Wiki generator (`tools/gen_wiki.py`).

#### Performance & Fixes in `v2.0.6`:
- [x] **100% JIT-clean `section code` (`WRITABLE labels in code section: 0 []`):** all writable variables moved to `data_p`/`bss_p`, zero `68040`/FPU instructions — ready for Amiberry JIT and future **`Emu68` / `AGAStorm`**.
- [x] **True hardware FPS counter (`hw_vbl_cnt`, `50 Hz INTB_VERTB`)** in techdemo.
- [x] **Faster rasterizer & engine:** `flat-shaded textured` + `4× unroll` (`A3D_FLAT_PX`) in `draw_uv_gouraud_z_tri`, `scan_gouraud_edge` without `mulu.w #40` or in-loop clipping, `draw_mesh_v2` without `3× mulu.w #6`, removed `divs.w #3` / `mulu.w #640`, `12-reg movem.l` in `fast_clear.i`, and `fs2_dup4_lut` in skybox.
- [x] **Balanced `LOD`:** full **`LOD0`** (`4027`/`3633`/`2804` tris) in intro & prologue, **`LOD_MID` (`1,100` tris)** in combat & techdemo (`rz = 2200..7499`), **`LOD1` (`220` tris)** from `rz >= 7500`.
- [x] **THEA1200 `1.0.5` `.cfg`:** `cpu_model=68020`, `cpu_speed=max`, `cachesize=16384`, `force_jit=true`, `comp_trustbyte=indirect`, `chip=4`, `fast=8`, `z3=16`, bypassed `manhattan`, `use_gui=no`.
- [x] **Measured performance (`640×480`, 256 colors, `50 Hz`):**
  - **PC (Amiberry x86-64, identical `68020` `.cfg`):** **`25 FPS`** at start near *Artemis*, then full **`50 FPS`**.
  - **Physical THEA1200 (Allwinner H6 + Linux + Amiberry):** **`2–5 FPS`** in full battle (with `LOD_MID`), up to **`12 FPS`** with fighters only.

#### Planned for `v2.0.7`:
- [ ] **Watertight LODs (*edge-collapse* decimation)** in `tools/solaris_pof_exporter.py` — cleaner, hole-free mid-distance meshes at lower triangle counts.
- [ ] **Large `.pof` station geometry (`data/shp_6.msh`)** and full playthrough/audio pass across all 29 missions.
- [ ] **Dedicated `Emu68` / `AGAStorm` / `PiStorm32` profile** in `releases/`.

## Requirements & Measured Performance (`v2.0.6` / `v2.0.7-dev`)

| Environment | Configuration | Measured Result |
| :--- | :--- | :--- |
| **PC (Amiberry / WinUAE / FS-UAE)** | `MC68020` + **JIT `16384 KB`**, `4 MB Chip`, `8 MB Fast`, `16 MB Z3`, AGA `640×480 @ 50 Hz` | **`25 FPS`** at start near *Artemis*, then full **`50 FPS`**. |
| **Physical THEA1200 (USB)** | `AstralFrontier_Solaris_AGA_EN.hdf` + `.cfg` (`68020`, `cpu_speed=max`, `cachesize=16384`, `comp_trustbyte=indirect`, `chip=4`, `fast=8`, `z3=16`) | **`2–5 FPS`** in full battle (with `LOD_MID`), up to **`12 FPS`** with fighters only. |
| **Emu68 / PiStorm32 / AGAStorm** | `releases/AstralFrontier_Solaris_AGA_EN_Emu68.uae` (`68020` integer, zero FPU/040) | Fully ready (`WRITABLE labels in code section: 0 []`). |

## Local Release Builds (`releases/`) & Downloads

Bootable `.hdf` images (**`9 MB` RDB**, `8 MB` FFS partition) and `.zip` packages are built locally with `tools/` (large binaries are not committed to Git; `.lha` packages are paused):
- **PL build:** `releases/AstralFrontier_Solaris_AGA_PL.hdf`, `AstralFrontier_Solaris_AGA_PL.cfg`, `releases/AstralFrontier_Solaris_AGA_PL_FSUAE.zip`, `releases/AstralFrontier_Solaris_AGA_PL_Emu68.uae`
- **EN build:** `releases/AstralFrontier_Solaris_AGA_EN.hdf`, `AstralFrontier_Solaris_AGA_EN.cfg`, `releases/AstralFrontier_Solaris_AGA_EN_FSUAE.zip`, `releases/AstralFrontier_Solaris_AGA_EN_Emu68.uae`
- **GitHub Releases:** [github.com/malek69/astral-frontier-aga/releases](https://github.com/malek69/astral-frontier-aga/releases)

> 📖 **Porting Other FS2 Open Mods:** see [Modding Guide (EN)](MODDING_EN.md) | [Przewodnik Modowania (PL)](MODDING.md) and run `./start_workbench.sh` (**Solaris 3D & Texture Workbench**).

## Gallery (640×480 Non-Interlaced AGA)

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. 3D Hangar — *Viper Defender*** | **2. VN Briefing — *Task Force 55*** | **3. 360° Combat — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

## Controls (100% playable with THEA1200 Joypad + Keyboard / Mouse)

### THEA1200 Joypad (7-button CD32 protocol — no keyboard or mouse required)

| Joypad Button | 360° Combat | Hangar / VN Briefing / Menus |
| :--- | :--- | :--- |
| **D-Pad** | 360° flight (`Pitch` / `Yaw`) | — |
| **`A` (Red)** | Primary cannons | Confirm / Next / Launch mission / Skip intro |
| **`B` (Blue)** | Homing missile (`LOCK`) | Launch mission / Techdemo (hangar) / Exit |
| **`X` (Green)** | Nearest / Next target (`E`/`T`) | Cycle mission (hangar) / Primary weapon (briefing) |
| **`Y` (Yellow)** | Afterburner | 3D Gauntlet (hangar) / Missiles (briefing) |
| **`L1`** | Decrease throttle | — |
| **`R1`** | Increase throttle | — |
| **`L1 + R1`** | Equalize shields (4 quadrants) | — |
| **`X + Y`** | Exit combat / return | — |

### Keyboard & Mouse

| Key / Controller | Action |
| :--- | :--- |
| **Mouse / Arrows** | 360° flight control (`Pitch` / `Yaw`) |
| **`LMB` / `Space` / `Enter`** | Primary cannons / Confirm / Skip intro |
| **`RMB` / `Tab`** | Afterburner |
| **`M` / `Left Alt`** | Homing missile |
| **`E` / `T`** | Nearest / Next target |
| **`F2`** | Toggle 3D Camera: Cockpit ↔ External Chase Cam |
| **`C`** | Center heading on squadron |
| **`Q` / `A` / `F` / `Backspace` / `\`** | Engine throttle (`0%–100%`) |
| **`1`–`4` / `S` / `R` / `V`** | `ETS` power / Subsystems / Equalize shields / Wingman orders (`4` in hangar = Techdemo) |
| **`Esc`** | Return to hangar & save progress (`data/pilot.sav`) |
