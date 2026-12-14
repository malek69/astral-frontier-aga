[Polski](README.md) | **English** | [Changelog (PL)](CHANGELOG.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (PL)](MODDING.md) | [Modding (EN)](MODDING_EN.md)

<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: OpenSpace AGA v2.0.3"></p>


## What's New in v2.0.3 (Universal FS2 Open Pipeline + Solaris 3D Workbench)

* **Universal Mod Pipeline (`tools/fs2_mod_builder.py` + `MODDING.md`):** automated extraction of AI tables (`ai.tbl`), 3D meshes (`.pof` with `FUEL` thrusters and `GPNT` gunpoints), audio (`.ogg` -> 14-bit Paula), and missions (`.fs2` / `.fc2`) for any FreeSpace 2 Open total conversion.
* **Browser-Based 3D & Texture Editor (`tools/solaris_workbench.py` / `start_workbench.sh`):** live 256-color AGA UV rasterizer, mirror-symmetry painting (`X ↔ -X`), `PILOT (EYE)` & `GPNT` markers, 3D auto-lighting, hole patching, and live engine cone placement.
* **Full PL/EN Localization & Mod Audio:** translated VN briefings and objectives alongside original *Solaris* weapon SFX, music tracks, and pilot voiceovers.

## Gallery v2.0.3 ( 640×480 Non-Interlaced AGA — *Solaris Edition* )

| ![1](docs/v203_shot1.png) | ![2](docs/v203_shot2.png) | ![3](docs/v203_shot3.png) | ![4](docs/v203_workbench.png) |
| :---: | :---: | :---: | :---: |
| **1. 3D Hangar — *Viper Defender*** | **2. VN Briefing — *Task Force 55*** | **3. 360° Combat — *Durius Sector*** | **4. Solaris 3D & Texture Workbench** |

## About the Project — *Solaris* Port for THEA1200 / Amiga AGA

**Astral Frontier: OpenSpace AGA** is a dedicated 3D engine and native port of the standalone space combat game **Solaris**, written from scratch in **pure Motorola M68k assembly** (`vasmm68k_mot`) — with zero C++/SDL wrapper overhead — targeting **THEA1200 (Retro Games Ltd)** and expanded **Amiga AGA (MC68040/060 + Fast RAM)** hardware in full **`640×480` (256-color, Non-Interlaced)** resolution.

### What Is *Solaris* and Where Is It Hosted?
- **What *Solaris* Is:** *Solaris* (created by *0rph3u5* and the *Hard Light Productions* community) is a critically acclaimed, free standalone total-conversion game built on the open-source **FreeSpace 2 Open (SCP)** engine. Set in the **25th century**, it follows Lieutenant Ross, a **Viper Defender** starfighter pilot serving aboard the carrier **FNS Artemis** (*Task Force 55*) in the Durius system during the conflict against the *Qahtadnan Union*.
- **Where Original *Solaris* Is Located:** The official PC release of *Solaris* is freely distributed via the **FSNebula / KnossosNET** mod repository (`fsnebula.org`, package `solaris`) and the **Hard Light Productions** community (`hard-light.net`).
- **How the Amiga Conversion Works:** This repository provides the 100% original M68k assembly engine and automated asset pipeline (`tools/fetch_open_pack.py`, `tools/import_mod_pack.py`) that fetches the open *Solaris* packages directly from **FSNebula**, converts `.pof` meshes, `.dds` textures, all 29 `.fs2` missions, Visual Novel scripts, and `.ogg` audio, and builds native Amiga AGA binaries.

### Current Development Status (`v2.0.3` — Playable Alpha / Engine & Fleet Milestone)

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

## Engine Architecture & Modding

* **Pure Motorola 68k ASM (`640×480` AGA, 256 colors):** `128×128` UV rasterizer, 16-bit Z-Buffer, 8-bitplane C2P, and 14-bit Paula audio mixer (28 kHz).
* **Universal FS2 Open Engine:** streamed `.fs2`/`.fc2` missions and `.ogg` music, 6DoF flight physics, squadron AI, 3D MFD holoprojector, and browser-based **Solaris 3D Workbench**.
* **Full technical architecture, quick start & tools list (`tools/`):** see [Modding Guide (EN)](MODDING_EN.md) or [Przewodnik Modowania (PL)](MODDING.md).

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
