# Changelog — Astral Frontier: Solaris AGA

> [Polski (PL)](CHANGELOG.md) | [README (EN)](README_EN.md) | [Wiki](docs/wiki/Home.md)

## [v2.1.0] — 2026-12-29 (True `14-bit` Paula Software Mixer `28 150 Hz`, Atomic `wait_vbl`, `-136.7 KB` Chip RAM)

### Verified on real THEA1200 hardware
- **Rebuilt `14-bit` Paula software mixer (`engine/paula_hal.i`, `engine/paula_mixer.i`):**
  - hardware channel pairing **`AUD0` (`vol=64`) + `AUD3` (`vol=1`) = L**, **`AUD1` (`vol=64`) + `AUD2` (`vol=1`) = R** (`DMACON = $820f`, 4-channel lockstep @ `28 150 Hz`);
  - CPU mixing into `P14_MUS_BLK = 4096` (`~145 ms`, low latency): music (looping + `-6 dB` voice auto-ducking), **2 independent `16-bit BE` SFX voices** read directly from Fast/ROM RAM, and **Betty radio/voice (`16 kHz` → `28 150 Hz` via `16.16` fixed-point resampler, `step = 37249`)** with hard saturation `[-32768..+32767]`;
  - saves **`136.7 KB` of Chip RAM** (`chip_mod`: `153 252 B` → **`16 514 B`**) with only `+12 B` of extra code.
- **Atomic `wait_vbl` (`engine/gfx_engine.i`):** moved `bm_set_cop_planes` **after** the `VPOSR` wait to eliminate page-flip tearing during combat.
- **Wiki & README cleanup:** replaced outdated `31.4 kHz Non-Interlaced` claims with the actual **`640×480 PAL HIRES LACE` (`BEAMCON0 = $0020`, `BPLCON0 = $8215`, `LOF` in VBL)** mode — reverted from earlier `31 kHz` attempts (`BEAMCON0 = $1b88`/`$5bb0`, black screen without `DEVS:Monitors/Multiscan`, see `TIMEMACHINE.md` TM-013/014) and updated `chip_mod` (`16 514 B`).

## [v2.0.9] — 2026-12-28 (FPS Jump: Techdemo `5–8 → 12–16 FPS` THEA1200, Fighter `LODM`, `2×2` Distant Raster, Stability)

### Real THEA1200 Results (`640×480`, 256-color AGA, `50 Hz` PAL)
- **In-game Techdemo:** **`5–8 FPS`** → **stable `12 FPS`** (`16 FPS` on red fighter, `10 FPS` on blue fighter, `08` on start / heavy close-ups).
- **Background only (nebula cache + C2P + HUD):** **`49 FPS`** ceiling (`20.4 ms`).
- **Engine showcase (`Aura3D Battle Cinematic`):** **`9–12 FPS`** → **avg `17 FPS`** (**`50 FPS`** in Amiberry).

### Key Optimizations & Fixes
- **Nebula cache (`fs2_sky_cache`):** `640×384` cache with `12-reg movem.l` linear copy (rebuild threshold lowered from `4` to **`2`** for smoother camera rotation).
- **Vertex transform (`engine/aura3d_math.i`):** zero stack ops in `.tp_lp` (`vx, vy, vz` kept in `a4/a5/a6` with safe `movem.l d0-d7/a0-a6`), early `Z_NEAR` reject (`rz >= 220`), zero `divs.w`/`divs.l` across `rz = 220..8190` via `recip_table_32` + `rz >> 2`.
- **Mesh pipeline (`engine/aura3d_mesh.i`):** removed `6× muls.w` directional lighting and dead `aura3d_calc_cam_sun` (uses `base_shade` + `a3d_flash_boost` + distance fog `4200/6500`), restored `lea v2_tri_pkt,a4`, slimmed culling to `Z-near` + unsigned guard-band `[-64..703]×[-64..447]` + `(0,0)` guard.
- **Rasterizer (`engine/aura3d_raster.i`):** **`2×2` UV-textured block rendering** for distant triangles (`sz0 >= 12000`, `rz >= 3000`), hoisted `lea recip_table_32,a6`, safe `tst.w v2_uv_anim_u/v`.
- **Complete 3-tier `LOD` for all 6 ships (`fs2_game/fs2_models.i`):** removed `136` duplicate triangles (`DUP = 0`), lifted `7,774` dark triangles (`shade < 6 → 6`), generated missing fighter **`LODM`** meshes (`fs2_hercules_lodm` `336` tris, `fs2_mara_lodm` `330` tris, `fs2_nephilim_lodm` `494` tris), dropped holey `fs2_mara_lod1`, kept full **`LOD0`** for player TPP and close-ups (`<= 2200`), lowered capital `LODM → LOD1` threshold from `7500` to **`5000`**.
- **Stability & Techdemo:** fixed `dt` death spiral (`AI 1×/frame`, `physics max 2 substeps`), `fs2_draw_pbeam_seg` (`128` steps, zero `divs.l`), full mission-state cleanup on techdemo enter/exit (`fire_held`, `fs2_pbeam_timer`, `fs2_hbeams`, `fs2_sky_cache_ok`, `a3d_flash_boost`), removed red particle dots (`color 191`), added `pt_ready` guard in `fs2_ptplayer.i`.

