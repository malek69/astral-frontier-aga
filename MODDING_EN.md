[Polski](MODDING.md) | **English** | [README (PL)](README.md) | [README (EN)](README_EN.md)

# Modding Guide & OpenSpace AGA Engine Architecture

**OpenSpace AGA** is a universal bare-metal Motorola M68k (`vasmm68k_mot`) 3D engine designed to port campaigns and total conversions from **FreeSpace 2 Open** to Commodore Amiga 1200 (030/060) and **THEA1200**.

## 1. Quick Start — Importing Any Mod

```bash
python3 tools/fetch_open_pack.py solaris              # fetches mod assets from repository
python3 tools/fs2_mod_builder.py --profile thea1200   # converts AI, meshes, audio, missions & builds PL/EN
./run_fs2.sh                                          # launches the compiled game in FS-UAE
```

`tools/fs2_mod_builder.py` flags:
* `--skip-models` — keeps manual mesh, canopy, and thruster edits saved in `fs2_game/fs2_models.i`.
* `--skip-audio` — skips `.ogg` re-encoding via `ffmpeg`.
* `--profile a1200` — builds for classic Amiga 1200 hardware.

## 2. Browser 3D & Texture Workbench (`tools/solaris_workbench.py`)

Launch via `./start_workbench.sh` (or the desktop shortcut):
* Live 256-color AGA 3D viewport with camera presets (`[1]–[5]`, `[F]`, `[R]`).
* Hull and canopy (`Bank 2`) UV painting with `X <-> -X` mirror symmetry and eyedropper (`Alt + click`).
* Visual overlays for `PILOT (EYE)` cockpit viewpoint and `GPNT` weapon hardpoints from `.pof` files.
* 3D auto-lighting, mesh hole patching, Laplacian smoothing, and live thruster cone editing (`Bank 3`).
* Direct `.pof` and texture import from `packs/` and `assets_raw/`.

## 3. Engine & Toolchain Architecture

* `engine/aura3d_v2.i` — `640×480` 256-color UV 3D rasterizer (`128×128` textures, 16-bit Z-Buffer).
* `engine/c2p_160x128.i` — 8-bitplane Chunky-to-Planar converter tuned for AGA / THEA1200.
* `engine/paula14.i` — 14-bit Paula audio mixer on Audio IRQ (SFX + streamed disk music).
* `fs2_game/fs2_prologue.i` — intro flyby, 3D hangar, VN briefings, and `data/pilot.sav` persistence.
* `fs2_game/fs2_world.i` — 3D squadron combat, AI, homing missiles, MFD, and `data/mXX.pak` streaming.
* `tools/fs2_mod_builder.py` — master build pipeline orchestrating full mod conversion.
* `tools/fs2_ai_extract.py` — parses `ai.tbl` and `ai_profiles.tbl` into 68k engine constants.
* `tools/solaris_pof_exporter.py` + `tools/pof_reader.py` — `.pof` mesh converter extracting `FUEL`, `GPNT`, and `EYE`.
* `tools/export_solaris_disk.py` + `tools/fs2_mission_parser.py` — `.fs2` / `.fc2` campaign exporter with PL/EN localization.
* `tools/solaris_audio_import.py` — converts weapon SFX, pilot voiceovers, and `.ogg` music to Paula format.
* `tools/build_fs2.py` — M68k assembler driver and `.zip` / `.lha` release packager.
