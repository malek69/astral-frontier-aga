# Changelog — Astral Frontier: OpenSpace AGA

## [v2.0.0-alpha.1] — 2026-12-12 (OpenSpace AGA / Solaris Edition)

| <img src="docs/v2_shot1.png" width="240"> | <img src="docs/v2_shot2.png" width="240"> | <img src="docs/v2_shot3.png" width="240"> |
|:---:|:---:|:---:|
| **1. 3D Flyby — *FNS Artemis* & *Viper Defender*** | **2. 360° Dogfight — *Solaris* Squadron** | **3. 3D Cockpit & Target Lock Brackets** |

- **Native `640×480` Non-Interlaced AGA Engine (`engine/aura3d_v2.i`, `engine/c2p_chunky.i`, `fs2_game/freespace2.s`):** upgraded from `320×256` to full `640×480` (256 colors, 8 bitplanes) with a 16-bit Z-Buffer (`614,400 B`), 32-bit `divs.l` perspective projection, and a seamless 360° fractal fBm nebula (`256×256`).
- **Gap-Free Closed 3D Hulls — Vertex Welding (`tools/fs2_pof_extract.py`, `tools/import_mod_pack.py`):** added vertex clustering and two-sided Z-buffering in `draw_mesh_v2`, rendering *FNS Artemis* (`battlecruiser3.pof`) and *Viper Defender* (`advfighter.pof`) as solid hulls (`1,000–1,150` triangles per ship).
- **28 kHz Hardware Paula Audio Engine on Level 4 IRQ (`engine/paula14_dsp.i`, `fs2_game/fs2_audio.i`):** physical ChipRAM double-buffering (`dcb.b`) driven by `AUD0 IRQ` (`28,000 Hz` independent of 3D FPS), CIA low-pass filter hardware bypass (`$bfe201`/`$bfe001`), dedicated `.ogg` soundtrack streamer, and 6-channel software SFX mixer.
- **FSNebula / KnossosNET Pipeline & *Solaris* Campaign (`tools/fetch_open_pack.py`, `tools/fs2_vp_convert.py`, `fs2_game/fs2_prologue.i`):** automated fetching and conversion of open campaigns (10 operations from *Solaris*), 3D *FNS Artemis* flyby, 3D hangar, *Fleet Communique*, and `data/pilot.sav` persistence via `dos.library`.
- **360° Combat & THEA1200 Releases (`fs2_game/fs2_flight.i`, `fs2_game/fs2_world.i`, `tools/build_fs2.py`):** responsive relative mouse / USB joypad / keyboard flight, 32-bit target lock brackets (`E`/`T`) with lead reticle, homing missiles, and unified `AstralFrontier_OpenSpace_AGA.lha` (THEA1200 carousel / WHDLoad) and `AstralFrontier_OpenSpace_AGA_THEA1200.zip` (FS-UAE) releases.

---

## [v1.0.0] — 2026-12-02 (Classic AGA 320×256 Edition)

| <img src="docs/fs2_screen_1.png" width="210"> | <img src="docs/fs2_screen_2.png" width="210"> | <img src="docs/fs2_screen_3.png" width="210"> | <img src="docs/fs2_screen_4.png" width="210"> |
|:---:|:---:|:---:|:---:|
| **1. Main Hall v1.0** | **2. Briefing v1.0** | **3. 3D Combat v1.0** | **4. Cockpit HUD v1.0** |

- Initial full release of the 3D AGA simulator (`320×256`, 256 colors) with original `.vp` archive support and Clean-Room mode with ProTracker `.MOD` audio.

---
