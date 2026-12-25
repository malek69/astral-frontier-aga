> **Technical Wiki Documentation:** [docs/wiki/Home.md](docs/wiki/Home.md) | [Architecture](docs/wiki/Architecture.md) | [Modules](docs/wiki/Modules.md) | [API Reference](docs/wiki/API-Reference.md)

| Language | Project Overview | Changelog | Modding Guide | Roadmap & Status |
| :---: | :---: | :---: | :---: | :---: |
| **English (EN)** | **README (EN)** | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (EN)](MODDING_EN.md) | [Roadmap (EN)](ROADMAP_EN.md) |
| **Polski (PL)** | [README (PL)](README.md) | [Changelog (PL)](CHANGELOG.md) | [Modding (PL)](MODDING.md) | [Roadmap (PL)](ROADMAP.md) |

## About the Project — *Solaris* Port for THEA1200 / Amiga AGA

**Astral Frontier: OpenSpace AGA** is a dedicated 3D engine and native port of the standalone space combat game **Solaris**, written from scratch in **pure Motorola M68k assembly** (`vasmm68k_mot`) — with zero C++/SDL wrapper overhead — targeting **THEA1200 (Retro Games Ltd)** and expanded **Amiga AGA (MC68040/060 + Fast RAM)** hardware in full **`640×480` (256-color, Non-Interlaced)** resolution.

### What Is *Solaris* and Where Is It Hosted?
- **What *Solaris* Is:** *Solaris* (created by *0rph3u5* and the *Hard Light Productions* community) is a critically acclaimed, free standalone total-conversion game built on the open-source **FreeSpace 2 Open (SCP)** engine. Set in the **25th century**, it follows Lieutenant Ross, a **Viper Defender** starfighter pilot serving aboard the carrier **FNS Artemis** (*Task Force 55*) in the Durius system during the conflict against the *Qahtadnan Union*.
- **Where Original *Solaris* Is Located:** The official PC release of *Solaris* is freely distributed via the **FSNebula / KnossosNET** mod repository (`fsnebula.org`, package `solaris`) and the **Hard Light Productions** community (`hard-light.net`).
- **How the Amiga Conversion Works:** This repository provides the 100% original M68k assembly engine and automated asset pipeline (`tools/fetch_open_pack.py`, `tools/import_mod_pack.py`) that fetches the open *Solaris* packages directly from **FSNebula**, converts `.pof` meshes, `.dds` textures, all 29 `.fs2` missions, Visual Novel scripts, and `.ogg` audio, and builds native Amiga AGA binaries.

### Current Development Status (`v2.0.4` — Bare-Metal AGA 640×480, Paula Chip RAM Audio & 32-bit Kalms C2P)

The game features a complete playable loop from the 3D *FNS Artemis* flyby and hangar, through tactical VN mission briefings, to 360° 3D space dogfights and pilot save persistence.

#### What Is Already Ported & Working (`Solaris` / `FreeSpace 2 Open`):
- **Native Pure M68k ASM 3D Engine (`640×480` AGA):** `vm_angles_2_matrix` + `g3_start_instance_matrix` instance transform pipeline, `128×128` UV texture mapping, 16-bit Z-Buffer (`614,400 B`), full X/Y screen guard-band culling, and an 8-bitplane Chunky-to-Planar converter.
- **6DoF Flight Physics & Combat Mechanics:** momentum-based velocity vector (`ship_vx/vy/vz`) with turn drift, afterburner (`Tab` / `RMB`), elastic ship-to-ship sphere collisions ($d^2 < R^2$), 4-quadrant directional shields, `ETS` energy management, homing missiles, external **3D Chase Camera (`F2`)**, and a rotating **3D target monitor** in the lower-left MFD.
- **Authentic *Solaris* Ships & Hull Textures:** 6 original `.pof` models imported from `slrs-assets` (*Viper Defender* `cwfighter.pof`, flagship carrier *FNS Artemis* `cwcarrier.pof`, *Sinarus* frigate `cwfrigate.pof`, *Qahtadnan Raider* `hunter.pof`, heavy bomber `bomber3.pof`, and corvette `corvette2.pof`) with multi-layer armor panel textures and distinct faction liveries.
- **29 *Solaris* Campaign Missions & PL/EN Localization:** complete 29-mission dataset (`data/m00.pak`..`m28.pak`) with `#Goals` objectives, Visual Novel briefing (*Cavill / Ramly*), weapon loadout selection, and `data/pilot.sav` persistence via `dos.library`.
- **28 kHz Hardware Paula Audio:** 6-channel software SFX mixer + disk-streamed `.ogg` soundtrack driven by Level 4 Audio IRQ.

