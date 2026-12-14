[Polski](README.md) | **English** | [Changelog (PL)](CHANGELOG.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (PL)](MODDING.md) | [Modding (EN)](MODDING_EN.md)

<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: OpenSpace AGA v2.0.3"></p>


## What's New in v2.0.3 (Universal FS2 Open Pipeline + Solaris 3D Workbench)

* **Universal Mod Pipeline (`tools/fs2_mod_builder.py` + `MODDING.md`):** automated extraction of AI tables (`ai.tbl`), 3D meshes (`.pof` with `FUEL` thrusters and `GPNT` gunpoints), audio (`.ogg` -> 14-bit Paula), and missions (`.fs2` / `.fc2`) for any FreeSpace 2 Open total conversion.
* **Browser-Based 3D & Texture Editor (`tools/solaris_workbench.py` / `start_workbench.sh`):** live 256-color AGA UV rasterizer, mirror-symmetry painting (`X ↔ -X`), `PILOT (EYE)` & `GPNT` markers, 3D auto-lighting, hole patching, and live engine cone placement.
* **Full PL/EN Localization & Mod Audio:** translated VN briefings and objectives alongside original *Solaris* weapon SFX, music tracks, and pilot voiceovers.

## Gallery v2.0.3 (640×480 AGA Scenes & Solaris 3D Workbench)

| 3D Flyby — *FNS Artemis* | Hangar — *Viper Defender* |
| :---: | :---: |
| ![3D Flyby](docs/v203_shot1.png) | ![Hangar 3D](docs/v203_shot2.png) |
| **3D Combat & Subach HL-7 Lasers** | **Solaris 3D & Texture Workbench** |
| ![3D Combat](docs/v203_shot3.png) | ![Workbench 3D](docs/v203_workbench.png) |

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

## Download (v2.0.3 — THEA1200 / Amiga AGA)

> **Language of this document: English (`EN`)** — original English briefings, objectives, HUD, and radio chatter. For the Polish translation (`PL`), see [README.md](README.md) or download the `PL` packages below.

| Platform | Language | Download Package (`v2.0.3`) | Description |
| :--- | :---: | :--- | :--- |
| **THEA1200 / WHDLoad** | **EN** | [`AstralFrontier_Solaris_AGA_EN.lha`](https://github.com) | **English version** for USB drive (FAT32/exFAT) on THEA1200 / AmigaOS |
| **FS-UAE / WinUAE** | **EN** | [`AstralFrontier_Solaris_AGA_EN_THEA1200.zip`](https://github.com) | **English version** — ready-to-run `DH0:` hard drive for emulators (MC68040 + AGA) |
| **THEA1200 / WHDLoad** | **PL** | [`AstralFrontier_Solaris_AGA_PL.lha`](https://github.com) | **Polish version (`PL`)** for USB drive / AmigaOS |
| **FS-UAE / WinUAE** | **PL** | [`AstralFrontier_Solaris_AGA_PL_THEA1200.zip`](https://github.com) | **Polish version (`PL`)** — ready-to-run `DH0:` hard drive for emulators |

📖 **Porting Other FS2 Open Mods:** see [Modding Guide (EN)](MODDING_EN.md) | [Przewodnik Modowania (PL)](MODDING.md) and run `./start_workbench.sh` (**Solaris 3D & Texture Workbench**).

## Quick Start (Import Any Open Mod from FSNebula)

```bash
python3 tools/fetch_open_pack.py solaris   # fetches campaigns, .pof models & .ogg audio from FSNebula
python3 tools/import_mod_pack.py           # converts assets & builds .lha and .zip releases
./run_fs2.sh                               # launches the game in FS-UAE (THEA1200 profile)
```

---

## Gallery `v2.0.3` (`640×480` Non-Interlaced AGA — *Solaris Edition*)

<table>
  <tr>
    <td align="center"><img src="docs/v201_shot1.png" width="210"><br><b>1. 3D Flyby — <i>FNS Artemis</i></b></td>
    <td align="center"><img src="docs/v201_shot2.png" width="210"><br><b>2. 3D Hangar — <i>Viper Defender</i></b></td>
    <td align="center"><img src="docs/v201_shot3.png" width="210"><br><b>3. VN Briefing — <i>Task Force 55</i></b></td>
    <td align="center"><img src="docs/v201_shot4.png" width="210"><br><b>4. 360° Combat &amp; MFD Target Monitor</b></td>
  </tr>
</table>

---

## Engine & Tools Architecture

| File | Role | Technical Details |
| :--- | :--- | :--- |
| `engine/aura3d_v2.i` | 3D UV Rasterizer | `640×480` (256 colors), `128×128` textures, `divs.l` projection, 16-bit Z-Buffer (`614,400 B`) |
| `engine/c2p_chunky.i` | AGA C2P Converter | 8-bitplane Chunky-to-Planar pipeline tuned for THEA1200 720p HDMI output |
| `engine/paula14_dsp.i` | Paula Audio Engine | `28 kHz`, ChipRAM double-buffering on **Audio Level 4 IRQ**, 6 SFX channels + music |
| `fs2_game/fs2_prologue.i` | Prologue & Save | 3D *FNS Artemis* flyby, 3D hangar, *Fleet Communique*, `data/pilot.sav` (`dos.library`) |
| `fs2_game/fs2_world.i` | 360° Space Combat | 14-ship squadrons, AI, target lock brackets + lead reticle, homing missiles |
| `tools/fetch_open_pack.py` | FSNebula Importer | Automated downloading of open campaign packs, `.pof` models & `.ogg` audio |
| `tools/fs2_pof_extract.py` | `.pof` Converter | Vertex welding producing gap-free closed 3D hulls (`1,000–1,150` triangles) |
| `tools/import_mod_pack.py` | Main Mod Converter | Scans `.7z`/`.vp` packs, maps `.pof` ships, converts `.ogg` audio via `ffmpeg`, and triggers build |
| `tools/fs2_vp_convert.py` | `.vp` / `.fc2` / `.fs2` Parser | Extracts campaign trees, squadron coordinates, ship classes, and mission briefings |
| `tools/build_fs2.py` | Build & Release Packager | Assembles M68k code (`vasmm68k_mot`) and packages `.lha` (THEA1200 / WHDLoad) & `.zip` (FS-UAE) |
| `tools/fs2_gfx_extract.py` | AGA Graphics Converter | Converts artwork and palettes into 256-color planar / chunky AGA assets |
| `tools/blender_obj2vec.py` | Blender -> 68k Exporter | Exports `.obj` meshes from Blender for vector cutscenes (`cutscenes_vec3d/`) |

---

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
