<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: OpenSpace AGA v2.0.1"></p>

<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

## Downloads (`v2.0.1` — THEA1200 / Amiga AGA)

| Platform | Package | Description |
| :--- | :--- | :--- |
| **THEA1200 / WHDLoad** | [AstralFrontier_OpenSpace_AGA.lha](releases/AstralFrontier_OpenSpace_AGA.lha) | Ready-to-use archive for THEA1200 USB carousel (FAT32/exFAT) & AmigaOS |
| **FS-UAE / WinUAE** | [AstralFrontier_OpenSpace_AGA_THEA1200.zip](releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip) | Ready-to-boot `DH0:` hard drive archive with `MC68040 + AGA` profile |

---

## Quick Start (Import Any Open Mod from FSNebula)

```bash
python3 tools/fetch_open_pack.py solaris   # fetches campaigns, .pof models & .ogg audio from FSNebula
python3 tools/import_mod_pack.py           # converts assets & builds .lha and .zip releases
./run_fs2.sh                               # launches the game in FS-UAE (THEA1200 profile)
```

---

## Gallery `v2.0.1` (`640×480` Non-Interlaced AGA)

<table>
  <tr>
    <td align="center"><img src="docs/v2_shot1.png" width="280"><br><b>1. 3D Flyby — <i>FNS Artemis</i> &amp; <i>Viper Defender</i></b></td>
    <td align="center"><img src="docs/v2_shot2.png" width="280"><br><b>2. 360° Dogfight — <i>Solaris</i> Squadron</b></td>
    <td align="center"><img src="docs/v2_shot3.png" width="280"><br><b>3. 3D Cockpit &amp; Target Lock</b></td>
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