### Engineering Trade-offs & Lessons Learned
- **Single-sided backface culling stays OFF** because imported meshes are *non-manifold* (`30–335` edges shared by `> 2` triangles); BFS winding made errors worse.
- **Heavy per-triangle culling hurts visible objects:** redundant guard-bands and `6×` needle checks burned `~96` instructions per triangle before computing 2D area.
- **`.flat_span_y` disabled (`a3d_flat_dist = 32767`)** and `tst.l v2_uv_anim_u` replaced with `tst.w` (matching the historical `TIMEMACHINE.md` note on `JIT=8192`).
- **Hard carousel exit after a crash is not a RAM leak:** there is no `AllocMem` in the main loop; `sys_takeover` owns the hardware (`Forbid()`, `PORTS IRQ`, `COP1LC`), so an exception before `sys_restore` leaves Amiberry waiting on bare metal.
- **`fs-uae` vs `Amiberry`:** `fs-uae` ran the new build at `10–12 FPS` (old build `08–10 FPS`), while **Amiberry 8.6.1** hits full **`50 FPS` PAL**.

## [v2.0.8] — 2026-12-27 (`Y=384` HUD Console + 2D Icon, `50 Hz` Clock, Smooth TPP, Beams & Audio)

### Added
- **Clean `Y = 384` HUD console with 2D tactical icon (`fs2_hud.i`):**
  - removed the 3D mini-render from the left MFD (zero `zbuf_3d` / `draw_mesh_v2` in HUD), replaced with a fast `48×32 px` 2D silhouette icon (fighter / bomber / capital ship);
  - single 12-reg `movem.l` clear across `Y = 384..479` with double divider line `#146/#144`;
  - shorter nebula skybox (`y = 0..383`, `-20%`), shorter Z-buffer clear (`clear_zbuffer_hud`, `-122 880 B`/frame), and split C2P (`c2p_hud_split_to_aga`).
- **Unified 3D player gun model & smooth TPP (`solaris_tpp.i`, `fs2_weapons.i`):**
  - smooth FPP ↔ TPP camera fly-out/in (`tpp_cam_dist` `0 ↔ 1700`, height `420`, stern facing camera, clear crosshair);
  - `MX-50` missiles spawn ahead of the player ship nose (`fs2_cc_sx/y/z` in TPP, `fwd * 320`, `up * -60`);
  - **thin fighter lasers** (`a3d_beam_thin = 1`) vs **thick `4×4` `CAPITAL` beams**, screen-space beam clipping (`aura3d_beams.i`, no dotted lines), **`±96 px` auto-aim cone**, short hit flashes (`asr.w #3`, `life = 6`), and sparser missile smoke trails (every 8th frame).
- **Two-part laser SFX `sfx16_laser.bin` & audio balance (`fs2_audio.i`, `paula_mixer.i`):**
  - trigger press plays *piuuu*, holding sustains **continuous coil hum** (`fs2_play_laser_hum`, `+16000 B`, `f_coil = 111.83 Hz`);
  - `AUD3` voice/radio channel lowered `64` → **`32`** so comms never drown out lasers (`AUD2 = 64`).
