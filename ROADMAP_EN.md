# ROADMAP: Astral Frontier: Solaris AGA (THEA1200 Bare-Metal)

## Target Architecture (21st Century / THEA1200)
- **Hardware Target:** THEA1200 (AGA M68020 replica + 8 MB Fast RAM), direct boot from `.hdf` / `.zip` disk image.
- **Execution Model:** AmigaDOS `LoadSeg` -> asset preload -> `sys_takeover` -> full **Bare-Metal 68020 + AGA + Paula** (WHDLoad `.lha` deferred until game completion).

## Rebuild Stages (Module by Module)
- [x] **Stage 1 — Bare-Metal Foundation (`freespace2.s`, `gfx_engine.i`, `copper_sky.i`):** custom `bm_copper` `640×480` AGA 256-color display (24-bit `BPLCON3`, `0× LoadRGB32`, `DIWSTOP=$1cc1`, `LOF` in VBL, RDB `.hdf` boot).
- [x] **Stage 2 — Paula 28 kHz Audio (`paula_hal.i`, `paula_mixer.i`):** `signed 8-bit PCM` @ `28 150 Hz`, `32 768` B double buffer in `chip_mod,data_c` (`MEMF_CHIP`), `1.60 MB` music buffer.
- [x] **Stage 3 — C2P & Fast Clear (`c2p_chunky.i`, `fast_clear.i`):** single-pass 32-bit Mikael Kalms C2P (`c2p1x1_8_c5`, `7.0×` faster) and `clear_zbuffer_v2` (`3 ms` on `Turbo 68040 JIT`).
- [ ] **Stage 4 — 3D Engine & Rasterizer (`aura3d_mesh.i`, `aura3d_raster.i`, `vector_engine_unified.i`):** further scanline loop (`438 ms`), Z-buffer and backface culling optimization.
- [ ] **Stage 5 — 6DoF Gameplay & Missions (`fs2_flight.i`, `fs2_world.i`, `fs2_hud.i`, `fs2_ai.i`):** full campaign flow, controls (LMB/kbd latches already in `wait_vbl`), AI and HUD polish.
