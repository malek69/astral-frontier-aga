<p align="center"><img src="docs/logo.png" alt="ASTRAL FRONTIER: OPENSPACE AGA" width="520"></p>

<p align="right"><a href="README.md">Polski</a> | <strong>English</strong> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <h1>ASTRAL FRONTIER: OPENSPACE AGA — v2.0.0</h1>
  <p><strong>Open-source bare-metal MC68040 3D client & engine for FreeSpace Open / FSNebula mods and campaigns on THEA1200 & Amiga 1200 AGA (640×480, 256 colors)</strong></p>
</div>

---

## Downloads (`v2.0.0` — THEA1200)

- **WHDLoad / THEA1200 Carousel (.LHA):** `releases/AstralFrontier_OpenSpace_AGA.lha`
- **FS-UAE / WinUAE (.ZIP):** `releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip`

---

## Recommended THEA1200 Configuration

- **CPU Clock:** Maximum / Turbo (`MC68040` / `MC68060`)
- **Fast RAM:** `8 MB – 16 MB+` (full asset preload with zero disk stalls)
- **Video Mode:** `640×480` Non-Interlaced AGA (256 colors, 720p HDMI scaling)

---

## What's New in `v2.0.0`

- **Native `640×480` Non-Interlaced AGA Engine (`engine/aura3d_v2.i`, `engine/c2p_chunky.i`):**
  - 32-bit `divs.l` perspective projection, 16-bit **Z-Buffer (`614,400 B`)**, `128×128` UV texture mapping with directional shading, and seamless 360° fractal fBm nebula (`256×256`).
- **Gap-Free Closed 3D Hulls (`tools/fs2_pof_extract.py`, `tools/import_mod_pack.py`):**
  - Vertex welding and two-sided Z-buffering in `draw_mesh_v2`, rendering solid hulls for *FNS Artemis* (`battlecruiser3.pof`) and *Viper Defender* (`advfighter.pof`) at `1,000–1,150` triangles per ship.
- **28 kHz Hardware Paula Audio Engine on Level 4 IRQ (`engine/paula14_dsp.i`, `fs2_game/fs2_audio.i`):**
  - Physical ChipRAM double-buffering (`dcb.b`) driven by `AUD0 IRQ` independent of 3D FPS, CIA low-pass filter hardware bypass (`$bfe201`/`$bfe001`), `.ogg` soundtrack streamer, and 6-channel software SFX mixer.
- **FSNebula / KnossosNET Pipeline & *Solaris* Campaign (`tools/fetch_open_pack.py`, `fs2_game/fs2_prologue.i`):**
  - Automated fetching and conversion of open campaigns (10 operations from *Solaris*), 3D *FNS Artemis* flyby, 3D hangar turntable, *Fleet Communique*, and `data/pilot.sav` persistence via `dos.library`.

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

### 1. *FNS Artemis* Hangar & Briefing
- **`Space` / `LMB` / `Enter`:** Proceed to *Fleet Communique* / Launch mission
- **`1` / `2`:** Select *Solaris* campaign operation / Cycle loadout (*Maxim / Vulcan*, *Rapier / Phalanx*)
- **`3`:** Replay 3D *FNS Artemis* flyby
- **`Esc`:** Exit to AmigaOS / WHDLoad

### 2. 3D Combat Cockpit
- **Mouse / USB Joypad / Arrow Keys:** 360° flight control (Pitch / Yaw)
- **`LMB` / `Space`:** Primary cannons | **`RMB` / `Tab`:** Afterburner | **`M` / `Left Alt`:** Homing missile
- **`E` / `T`:** Nearest / Next target | **`C`:** Center heading | **`S`:** Cycle subsystem | **`R`:** Equalize shields
- **`Q` / `A` / `F` / `Backspace` / `\`:** Engine throttle (`0%–100%`)
- **`1` / `2` / `3` / `4`:** `ETS` energy (Weapons / Shields / Engines / Reset) | **`V`:** Wingman orders | **`Esc`:** Return to hangar & save progress