- **Hardware `50 Hz` clock (`hw_vbl_cnt`) for `dt` (`fs2_world.i`, `fs2_audio.i`, `paula_mixer.i`):**
  - real `fs2_dt` (`1..5`) drives weapon cooldowns (`fs2_fire_cd`, `fs2_msl_cd`), `solaris_ai_step` + `solaris_physics_step` catch-up substeps, and laser SFX cooldowns.

### Fixed
- **In-game techdemo (`solaris_techdemo.i`):** full `Y = 384..479` banner strip (zero garbage), `clear_zbuffer_hud`, fighter dogfight lasers (`Slot 0 ↔ Slot 7`), and bomber torpedo (`Slot 4 → Slot 13`).
- **Performance (`engine/aura3d_raster.i`, `engine/aura3d_beams.i`, `engine/aura3d_particles.i`):** removed `mulu.w #640` (`(y << 7) + (y << 9)`), added lightweight `LOD1` for fighters/bombers (`50`/`47`/`54` verts).
- **Fixed `tpp_cam_dist` fallthrough (`solaris_tpp.i`):** added missing `bra.s .tpp_ret` before `.tpp_ret_clr:` and removed extra `add.w #128,d0`.
- `PL` (`76 206 B`) and `EN` (`76 180 B`) builds: **`0` errors, `0` warnings**.

---

## [v2.0.7] — 2026-12-26 (8 AGA Sprites `SPR0..7`, AI/Audio `AUD2` Fixes, Squadron Campaign & Watertight `LOD`s)

### Added
- **Watertight `LOD_MID` & `LOD1` via *Rossignac–Borrel Vertex Clustering*** (`tools/solaris_pof_exporter.py` + automated checks in `tools/qa_solaris_audit.py`): `fs2_fenris_lodm` (`286` verts, `850` tris, `open=9.7%`), `fs2_capital_lodm` (`321` verts, `850` tris, `open=9.8%`), `fs2_deimos_lodm` (`389` verts, `848` tris, `open=16.5%`), preserving the original `fs2_texbank.bin` and engine thrusters.
- **All 8 AGA Hardware Sprites (`SPR0`–`SPR7`, `50 Hz`, `BPLCON4=$00ff`)** (`engine/gfx_engine.i`):
  - `SPR0` crosshair, `SPR1` hit marker `X`, `SPR2` blinking `LOCK`, `SPR3`–`SPR6` off-screen arrows `← → ↑ ↓`, `SPR7` pulsing wave-2 `ALERT`, plus `spr_hud_timeout` watchdog.
- **Combat, AI & Visual Enhancements:**
  - **homing missiles** with 3D trails, `22` debris fragments, **`a3d_flash_boost`**, camera shake, laser aim-assist (`±24`), and **3-shot `CAPITAL` salvos** with thick yellow/white **`7 px` plasma (`48 DMG`)**;
  - **cinematic `~45°` fighter banking** (`roll LERP /8`), curved `EVADE`, heavier inertia (`asr.l #5`), arena leash (`±9500`, `Z: -3500..14500`) preventing `999 km` escapes, and balanced speeds (fighters **`14`**, `CAPITAL` **`2`**);
  - **squadron vs squadron campaign (`M0`–`M9`):** `M0`/`M1` pure dogfights, `M2`–`M9` max **`1` flagship per side** in the background (`MIN_DIST = 1981–2023`);
  - **large yellow off-screen arrow (`#25 = #FFFF00`)** at `48 px` from crosshair, larger **EMA-smoothed lead indicator** resetting on target switch;
  - **`Emu68` / `PiStorm32` / `AGAStorm` profile** (`releases/*_Emu68.uae`), updated THEA1200 controller docs and refreshed Wiki (`docs/wiki/`).

