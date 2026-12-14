# OpenSpace AGA Engine — Modding Guide (FS2 Open -> Amiga AGA)

The **OpenSpace AGA** engine (`engine/` + `fs2_game/`) is a universal bare-metal Motorola 68k platform designed to convert and run **FreeSpace 2 Open** total conversions on Commodore Amiga 1200 (030/060) and **THEA1200**.

## 1. Repository Layout
* `engine/` — 16-bit Z-buffered UV rasterizer (`aura3d_v2.i`), 8-bitplane Chunky-to-Planar converter (`c2p_160x128.i`), and 14-bit Paula audio mixer (`paula14.i`).
* `fs2_game/` — flight physics, 3D AI, HUD/MFD, VN briefings, and streamed disk campaign packets (`data/m00.pak` .. `m28.pak`, `data/mus_*.adp`).
* `packs/` — drop folder for source FS2 Open mod assets (`data/models/*.pof`, `data/tables/*.tbl`, `data/missions/*.fs2`, `data/music/*.ogg`, `data/sounds/*.ogg`, `data/voice/*.ogg`).
* `tools/` — automated conversion pipeline and browser-based 3D workbench.

## 2. Automated Mod Compilation (`tools/fs2_mod_builder.py`)
Build a complete campaign release (PL + EN, `.zip` and `.lha` archives) from `packs/`:
```bash
python3 tools/fs2_mod_builder.py --profile thea1200
```
Flags:
* `--skip-models` — keep manual 3D mesh, canopy, and thruster edits saved in `fs2_game/fs2_models.i`.
* `--skip-audio` — skip `.ogg` re-encoding via `ffmpeg`.
* `--profile a1200` — target classic Amiga 1200 hardware.

## 3. Browser 3D & Texture Workbench (`tools/solaris_workbench.py`)
Launch via `./start_workbench.sh` (or the desktop shortcut):
```bash
python3 tools/solaris_workbench.py
```
Features a live 256-color AGA UV rasterizer, mirror-symmetry painting (`X <-> -X`), `PILOT (EYE)` and `GPNT` gunpoint overlays, 3D auto-lighting, mesh hole patching, Laplacian smoothing, live engine cone placement (`Bank 3`), and direct `.pof` import from `packs/`.
