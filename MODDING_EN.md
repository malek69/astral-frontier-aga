[Polski](MODDING.md) | **English** | [README (EN)](README_EN.md) | [Roadmap (EN)](ROADMAP_EN.md) | [Wiki](docs/wiki/Home.md)

# Modding Guide & Engine Architecture (v2.0.5)

**Astral Frontier: Solaris AGA** runs on the modular **[Aura3D AGA Engine v2.0.5](https://github.com/malek69/aura3d-aga-engine)** written in pure Motorola M68k assembly (`vasmm68k_mot`), porting **FreeSpace 2 Open** campaigns and mods to Amiga 1200 (040/060) and **THEA1200**.

> **Note:** **WHDLoad `.lha` packaging is currently paused** — the active release targets are bootable **`.hdf` + `.cfg`** images for THEA1200 and **`_FSUAE.zip`** archives for emulators.

## 1. Quick Start — Importing & Building a Mod

```bash
python3 tools/fetch_open_pack.py solaris              # fetch mod assets into packs/
python3 tools/fs2_mod_builder.py --profile thea1200   # convert AI, meshes, audio, missions & build PL/EN
python3 tools/code_police.py                          # static M68k code check
python3 tools/qa_solaris_audit.py                     # QA audit (0 errors / 0 warnings)
python3 tools/gen_wiki.py                             # regenerate docs/wiki/
```

`tools/fs2_mod_builder.py` flags:
- `--skip-models` — keeps manual mesh, canopy, and thruster edits in `fs2_game/fs2_models.i`.
- `--skip-audio` — skips `.ogg` re-encoding via `ffmpeg`.
- `--profile a1200` — builds for classic Amiga 1200 hardware.

## 2. Browser 3D & Texture Workbench (`tools/solaris_workbench.py` + `tools/workbench/`)

Launch via `./start_workbench.sh`. The editor is split into 4 modules under `tools/workbench/`: `wb_io.py`, `wb_importers.py`, `wb_subobjects.py`, `wb_server.py`.
- 256-color AGA 3D viewport with camera presets (`[1]–[5]`, `[F]`, `[R]`).
- Hull and canopy (`Bank 2`) UV painting with `X ↔ -X` mirror symmetry and eyedropper (`Alt + click`).
- Overlays for `PILOT (EYE)` cockpit viewpoint and `GPNT` gun hardpoints from `.pof` files.
- 3D turret and radar generator (`wb_subobjects.py`), auto-lighting, hole patching, and thruster cones (`Bank 3`).

## 3. Current Source Architecture (`v2.0.5`)

### Engine `engine/` (`46` `.i` modules)
- `engine/aura3d_v2.i` — main 3D integration header (`640×480`, 256 colors, 16-bit Z-Buffer `614,400 B`).
- `engine/aura3d_scene.i`, `aura3d_physics.i`, `aura3d_ai.i` — 16-entity scene, `X/Y/Z` physics (3-sphere `CAPITAL` collision), and generic AI (0% camera coupling).
- `engine/aura3d_camera.i`, `aura3d_math.i`, `aura3d_clip.i`, `aura3d_beams.i` — level-horizon `LookAt` camera (`Ry=0`), `3×3` matrices, Sutherland–Hodgman clipping (`Z_NEAR=220`), screen-space culled 3D beams.
- `engine/aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_particles.i`, `aura3d_envmap.i` — UV rasterizer, directional sun lighting, 3D particles, and `LOD1`.
- `engine/gfx_engine.i` & `engine/copper_sky.i` — bare-metal AGA `640×480`, `bm_copper` copperlist, 8 `BPLCON3` banks.
- `engine/c2p_chunky.i` & `engine/fast_clear.i` — single-pass 32-bit Mikael Kalms C2P (`c2p1x1_8_c5`) and fast buffer clears.
- `engine/paula_hal.i` & `engine/paula_mixer.i` — non-IRQ DMA `AUD0–AUD3` (`28,150 Hz` music, 2-voice additive SFX mixer, `16 kHz` voiceovers with auto-ducking).

### Game `fs2_game/` (`34` `.i` modules)
- `solaris_obj.i`, `solaris_physics.i`, `solaris_ai.i` — thin adapters over `engine/aura3d_*`.
- `fs2_weapons.i` — full `3×3` gunpoint rotation, `fso_fvi_ray_sphere`, 3 weapon silhouettes (laser, plasma, missile).
- `solaris_events.i` — `#Events` interpreter for missions `M0..M9`.
- `solaris_tpp.i` — external `F2` chase camera.
- `solaris_techdemo.i` — 14-ship AI vs AI battle with 3 director shots.
- `fs2_prologue.i`, `fs2_world.i`, `fs2_hud.i`, `fs2_flight.i`, `fs2_title.i` — hangar, VN briefings, 6DoF flight, HUD/MFD, title screen.

### Toolchain `tools/`
- `tools/fs2_mod_builder.py` — master mod conversion pipeline.
- `tools/fs2_ai_extract.py` — parses `ai.tbl` and `ai_profiles.tbl` into 68k constants.
- `tools/solaris_pof_exporter.py` + `tools/pof_reader.py` — `.pof` mesh converter (`FUEL`, `GPNT`, `EYE`).
- `tools/export_solaris_disk.py` + `tools/fs2_mission_parser.py` — `.fs2` / `.fc2` mission exporter (PL/EN).
- `tools/solaris_audio_import.py` — converts SFX, `16 kHz` voiceovers, and `.ogg` music to Paula format.
- `tools/build_fs2.py` — M68k assembler & `.hdf` / `_FSUAE.zip` builder (`.lha` packaging paused).
- `tools/code_police.py`, `tools/qa_solaris_audit.py`, `tools/gen_wiki.py` — static checks, QA audit, and Wiki generator.