### Fixed
- **Critical AI & Camera Fix (`a3d_atan2_256`):** both call sites in `engine/aura3d_ai.i` and `engine/aura3d_math.i` passed `(d0, d1)` instead of **`(d1=dx, d3=dz)`**!
- **`AUD2` Weapon SFX Dropout (`engine/paula_mixer.i`):** removed the `p14_sfx_running` block that left `AUD2` looping on silence `p14_zero_b0` after the first shot.
- **Sprite DMA Kill Bug (`fs2_game/fs2_hud.i`):** removed per-frame `clr.l $dff140..$dff14c` and `move.w #$0020,$dff096`.
- **Model, Cockpit & Campaign Consistency (`M0`–`M28`):**
  - enemy capital ships (`team=1, type>=2`) always rendered as red-orange **`fs2_deimos` (bank `1`)** instead of blue `fs2_capital` (bank `0`), plus fixed `22` mismatched entries in `fs2_campaign_vp.i`;
  - two-way `fs2_ships ↔ a3d_ents` HP sync (no ghost ships), real faction labels in MFD (`SOJUSZNIK GTVA` / `BRAK WROGOW` / `QAHTADNAN DESTROYER`);
  - fixed **`T` key (`fs2_cycle_next_enemy`)**, `team == 1` validation, `vp_camp_titles` / `fs2_camp_vic_ptrs` clamps (`cmp #9`), `fs2_load_disk_mission` for `M1`–`M28`, removed dead `m29.pak`, removed periodic friendly damage in `fs2_mission_director`, wave-2 spawn ahead of player;
  - `(0, 0)` degenerate vertex & `> 180 px` needle filter in `draw_mesh_v2`;
  - `code_police.py`: **`0 critical errors, 0 warnings`**, `qa_solaris_audit.py`: **`0 errors, 0 warnings`**.

### Removed & Cleaned Up
- Removed `429` lines of dead `.init_m0..m5` code (`fs2_world.i`) and `155` lines of unused tables/strings (`fs2_story_data.i`).
- Deleted old GitHub Releases (`v2.0.5`, `v2.0.3`, `v2.0.2`), keeping **`v2.0.6` (`Latest`)** and historic **`v1.0.0`**.

---

## [v2.0.6] — 2026-12-26 (100% JIT-Clean `section code`, Turbo Rasterizer, Hardware FPS Counter & Balanced `LOD`)

### Changed & Optimized
- **100% JIT-clean `section code` (`WRITABLE labels in code section: 0 []`):** moved all remaining writable variables into `data_p`/`bss_p` (`c2p_end`, `vbl_tick`, `hw_vbl_cnt`, `draw_bpl1..8`, `disp_bpl1..8`, `cop_bpl1..8_ptr`, `cam_*`, `g_*`, `fs2_ai_tx/ty/tz`, `fs2_campaign_mission`, `hud_*`, `sky_current_theme`, `ptrail_*`, `zfog_*`, `vec_ipc_active_ptr`).
- **True hardware FPS counter (`hw_vbl_cnt`, `50 Hz INTB_VERTB`)** in `engine/gfx_engine.i` and `fs2_game/solaris_techdemo.i` (`cnt * 50 / elapsed_hw_vbl`).
- **Rasterizer & 3D Pipeline:**
  - `flat-shaded textured` + `4× unroll` (`A3D_FLAT_PX`) in `draw_uv_gouraud_z_tri` (`engine/aura3d_envmap.i`).
  - `scan_gouraud_edge` without `mulu.w #40` or in-loop clipping; steps kept in registers `d0/a0/a1/a2`.
  - `draw_mesh_v2` without `3× mulu.w #6` per triangle (`engine/aura3d_mesh.i`) plus removed `mulu.w #40/#640` and `divs.w #3`.
  - `12-reg movem.l` in `clear_chunky` and `clear_zbuffer_v2` (`engine/fast_clear.i`).
  - `fs2_dup4_lut` in `fs2_render_space_skybox` (`fs2_game/fs2_world.i`).
- **Balanced `LOD`:** full **`LOD0`** (`4027`/`3633`/`2804` tris) kept in intro & prologue; **`LOD_MID` (`1,100` tris)** in combat & techdemo (`rz = 2200..7499`); **`LOD1` (`220` tris)** from `rz >= 7500`.
- **THEA1200 `1.0.5` `.cfg`:** `cpu_model=68020` (zero FPU/040), `cachesize=16384`, `force_jit=true`, `comp_trustbyte=indirect`, `chip=4`, `fast=8`, `z3=16`, bypassed `manhattan`, `use_gui=no`.
- **Measured performance (`640×480`, 256 colors, `50 Hz`):** PC **`25–50 FPS`**, physical THEA1200 **`2–5 FPS`** in full battle (with `LOD_MID`), up to **`12 FPS`** with fighters only.

---

