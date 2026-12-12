# Changelog — Astral Frontier: OpenSpace AGA

## — 2026-12-12 (OpenSpace AGA / Solaris Edition)
### 3D AGA Engine & Graphics (`engine/aura3d_v2.i`, `engine/c2p_chunky.i`, `tools/fs2_pof_extract.py`)
- **Native `640×480` Non-Interlaced (256-color AGA):** upgraded from `320×256` to full `640×480` with a 16-bit Z-Buffer (`614,400 B`) and fast Chunky-to-Planar conversion.
- **Gap-Free Closed 3D Hulls (Vertex Welding):** added vertex clustering in `tools/fs2_pof_extract.py` and two-sided Z-buffering in `draw_mesh_v2`, rendering *FNS Artemis* (`battlecruiser3.pof`) and *Viper Defender* (`advfighter.pof`) as solid hulls (`1,000–1,150` triangles).
- **360° Fractal fBm Nebula (`fs2_game/fs2_world.i`):** seamless wrap-around space backdrop in 256 AGA colors.

### 28 kHz Hardware Paula Audio Engine (`engine/paula14_dsp.i`, `fs2_game/fs2_audio.i`)
- **Audio Level 4 IRQ Double-Buffering:** ChipRAM double-buffered playback at `28,000 Hz` independent of 3D frame rate, with CIA low-pass filter hardware bypass (`$bfe201`/`$bfe001`).
- **6-Channel Software SFX Mixer + `.ogg` Soundtrack Streamer:** automated `ffmpeg` conversion of music and combat SFX from FSNebula packs (*Solaris*).

### Campaign, Gameplay & THEA1200 Releases (`fs2_game/`, `tools/`)
- **FSNebula / KnossosNET Pipeline (`tools/fetch_open_pack.py`, `tools/import_mod_pack.py`):** automated fetching and conversion of open campaigns (10 operations from *Solaris*).
- **New Prologue & Save System (`fs2_game/fs2_prologue.i`):** 3D *FNS Artemis* flyby, 3D hangar turntable, *Fleet Communique* terminal, and `data/pilot.sav` persistence via `dos.library`.
- **360° Space Combat (`fs2_game/fs2_flight.i`, `fs2_game/fs2_world.i`):** responsive relative mouse / USB joypad / keyboard flight, 32-bit `divs.l` target lock brackets, and homing missiles.
- **THEA1200 Release Packages:** unified `AstralFrontier_OpenSpace_AGA.lha` (THEA1200 carousel / WHDLoad) and `AstralFrontier_OpenSpace_AGA_THEA1200.zip` (FS-UAE).
