# Roadmap & Honest Engine Status — OpenSpace AGA

## 1. Verified and working in practice (`[x]`)
- [x] **Native 3D Rasterizer `640×480` AGA (256 colors)** with 16-bit Z-Buffer (`614 KB`) and Chunky-to-Planar converter (`engine/aura3d_v2.i`).
- [x] **6 *Solaris* 3D fleet models** (GTVA & Shivan/Qahtadnan) with `128×128` UV texture mapping (`fs2_models.i`, `fs2_texbank.bin`).
- [x] **Dynamic 3D directional sunlight shading & nebula distance falloff** (`engine/aura3d_v2.i`).
- [x] **Player Subach HL-7 lasers & MX-50 homing missiles** with ray-sphere hit detection (`fso_fvi_ray_sphere`), hull sparks, and kill counter (`fs2_world.i`).
- [x] **Capital Ship Beam Cannons** firing across 3D space between capital ships (`fs2_world.i`).
- [x] **28,000 Hz Paula audio mixer** (`paula14_dsp.i`) with weapon SFX, explosions, and disk-streamed `.adp` music.
- [x] **Interactive Mainhall Hangar** with 29 campaign missions (`data/m00.pak .. m28.pak`), Test Arena (`m29.pak`), and **Solaris 3D Workbench** (`./start_workbench.sh`).

## 2. Work in progress / requires rework (`[?]`)
- [?] **Dogfighting AI & 3D spatial maneuvers (`fs2_update_shivan_ai`):** AI ships still orbit around a central point instead of flying wide banking arcs with full `Forward/Up/Right` orientation.
- [?] **AI & wingman laser bolt flight paths (`fs2_update_and_draw_bolts`):** stray wingman/enemy laser beams still occasionally anchor to the center crosshair `(320, 240)` during perspective projection.
- [?] **6DoF flight physics & `F2` chase camera (`fs2_flight.i`):** spatial rotation responsiveness and full rear-chase camera offset behind the fighter need rework.
- [?] **Clean geometry for disk-streamed `.msh` models (`data/shp_6.msh`):** automatic `.pof` parser needs better polygon stitching for large orbital stations.
- [?] **Onboard computer *Betty* voice warnings (`28 kHz`) & mission events (`#Events`):** wired in assembly code, awaiting live audio and mission testing.
