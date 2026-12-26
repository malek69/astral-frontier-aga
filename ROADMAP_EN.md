# ROADMAP: Astral Frontier: Solaris AGA (THEA1200 Bare-Metal)

> [Polski (PL)](ROADMAP.md) | [README (EN)](README_EN.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Wiki](docs/wiki/Home.md)

## Target Architecture (`v2.0.5`)
- **Hardware Target:** **THEA1200** (Amiga AGA + `MC68040` + Fast RAM) and **Amiberry / WinUAE / FS-UAE**.
- **Distribution:** direct boot from RDB disk image **`.hdf` + `.cfg`** (and `_FSUAE.zip` archive for emulators).
- **WHDLoad `.lha`:** **paused** until physical THEA1200 FPS optimization and campaign completion are finished.

## Rebuild Stages (Actual State `v2.0.5`)
- [x] **Stage 1 — Bare-Metal Foundation (`freespace2.s`, `engine/gfx_engine.i`, `engine/copper_sky.i`):** custom `bm_copper` `640×480` AGA 256-color display (24-bit `BPLCON3`, `0× LoadRGB32`, `DIWSTOP=$1cc1`, `LOF` in VBL, RDB `.hdf` boot).
- [x] **Stage 2 — Paula DMA Audio (`engine/paula_hal.i`, `engine/paula_mixer.i`):** non-IRQ DMA `AUD0–AUD3`, `28,150 Hz` music (`32,768 B` in `MEMF_CHIP`), 2-voice additive SFX mixer with `[-127..+127]` saturation, `16 kHz` voiceovers (EQ/compressor), and music auto-ducking (`18 → 10`).
- [x] **Stage 3 — C2P & Fast Clear (`engine/c2p_chunky.i`, `engine/fast_clear.i`):** single-pass 32-bit Mikael Kalms C2P (`c2p1x1_8_c5`, `7.0×` faster) and `clear_zbuffer_v2` (`614,400 B`).
- [x] **Stage 4 — Modular Aura3D v2.0.5 Core (`engine/aura3d_*.i`):** decoupled `aura3d_scene.i`, `aura3d_physics.i`, `aura3d_ai.i`, `aura3d_camera.i`, `aura3d_clip.i` (Sutherland–Hodgman `Z_NEAR=220`), `aura3d_beams.i`, and thin `solaris_*.i` adapters.
- [x] **Stage 5 — 14-Ship AI vs AI Techdemo (`solaris_techdemo.i`):** 2 clean fighter squadrons, 3 director camera shots, 3D Line of Sight, 3 distinct weapon silhouettes (laser, plasma, missile), and screen-space culling.
- [ ] **Stage 6 — Physical THEA1200 FPS Optimization (PRIORITY):** current real-hardware result is **`~5 FPS` (title) / `~1 FPS` (techdemo)**. Planned: optimize `fs2_render_space_skybox`, drop redundant buffer clear in `fs2_title.i`, keep C2P pointers/counter in registers, lower `LOD1` threshold (`7500 → ~3500–4000`), and verify `manhattan.cpu_speed` in `.cfg`.
- [ ] **Stage 7 — Combat Feel & Campaign (`fs2_weapons.i`, `solaris_events.i`, `data/m00..m28.pak`):** enlarge fighter/bomber hit spheres (`140 → ~240–280`) and improve laser aiming feel, fix large `.pof` station geometry (`data/shp_6.msh`), and complete playthrough tests across all 29 missions.
