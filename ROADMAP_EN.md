# ROADMAP: Astral Frontier: Solaris AGA (`v2.0.8`)

> [Polski (PL)](ROADMAP.md) | [README (EN)](README_EN.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Wiki](docs/wiki/Home.md)

## Target Architecture (`v2.0.8`)
- **Platform:** **THEA1200**, **Amiga 1200 / 4000 (`MC68020+`)**, **Emu68 / PiStorm32**, and **Amiberry / WinUAE / FS-UAE**.
- **Video Mode:** native **`640×480` AGA, 256 colors, Non-Interlaced, `50 Hz` PAL** (never downgraded).
- **Distribution:** 4 clean packages in GitHub Releases — `PL`/`EN` × `THEA1200.zip` (`.hdf` + `.cfg`) and `FSUAE_WinUAE.zip`.

## Completed Milestones (Actual State `v2.0.8`)
- [x] **Stage 1 — Bare-Metal Foundation (`freespace2.s`, `engine/gfx_engine.i`, `engine/copper_sky.i`):** custom `bm_copper` `640×480` AGA 256-color copperlist (24-bit `BPLCON3`), 8 hardware sprites `SPR0`–`SPR7` (`50 Hz`), and bootable `9 MB` RDB `.hdf`.
- [x] **Stage 2 — Paula Audio (`engine/paula_hal.i`, `engine/paula_mixer.i`):** non-IRQ `AUD0–AUD3` DMA, `28 kHz` stereo streamed music, two-part laser (*pew* + continuous coil hum) on `AUD2` (`64`), `16 kHz` voice comms on `AUD3` (`32`) with music auto-ducking.
- [x] **Stage 3 — C2P, `Y = 384` HUD & Buffers (`engine/c2p_chunky.i`, `engine/fast_clear.i`, `fs2_game/fs2_hud.i`):** single-pass 32-bit Mika Kalms C2P, **`Y = 384` HUD console with a 2D tactical icon (`48×32 px`)**, `clear_zbuffer_hud` (`-122,880 B`/frame), shorter nebula skybox (`-20%`), and `c2p_hud_split_to_aga`.
- [x] **Stage 4 — Modular Aura3D v2.0.8 Core (`engine/aura3d_*.i`):** 3D scene (`16` entities), 3-axis physics with 3-sphere `CAPITAL` collisions, AI with smooth `~45°` banking, `LookAt` camera, Sutherland–Hodgman `Z_NEAR = 220`, screen-space beam clipping, thin fighter lasers vs thick `4×4` `CAPITAL` salvos, and short hit flashes.
- [x] **Stage 5 — `50 Hz` Clock (`hw_vbl_cnt`), TPP & Combat (`fs2_world.i`, `solaris_tpp.i`, `fs2_weapons.i`):** real `fs2_dt` (`1..5`) for AI/physics/cooldowns and SFX timing, smooth FPP ↔ TPP (`F2`), `MX-50` missiles launching from ship nose, and `±96 px` auto-aim cone.
- [x] **Stage 6 — 14-Ship AI vs AI Techdemo (`solaris_techdemo.i`):** full `Y = 384..479` info bar (zero garbage), mutual fighter fire, bomber torpedo, and capital-ship broadsides.
- [x] **Stage 7 — 100% JIT-Clean & Docs (`v2.0.8`):** `0` writable variables in `section code`, `0` errors / `0` warnings in `vasm`, updated README/CHANGELOG/Wiki.

## Next Goals (`v2.0.9+`)
- [ ] **Full playthrough & balancing for missions `M10`–`M28`** (`M0`–`M9` currently have full campaign titles/briefings in `fs2_campaign_vp.i`; `data/m00.pak .. m28.pak` hold all 29 missions).
- [ ] **Large `.pof` station geometry (`data/shp_6.msh`)** and cleanup of unused `data/m29.pak`.
- [ ] **Further CPU optimizations on physical THEA1200** (trim remaining `mulu`/`muls` in `fs2_hud.i` and `fs2_world.i`, optional lightweight background mode).
- [ ] **WHDLoad `.lha` packages** once the full campaign is finalized.