## [v2.0.5] — 2026-12-26 (Aura3D v2.0.5 Engine, 14-Ship AI vs AI Battle, Real Solaris Audio)

### Added
- **Migration to modular `Aura3D v2.0.5` core** (`TM-090 → TM-100`):
  - `solaris_obj.i` → thin adapter over `engine/aura3d_scene.i` (`a3d_ents`; `fs2_bss` dropped from `918 B` to **`50 B`**).
  - `solaris_physics.i` → `jmp a3d_phys_step` (`0%` camera coupling, 3-sphere `CAPITAL` collisions across `X/Y/Z`).
  - `solaris_ai.i` → thin adapter over `engine/aura3d_ai.i` + narrow nose cone **`~±38°`** + **3D Line of Sight** check against capital ships.
  - `solaris_events.i` → lightweight `#Events` and message interpreter for missions `M0..M9`.
  - `engine/aura3d_clip.i` — Sutherland–Hodgman triangle clipping at `A3D_Z_NEAR = 220`.
- **Weapons & Effects:**
  - Full **`3×3`** matrix rotation for `fs2_ship_guns` hardpoints (`fs2_weapons.i`).
  - Normalized constant AI projectile speed (`~38` units/frame) and blocking against friendly capital ships.
  - **3 distinct weapon silhouettes:** slim **laser** (fighters), heavy **`5×5` plasma orb** (capital ships), and **missile/torpedo** with fiery trail (bombers).
  - **Screen-space culling** for lasers and beams outside the viewport (`16..623 × 12..468`) — zero edge clamping artifacts.
- **Aura3D Showcase (`key 4` or autostart after `10 s`):**
  - 14 live ships arranged in **2 clean squadrons** flying above the capital line (*Artemis*, *Commonwealth*, *Qahtadnan*).
  - **3 smooth director camera shots (`6.0 s` each):** flyby along *Artemis* → `a3d_cam_follow_entity` tracking a *Viper* → wide panorama above *Qahtadnan*.
  - Pulsing `64`-step capital energy beam (`engine/aura3d_beams.i`).
- **Dual-Bus Paula Audio:**
  - All **12** `sfx16_*.bin` assets replaced with original recordings from `packs/slrs-audio/`.
  - `16 kHz` pilot voiceovers (up to `4.01 s`, EQ `+4 dB @ 2.8 kHz`, `4:1` compressor), **music auto-ducking** (`18 → 10`), and a **2-voice additive SFX mixer** with `[-127..+127]` saturation on `AUD2`.
  - `rom_p` memory footprint reduced from `1,067,048 B` to **`617,610 B` (`-449 KB`)**.
- **QA & Wiki:** `tools/code_police.py`, `tools/qa_solaris_audit.py` (**0 errors, 0 warnings**), Wiki **119 modules / 1,031 procedures**.

### Fixed
- Eliminated double Paula mixer ticks (`p14_last_vbl`), added a 2-raster-line `VHPOSR` delay before `AUD2/AUD3` DMA restart, fixed the `asr.l #5 → #8` AI gunpoint scaling bug, and added missing `d0=-dx, d1=dz` before `a3d_atan2_256` in `solaris_ai.i`.
- `aura3d_camera_lookat` maintains a level horizon (`Ry = 0`) and updates `cam_yaw`/`cam_pitch` for the 360° nebula skybox.

---

## [v2.0.4] — 2026-12-25 (Bare-Metal AGA 640×480, Paula Chip RAM Audio, 32-bit Kalms C2P & THEA1200 .HDF/.CFG)

### Added
- **Full Bare-Metal AGA `640×480` (`engine/gfx_engine.i`):** custom `bm_copper` copperlist (256 colors, 24-bit palette across 8 `BPLCON3` banks, `0× LoadRGB32`), double buffering in `chip_gfx,bss_c` (`bm_bpl0`/`bm_bpl1`), `LOF` field switching in `vbl_music_server`, first-frame start on `bm_bpl0`, `DIWSTOP=$1cc1` (exact `480` lines), and hardware `VPOSR` `wait_vbl` (no `Intuition`/`WaitTOF()`).
- **Optimized THEA1200 Configs (`releases/*.cfg`, `releases/*.uae`):** native Manhattan format (`force_jit=true`, `cachesize=8192`, `immediate_blits=true`, `fast_copper=true`, `gfx_linemode=double`), fixed `hardfile2=` RDB `.hdf` boot (`DOS\1`), and `Turbo040.uae` (`68040 JIT`).
- **Time Machine Log (`docs/TIMEMACHINE.md`):** entries **TM-001**–**TM-021** with CRC32 hashes, `SERIAL:` profiling, and `spectacle` screenshot verification.

