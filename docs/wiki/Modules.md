**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Przegląd Modułów Kodu (119)

| Plik | Linie | Rola w projekcie |
|---|---:|---|
| `engine/aura3d_ai.i` | 364 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_beams.i` | 312 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_camera.i` | 85 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_clip.i` | 262 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_envmap.i` | 1174 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_math.i` | 547 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_mesh.i` | 464 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_particles.i` | 238 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_physics.i` | 271 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_raster.i` | 352 | Superskalarny rasteryzer skanlinii UV + 16-bit Z-Buffer (pre-shifted 68020) |
| `engine/aura3d_scene.i` | 157 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/aura3d_v2.i` | 14 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/c2p_chunky.i` | 163 | 32-bitowy C2P M68020 (32 piksele -> 8x move.l do bitplanow AGA) |
| `engine/cinematic_fx.i` | 240 | Czcionki ekranowe 5x5 / 5x7, ramki dialogowe VN i przejścia |
| `engine/copper_sky.i` | 235 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/cutscene_export.i` | 17906 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/demo_gfx.i` | 178 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/disk_loader.i` | 64 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/engine3d_core.i` | 481 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/engine_ipc.i` | 89 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/eon_poly_player.i` | 233 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/exec/execbase.i` | 0 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/exec/types.i` | 68 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/fast_clear.i` | 81 | 14-rejestrowe czyszczenie buforow chunky_buf i zbuf_3d (56 B/instr movem.l) |
| `engine/flight_ctrl.i` | 84 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/gfx_engine.i` | 685 | Bare-metal HAL AGA `640×480` PAL HIRES LACE (`BEAMCON0=$0020`, `bm_copper`, 256 kol. `BPLCON3`, atomowy `wait_vbl`) |
| `engine/graphics/modeid.i` | 0 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/ground_grid.i` | 280 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/hp_meshes.i` | 1088 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/hud_fps.i` | 583 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/input_ctrl.i` | 282 | Odczyt klawiatury, myszy i joysticka (Port 1 / Port 2) |
| `engine/lens_flare.i` | 255 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/libraries/dos.i` | 0 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/mirror_reflect.i` | 292 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/narrator_fx.i` | 296 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/particle_trail.i` | 253 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/paula14_dsp.i` | 5 | Modularny podsystem audio Paula 28 kHz (HAL + mikser) |
| `engine/paula_hal.i` | 85 | Warstwa sprzętowa HAL układu audio Paula (DMA Chip RAM, 32 KB półbufor) |
| `engine/paula_mixer.i` | 246 | Programowy mikser `14-bit` Paula `28 150 Hz` (`AUD0+3` L / `AUD1+2` P, muzyka + 2× SFX `16-bit` + Betty `16 kHz → 28 150 Hz`) |
| `engine/planar_shadow.i` | 515 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/pt_player.i` | 220 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/realtime_3d.i` | 120 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/scene_player.i` | 78 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sincos_tab.i` | 22 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/demo_scenes.i` | 389 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/demo_v2_scene.i` | 821 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/imported_mesh.i` | 885 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/main.s` | 191 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/morph_target.i` | 507 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/net_obj_mesh.i` | 1992 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/shuttle_mesh.i` | 1150 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/sys_amiga/torus_mesh.i` | 2026 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/terrain_3d.i` | 348 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/thea1200_hw.i` | 264 | Obsługa peryferiów i kursora myszy dla THEA1200 |
| `engine/utility/tagitem.i` | 24 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/vec3d_engine.i` | 176 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/vec_cutscene_module.i` | 170 | Moduł pomocniczy lub narzędzie konwersji danych |
| `engine/vector_engine_unified.i` | 1041 | Zunifikowany silnik 3D: transformacje macierzowe, rzutowanie, kokpit i siatki |
| `engine/voxel_space.i` | 475 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/freespace2.s` | 246 | Główny punkt wejścia gry, sekwencja startowa i pętla główna (mainloop) |
| `fs2_game/fs2_ai.i` | 541 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_assets.i` | 99 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_audio.i` | 178 | Wywołania muzyki i efektów dźwiękowych (lasery, eksplozje, komunikaty) |
| `fs2_game/fs2_boot.i` | 308 | Wczytywanie z dysku zapisu gry, ekranów prologu, misji (.pak) i siatek (.msh) |
| `fs2_game/fs2_campaign_vp.i` | 218 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_cockpit_3d.i` | 1310 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_cockpit_mesh.i` | 1310 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_defs.i` | 44 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_flight.i` | 715 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_fx_beams.i` | 376 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_gouraud.i` | 5 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_hp_models.i` | 807 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_hud.i` | 1327 | Kokpit myśliwca: celownik, radar 3D, wskaźniki tarcz, kadłuba i energii |
| `fs2_game/fs2_input.i` | 79 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_intro.i` | 2745 | Animacja wektorowa 3D statków w intro oraz efekt skoku nadprzestrzennego |
| `fs2_game/fs2_math_fso.i` | 459 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_mission_data.i` | 7 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_models.i` | 25133 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_prologue.i` | 1256 | Intro 3D z przelotem nad krążownikiem FNS Artemis oraz plansze fabularne VN |
| `fs2_game/fs2_ptplayer.i` | 217 | Pomocniczy odtwarzacz modułów ProTracker dla przerywników |
| `fs2_game/fs2_rules.i` | 172 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_sintab10.i` | 83 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_story_data.i` | 21 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_tables.i` | 34 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_texgen.i` | 16 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/fs2_title.i` | 151 | Ekran tytułowy gry z polem gwiazd i obsługą rozpoczęcia misji |
| `fs2_game/fs2_weapons.i` | 1193 | Obsługa dział Subach HL oraz rakiet samonaprowadzających MX-50 |
| `fs2_game/fs2_world.i` | 1453 | Obiekty w przestrzeni 3D, AI eskadry, fizyka lotu 6DoF i kolizje |
| `fs2_game/solaris_ai.i` | 210 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/solaris_events.i` | 47 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/solaris_obj.i` | 177 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/solaris_physics.i` | 9 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/solaris_techdemo.i` | 645 | Moduł pomocniczy lub narzędzie konwersji danych |
| `fs2_game/solaris_tpp.i` | 215 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/build_fs2.py` | 275 | Skrypt budujący binarkę M68k oraz paczki .hdf, .zip i .lha (PL/EN) |
| `tools/code_cop.py` | 60 | Audytor jakości kodu asemblera (wyrównanie adresów i sekcji) |
| `tools/code_police.py` | 172 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/export_solaris_disk.py` | 235 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/fetch_open_pack.py` | 75 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/fs2_ai_extract.py` | 82 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/fs2_mission_parser.py` | 56 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/fs2_mod_builder.py` | 56 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/fs2_pof_extract.py` | 368 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/fs2_story_extract.py` | 219 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/fs2_tbl_extract.py` | 71 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/gen_wiki.py` | 83 | Generator dokumentacji Wiki w docs/wiki/ dla GitHuba i IDE |
| `tools/import_mod_pack.py` | 133 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/import_solaris_missions.py` | 201 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/import_solaris_paks.py` | 99 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/pof_reader.py` | 68 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/qa_solaris_audit.py` | 265 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/solaris_audio_import.py` | 39 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/solaris_pof_exporter.py` | 199 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/solaris_workbench.py` | 10 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/texbank_builder.py` | 47 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/workbench/wb_importers.py` | 53 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/workbench/wb_io.py` | 41 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/workbench/wb_server.py` | 57 | Moduł pomocniczy lub narzędzie konwersji danych |
| `tools/workbench/wb_subobjects.py` | 18 | Moduł pomocniczy lub narzędzie konwersji danych |
