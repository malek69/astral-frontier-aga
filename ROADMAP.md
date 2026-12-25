# ROADMAP: Astral Frontier: Solaris AGA (THEA1200 Bare-Metal)

## Architektura Docelowa (XXI Wiek / THEA1200)
- **Platforma:** THEA1200 (replika AGA M68020 + 8 MB Fast RAM), uruchomienie bezpośrednio z dysku `.hdf` / `.zip`.
- **Model wykonania:** Start AmigaDOS (`LoadSeg`) -> wczytanie zasobów -> `sys_takeover` -> pełny **Bare-Metal 68020 + AGA + Paula** (WHDLoad `.lha` wycofany z aktywnej ścieżki do czasu ukończenia gry).

## Etapy Przebudowy (Moduł po Module)
- [x] **Etap 1 — Fundament Bare-Metal (`freespace2.s`, `gfx_engine.i`, `copper_sky.i`):** własna copperlista `bm_copper` `640×480` AGA 256 kolorów (24-bit `BPLCON3`, `0× LoadRGB32`, `DIWSTOP=$1cc1`, `LOF` w VBL, boot RDB `.hdf`).
- [x] **Etap 2 — Podsystem Audio Paula (`paula_hal.i`, `paula_mixer.i`):** `signed 8-bit PCM` @ `28 150 Hz`, podwójny bufor `32 768` B w `chip_mod,data_c` (`MEMF_CHIP`), bufor dyskowy `1.60 MB`.
- [x] **Etap 3 — Konwersja C2P i Bufory (`c2p_chunky.i`, `fast_clear.i`):** 1-przebiegowy 32-bitowy C2P Miki Kalmsa (`c2p1x1_8_c5`, `7.0×` szybciej) i `clear_zbuffer_v2` (`3 ms` na `Turbo 68040 JIT`).
- [ ] **Etap 4 — Silnik 3D i Rasteryzator (`aura3d_mesh.i`, `aura3d_raster.i`, `vector_engine_unified.i`):** dalsza optymalizacja pętli skanlinii (`438 ms`), Z-bufora i backface cullingu.
- [ ] **Etap 5 — Rozgrywka 6DoF i Misje (`fs2_flight.i`, `fs2_world.i`, `fs2_hud.i`, `fs2_ai.i`):** pełne przejście kampanii, dopracowanie sterowania (zatrzaski LMB/kbd już w `wait_vbl`), AI i HUD.
