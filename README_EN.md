<p align="center"><img src="docs/logo.png" alt="ASTRAL FRONTIER: OPENSPACE AGA" width="520"></p>

<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <h1>ASTRAL FRONTIER: OPENSPACE AGA — v2.0.0</h1>
  <p><strong>Open-source bare-metal MC68040 3D client &amp; engine for FreeSpace Open / FSNebula campaigns and mods on THEA1200 &amp; Amiga 1200 AGA (640×480, 256 colors)</strong></p>
</div>

---

## Downloads (`v2.0.0` — THEA1200)

- **WHDLoad / THEA1200 Carousel (.LHA):** `releases/AstralFrontier_OpenSpace_AGA.lha`
- **FS-UAE / WinUAE (.ZIP):** `releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip`

---

## Engine Architecture (`engine/` & `fs2_game/`)

- **`engine/aura3d_v2.i`:** 3D UV rasterizer (`640×480` non-interlaced, 256 colors, `128×128` textures), 32-bit `divs.l` perspective projection, and 16-bit depth **Z-Buffer (`614,400 B`)**.
- **`engine/c2p_chunky.i`:** Fast 8-bitplane Chunky-to-Planar converter for AGA chipsets tuned for THEA1200 720p HDMI output.
- **`engine/paula14_dsp.i`:** 28 kHz hardware Paula audio engine with physical ChipRAM double-buffering driven by **Audio Level 4 IRQ**, CIA low-pass filter hardware bypass, and a 6-channel software SFX mixer.
- **`engine/thea1200_hw.i` & `engine/whdload_slave.s`:** THEA1200 peripheral drivers (relative mouse, USB joypad, keyboard) and standalone WHDLoad v17 slave.
- **`fs2_game/fs2_prologue.i` & `fs2_game/fs2_world.i`:** Capital ship 3D flyby, 3D hangar turntable, *Fleet Communique* terminal, 360° dogfighting with target lock brackets, and `data/pilot.sav` persistence via `dos.library`.

---

## Mod Conversion Tools (`tools/`)

- **`tools/fetch_open_pack.py`:** Automatically downloads open campaign packs, `.pof` models, and `.ogg` audio from the **FSNebula / KnossosNET** repository (e.g., `python3 tools/fetch_open_pack.py solaris`).
- **`tools/import_mod_pack.py`:** Main mod importer — scans extracted `.7z`/`.vp` archives, builds mission tables and 3D meshes, and converts `.ogg`/`.mp3` tracks via `ffmpeg` into 28 kHz Paula audio streams.
- **`tools/fs2_pof_extract.py`:** `.pof` geometry extractor with vertex welding, producing gap-free closed 3D hulls (`1,000–1,150` triangles per ship).
- **`tools/fs2_vp_convert.py`:** Parser for `.fc2` campaigns and `.fs2` mission scripts (squadron coordinates, ship classes, objectives, and text briefings).
- **`tools/build_fs2.py`:** Assembles the M68k source (`vasmm68k_mot`) and packages ready-to-run `.lha` (THEA1200 / WHDLoad) and `.zip` (FS-UAE) releases.

---

## Gallery `v2.0.0` (`640×480` Non-Interlaced AGA)

<table>
  <tr>
    <td align="center"><img src="docs/v2_shot1.png" width="280"><br><b>1. 3D Flyby — <i>FNS Artemis</i> &amp; <i>Viper Defender</i></b></td>
    <td align="center"><img src="docs/v2_shot2.png" width="280"><br><b>2. 360° Dogfight — <i>Solaris</i> Squadron</b></td>
    <td align="center"><img src="docs/v2_shot3.png" width="280"><br><b>3. 3D Cockpit &amp; Target Lock</b></td>
  </tr>
</table>

---

## Controls

- **Mouse / USB Joypad / Arrow Keys:** 360° flight control (Pitch / Yaw)
- **`LMB` / `Space`:** Primary cannons / Confirm | **`RMB` / `Tab`:** Afterburner | **`M` / `Left Alt`:** Homing missile
- **`E` / `T`:** Nearest / Next target | **`C`:** Center heading | **`S`:** Cycle subsystem | **`R`:** Equalize shields
- **`Q` / `A` / `F` / `Backspace` / `\`:** Engine throttle (`0%–100%`)
- **`1` / `2` / `3` / `4`:** `ETS` energy (Weapons / Shields / Engines / Reset) | **`V`:** Wingman orders | **`Esc`:** Hangar &amp; save progress
