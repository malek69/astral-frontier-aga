**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)

---

# Architektura Silnika

1. **Tryb AmigaOS 3.1 (`*_FSUAE.zip`):** `sys_takeover` -> ekran AGA `640x480x8` (`$00039024`, `LoadRGB32`, `ChangeScreenBuffer`) -> `sys_restore`.
2. **Tryb WHDLoad (`*.lha`, `engine/whdload_slave.s`):** oficjalny `SLAVE_HEADER` (`whdload.i`) z `ExpMem = $00780000` (7.5 MB THEA1200) oraz `KickEmu 3.1` (`40068.A1200`) / warstwą HAL.
3. **Potok klatki (`mainloop`):** `wait_vbl` -> `input_update_controls` -> `fs2_flight_update_360` -> `fs2_render_space_skybox` -> `fs2_update_and_draw_world` -> `fs2_draw_cockpit_hud` -> `fs2_audio_tick` -> `c2p` -> `hud_fps_tick`.