### Fixed
- **Paula Audio Chip RAM Fix (`engine/paula_hal.i`, `fs2_game/fs2_assets.i`, `engine/sys_amiga/main.s`):** restored `section chip_mod,data_c` (`MEMF_CHIP`), enlarged `P14_MUS_BLK` from `8192` to **`32,768` B (`1.16 s`)**, extended DMA start wait to `4` raster lines, and raised `fs2_disk_mus_buf` from `1.25 MB` to `1.60 MB` (`data/mus_*.adp` = `signed 8-bit PCM` @ `28,150 Hz`).
- **32-bit Mikael Kalms C2P (`engine/c2p_chunky.i`):** rewritten to single-pass `c2p1x1_8_c5` (zero lookup tables/multiplies, `1000/1000` bit-exact, `-708 B` code, **`1288 ms` → `183 ms` = `7.0×` faster** on `Turbo 68040 JIT`).
- **Skybox & Rasterizer Optimization (`fs2_game/fs2_world.i`, `engine/aura3d_raster.i`):** `240` computed nebula rows with `move.l d3,640(a1)`, removed redundant `and.w #$ff,d0` and `moveq #0,d6`. Total frame time: `2556 ms` (`0.39 FPS`) → `766 ms` (`1.31 FPS`) = **`3.3×` faster**.
- **Bare-Metal Palettes & Input (`fs2_game/fs2_input.i`, `fs2_game/fs2_prologue.i`, `engine/thea1200_hw.i`, `fs2_game/fs2_intro.i`):** latched `kbd_latched_raw`/`lmb_latched` polled safely in `wait_vbl` (outside Level 3 IRQ), plus `aga_apply_24bit_fade` and `vec_play_intro` switched to direct `load_aga_256_palette`.

---

## [2026-12-15] — Modular Engine & Toolchain Architecture (THEA1200 / A1200 AGA)

- **Engine (`engine/` — 16 modules):** split the 3D pipeline into `aura3d_math.i`, `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i`, and `aura3d_particles.i`, and audio into `paula_hal.i` and `paula_mixer.i` (non-IRQ `28 kHz` DMA with `INTREQR` sync).
- **New 3D Features:** directional sun lighting, 128 Z-tested 3D stars/dust, hierarchical 3D sub-objects (`draw_subobject_v2` — rotating turrets and radar dishes), and 3D spark particles on hits and explosions.
- **Gameplay & UI:** unified 6DoF control axes, added 4-quadrant MFD shields, restored full Tech Demo HUD, and moved cutscenes into `fs2_game/fs2_intro.i`.
- **Editor (`tools/workbench/`):** split *Solaris 3D & Texture Workbench* into 4 modules (`wb_io.py`, `wb_importers.py`, `wb_subobjects.py`, `wb_server.py`) with 3D turret and radar generators.

---

## [v2.0.3] — 2026-12-14 (Universal FS2 Open Engine + Solaris 3D Workbench)

### Added
- **Browser-Based 3D & Texture Editor (`tools/solaris_workbench.py` / `start_workbench.sh`):** live 256-color AGA UV rasterizer, canopy (`Bank 2`) & hull painting with mirror symmetry `X ↔ -X`, `PILOT (EYE)` & `GPNT` gunpoint markers, 3D auto-lighting, hole patching, mesh smoothing, and live engine cone placement (`Bank 3`).
- **Universal Mod Pipeline (`tools/fs2_mod_builder.py` + `MODDING.md`):** automated extraction of `ai.tbl` parameters (`tools/fs2_ai_extract.py`), `.pof` meshes with `FUEL` thrusters & gunpoints (`tools/solaris_pof_exporter.py`), `.ogg` audio conversion to 14-bit Paula (`tools/solaris_audio_import.py`), and `.fs2` / `.fc2` mission parsing.
- **Full PL/EN Localization & *Solaris* Audio:** Polish VN briefings, mission objectives, and radio chatter preserving proper names, plus original weapon SFX (`cwlaser`, `maxim`), music tracks, and pilot voiceovers.