#### Planned Next Milestones:
- Ray-sphere projectile collision detection (`fvi_ray_sphere` from `fs2_open`).
- Vector-based enemy pursuit AI and firing cone checks (`ai_turn_towards_vector` using `rvec/uvec/fvec` dot products) plus capital ship course stabilization.
- Smooth `3D Near-Plane Frustum Clipping` for triangles intersecting the camera plane.

---

## Download — English Version (`EN`) (v2.0.3 — THEA1200 / Amiga AGA)

| Platform | Package (`EN` — English Version) | Description |
| :--- | :--- | :--- |
| **THEA1200 / WHDLoad** | [`AstralFrontier_Solaris_AGA_EN.lha`](https://github.com/AstralFrontier_Solaris_AGA_EN.lha) | **English version (`EN`)** for USB drive (FAT32/exFAT) on THEA1200 / AmigaOS |
| **FS-UAE / WinUAE** | [`AstralFrontier_Solaris_AGA_EN_THEA1200.zip`](https://github.com/AstralFrontier_Solaris_AGA_EN_THEA1200.zip) | **English version (`EN`)** — ready-to-run `DH0:` hard drive for emulators (MC68040 + AGA) |

> Looking for the Polish version (`PL`)? See [README.md](README.md).  
> 📖 **Porting Other FS2 Open Mods:** see [Modding Guide (EN)](MODDING_EN.md) | [Przewodnik Modowania (PL)](MODDING.md) and run `./start_workbench.sh` (**Solaris 3D & Texture Workbench**).

## Gallery `v2.0.3` (`640×480` Non-Interlaced AGA — *Solaris Edition*)

<table>
  <tr>
    <td align="center"><img src="docs/v203_shot1.png" width="210"><br><b>1. 3D Flyby — <i>FNS Artemis</i></b></td>
    <td align="center"><img src="docs/v203_shot2.png" width="210"><br><b>2. 3D Hangar — <i>Viper Defender</i></b></td>
    <td align="center"><img src="docs/v203_shot3.png" width="210"><br><b>3. VN Briefing — <i>Task Force 55</i></b></td>
    <td align="center"><img src="docs/v203_workbench.png" width="210"><br><b>4. 360° Combat &amp; MFD Target Monitor</b></td>
  </tr>
</table>

---

## Custom OpenSpace AGA 3D Engine & Toolchain

**Astral Frontier: OpenSpace AGA** is built 100% from scratch in pure **Motorola M68k assembly (`vasmm68k_mot`)**, powered by our own custom bare-metal subsystems with zero C/C++ overhead or external libraries:

* **Custom Aura3D Rasterizer (`640×480` AGA, 256 Colors):** full 3D matrix pipeline, `128×128` UV texture mapping, 16-bit Z-Buffer (`614 KB`) for artifact-free solid geometry, full screen guard-band clipping, and a high-speed 8-bitplane **Chunky-to-Planar (C2P)** converter tuned for THEA1200 and 030/060 accelerators.
* **Custom 14-bit Paula Audio Engine (`28 kHz`):** real-time multi-channel software mixer running on Audio IRQ with double-buffered ChipRAM DMA — mixing weapon SFX, pilot voiceovers, and disk-streamed `.ogg` / `.adp` soundtracks simultaneously.
* **6DoF Inertial Flight & 3D Space Combat:** Newtonian momentum with drift, afterburners, elastic sphere-to-sphere ship collisions, 4-quadrant shields, **ETS** power management, homing missiles, **3D Chase Cam (`F2`)**, and a live rotating **3D Target Holoprojector** in the MFD.
* **Universal FreeSpace 2 Open Mod Platform:** streams `.fc2` campaigns, `.fs2` missions (`data/m00.pak .. m28.pak`), `ai.tbl` behaviors, and `.pof` meshes with thrusters and hardpoints directly from disk, backed by our browser-based **Solaris 3D & Texture Workbench**.

📖 **Full technical architecture, quick start & complete toolchain (`tools/`):** see [Modding Guide (EN)](MODDING_EN.md) | [Przewodnik Modowania (PL)](MODDING.md).

## Controls

| Key / Controller | Action |
| :--- | :--- |
| **Mouse / USB Joypad / Arrows** | 360° flight control (Pitch / Yaw) |
| **`LMB` / `Space`** | Primary cannons / Confirm |
| **`RMB` / `Tab`** | Afterburner |
| **`M` / `Left Alt`** | Homing missile |
| **`E` / `T`** | Nearest / Next target |
| **`F2`** | Toggle 3D Camera: Cockpit ↔ External Chase Cam |
| **`C`** | Center heading on squadron |
| **`Q` / `A` / `F` / `Backspace` / `\`** | Engine throttle (`0%–100%`) |
| **`1`–`4` / `S` / `R` / `V`** | `ETS` power / Subsystems / Equalize shields / Wingman orders |
| **`Esc`** | Return to hangar & save progress (`data/pilot.sav`) |