### Fixed
- **Player Laser Hardpoints (`fs2_math_fso.i`):** fixed wingtip cannon vectors so *Subach HL-7* bolts fire cleanly from the lower-left and lower-right wings toward the crosshair.
- **3D AI Combat & Disk Mission Loader (`fs2_world.i`, `freespace2.s`):** separated faction laser colors (cyan vs crimson), added squadron formation spread, fixed disk mission packet offset (`data/m00.pak .. m28.pak`), and checked `player_hull` before triggering ejection.

### Gallery v2.0.3 — New Scenes & Solaris 3D Workbench

| *Viper Defender* Hangar | Briefing Room | 3D Combat & *Subach HL-7* Lasers | Solaris 3D & Texture Workbench |
| :---: | :---: | :---: | :---: |
| ![Hangar](docs/v203_shot1.png) | ![Briefing](docs/v203_shot2.png) | ![3D Combat](docs/v203_shot3.png) | ![Workbench](docs/v203_workbench.png) |

---

## [v2.0.2] — 2026-12-13 (Improvements & Fixes — Solaris Edition)

- **3D Model & Texture Conversion (`.pof` / `.dds` → AGA):** refined `tools/fs2_tex_conv.py` pipeline with `128×128` UV textures and authentic *Solaris* fleet geometry (*Viper Defender*, *FNS Artemis*, *Sinarus*, *Qahtadnan Raider*).
- **3D Engine Exhaust Cones & Combat Beams:** added 3D thruster exhaust cones, continuous 3D laser beams with lead target prediction, and opaque MFD panel backgrounds.
- **HUD Panel Optimization:** unrolled 16-byte MFD background fills and aligned target, radar, and shield panel frames.

---

## [v2.0.1] — 2026-12-13 (Solaris 6DoF & Pure M68k 3D Math Update)

| <img src="docs/v201_shot1.png" width="210"> | <img src="docs/v201_shot2.png" width="210"> | <img src="docs/v201_shot3.png" width="210"> | <img src="docs/v201_shot4.png" width="210"> |
|:---:|:---:|:---:|:---:|
| **1. 3D Flyby — *FNS Artemis*** | **2. 3D Hangar — *Viper Defender*** | **3. VN Briefing — *Task Force 55*** | **4. 360° Combat & 3D MFD** |

- **Unified Matrix Pipeline `vm_angles_2_matrix` + `g3_start_instance_matrix` (`engine/aura3d_v2.i`):** ported the *FreeSpace 2 Open* instance matrix math to pure M68k assembly (`M_inst = M_cam · M_obj` computed once per ship), fixed `recip_table_32` range handling (`Z >= 512` routed to 32-bit hardware `divs.l`), and added full `X/Y` screen guard-band culling.
- **6DoF Inertial Flight Physics & Ship-to-Ship Sphere Collision (`fs2_game/fs2_flight.i`, `fs2_game/fs2_world.i`):** added momentum-based velocity (`ship_vx/vy/vz`) with natural turn drift, elastic spherical hull bounce on proximity collision, and eliminated post-briefing trigger autofire latch.
- **Authentic *Solaris* Ships, Hull Textures & 29 Missions (`fs2_game/fs2_models.i`, `fs2_game/fs2_texbank.bin`, `data/m00.pak`..`m28.pak`):** imported 6 original `.pof` meshes from *Solaris* (`cwfighter`, `hunter`, `bomber3`, `cwfrigate`, `cwcarrier` flagship *FNS Artemis*, `corvette2`) with sub-object edge filtering, multi-panel armor plating textures, clear faction color separation, and all 29 campaign missions.
- **Redesigned *Solaris* VN Briefing, `F2` Chase Cam & MFD Target Monitor (`fs2_game/fs2_prologue.i`, `fs2_game/fs2_hud.i`):** rebuilt the Fleet Communique briefing screen (*Cavill / Ramly*, `#Goals`, weapon loadout), added 3D third-person chase camera on **`F2`**, and added a rotating 3D target wireframe monitor in the lower-left MFD.

---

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
