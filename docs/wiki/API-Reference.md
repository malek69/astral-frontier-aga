**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Indeks Procedur API (1062)

## `engine/aura3d_ai.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 13 | **a3d_ai_step** | Podprocedura modułu `aura3d_ai.i` |

## `engine/aura3d_beams.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 18 | **a3d_draw_beam_3d** | Podprocedura modułu `aura3d_beams.i` |

## `engine/aura3d_camera.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 18 | **a3d_cam_look_at_pos** | Podprocedura modułu `aura3d_camera.i` |
| 52 | **a3d_cam_follow_entity** | Podprocedura modułu `aura3d_camera.i` |

## `engine/aura3d_clip.i` (5)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 19 | **a3d_atan2_256** | Podprocedura modułu `aura3d_clip.i` |
| 78 | **a3d_rot_forward** | Podprocedura modułu `aura3d_clip.i` |
| 107 | **a3d_approx_dist3** | Podprocedura modułu `aura3d_clip.i` |
| 139 | **a3d_vec3_dot** | Podprocedura modułu `aura3d_clip.i` |
| 158 | **a3d_clip_tri_znear** | Podprocedura modułu `aura3d_clip.i` |

## `engine/aura3d_envmap.i` (11)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 32 | **transform_normals_envmap** | Podprocedura modułu `aura3d_envmap.i` |
| 144 | **draw_env_mesh_v2** | Podprocedura modułu `aura3d_envmap.i` |
| 315 | **phong_norm_lut** | Podprocedura modułu `aura3d_envmap.i` |
| 318 | **recip_table_32** | Podprocedura modułu `aura3d_envmap.i` |
| 321 | **shade_lut_v2** | Podprocedura modułu `aura3d_envmap.i` |
| 347 | **draw_gouraud_env_mesh_v2** | Podprocedura modułu `aura3d_envmap.i` |
| 489 | **draw_uv_gouraud_z_tri** | Podprocedura modułu `aura3d_envmap.i` |
| 766 | **scan_gouraud_edge** | Podprocedura modułu `aura3d_envmap.i` |
| 925 | **draw_z_orb_v2** | Podprocedura modułu `aura3d_envmap.i` |
| 1087 | **build_cam_matrix_3d** | Podprocedura modułu `aura3d_envmap.i` |
| 1128 | **morph_verts_3d** | Podprocedura modułu `aura3d_envmap.i` |

## `engine/aura3d_math.i` (5)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **build_rot_matrix_3d** | Podprocedura modułu `aura3d_math.i` |
| 116 | **aura3d_set_camera_angles** | Podprocedura modułu `aura3d_math.i` |
| 144 | **aura3d_isqrt32** | Podprocedura modułu `aura3d_math.i` |
| 178 | **aura3d_camera_lookat** | Podprocedura modułu `aura3d_math.i` |
| 312 | **transform_and_project_verts** | Podprocedura modułu `aura3d_math.i` |

## `engine/aura3d_mesh.i` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **draw_mesh_v2** | Podprocedura modułu `aura3d_mesh.i` |
| 269 | **aura3d_draw_starfield** | Podprocedura modułu `aura3d_mesh.i` |
| 382 | **aura3d_calc_cam_sun** | Podprocedura modułu `aura3d_mesh.i` |
| 435 | **draw_subobject_v2** | Podprocedura modułu `aura3d_mesh.i` |

## `engine/aura3d_particles.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **aura3d_particles_init** | Podprocedura modułu `aura3d_particles.i` |
| 25 | **aura3d_spawn_particles** | Podprocedura modułu `aura3d_particles.i` |
| 75 | **aura3d_update_draw_particles** | Podprocedura modułu `aura3d_particles.i` |

## `engine/aura3d_physics.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 13 | **a3d_phys_step** | Podprocedura modułu `aura3d_physics.i` |

## `engine/aura3d_raster.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **draw_uv_z_tri** | Podprocedura modułu `aura3d_raster.i` |
| 248 | **scan_uvz_edge** | Podprocedura modułu `aura3d_raster.i` |

## `engine/aura3d_scene.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 69 | **a3d_scene_reset** | Podprocedura modułu `aura3d_scene.i` |
| 89 | **a3d_scene_local_to_world** | Podprocedura modułu `aura3d_scene.i` |

## `engine/c2p_chunky.i` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 60 | **c2p_640x480_to_aga** | Konwersja obrazu z Chunky na 8 bitplanów AGA (`c2p_640x480_to_aga`) |
| 70 | **c2p_common_body** | Konwersja obrazu z Chunky na 8 bitplanów AGA (`c2p_common_body`) |
| 131 | **c2p_160x128_to_aga** | Konwersja obrazu z Chunky na 8 bitplanów AGA (`c2p_160x128_to_aga`) |
| 137 | **c2p_hud_split_to_aga** | Konwersja obrazu z Chunky na 8 bitplanów AGA (`c2p_hud_split_to_aga`) |

## `engine/cinematic_fx.i` (6)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **cine_draw_letterbox** | Procedura scenek i paneli dialogowych VN (`cine_draw_letterbox`) |
| 28 | **cine_move_camera_smooth** | Procedura scenek i paneli dialogowych VN (`cine_move_camera_smooth`) |
| 48 | **cine_draw_portrait_anim** | Procedura scenek i paneli dialogowych VN (`cine_draw_portrait_anim`) |
| 123 | **cine_draw_dialogue_panel** | Procedura scenek i paneli dialogowych VN (`cine_draw_dialogue_panel`) |
| 160 | **cine_print_n_5x7** | Procedura scenek i paneli dialogowych VN (`cine_print_n_5x7`) |
| 196 | **cine_update_and_draw** | Procedura scenek i paneli dialogowych VN (`cine_update_and_draw`) |

## `engine/copper_sky.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 23 | **copper_set_sky_theme** | Podprocedura modułu `copper_sky.i` |
| 219 | **sky_themes_table** | Podprocedura modułu `copper_sky.i` |

## `engine/cutscene_export.i` (579)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **fluke_pal256** | Podprocedura modułu `cutscene_export.i` |
| 260 | **cue_table** | Podprocedura modułu `cutscene_export.i` |
| 264 | **cue_texts** | Podprocedura modułu `cutscene_export.i` |
| 279 | **fluke_frame_table** | Podprocedura modułu `cutscene_export.i` |
| 855 | **cs_f0** | Podprocedura modułu `cutscene_export.i` |
| 907 | **cs_f1** | Podprocedura modułu `cutscene_export.i` |
| 959 | **cs_f2** | Podprocedura modułu `cutscene_export.i` |
| 1011 | **cs_f3** | Podprocedura modułu `cutscene_export.i` |
| 1061 | **cs_f4** | Podprocedura modułu `cutscene_export.i` |
| 1111 | **cs_f5** | Podprocedura modułu `cutscene_export.i` |
| 1161 | **cs_f6** | Podprocedura modułu `cutscene_export.i` |
| 1210 | **cs_f7** | Podprocedura modułu `cutscene_export.i` |
| 1260 | **cs_f8** | Podprocedura modułu `cutscene_export.i` |
| 1312 | **cs_f9** | Podprocedura modułu `cutscene_export.i` |
| 1364 | **cs_f10** | Podprocedura modułu `cutscene_export.i` |
| 1415 | **cs_f11** | Podprocedura modułu `cutscene_export.i` |
| 1466 | **cs_f12** | Podprocedura modułu `cutscene_export.i` |
| 1517 | **cs_f13** | Podprocedura modułu `cutscene_export.i` |
| 1568 | **cs_f14** | Podprocedura modułu `cutscene_export.i` |
| 1619 | **cs_f15** | Podprocedura modułu `cutscene_export.i` |
| 1669 | **cs_f16** | Podprocedura modułu `cutscene_export.i` |
| 1718 | **cs_f17** | Podprocedura modułu `cutscene_export.i` |
| 1767 | **cs_f18** | Podprocedura modułu `cutscene_export.i` |
| 1816 | **cs_f19** | Podprocedura modułu `cutscene_export.i` |
| 1865 | **cs_f20** | Podprocedura modułu `cutscene_export.i` |
| 1922 | **cs_f21** | Podprocedura modułu `cutscene_export.i` |
| 1979 | **cs_f22** | Podprocedura modułu `cutscene_export.i` |
| 2033 | **cs_f23** | Podprocedura modułu `cutscene_export.i` |
| 2087 | **cs_f24** | Podprocedura modułu `cutscene_export.i` |
| 2141 | **cs_f25** | Podprocedura modułu `cutscene_export.i` |
| 2195 | **cs_f26** | Podprocedura modułu `cutscene_export.i` |
| 2249 | **cs_f27** | Podprocedura modułu `cutscene_export.i` |
| 2303 | **cs_f28** | Podprocedura modułu `cutscene_export.i` |
| 2357 | **cs_f29** | Podprocedura modułu `cutscene_export.i` |
| 2411 | **cs_f30** | Podprocedura modułu `cutscene_export.i` |
| 2465 | **cs_f31** | Podprocedura modułu `cutscene_export.i` |
| 2519 | **cs_f32** | Podprocedura modułu `cutscene_export.i` |
| 2573 | **cs_f33** | Podprocedura modułu `cutscene_export.i` |
| 2627 | **cs_f34** | Podprocedura modułu `cutscene_export.i` |
| 2681 | **cs_f35** | Podprocedura modułu `cutscene_export.i` |
| 2736 | **cs_f36** | Podprocedura modułu `cutscene_export.i` |
| 2790 | **cs_f37** | Podprocedura modułu `cutscene_export.i` |
| 2844 | **cs_f38** | Podprocedura modułu `cutscene_export.i` |
| 2897 | **cs_f39** | Podprocedura modułu `cutscene_export.i` |
| 2950 | **cs_f40** | Podprocedura modułu `cutscene_export.i` |
| 3003 | **cs_f41** | Podprocedura modułu `cutscene_export.i` |
| 3058 | **cs_f42** | Podprocedura modułu `cutscene_export.i` |
| 3113 | **cs_f43** | Podprocedura modułu `cutscene_export.i` |
| 3168 | **cs_f44** | Podprocedura modułu `cutscene_export.i` |
| 3223 | **cs_f45** | Podprocedura modułu `cutscene_export.i` |
| 3278 | **cs_f46** | Podprocedura modułu `cutscene_export.i` |
| 3333 | **cs_f47** | Podprocedura modułu `cutscene_export.i` |
| 3388 | **cs_f48** | Podprocedura modułu `cutscene_export.i` |
| 3443 | **cs_f49** | Podprocedura modułu `cutscene_export.i` |
| 3498 | **cs_f50** | Podprocedura modułu `cutscene_export.i` |
| 3553 | **cs_f51** | Podprocedura modułu `cutscene_export.i` |
| 3608 | **cs_f52** | Podprocedura modułu `cutscene_export.i` |
| 3663 | **cs_f53** | Podprocedura modułu `cutscene_export.i` |
| 3718 | **cs_f54** | Podprocedura modułu `cutscene_export.i` |
| 3773 | **cs_f55** | Podprocedura modułu `cutscene_export.i` |
| 3828 | **cs_f56** | Podprocedura modułu `cutscene_export.i` |
| 3883 | **cs_f57** | Podprocedura modułu `cutscene_export.i` |
| 3938 | **cs_f58** | Podprocedura modułu `cutscene_export.i` |
| 3991 | **cs_f59** | Podprocedura modułu `cutscene_export.i` |
| 4044 | **cs_f60** | Podprocedura modułu `cutscene_export.i` |
| 4096 | **cs_f61** | Podprocedura modułu `cutscene_export.i` |
| 4148 | **cs_f62** | Podprocedura modułu `cutscene_export.i` |
| 4200 | **cs_f63** | Podprocedura modułu `cutscene_export.i` |
| 4252 | **cs_f64** | Podprocedura modułu `cutscene_export.i` |
| 4294 | **cs_f65** | Podprocedura modułu `cutscene_export.i` |
| 4336 | **cs_f66** | Podprocedura modułu `cutscene_export.i` |
| 4378 | **cs_f67** | Podprocedura modułu `cutscene_export.i` |
| 4419 | **cs_f68** | Podprocedura modułu `cutscene_export.i` |
| 4460 | **cs_f69** | Podprocedura modułu `cutscene_export.i` |
| 4501 | **cs_f70** | Podprocedura modułu `cutscene_export.i` |
| 4544 | **cs_f71** | Podprocedura modułu `cutscene_export.i` |
| 4587 | **cs_f72** | Podprocedura modułu `cutscene_export.i` |
| 4630 | **cs_f73** | Podprocedura modułu `cutscene_export.i` |
| 4673 | **cs_f74** | Podprocedura modułu `cutscene_export.i` |
| 4716 | **cs_f75** | Podprocedura modułu `cutscene_export.i` |
| 4760 | **cs_f76** | Podprocedura modułu `cutscene_export.i` |
| 4804 | **cs_f77** | Podprocedura modułu `cutscene_export.i` |
| 4846 | **cs_f78** | Podprocedura modułu `cutscene_export.i` |
| 4891 | **cs_f79** | Podprocedura modułu `cutscene_export.i` |
| 4936 | **cs_f80** | Podprocedura modułu `cutscene_export.i` |
| 4981 | **cs_f81** | Podprocedura modułu `cutscene_export.i` |
| 5026 | **cs_f82** | Podprocedura modułu `cutscene_export.i` |
| 5073 | **cs_f83** | Podprocedura modułu `cutscene_export.i` |
| 5121 | **cs_f84** | Podprocedura modułu `cutscene_export.i` |
| 5170 | **cs_f85** | Podprocedura modułu `cutscene_export.i` |
| 5219 | **cs_f86** | Podprocedura modułu `cutscene_export.i` |
| 5264 | **cs_f87** | Podprocedura modułu `cutscene_export.i` |
| 5310 | **cs_f88** | Podprocedura modułu `cutscene_export.i` |
| 5356 | **cs_f89** | Podprocedura modułu `cutscene_export.i` |
| 5403 | **cs_f90** | Podprocedura modułu `cutscene_export.i` |
| 5449 | **cs_f91** | Podprocedura modułu `cutscene_export.i` |
| 5506 | **cs_f92** | Podprocedura modułu `cutscene_export.i` |
| 5565 | **cs_f93** | Podprocedura modułu `cutscene_export.i` |
| 5624 | **cs_f94** | Podprocedura modułu `cutscene_export.i` |
| 5683 | **cs_f95** | Podprocedura modułu `cutscene_export.i` |
| 5742 | **cs_f96** | Podprocedura modułu `cutscene_export.i` |
| 5803 | **cs_f97** | Podprocedura modułu `cutscene_export.i` |
| 5865 | **cs_f98** | Podprocedura modułu `cutscene_export.i` |
| 5927 | **cs_f99** | Podprocedura modułu `cutscene_export.i` |
| 5989 | **cs_f100** | Podprocedura modułu `cutscene_export.i` |
| 6049 | **cs_f101** | Podprocedura modułu `cutscene_export.i` |
| 6109 | **cs_f102** | Podprocedura modułu `cutscene_export.i` |
| 6169 | **cs_f103** | Podprocedura modułu `cutscene_export.i` |
| 6228 | **cs_f104** | Podprocedura modułu `cutscene_export.i` |
| 6287 | **cs_f105** | Podprocedura modułu `cutscene_export.i` |
| 6347 | **cs_f106** | Podprocedura modułu `cutscene_export.i` |
| 6407 | **cs_f107** | Podprocedura modułu `cutscene_export.i` |
| 6468 | **cs_f108** | Podprocedura modułu `cutscene_export.i` |
| 6529 | **cs_f109** | Podprocedura modułu `cutscene_export.i` |
| 6590 | **cs_f110** | Podprocedura modułu `cutscene_export.i` |
| 6651 | **cs_f111** | Podprocedura modułu `cutscene_export.i` |
| 6712 | **cs_f112** | Podprocedura modułu `cutscene_export.i` |
| 6773 | **cs_f113** | Podprocedura modułu `cutscene_export.i` |
| 6835 | **cs_f114** | Podprocedura modułu `cutscene_export.i` |
| 6897 | **cs_f115** | Podprocedura modułu `cutscene_export.i` |
| 6959 | **cs_f116** | Podprocedura modułu `cutscene_export.i` |
| 7021 | **cs_f117** | Podprocedura modułu `cutscene_export.i` |
| 7082 | **cs_f118** | Podprocedura modułu `cutscene_export.i` |
| 7143 | **cs_f119** | Podprocedura modułu `cutscene_export.i` |
| 7204 | **cs_f120** | Podprocedura modułu `cutscene_export.i` |
| 7265 | **cs_f121** | Podprocedura modułu `cutscene_export.i` |
| 7326 | **cs_f122** | Podprocedura modułu `cutscene_export.i` |
| 7387 | **cs_f123** | Podprocedura modułu `cutscene_export.i` |
| 7448 | **cs_f124** | Podprocedura modułu `cutscene_export.i` |
| 7509 | **cs_f125** | Podprocedura modułu `cutscene_export.i` |
| 7570 | **cs_f126** | Podprocedura modułu `cutscene_export.i` |
| 7631 | **cs_f127** | Podprocedura modułu `cutscene_export.i` |
| 7692 | **cs_f128** | Podprocedura modułu `cutscene_export.i` |
| 7753 | **cs_f129** | Podprocedura modułu `cutscene_export.i` |
| 7813 | **cs_f130** | Podprocedura modułu `cutscene_export.i` |
| 7874 | **cs_f131** | Podprocedura modułu `cutscene_export.i` |
| 7935 | **cs_f132** | Podprocedura modułu `cutscene_export.i` |
| 7996 | **cs_f133** | Podprocedura modułu `cutscene_export.i` |
| 8057 | **cs_f134** | Podprocedura modułu `cutscene_export.i` |
| 8118 | **cs_f135** | Podprocedura modułu `cutscene_export.i` |
| 8179 | **cs_f136** | Podprocedura modułu `cutscene_export.i` |
| 8240 | **cs_f137** | Podprocedura modułu `cutscene_export.i` |
| 8301 | **cs_f138** | Podprocedura modułu `cutscene_export.i` |
| 8362 | **cs_f139** | Podprocedura modułu `cutscene_export.i` |
| 8423 | **cs_f140** | Podprocedura modułu `cutscene_export.i` |
| 8484 | **cs_f141** | Podprocedura modułu `cutscene_export.i` |
| 8545 | **cs_f142** | Podprocedura modułu `cutscene_export.i` |
| 8606 | **cs_f143** | Podprocedura modułu `cutscene_export.i` |
| 8667 | **cs_f144** | Podprocedura modułu `cutscene_export.i` |
| 8728 | **cs_f145** | Podprocedura modułu `cutscene_export.i` |
| 8789 | **cs_f146** | Podprocedura modułu `cutscene_export.i` |
| 8850 | **cs_f147** | Podprocedura modułu `cutscene_export.i` |
| 8911 | **cs_f148** | Podprocedura modułu `cutscene_export.i` |
| 8972 | **cs_f149** | Podprocedura modułu `cutscene_export.i` |
| 9033 | **cs_f150** | Podprocedura modułu `cutscene_export.i` |
| 9094 | **cs_f151** | Podprocedura modułu `cutscene_export.i` |
| 9155 | **cs_f152** | Podprocedura modułu `cutscene_export.i` |
| 9215 | **cs_f153** | Podprocedura modułu `cutscene_export.i` |
| 9275 | **cs_f154** | Podprocedura modułu `cutscene_export.i` |
| 9336 | **cs_f155** | Podprocedura modułu `cutscene_export.i` |
| 9397 | **cs_f156** | Podprocedura modułu `cutscene_export.i` |
| 9458 | **cs_f157** | Podprocedura modułu `cutscene_export.i` |
| 9518 | **cs_f158** | Podprocedura modułu `cutscene_export.i` |
| 9568 | **cs_f159** | Podprocedura modułu `cutscene_export.i` |
| 9618 | **cs_f160** | Podprocedura modułu `cutscene_export.i` |
| 9668 | **cs_f161** | Podprocedura modułu `cutscene_export.i` |
| 9718 | **cs_f162** | Podprocedura modułu `cutscene_export.i` |
| 9768 | **cs_f163** | Podprocedura modułu `cutscene_export.i` |
| 9821 | **cs_f164** | Podprocedura modułu `cutscene_export.i` |
| 9874 | **cs_f165** | Podprocedura modułu `cutscene_export.i` |
| 9927 | **cs_f166** | Podprocedura modułu `cutscene_export.i` |
| 9980 | **cs_f167** | Podprocedura modułu `cutscene_export.i` |
| 10033 | **cs_f168** | Podprocedura modułu `cutscene_export.i` |
| 10084 | **cs_f169** | Podprocedura modułu `cutscene_export.i` |
| 10135 | **cs_f170** | Podprocedura modułu `cutscene_export.i` |
| 10186 | **cs_f171** | Podprocedura modułu `cutscene_export.i` |
| 10237 | **cs_f172** | Podprocedura modułu `cutscene_export.i` |
| 10288 | **cs_f173** | Podprocedura modułu `cutscene_export.i` |
| 10341 | **cs_f174** | Podprocedura modułu `cutscene_export.i` |
| 10394 | **cs_f175** | Podprocedura modułu `cutscene_export.i` |
| 10418 | **cs_f176** | Podprocedura modułu `cutscene_export.i` |
| 10442 | **cs_f177** | Podprocedura modułu `cutscene_export.i` |
| 10466 | **cs_f178** | Podprocedura modułu `cutscene_export.i` |
| 10489 | **cs_f179** | Podprocedura modułu `cutscene_export.i` |
| 10512 | **cs_f180** | Podprocedura modułu `cutscene_export.i` |
| 10535 | **cs_f181** | Podprocedura modułu `cutscene_export.i` |
| 10559 | **cs_f182** | Podprocedura modułu `cutscene_export.i` |
| 10583 | **cs_f183** | Podprocedura modułu `cutscene_export.i` |
| 10607 | **cs_f184** | Podprocedura modułu `cutscene_export.i` |
| 10632 | **cs_f185** | Podprocedura modułu `cutscene_export.i` |
| 10657 | **cs_f186** | Podprocedura modułu `cutscene_export.i` |
| 10682 | **cs_f187** | Podprocedura modułu `cutscene_export.i` |
| 10706 | **cs_f188** | Podprocedura modułu `cutscene_export.i` |
| 10730 | **cs_f189** | Podprocedura modułu `cutscene_export.i` |
| 10754 | **cs_f190** | Podprocedura modułu `cutscene_export.i` |
| 10778 | **cs_f191** | Podprocedura modułu `cutscene_export.i` |
| 10802 | **cs_f192** | Podprocedura modułu `cutscene_export.i` |
| 10825 | **cs_f193** | Podprocedura modułu `cutscene_export.i` |
| 10847 | **cs_f194** | Podprocedura modułu `cutscene_export.i` |
| 10869 | **cs_f195** | Podprocedura modułu `cutscene_export.i` |
| 10891 | **cs_f196** | Podprocedura modułu `cutscene_export.i` |
| 10913 | **cs_f197** | Podprocedura modułu `cutscene_export.i` |
| 10936 | **cs_f198** | Podprocedura modułu `cutscene_export.i` |
| 10960 | **cs_f199** | Podprocedura modułu `cutscene_export.i` |
| 10984 | **cs_f200** | Podprocedura modułu `cutscene_export.i` |
| 11008 | **cs_f201** | Podprocedura modułu `cutscene_export.i` |
| 11031 | **cs_f202** | Podprocedura modułu `cutscene_export.i` |
| 11055 | **cs_f203** | Podprocedura modułu `cutscene_export.i` |
| 11079 | **cs_f204** | Podprocedura modułu `cutscene_export.i` |
| 11104 | **cs_f205** | Podprocedura modułu `cutscene_export.i` |
| 11128 | **cs_f206** | Podprocedura modułu `cutscene_export.i` |
| 11153 | **cs_f207** | Podprocedura modułu `cutscene_export.i` |
| 11178 | **cs_f208** | Podprocedura modułu `cutscene_export.i` |
| 11202 | **cs_f209** | Podprocedura modułu `cutscene_export.i` |
| 11225 | **cs_f210** | Podprocedura modułu `cutscene_export.i` |
| 11248 | **cs_f211** | Podprocedura modułu `cutscene_export.i` |
| 11270 | **cs_f212** | Podprocedura modułu `cutscene_export.i` |
| 11293 | **cs_f213** | Podprocedura modułu `cutscene_export.i` |
| 11315 | **cs_f214** | Podprocedura modułu `cutscene_export.i` |
| 11338 | **cs_f215** | Podprocedura modułu `cutscene_export.i` |
| 11360 | **cs_f216** | Podprocedura modułu `cutscene_export.i` |
| 11381 | **cs_f217** | Podprocedura modułu `cutscene_export.i` |
| 11400 | **cs_f218** | Podprocedura modułu `cutscene_export.i` |
| 11420 | **cs_f219** | Podprocedura modułu `cutscene_export.i` |
| 11440 | **cs_f220** | Podprocedura modułu `cutscene_export.i` |
| 11460 | **cs_f221** | Podprocedura modułu `cutscene_export.i` |
| 11481 | **cs_f222** | Podprocedura modułu `cutscene_export.i` |
| 11502 | **cs_f223** | Podprocedura modułu `cutscene_export.i` |
| 11523 | **cs_f224** | Podprocedura modułu `cutscene_export.i` |
| 11546 | **cs_f225** | Podprocedura modułu `cutscene_export.i` |
| 11567 | **cs_f226** | Podprocedura modułu `cutscene_export.i` |
| 11590 | **cs_f227** | Podprocedura modułu `cutscene_export.i` |
| 11614 | **cs_f228** | Podprocedura modułu `cutscene_export.i` |
| 11638 | **cs_f229** | Podprocedura modułu `cutscene_export.i` |
| 11662 | **cs_f230** | Podprocedura modułu `cutscene_export.i` |
| 11685 | **cs_f231** | Podprocedura modułu `cutscene_export.i` |
| 11708 | **cs_f232** | Podprocedura modułu `cutscene_export.i` |
| 11731 | **cs_f233** | Podprocedura modułu `cutscene_export.i` |
| 11755 | **cs_f234** | Podprocedura modułu `cutscene_export.i` |
| 11779 | **cs_f235** | Podprocedura modułu `cutscene_export.i` |
| 11803 | **cs_f236** | Podprocedura modułu `cutscene_export.i` |
| 11828 | **cs_f237** | Podprocedura modułu `cutscene_export.i` |
| 11853 | **cs_f238** | Podprocedura modułu `cutscene_export.i` |
| 11878 | **cs_f239** | Podprocedura modułu `cutscene_export.i` |
| 11902 | **cs_f240** | Podprocedura modułu `cutscene_export.i` |
| 11926 | **cs_f241** | Podprocedura modułu `cutscene_export.i` |
| 11950 | **cs_f242** | Podprocedura modułu `cutscene_export.i` |
| 11974 | **cs_f243** | Podprocedura modułu `cutscene_export.i` |
| 11998 | **cs_f244** | Podprocedura modułu `cutscene_export.i` |
| 12022 | **cs_f245** | Podprocedura modułu `cutscene_export.i` |
| 12044 | **cs_f246** | Podprocedura modułu `cutscene_export.i` |
| 12066 | **cs_f247** | Podprocedura modułu `cutscene_export.i` |
| 12088 | **cs_f248** | Podprocedura modułu `cutscene_export.i` |
| 12110 | **cs_f249** | Podprocedura modułu `cutscene_export.i` |
| 12133 | **cs_f250** | Podprocedura modułu `cutscene_export.i` |
| 12156 | **cs_f251** | Podprocedura modułu `cutscene_export.i` |
| 12180 | **cs_f252** | Podprocedura modułu `cutscene_export.i` |
| 12204 | **cs_f253** | Podprocedura modułu `cutscene_export.i` |
| 12227 | **cs_f254** | Podprocedura modułu `cutscene_export.i` |
| 12249 | **cs_f255** | Podprocedura modułu `cutscene_export.i` |
| 12273 | **cs_f256** | Podprocedura modułu `cutscene_export.i` |
| 12298 | **cs_f257** | Podprocedura modułu `cutscene_export.i` |
| 12322 | **cs_f258** | Podprocedura modułu `cutscene_export.i` |
| 12347 | **cs_f259** | Podprocedura modułu `cutscene_export.i` |
| 12372 | **cs_f260** | Podprocedura modułu `cutscene_export.i` |
| 12397 | **cs_f261** | Podprocedura modułu `cutscene_export.i` |
| 12420 | **cs_f262** | Podprocedura modułu `cutscene_export.i` |
| 12443 | **cs_f263** | Podprocedura modułu `cutscene_export.i` |
| 12465 | **cs_f264** | Podprocedura modułu `cutscene_export.i` |
| 12487 | **cs_f265** | Podprocedura modułu `cutscene_export.i` |
| 12508 | **cs_f266** | Podprocedura modułu `cutscene_export.i` |
| 12530 | **cs_f267** | Podprocedura modułu `cutscene_export.i` |
| 12552 | **cs_f268** | Podprocedura modułu `cutscene_export.i` |
| 12573 | **cs_f269** | Podprocedura modułu `cutscene_export.i` |
| 12592 | **cs_f270** | Podprocedura modułu `cutscene_export.i` |
| 12612 | **cs_f271** | Podprocedura modułu `cutscene_export.i` |
| 12632 | **cs_f272** | Podprocedura modułu `cutscene_export.i` |
| 12652 | **cs_f273** | Podprocedura modułu `cutscene_export.i` |
| 12673 | **cs_f274** | Podprocedura modułu `cutscene_export.i` |
| 12694 | **cs_f275** | Podprocedura modułu `cutscene_export.i` |
| 12715 | **cs_f276** | Podprocedura modułu `cutscene_export.i` |
| 12737 | **cs_f277** | Podprocedura modułu `cutscene_export.i` |
| 12757 | **cs_f278** | Podprocedura modułu `cutscene_export.i` |
| 12779 | **cs_f279** | Podprocedura modułu `cutscene_export.i` |
| 12802 | **cs_f280** | Podprocedura modułu `cutscene_export.i` |
| 12825 | **cs_f281** | Podprocedura modułu `cutscene_export.i` |
| 12848 | **cs_f282** | Podprocedura modułu `cutscene_export.i` |
| 12870 | **cs_f283** | Podprocedura modułu `cutscene_export.i` |
| 12892 | **cs_f284** | Podprocedura modułu `cutscene_export.i` |
| 12914 | **cs_f285** | Podprocedura modułu `cutscene_export.i` |
| 12937 | **cs_f286** | Podprocedura modułu `cutscene_export.i` |
| 12961 | **cs_f287** | Podprocedura modułu `cutscene_export.i` |
| 12985 | **cs_f288** | Podprocedura modułu `cutscene_export.i` |
| 13010 | **cs_f289** | Podprocedura modułu `cutscene_export.i` |
| 13035 | **cs_f290** | Podprocedura modułu `cutscene_export.i` |
| 13060 | **cs_f291** | Podprocedura modułu `cutscene_export.i` |
| 13084 | **cs_f292** | Podprocedura modułu `cutscene_export.i` |
| 13107 | **cs_f293** | Podprocedura modułu `cutscene_export.i` |
| 13131 | **cs_f294** | Podprocedura modułu `cutscene_export.i` |
| 13155 | **cs_f295** | Podprocedura modułu `cutscene_export.i` |
| 13179 | **cs_f296** | Podprocedura modułu `cutscene_export.i` |
| 13203 | **cs_f297** | Podprocedura modułu `cutscene_export.i` |
| 13225 | **cs_f298** | Podprocedura modułu `cutscene_export.i` |
| 13247 | **cs_f299** | Podprocedura modułu `cutscene_export.i` |
| 13269 | **cs_f300** | Podprocedura modułu `cutscene_export.i` |
| 13291 | **cs_f301** | Podprocedura modułu `cutscene_export.i` |
| 13314 | **cs_f302** | Podprocedura modułu `cutscene_export.i` |
| 13337 | **cs_f303** | Podprocedura modułu `cutscene_export.i` |
| 13361 | **cs_f304** | Podprocedura modułu `cutscene_export.i` |
| 13385 | **cs_f305** | Podprocedura modułu `cutscene_export.i` |
| 13408 | **cs_f306** | Podprocedura modułu `cutscene_export.i` |
| 13430 | **cs_f307** | Podprocedura modułu `cutscene_export.i` |
| 13454 | **cs_f308** | Podprocedura modułu `cutscene_export.i` |
| 13479 | **cs_f309** | Podprocedura modułu `cutscene_export.i` |
| 13503 | **cs_f310** | Podprocedura modułu `cutscene_export.i` |
| 13528 | **cs_f311** | Podprocedura modułu `cutscene_export.i` |
| 13553 | **cs_f312** | Podprocedura modułu `cutscene_export.i` |
| 13578 | **cs_f313** | Podprocedura modułu `cutscene_export.i` |
| 13602 | **cs_f314** | Podprocedura modułu `cutscene_export.i` |
| 13625 | **cs_f315** | Podprocedura modułu `cutscene_export.i` |
| 13648 | **cs_f316** | Podprocedura modułu `cutscene_export.i` |
| 13671 | **cs_f317** | Podprocedura modułu `cutscene_export.i` |
| 13693 | **cs_f318** | Podprocedura modułu `cutscene_export.i` |
| 13715 | **cs_f319** | Podprocedura modułu `cutscene_export.i` |
| 13738 | **cs_f320** | Podprocedura modułu `cutscene_export.i` |
| 13760 | **cs_f321** | Podprocedura modułu `cutscene_export.i` |
| 13780 | **cs_f322** | Podprocedura modułu `cutscene_export.i` |
| 13801 | **cs_f323** | Podprocedura modułu `cutscene_export.i` |
| 13822 | **cs_f324** | Podprocedura modułu `cutscene_export.i` |
| 13843 | **cs_f325** | Podprocedura modułu `cutscene_export.i` |
| 13865 | **cs_f326** | Podprocedura modułu `cutscene_export.i` |
| 13887 | **cs_f327** | Podprocedura modułu `cutscene_export.i` |
| 13909 | **cs_f328** | Podprocedura modułu `cutscene_export.i` |
| 13932 | **cs_f329** | Podprocedura modułu `cutscene_export.i` |
| 13952 | **cs_f330** | Podprocedura modułu `cutscene_export.i` |
| 13974 | **cs_f331** | Podprocedura modułu `cutscene_export.i` |
| 13997 | **cs_f332** | Podprocedura modułu `cutscene_export.i` |
| 14020 | **cs_f333** | Podprocedura modułu `cutscene_export.i` |
| 14043 | **cs_f334** | Podprocedura modułu `cutscene_export.i` |
| 14065 | **cs_f335** | Podprocedura modułu `cutscene_export.i` |
| 14087 | **cs_f336** | Podprocedura modułu `cutscene_export.i` |
| 14109 | **cs_f337** | Podprocedura modułu `cutscene_export.i` |
| 14132 | **cs_f338** | Podprocedura modułu `cutscene_export.i` |
| 14155 | **cs_f339** | Podprocedura modułu `cutscene_export.i` |
| 14178 | **cs_f340** | Podprocedura modułu `cutscene_export.i` |
| 14201 | **cs_f341** | Podprocedura modułu `cutscene_export.i` |
| 14225 | **cs_f342** | Podprocedura modułu `cutscene_export.i` |
| 14249 | **cs_f343** | Podprocedura modułu `cutscene_export.i` |
| 14272 | **cs_f344** | Podprocedura modułu `cutscene_export.i` |
| 14294 | **cs_f345** | Podprocedura modułu `cutscene_export.i` |
| 14318 | **cs_f346** | Podprocedura modułu `cutscene_export.i` |
| 14342 | **cs_f347** | Podprocedura modułu `cutscene_export.i` |
| 14366 | **cs_f348** | Podprocedura modułu `cutscene_export.i` |
| 14390 | **cs_f349** | Podprocedura modułu `cutscene_export.i` |
| 14412 | **cs_f350** | Podprocedura modułu `cutscene_export.i` |
| 14434 | **cs_f351** | Podprocedura modułu `cutscene_export.i` |
| 14456 | **cs_f352** | Podprocedura modułu `cutscene_export.i` |
| 14478 | **cs_f353** | Podprocedura modułu `cutscene_export.i` |
| 14501 | **cs_f354** | Podprocedura modułu `cutscene_export.i` |
| 14524 | **cs_f355** | Podprocedura modułu `cutscene_export.i` |
| 14548 | **cs_f356** | Podprocedura modułu `cutscene_export.i` |
| 14572 | **cs_f357** | Podprocedura modułu `cutscene_export.i` |
| 14596 | **cs_f358** | Podprocedura modułu `cutscene_export.i` |
| 14618 | **cs_f359** | Podprocedura modułu `cutscene_export.i` |
| 14642 | **cs_f360** | Podprocedura modułu `cutscene_export.i` |
| 14667 | **cs_f361** | Podprocedura modułu `cutscene_export.i` |
| 14691 | **cs_f362** | Podprocedura modułu `cutscene_export.i` |
| 14716 | **cs_f363** | Podprocedura modułu `cutscene_export.i` |
| 14741 | **cs_f364** | Podprocedura modułu `cutscene_export.i` |
| 14766 | **cs_f365** | Podprocedura modułu `cutscene_export.i` |
| 14790 | **cs_f366** | Podprocedura modułu `cutscene_export.i` |
| 14814 | **cs_f367** | Podprocedura modułu `cutscene_export.i` |
| 14837 | **cs_f368** | Podprocedura modułu `cutscene_export.i` |
| 14860 | **cs_f369** | Podprocedura modułu `cutscene_export.i` |
| 14883 | **cs_f370** | Podprocedura modułu `cutscene_export.i` |
| 14905 | **cs_f371** | Podprocedura modułu `cutscene_export.i` |
| 14928 | **cs_f372** | Podprocedura modułu `cutscene_export.i` |
| 14950 | **cs_f373** | Podprocedura modułu `cutscene_export.i` |
| 14970 | **cs_f374** | Podprocedura modułu `cutscene_export.i` |
| 14990 | **cs_f375** | Podprocedura modułu `cutscene_export.i` |
| 15007 | **cs_f376** | Podprocedura modułu `cutscene_export.i` |
| 15022 | **cs_f377** | Podprocedura modułu `cutscene_export.i` |
| 15037 | **cs_f378** | Podprocedura modułu `cutscene_export.i` |
| 15052 | **cs_f379** | Podprocedura modułu `cutscene_export.i` |
| 15067 | **cs_f380** | Podprocedura modułu `cutscene_export.i` |
| 15082 | **cs_f381** | Podprocedura modułu `cutscene_export.i` |
| 15097 | **cs_f382** | Podprocedura modułu `cutscene_export.i` |
| 15112 | **cs_f383** | Podprocedura modułu `cutscene_export.i` |
| 15126 | **cs_f384** | Podprocedura modułu `cutscene_export.i` |
| 15140 | **cs_f385** | Podprocedura modułu `cutscene_export.i` |
| 15153 | **cs_f386** | Podprocedura modułu `cutscene_export.i` |
| 15167 | **cs_f387** | Podprocedura modułu `cutscene_export.i` |
| 15181 | **cs_f388** | Podprocedura modułu `cutscene_export.i` |
| 15195 | **cs_f389** | Podprocedura modułu `cutscene_export.i` |
| 15210 | **cs_f390** | Podprocedura modułu `cutscene_export.i` |
| 15225 | **cs_f391** | Podprocedura modułu `cutscene_export.i` |
| 15239 | **cs_f392** | Podprocedura modułu `cutscene_export.i` |
| 15253 | **cs_f393** | Podprocedura modułu `cutscene_export.i` |
| 15267 | **cs_f394** | Podprocedura modułu `cutscene_export.i` |
| 15280 | **cs_f395** | Podprocedura modułu `cutscene_export.i` |
| 15294 | **cs_f396** | Podprocedura modułu `cutscene_export.i` |
| 15308 | **cs_f397** | Podprocedura modułu `cutscene_export.i` |
| 15322 | **cs_f398** | Podprocedura modułu `cutscene_export.i` |
| 15336 | **cs_f399** | Podprocedura modułu `cutscene_export.i` |
| 15350 | **cs_f400** | Podprocedura modułu `cutscene_export.i` |
| 15364 | **cs_f401** | Podprocedura modułu `cutscene_export.i` |
| 15379 | **cs_f402** | Podprocedura modułu `cutscene_export.i` |
| 15393 | **cs_f403** | Podprocedura modułu `cutscene_export.i` |
| 15407 | **cs_f404** | Podprocedura modułu `cutscene_export.i` |
| 15421 | **cs_f405** | Podprocedura modułu `cutscene_export.i` |
| 15434 | **cs_f406** | Podprocedura modułu `cutscene_export.i` |
| 15447 | **cs_f407** | Podprocedura modułu `cutscene_export.i` |
| 15460 | **cs_f408** | Podprocedura modułu `cutscene_export.i` |
| 15472 | **cs_f409** | Podprocedura modułu `cutscene_export.i` |
| 15484 | **cs_f410** | Podprocedura modułu `cutscene_export.i` |
| 15495 | **cs_f411** | Podprocedura modułu `cutscene_export.i` |
| 15506 | **cs_f412** | Podprocedura modułu `cutscene_export.i` |
| 15517 | **cs_f413** | Podprocedura modułu `cutscene_export.i` |
| 15528 | **cs_f414** | Podprocedura modułu `cutscene_export.i` |
| 15539 | **cs_f415** | Podprocedura modułu `cutscene_export.i` |
| 15550 | **cs_f416** | Podprocedura modułu `cutscene_export.i` |
| 15561 | **cs_f417** | Podprocedura modułu `cutscene_export.i` |
| 15572 | **cs_f418** | Podprocedura modułu `cutscene_export.i` |
| 15583 | **cs_f419** | Podprocedura modułu `cutscene_export.i` |
| 15591 | **cs_f420** | Podprocedura modułu `cutscene_export.i` |
| 15599 | **cs_f421** | Podprocedura modułu `cutscene_export.i` |
| 15608 | **cs_f422** | Podprocedura modułu `cutscene_export.i` |
| 15619 | **cs_f423** | Podprocedura modułu `cutscene_export.i` |
| 15630 | **cs_f424** | Podprocedura modułu `cutscene_export.i` |
| 15641 | **cs_f425** | Podprocedura modułu `cutscene_export.i` |
| 15652 | **cs_f426** | Podprocedura modułu `cutscene_export.i` |
| 15663 | **cs_f427** | Podprocedura modułu `cutscene_export.i` |
| 15675 | **cs_f428** | Podprocedura modułu `cutscene_export.i` |
| 15687 | **cs_f429** | Podprocedura modułu `cutscene_export.i` |
| 15699 | **cs_f430** | Podprocedura modułu `cutscene_export.i` |
| 15711 | **cs_f431** | Podprocedura modułu `cutscene_export.i` |
| 15723 | **cs_f432** | Podprocedura modułu `cutscene_export.i` |
| 15736 | **cs_f433** | Podprocedura modułu `cutscene_export.i` |
| 15749 | **cs_f434** | Podprocedura modułu `cutscene_export.i` |
| 15762 | **cs_f435** | Podprocedura modułu `cutscene_export.i` |
| 15777 | **cs_f436** | Podprocedura modułu `cutscene_export.i` |
| 15793 | **cs_f437** | Podprocedura modułu `cutscene_export.i` |
| 15809 | **cs_f438** | Podprocedura modułu `cutscene_export.i` |
| 15826 | **cs_f439** | Podprocedura modułu `cutscene_export.i` |
| 15843 | **cs_f440** | Podprocedura modułu `cutscene_export.i` |
| 15860 | **cs_f441** | Podprocedura modułu `cutscene_export.i` |
| 15877 | **cs_f442** | Podprocedura modułu `cutscene_export.i` |
| 15894 | **cs_f443** | Podprocedura modułu `cutscene_export.i` |
| 15911 | **cs_f444** | Podprocedura modułu `cutscene_export.i` |
| 15926 | **cs_f445** | Podprocedura modułu `cutscene_export.i` |
| 15941 | **cs_f446** | Podprocedura modułu `cutscene_export.i` |
| 15955 | **cs_f447** | Podprocedura modułu `cutscene_export.i` |
| 15969 | **cs_f448** | Podprocedura modułu `cutscene_export.i` |
| 15983 | **cs_f449** | Podprocedura modułu `cutscene_export.i` |
| 15997 | **cs_f450** | Podprocedura modułu `cutscene_export.i` |
| 16012 | **cs_f451** | Podprocedura modułu `cutscene_export.i` |
| 16028 | **cs_f452** | Podprocedura modułu `cutscene_export.i` |
| 16044 | **cs_f453** | Podprocedura modułu `cutscene_export.i` |
| 16060 | **cs_f454** | Podprocedura modułu `cutscene_export.i` |
| 16076 | **cs_f455** | Podprocedura modułu `cutscene_export.i` |
| 16092 | **cs_f456** | Podprocedura modułu `cutscene_export.i` |
| 16107 | **cs_f457** | Podprocedura modułu `cutscene_export.i` |
| 16121 | **cs_f458** | Podprocedura modułu `cutscene_export.i` |
| 16136 | **cs_f459** | Podprocedura modułu `cutscene_export.i` |
| 16151 | **cs_f460** | Podprocedura modułu `cutscene_export.i` |
| 16166 | **cs_f461** | Podprocedura modułu `cutscene_export.i` |
| 16181 | **cs_f462** | Podprocedura modułu `cutscene_export.i` |
| 16196 | **cs_f463** | Podprocedura modułu `cutscene_export.i` |
| 16211 | **cs_f464** | Podprocedura modułu `cutscene_export.i` |
| 16226 | **cs_f465** | Podprocedura modułu `cutscene_export.i` |
| 16241 | **cs_f466** | Podprocedura modułu `cutscene_export.i` |
| 16256 | **cs_f467** | Podprocedura modułu `cutscene_export.i` |
| 16271 | **cs_f468** | Podprocedura modułu `cutscene_export.i` |
| 16286 | **cs_f469** | Podprocedura modułu `cutscene_export.i` |
| 16301 | **cs_f470** | Podprocedura modułu `cutscene_export.i` |
| 16316 | **cs_f471** | Podprocedura modułu `cutscene_export.i` |
| 16331 | **cs_f472** | Podprocedura modułu `cutscene_export.i` |
| 16346 | **cs_f473** | Podprocedura modułu `cutscene_export.i` |
| 16361 | **cs_f474** | Podprocedura modułu `cutscene_export.i` |
| 16375 | **cs_f475** | Podprocedura modułu `cutscene_export.i` |
| 16389 | **cs_f476** | Podprocedura modułu `cutscene_export.i` |
| 16403 | **cs_f477** | Podprocedura modułu `cutscene_export.i` |
| 16417 | **cs_f478** | Podprocedura modułu `cutscene_export.i` |
| 16431 | **cs_f479** | Podprocedura modułu `cutscene_export.i` |
| 16445 | **cs_f480** | Podprocedura modułu `cutscene_export.i` |
| 16460 | **cs_f481** | Podprocedura modułu `cutscene_export.i` |
| 16475 | **cs_f482** | Podprocedura modułu `cutscene_export.i` |
| 16490 | **cs_f483** | Podprocedura modułu `cutscene_export.i` |
| 16505 | **cs_f484** | Podprocedura modułu `cutscene_export.i` |
| 16520 | **cs_f485** | Podprocedura modułu `cutscene_export.i` |
| 16535 | **cs_f486** | Podprocedura modułu `cutscene_export.i` |
| 16549 | **cs_f487** | Podprocedura modułu `cutscene_export.i` |
| 16563 | **cs_f488** | Podprocedura modułu `cutscene_export.i` |
| 16577 | **cs_f489** | Podprocedura modułu `cutscene_export.i` |
| 16591 | **cs_f490** | Podprocedura modułu `cutscene_export.i` |
| 16605 | **cs_f491** | Podprocedura modułu `cutscene_export.i` |
| 16619 | **cs_f492** | Podprocedura modułu `cutscene_export.i` |
| 16634 | **cs_f493** | Podprocedura modułu `cutscene_export.i` |
| 16649 | **cs_f494** | Podprocedura modułu `cutscene_export.i` |
| 16664 | **cs_f495** | Podprocedura modułu `cutscene_export.i` |
| 16679 | **cs_f496** | Podprocedura modułu `cutscene_export.i` |
| 16694 | **cs_f497** | Podprocedura modułu `cutscene_export.i` |
| 16710 | **cs_f498** | Podprocedura modułu `cutscene_export.i` |
| 16725 | **cs_f499** | Podprocedura modułu `cutscene_export.i` |
| 16740 | **cs_f500** | Podprocedura modułu `cutscene_export.i` |
| 16756 | **cs_f501** | Podprocedura modułu `cutscene_export.i` |
| 16772 | **cs_f502** | Podprocedura modułu `cutscene_export.i` |
| 16788 | **cs_f503** | Podprocedura modułu `cutscene_export.i` |
| 16804 | **cs_f504** | Podprocedura modułu `cutscene_export.i` |
| 16820 | **cs_f505** | Podprocedura modułu `cutscene_export.i` |
| 16836 | **cs_f506** | Podprocedura modułu `cutscene_export.i` |
| 16852 | **cs_f507** | Podprocedura modułu `cutscene_export.i` |
| 16870 | **cs_f508** | Podprocedura modułu `cutscene_export.i` |
| 16888 | **cs_f509** | Podprocedura modułu `cutscene_export.i` |
| 16906 | **cs_f510** | Podprocedura modułu `cutscene_export.i` |
| 16924 | **cs_f511** | Podprocedura modułu `cutscene_export.i` |
| 16942 | **cs_f512** | Podprocedura modułu `cutscene_export.i` |
| 16960 | **cs_f513** | Podprocedura modułu `cutscene_export.i` |
| 16978 | **cs_f514** | Podprocedura modułu `cutscene_export.i` |
| 16993 | **cs_f515** | Podprocedura modułu `cutscene_export.i` |
| 17008 | **cs_f516** | Podprocedura modułu `cutscene_export.i` |
| 17023 | **cs_f517** | Podprocedura modułu `cutscene_export.i` |
| 17038 | **cs_f518** | Podprocedura modułu `cutscene_export.i` |
| 17053 | **cs_f519** | Podprocedura modułu `cutscene_export.i` |
| 17070 | **cs_f520** | Podprocedura modułu `cutscene_export.i` |
| 17088 | **cs_f521** | Podprocedura modułu `cutscene_export.i` |
| 17105 | **cs_f522** | Podprocedura modułu `cutscene_export.i` |
| 17121 | **cs_f523** | Podprocedura modułu `cutscene_export.i` |
| 17137 | **cs_f524** | Podprocedura modułu `cutscene_export.i` |
| 17153 | **cs_f525** | Podprocedura modułu `cutscene_export.i` |
| 17169 | **cs_f526** | Podprocedura modułu `cutscene_export.i` |
| 17185 | **cs_f527** | Podprocedura modułu `cutscene_export.i` |
| 17201 | **cs_f528** | Podprocedura modułu `cutscene_export.i` |
| 17217 | **cs_f529** | Podprocedura modułu `cutscene_export.i` |
| 17233 | **cs_f530** | Podprocedura modułu `cutscene_export.i` |
| 17249 | **cs_f531** | Podprocedura modułu `cutscene_export.i` |
| 17265 | **cs_f532** | Podprocedura modułu `cutscene_export.i` |
| 17282 | **cs_f533** | Podprocedura modułu `cutscene_export.i` |
| 17299 | **cs_f534** | Podprocedura modułu `cutscene_export.i` |
| 17316 | **cs_f535** | Podprocedura modułu `cutscene_export.i` |
| 17333 | **cs_f536** | Podprocedura modułu `cutscene_export.i` |
| 17350 | **cs_f537** | Podprocedura modułu `cutscene_export.i` |
| 17367 | **cs_f538** | Podprocedura modułu `cutscene_export.i` |
| 17384 | **cs_f539** | Podprocedura modułu `cutscene_export.i` |
| 17400 | **cs_f540** | Podprocedura modułu `cutscene_export.i` |
| 17415 | **cs_f541** | Podprocedura modułu `cutscene_export.i` |
| 17430 | **cs_f542** | Podprocedura modułu `cutscene_export.i` |
| 17444 | **cs_f543** | Podprocedura modułu `cutscene_export.i` |
| 17458 | **cs_f544** | Podprocedura modułu `cutscene_export.i` |
| 17472 | **cs_f545** | Podprocedura modułu `cutscene_export.i` |
| 17486 | **cs_f546** | Podprocedura modułu `cutscene_export.i` |
| 17500 | **cs_f547** | Podprocedura modułu `cutscene_export.i` |
| 17514 | **cs_f548** | Podprocedura modułu `cutscene_export.i` |
| 17528 | **cs_f549** | Podprocedura modułu `cutscene_export.i` |
| 17542 | **cs_f550** | Podprocedura modułu `cutscene_export.i` |
| 17556 | **cs_f551** | Podprocedura modułu `cutscene_export.i` |
| 17570 | **cs_f552** | Podprocedura modułu `cutscene_export.i` |
| 17584 | **cs_f553** | Podprocedura modułu `cutscene_export.i` |
| 17598 | **cs_f554** | Podprocedura modułu `cutscene_export.i` |
| 17612 | **cs_f555** | Podprocedura modułu `cutscene_export.i` |
| 17627 | **cs_f556** | Podprocedura modułu `cutscene_export.i` |
| 17641 | **cs_f557** | Podprocedura modułu `cutscene_export.i` |
| 17656 | **cs_f558** | Podprocedura modułu `cutscene_export.i` |
| 17671 | **cs_f559** | Podprocedura modułu `cutscene_export.i` |
| 17686 | **cs_f560** | Podprocedura modułu `cutscene_export.i` |
| 17701 | **cs_f561** | Podprocedura modułu `cutscene_export.i` |
| 17715 | **cs_f562** | Podprocedura modułu `cutscene_export.i` |
| 17729 | **cs_f563** | Podprocedura modułu `cutscene_export.i` |
| 17743 | **cs_f564** | Podprocedura modułu `cutscene_export.i` |
| 17757 | **cs_f565** | Podprocedura modułu `cutscene_export.i` |
| 17772 | **cs_f566** | Podprocedura modułu `cutscene_export.i` |
| 17787 | **cs_f567** | Podprocedura modułu `cutscene_export.i` |
| 17802 | **cs_f568** | Podprocedura modułu `cutscene_export.i` |
| 17817 | **cs_f569** | Podprocedura modułu `cutscene_export.i` |
| 17832 | **cs_f570** | Podprocedura modułu `cutscene_export.i` |
| 17847 | **cs_f571** | Podprocedura modułu `cutscene_export.i` |
| 17862 | **cs_f572** | Podprocedura modułu `cutscene_export.i` |
| 17877 | **cs_f573** | Podprocedura modułu `cutscene_export.i` |
| 17892 | **cs_f574** | Podprocedura modułu `cutscene_export.i` |

## `engine/demo_gfx.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **draw_aga_overlays** | Podprocedura modułu `demo_gfx.i` |
| 72 | **draw_starfield_3d** | Podprocedura modułu `demo_gfx.i` |
| 114 | **star_pts** | Podprocedura modułu `demo_gfx.i` |

## `engine/disk_loader.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **load_file_from_disk** | Podprocedura modułu `disk_loader.i` |

## `engine/engine3d_core.i` (5)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **proj_3d_cam** | Podprocedura modułu `engine3d_core.i` |
| 39 | **calc_dual_light** | Podprocedura modułu `engine3d_core.i` |
| 94 | **draw_hires_tri** | Podprocedura modułu `engine3d_core.i` |
| 241 | **span_blit_32** | Podprocedura modułu `engine3d_core.i` |
| 353 | **tex_bank** | Podprocedura modułu `engine3d_core.i` |

## `engine/engine_ipc.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 53 | **vec_ipc_validate** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_ipc_validate`) |
| 72 | **vec_ipc_commit_out** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_ipc_commit_out`) |

## `engine/eon_poly_player.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 13 | **af_aw_fill_ngon** | Podprocedura modułu `eon_poly_player.i` |
| 38 | **af_aw_fill_tri** | Podprocedura modułu `eon_poly_player.i` |
| 207 | **af_play_eon_scene** | Podprocedura modułu `eon_poly_player.i` |

## `engine/fast_clear.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 4 | **clear_chunky** | Podprocedura modułu `fast_clear.i` |
| 30 | **clear_zbuffer_v2** | Podprocedura modułu `fast_clear.i` |
| 57 | **clear_zbuffer_hud** | Podprocedura modułu `fast_clear.i` |

## `engine/flight_ctrl.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **flight_update_360** | Podprocedura modułu `flight_ctrl.i` |

## `engine/gfx_engine.i` (22)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 19 | **sys_takeover** | Podprocedura modułu `gfx_engine.i` |
| 103 | **bm_build_copper** | Podprocedura modułu `gfx_engine.i` |
| 177 | **bm_set_cop_planes** | Podprocedura modułu `gfx_engine.i` |
| 193 | **bm_set_draw_planes** | Podprocedura modułu `gfx_engine.i` |
| 204 | **sys_restore** | Podprocedura modułu `gfx_engine.i` |
| 242 | **wait_vbl** | Podprocedura modułu `gfx_engine.i` |
| 279 | **swap_buffers** | Podprocedura modułu `gfx_engine.i` |
| 286 | **load_aga_256_palette** | Podprocedura modułu `gfx_engine.i` |
| 363 | **vbl_int_node** | Podprocedura modułu `gfx_engine.i` |
| 369 | **vbl_srv_on** | Podprocedura modułu `gfx_engine.i` |
| 373 | **vbl_srv_name** | Podprocedura modułu `gfx_engine.i` |
| 376 | **vbl_music_server** | Podprocedura modułu `gfx_engine.i` |
| 400 | **bm_update_sprites** | Podprocedura modułu `gfx_engine.i` |
| 527 | **bm_spr_blank** | Podprocedura modułu `gfx_engine.i` |
| 531 | **bm_spr0_crosshair** | Podprocedura modułu `gfx_engine.i` |
| 551 | **bm_spr1_hitmark** | Podprocedura modułu `gfx_engine.i` |
| 571 | **bm_spr2_lock** | Podprocedura modułu `gfx_engine.i` |
| 587 | **bm_spr3_left** | Podprocedura modułu `gfx_engine.i` |
| 607 | **bm_spr4_right** | Podprocedura modułu `gfx_engine.i` |
| 627 | **bm_spr5_up** | Podprocedura modułu `gfx_engine.i` |
| 647 | **bm_spr6_down** | Podprocedura modułu `gfx_engine.i` |
| 667 | **bm_spr7_alert** | Podprocedura modułu `gfx_engine.i` |

## `engine/ground_grid.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 10 | **draw_3d_ground_grid** | Podprocedura modułu `ground_grid.i` |
| 273 | **ground_fill_screen_margins** | Podprocedura modułu `ground_grid.i` |

## `engine/hp_meshes.i` (8)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **hp_coriolis_verts** | Podprocedura modułu `hp_meshes.i` |
| 128 | **hp_coriolis_tris** | Podprocedura modułu `hp_meshes.i` |
| 371 | **hp_falcon_verts** | Podprocedura modułu `hp_meshes.i` |
| 458 | **hp_falcon_tris** | Podprocedura modułu `hp_meshes.i` |
| 593 | **hp_lucifer_verts** | Podprocedura modułu `hp_meshes.i` |
| 672 | **hp_lucifer_tris** | Podprocedura modułu `hp_meshes.i` |
| 805 | **hp_tunnel_verts** | Podprocedura modułu `hp_meshes.i` |
| 906 | **hp_tunnel_tris** | Podprocedura modułu `hp_meshes.i` |

## `engine/hud_fps.i` (13)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **hud_fps_init** | Podprocedura modułu `hud_fps.i` |
| 20 | **hud_fps_tick** | Podprocedura modułu `hud_fps.i` |
| 43 | **hud_bake_bitmap** | Podprocedura modułu `hud_fps.i` |
| 162 | **hud_draw_overlay** | Podprocedura modułu `hud_fps.i` |
| 253 | **hud_bake_keymap** | Podprocedura modułu `hud_fps.i` |
| 314 | **hud_k_badge** | Podprocedura modułu `hud_fps.i` |
| 330 | **keymap_lines** | Podprocedura modułu `hud_fps.i` |
| 342 | **keymap_lines_eng** | Podprocedura modułu `hud_fps.i` |
| 350 | **hud_ascii_5x7** | Podprocedura modułu `hud_fps.i` |
| 400 | **hud_font_5x7** | Podprocedura modułu `hud_fps.i` |
| 419 | **hud_draw_scene_info** | Podprocedura modułu `hud_fps.i` |
| 489 | **hud_bake_scene_info** | Podprocedura modułu `hud_fps.i` |
| 567 | **scene_info_strings** | Podprocedura modułu `hud_fps.i` |

## `engine/input_ctrl.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 6 | **input_update_controls** | Podprocedura modułu `input_ctrl.i` |

## `engine/lens_flare.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **draw_3d_lens_flare** | Podprocedura modułu `lens_flare.i` |

## `engine/mirror_reflect.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **project_mirror_verts_3d** | Podprocedura modułu `mirror_reflect.i` |
| 172 | **draw_mirror_env_mesh_v2** | Podprocedura modułu `mirror_reflect.i` |

## `engine/narrator_fx.i` (6)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 6 | **cine_draw_letterbox** | Procedura scenek i paneli dialogowych VN (`cine_draw_letterbox`) |
| 40 | **cine_draw_portrait_anim** | Procedura scenek i paneli dialogowych VN (`cine_draw_portrait_anim`) |
| 151 | **cine_draw_dialogue_panel** | Procedura scenek i paneli dialogowych VN (`cine_draw_dialogue_panel`) |
| 200 | **cine_print_n_5x7** | Procedura scenek i paneli dialogowych VN (`cine_print_n_5x7`) |
| 244 | **cine_set_dialogue** | Procedura scenek i paneli dialogowych VN (`cine_set_dialogue`) |
| 252 | **cine_update_and_draw** | Procedura scenek i paneli dialogowych VN (`cine_update_and_draw`) |

## `engine/particle_trail.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 24 | **ptrail_reset** | Podprocedura modułu `particle_trail.i` |
| 45 | **ptrail_emit_twin_nozzles** | Podprocedura modułu `particle_trail.i` |
| 178 | **ptrail_update_and_draw** | Podprocedura modułu `particle_trail.i` |

## `engine/paula_hal.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 14 | **paula14_init** | Procedura 14-bitowego podsystemu audio Paula (`paula14_init`) |

## `engine/paula_mixer.i` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 8 | **p14_fill_mus_blk** | Wewnętrzna procedura buforowania audio 14-bit (`p14_fill_mus_blk`) |
| 37 | **p14_trigger_sfx** | Wewnętrzna procedura buforowania audio 14-bit (`p14_trigger_sfx`) |
| 160 | **pt_music** | Procedura odtwarzacza ProTracker (`pt_music`) |
| 161 | **paula14_mix_frame** | Procedura 14-bitowego podsystemu audio Paula (`paula14_mix_frame`) |

## `engine/planar_shadow.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **project_planar_shadows_3d** | Podprocedura modułu `planar_shadow.i` |
| 179 | **draw_shadow_mesh_v2** | Podprocedura modułu `planar_shadow.i` |
| 276 | **draw_shadow_z_tri** | Podprocedura modułu `planar_shadow.i` |

## `engine/pt_player.i` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **pt_init** | Procedura odtwarzacza ProTracker (`pt_init`) |
| 58 | **pt_music** | Procedura odtwarzacza ProTracker (`pt_music`) |
| 199 | **pt_wait_raster** | Procedura odtwarzacza ProTracker (`pt_wait_raster`) |
| 208 | **vbl_irq_handler** | Podprocedura modułu `pt_player.i` |

## `engine/realtime_3d.i` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 1 | **render_realtime_3d** | Podprocedura modułu `realtime_3d.i` |
| 55 | **decode_splash_to_draw_bpl** | Podprocedura modułu `realtime_3d.i` |
| 90 | **copy_draw_to_disp_bpl** | Podprocedura modułu `realtime_3d.i` |
| 108 | **clear_both_bpl_buffers** | Podprocedura modułu `realtime_3d.i` |

## `engine/scene_player.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 4 | **play_vector_frame** | Podprocedura modułu `scene_player.i` |
| 29 | **update_copper_sky** | Podprocedura modułu `scene_player.i` |

## `engine/sincos_tab.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **sin_tab** | Podprocedura modułu `sincos_tab.i` |

## `engine/sys_amiga/demo_scenes.i` (9)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 1 | **scene_timeline_table** | Podprocedura modułu `demo_scenes.i` |
| 12 | **demo_act1_flyin** | Podprocedura modułu `demo_scenes.i` |
| 36 | **demo_act2_orbit_zsort** | Podprocedura modułu `demo_scenes.i` |
| 56 | **demo_act3_hero_closeup** | Podprocedura modułu `demo_scenes.i` |
| 75 | **draw_256_starfield** | Podprocedura modułu `demo_scenes.i` |
| 148 | **draw_orbiting_lights** | Podprocedura modułu `demo_scenes.i` |
| 178 | **render_zsorted_hero** | Podprocedura modułu `demo_scenes.i` |
| 313 | **proj_uv_160** | Podprocedura modułu `demo_scenes.i` |
| 351 | **draw_256_firefly** | Podprocedura modułu `demo_scenes.i` |

## `engine/sys_amiga/demo_v2_scene.i` (16)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 1 | **demo_act0_v2_zbuffer** | Podprocedura modułu `demo_v2_scene.i` |
| 85 | **v2_cube_verts** | Podprocedura modułu `demo_v2_scene.i` |
| 95 | **v2_cube_mesh** | Podprocedura modułu `demo_v2_scene.i` |
| 134 | **v2_octa_verts** | Podprocedura modułu `demo_v2_scene.i` |
| 142 | **v2_octa_mesh** | Podprocedura modułu `demo_v2_scene.i` |
| 169 | **v2_tex_bank** | Podprocedura modułu `demo_v2_scene.i` |
| 172 | **demo_act0b_v2_gouraud_torus** | Podprocedura modułu `demo_v2_scene.i` |
| 241 | **v2_chrome_bank** | Podprocedura modułu `demo_v2_scene.i` |
| 244 | **demo_act0c_v2_planetary** | Podprocedura modułu `demo_v2_scene.i` |
| 424 | **v2_sat_verts** | Podprocedura modułu `demo_v2_scene.i` |
| 434 | **demo_act0d_v2_cam_flythrough** | Podprocedura modułu `demo_v2_scene.i` |
| 502 | **demo_act0e_v2_shuttle** | Podprocedura modułu `demo_v2_scene.i` |
| 604 | **demo_act0f_v2_morph** | Podprocedura modułu `demo_v2_scene.i` |
| 689 | **v2_png_tex_bank** | Podprocedura modułu `demo_v2_scene.i` |
| 692 | **demo_act0g_v2_terrain** | Podprocedura modułu `demo_v2_scene.i` |
| 752 | **demo_act0h_v2_net_obj** | Podprocedura modułu `demo_v2_scene.i` |

## `engine/sys_amiga/imported_mesh.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **imported_mesh** | Podprocedura modułu `imported_mesh.i` |

## `engine/sys_amiga/main.s` (8)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 25 | **start** | Podprocedura modułu `main.s` |
| 39 | **mainloop** | Podprocedura modułu `main.s` |
| 61 | **shutdown** | Podprocedura modułu `main.s` |
| 63 | **exit_program** | Podprocedura modułu `main.s` |
| 127 | **sin_tab** | Podprocedura modułu `main.s` |
| 167 | **splash_pal_data** | Podprocedura modułu `main.s` |
| 169 | **splash_bpl_rle** | Podprocedura modułu `main.s` |
| 177 | **aura_vec_ipc_ctx** | Podprocedura modułu `main.s` |

## `engine/sys_amiga/morph_target.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 3 | **torus3d_morph_target** | Podprocedura modułu `morph_target.i` |

## `engine/sys_amiga/net_obj_mesh.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **netobj3d_verts** | Podprocedura modułu `net_obj_mesh.i` |
| 514 | **netobj3d_norms** | Podprocedura modułu `net_obj_mesh.i` |
| 1023 | **netobj3d_env_mesh** | Podprocedura modułu `net_obj_mesh.i` |

## `engine/sys_amiga/shuttle_mesh.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **shuttle3d_verts** | Podprocedura modułu `shuttle_mesh.i` |
| 289 | **shuttle3d_norms** | Podprocedura modułu `shuttle_mesh.i` |
| 573 | **shuttle3d_env_mesh** | Podprocedura modułu `shuttle_mesh.i` |

## `engine/sys_amiga/torus_mesh.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **torus3d_verts** | Podprocedura modułu `torus_mesh.i` |
| 511 | **torus3d_norms** | Podprocedura modułu `torus_mesh.i` |
| 1017 | **torus3d_env_mesh** | Podprocedura modułu `torus_mesh.i` |

## `engine/terrain_3d.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 13 | **terrain_3d_init** | Podprocedura modułu `terrain_3d.i` |
| 52 | **render_3d_terrain_flyover** | Podprocedura modułu `terrain_3d.i` |

## `engine/thea1200_hw.i` (6)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **thea1200_init_hw** | Obsługa sprzętu i wejść THEA1200 (`thea1200_init_hw`) |
| 11 | **thea1200_read_peripherals** | Obsługa sprzętu i wejść THEA1200 (`thea1200_read_peripherals`) |
| 149 | **thea1200_trigger_shake** | Obsługa sprzętu i wejść THEA1200 (`thea1200_trigger_shake`) |
| 153 | **thea1200_trigger_hit** | Obsługa sprzętu i wejść THEA1200 (`thea1200_trigger_hit`) |
| 157 | **thea1200_draw_mouse_cursor** | Obsługa sprzętu i wejść THEA1200 (`thea1200_draw_mouse_cursor`) |
| 208 | **aga_apply_24bit_fade** | Podprocedura modułu `thea1200_hw.i` |

## `engine/vec3d_engine.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **init_fill_lut** | Podprocedura modułu `vec3d_engine.i` |
| 32 | **draw_polygon_mode** | Podprocedura modułu `vec3d_engine.i` |

## `engine/vec_cutscene_module.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 16 | **vec_play_ipc_cutscene** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_play_ipc_cutscene`) |
| 132 | **vec_launch_external_v130** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_launch_external_v130`) |

## `engine/vector_engine_unified.i` (13)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 6 | **vec_transform_hp_mesh** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_transform_hp_mesh`) |
| 163 | **vec_draw_gouraud_mesh** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_draw_gouraud_mesh`) |
| 232 | **vec_fill_gouraud_tri** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_fill_gouraud_tri`) |
| 420 | **vec_set_rot_y** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_set_rot_y`) |
| 425 | **vec_set_rot_xyz** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_set_rot_xyz`) |
| 531 | **vec_clear_nebula** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_clear_nebula`) |
| 560 | **vec_draw_beam** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_draw_beam`) |
| 600 | **vec_draw_particles** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_draw_particles`) |
| 681 | **vec_draw_letterbox** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_draw_letterbox`) |
| 704 | **vec_draw_stars** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_draw_stars`) |
| 771 | **vec_draw_3d_debris** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_draw_3d_debris`) |
| 853 | **vec_play_cutscene** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_play_cutscene`) |
| 1020 | **vec_morph_hp_mesh** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_morph_hp_mesh`) |

## `engine/voxel_space.i` (5)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 6 | **terrain_3d_init** | Podprocedura modułu `voxel_space.i` |
| 7 | **af_voxel_init_mission** | Podprocedura modułu `voxel_space.i` |
| 108 | **render_3d_terrain_flyover** | Podprocedura modułu `voxel_space.i` |
| 306 | **af_draw_3d_clouds** | Podprocedura modułu `voxel_space.i` |
| 466 | **af_cloud_table** | Podprocedura modułu `voxel_space.i` |

## `fs2_game/freespace2.s` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **start** | Podprocedura modułu `freespace2.s` |
| 58 | **mainloop** | Podprocedura modułu `freespace2.s` |
| 104 | **fs2_update_camera_matrix** | Aktualizuje logikę, fizykę lub AI w bieżącej klatce (`fs2_update_camera_matrix`) |

## `fs2_game/fs2_ai.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 21 | **fs2_update_shivan_ai** | Aktualizuje logikę, fizykę lub AI w bieżącej klatce (`fs2_update_shivan_ai`) |

## `fs2_game/fs2_assets.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 41 | **sin_tab** | Podprocedura modułu `fs2_assets.i` |
| 65 | **fs2_briefing_ipc** | Podprocedura modułu `fs2_assets.i` |

## `fs2_game/fs2_audio.i` (14)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **fs2_audio_init** | Podprocedura modułu `fs2_audio.i` |
| 8 | **fs2_audio_tick** | Podprocedura modułu `fs2_audio.i` |
| 17 | **fs2_play_laser_sfx** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_laser_sfx`) |
| 40 | **fs2_play_laser_hum** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_laser_hum`) |
| 50 | **fs2_play_msl_sfx** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_msl_sfx`) |
| 59 | **fs2_play_boom_sfx** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_boom_sfx`) |
| 68 | **fs2_play_radio_sfx** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_radio_sfx`) |
| 77 | **fs2_play_voice_engage** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_voice_engage`) |
| 86 | **fs2_play_voice_kill** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_voice_kill`) |
| 95 | **fs2_play_voice_alert** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_voice_alert`) |
| 104 | **fs2_play_voice_victory** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_voice_victory`) |
| 124 | **fs2_play_betty_hull** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_betty_hull`) |
| 133 | **fs2_play_betty_subspace** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_betty_subspace`) |
| 142 | **fs2_play_betty_comms** | Odtwarza efekt dźwiękowy lub komunikat (`fs2_play_betty_comms`) |

## `fs2_game/fs2_boot.i` (11)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 1 | **fs2_preload_disk_screens** | Podprocedura modułu `fs2_boot.i` |
| 70 | **fs2_load_savegame** | Wczytuje zasób gry z dysku (`fs2_load_savegame`) |
| 114 | **fs2_write_savegame** | Podprocedura modułu `fs2_boot.i` |
| 149 | **fs2_load_disk_music_buf** | Wczytuje zasób gry z dysku (`fs2_load_disk_music_buf`) |
| 168 | **fs2_select_intro_music** | Podprocedura modułu `fs2_boot.i` |
| 182 | **fs2_select_battle_music** | Podprocedura modułu `fs2_boot.i` |
| 202 | **fs2_load_disk_mission** | Wczytuje zasób gry z dysku (`fs2_load_disk_mission`) |
| 218 | **fs2_load_file_dos** | Wczytuje zasób gry z dysku (`fs2_load_file_dos`) |
| 260 | **fs2_load_disk_meshes** | Wczytuje zasób gry z dysku (`fs2_load_disk_meshes`) |
| 299 | **shutdown** | Podprocedura modułu `fs2_boot.i` |
| 302 | **exit_program** | Podprocedura modułu `fs2_boot.i` |

## `fs2_game/fs2_campaign_vp.i` (10)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **vp_m0_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 30 | **vp_m1_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 51 | **vp_m2_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 72 | **vp_m3_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 93 | **vp_m4_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 114 | **vp_m5_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 135 | **vp_m6_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 156 | **vp_m7_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 177 | **vp_m8_ships** | Podprocedura modułu `fs2_campaign_vp.i` |
| 198 | **vp_m9_ships** | Podprocedura modułu `fs2_campaign_vp.i` |

## `fs2_game/fs2_cockpit_3d.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **fs2_cockpit_verts** | Podprocedura modułu `fs2_cockpit_3d.i` |
| 427 | **fs2_cockpit_mesh** | Podprocedura modułu `fs2_cockpit_3d.i` |

## `fs2_game/fs2_cockpit_mesh.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **fs2_cockpit_verts** | Podprocedura modułu `fs2_cockpit_mesh.i` |
| 427 | **fs2_cockpit_mesh** | Podprocedura modułu `fs2_cockpit_mesh.i` |

## `fs2_game/fs2_flight.i` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **fs2_flight_init_6dof** | Podprocedura modułu `fs2_flight.i` |
| 24 | **fs2_flight_update_360** | Podprocedura modułu `fs2_flight.i` |
| 574 | **fs2_orthonormalize_cam** | Podprocedura modułu `fs2_flight.i` |
| 661 | **fs2_equalize_shields** | Podprocedura modułu `fs2_flight.i` |

## `fs2_game/fs2_fx_beams.i` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **fs2_draw_explosion_3d** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_explosion_3d`) |
| 199 | **fs2_draw_capital_beams_3d** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_capital_beams_3d`) |
| 253 | **fs2_render_beam_segment** | Renderuje warstwę graficzną 3D w buforze chunky (`fs2_render_beam_segment`) |

## `fs2_game/fs2_hp_models.i` (8)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **g_fs2_hercules_verts** | Podprocedura modułu `fs2_hp_models.i` |
| 83 | **g_fs2_hercules_tris** | Podprocedura modułu `fs2_hp_models.i` |
| 200 | **g_fs2_mara_verts** | Podprocedura modułu `fs2_hp_models.i` |
| 272 | **g_fs2_mara_tris** | Podprocedura modułu `fs2_hp_models.i` |
| 377 | **g_fs2_fenris_verts** | Podprocedura modułu `fs2_hp_models.i` |
| 463 | **g_fs2_fenris_tris** | Podprocedura modułu `fs2_hp_models.i` |
| 592 | **g_fs2_capital_verts** | Podprocedura modułu `fs2_hp_models.i` |
| 680 | **g_fs2_capital_tris** | Podprocedura modułu `fs2_hp_models.i` |

## `fs2_game/fs2_hud.i` (15)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **fs2_draw_cockpit_hud** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_cockpit_hud`) |
| 897 | **hud_draw_rect** | Podprocedura modułu `fs2_hud.i` |
| 925 | **hud_draw_strut** | Podprocedura modułu `fs2_hud.i` |
| 984 | **hud_mfd_box** | Podprocedura modułu `fs2_hud.i` |
| 1005 | **fs2_draw_mini_text** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_mini_text`) |
| 1042 | **fs2_draw_pad_badge** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_pad_badge`) |
| 1147 | **fs2_draw_pad_hint** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_pad_hint`) |
| 1152 | **fs2_u16_to_3dec** | Podprocedura modułu `fs2_hud.i` |
| 1170 | **hud_fnt5x5** | Podprocedura modułu `fs2_hud.i` |
| 1183 | **hud_arc_offsets** | Podprocedura modułu `fs2_hud.i` |
| 1200 | **hud_ico2d_fgt** | Podprocedura modułu `fs2_hud.i` |
| 1217 | **hud_ico2d_bmb** | Podprocedura modułu `fs2_hud.i` |
| 1234 | **hud_ico2d_cap** | Podprocedura modułu `fs2_hud.i` |
| 1263 | **fs2_draw_tech_demo_banner** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_tech_demo_banner`) |
| 1287 | **td_titles** | Podprocedura modułu `fs2_hud.i` |

## `fs2_game/fs2_input.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **vbl_poll_kbd_lmb** | Podprocedura modułu `fs2_input.i` |
| 39 | **input_update_controls** | Podprocedura modułu `fs2_input.i` |

## `fs2_game/fs2_intro.i` (16)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **vec_play_intro** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_play_intro`) |
| 168 | **vec_play_jump** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_play_jump`) |
| 208 | **vec_play_victory** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_play_victory`) |
| 346 | **g_fs2_hercules_verts** | Podprocedura modułu `fs2_intro.i` |
| 611 | **g_fs2_hercules_tris** | Podprocedura modułu `fs2_intro.i` |
| 702 | **g_fs2_mara_verts** | Podprocedura modułu `fs2_intro.i` |
| 967 | **g_fs2_mara_tris** | Podprocedura modułu `fs2_intro.i` |
| 1058 | **g_fs2_fenris_verts** | Podprocedura modułu `fs2_intro.i` |
| 1323 | **g_fs2_fenris_tris** | Podprocedura modułu `fs2_intro.i` |
| 1414 | **g_fs2_capital_verts** | Podprocedura modułu `fs2_intro.i` |
| 1679 | **g_fs2_capital_tris** | Podprocedura modułu `fs2_intro.i` |
| 1770 | **g_af_coriolis_verts** | Podprocedura modułu `fs2_intro.i` |
| 2035 | **g_af_coriolis_tris** | Podprocedura modułu `fs2_intro.i` |
| 2126 | **g_af_jumpgate_verts** | Podprocedura modułu `fs2_intro.i` |
| 2391 | **g_af_jumpgate_tris** | Podprocedura modułu `fs2_intro.i` |
| 2482 | **vec_intro_rgb32** | Procedura wektorowa 3D lub efektów kosmicznych (`vec_intro_rgb32`) |

## `fs2_game/fs2_math_fso.i` (6)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 11 | **fso_g3_rotate_and_project** | Podprocedura modułu `fs2_math_fso.i` |
| 65 | **fso_draw_3d_starfield** | Podprocedura modułu `fs2_math_fso.i` |
| 138 | **fso_calc_bolt_vectors** | Podprocedura modułu `fs2_math_fso.i` |
| 305 | **fso_vm_vec_dot** | Podprocedura modułu `fs2_math_fso.i` |
| 323 | **fso_fvi_ray_sphere** | Podprocedura modułu `fs2_math_fso.i` |
| 424 | **fso_ai_check_firing_cone** | Podprocedura modułu `fs2_math_fso.i` |

## `fs2_game/fs2_models.i` (33)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **fs2_hercules_verts** | Podprocedura modułu `fs2_models.i` |
| 475 | **fs2_hercules_mesh** | Podprocedura modułu `fs2_models.i` |
| 1500 | **fs2_mara_verts** | Podprocedura modułu `fs2_models.i` |
| 1925 | **fs2_mara_mesh** | Podprocedura modułu `fs2_models.i` |
| 2788 | **fs2_fenris_verts** | Podprocedura modułu `fs2_models.i` |
| 4422 | **fs2_fenris_mesh** | Podprocedura modułu `fs2_models.i` |
| 8058 | **fs2_fenris_lod1_verts** | Podprocedura modułu `fs2_models.i` |
| 8145 | **fs2_fenris_lod1_mesh** | Podprocedura modułu `fs2_models.i` |
| 8408 | **fs2_fenris_lodm_verts** | Podprocedura modułu `fs2_models.i` |
| 8695 | **fs2_fenris_lodm_mesh** | Podprocedura modułu `fs2_models.i` |
| 9548 | **fs2_capital_verts** | Podprocedura modułu `fs2_models.i` |
| 11391 | **fs2_capital_mesh** | Podprocedura modułu `fs2_models.i` |
| 15421 | **fs2_capital_lod1_verts** | Podprocedura modułu `fs2_models.i` |
| 15511 | **fs2_capital_lod1_mesh** | Podprocedura modułu `fs2_models.i` |
| 15774 | **fs2_capital_lodm_verts** | Podprocedura modułu `fs2_models.i` |
| 16096 | **fs2_capital_lodm_mesh** | Podprocedura modułu `fs2_models.i` |
| 16949 | **fs2_nephilim_verts** | Podprocedura modułu `fs2_models.i` |
| 17448 | **fs2_nephilim_mesh** | Podprocedura modułu `fs2_models.i` |
| 18748 | **fs2_deimos_verts** | Podprocedura modułu `fs2_models.i` |
| 20145 | **fs2_deimos_mesh** | Podprocedura modułu `fs2_models.i` |
| 22952 | **fs2_deimos_lod1_verts** | Podprocedura modułu `fs2_models.i` |
| 23049 | **fs2_deimos_lod1_mesh** | Podprocedura modułu `fs2_models.i` |
| 23312 | **fs2_deimos_lodm_verts** | Podprocedura modułu `fs2_models.i` |
| 23702 | **fs2_deimos_lodm_mesh** | Podprocedura modułu `fs2_models.i` |
| 24552 | **fs2_type_fuel_pts** | Podprocedura modułu `fs2_models.i` |
| 24554 | **fs2_ship_guns** | Podprocedura modułu `fs2_models.i` |
| 24579 | **fs2_ship_eyes** | Podprocedura modułu `fs2_models.i` |
| 24590 | **fs2_hercules_lod1_verts** | Podprocedura modułu `fs2_models.i` |
| 24642 | **fs2_hercules_lod1_mesh** | Podprocedura modułu `fs2_models.i` |
| 24783 | **fs2_mara_lod1_verts** | Podprocedura modułu `fs2_models.i` |
| 24832 | **fs2_mara_lod1_mesh** | Podprocedura modułu `fs2_models.i` |
| 24931 | **fs2_nephilim_lod1_verts** | Podprocedura modułu `fs2_models.i` |
| 24987 | **fs2_nephilim_lod1_mesh** | Podprocedura modułu `fs2_models.i` |

## `fs2_game/fs2_prologue.i` (15)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 3 | **fs2_run_full_prologue** | Podprocedura modułu `fs2_prologue.i` |
| 24 | **fs2_run_mission_briefings** | Podprocedura modułu `fs2_prologue.i` |
| 45 | **ui_reset_cam** | Podprocedura modułu `fs2_prologue.i` |
| 61 | **fs2_stage_intro_video** | Podprocedura modułu `fs2_prologue.i` |
| 438 | **fs2_stage_main_hall** | Podprocedura modułu `fs2_prologue.i` |
| 655 | **fs2_stage_cmd_briefing** | Podprocedura modułu `fs2_prologue.i` |
| 880 | **fs2_cycle_mission** | Podprocedura modułu `fs2_prologue.i` |
| 889 | **ui_clear_zbuf** | Podprocedura modułu `fs2_prologue.i` |
| 898 | **ui_set_rot_y** | Podprocedura modułu `fs2_prologue.i` |
| 920 | **ui_draw_panel** | Podprocedura modułu `fs2_prologue.i` |
| 951 | **fs2_draw_mouse_cursor** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_mouse_cursor`) |
| 985 | **fs2_wait_release** | Podprocedura modułu `fs2_prologue.i` |
| 1019 | **fs2_get_pilot_rank_ptr** | Podprocedura modułu `fs2_prologue.i` |
| 1084 | **fs2_stage_chapter1_outro** | Podprocedura modułu `fs2_prologue.i` |
| 1127 | **fs2_stage_campaign_finale** | Podprocedura modułu `fs2_prologue.i` |

## `fs2_game/fs2_ptplayer.i` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **pt_init** | Procedura odtwarzacza ProTracker (`pt_init`) |
| 57 | **pt_music** | Procedura odtwarzacza ProTracker (`pt_music`) |
| 196 | **pt_wait_raster** | Procedura odtwarzacza ProTracker (`pt_wait_raster`) |
| 205 | **vbl_irq_handler** | Podprocedura modułu `fs2_ptplayer.i` |

## `fs2_game/fs2_rules.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 93 | **fs2_check_defeat** | Sprawdza warunki zwycięstwa lub porażki (`fs2_check_defeat`) |

## `fs2_game/fs2_sintab10.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 3 | **sin_tab_1024** | Podprocedura modułu `fs2_sintab10.i` |

## `fs2_game/fs2_story_data.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 8 | **fs2_camp_vic_ptrs** | Podprocedura modułu `fs2_story_data.i` |

## `fs2_game/fs2_texgen.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 2 | **fs2_build_ship_textures** | Podprocedura modułu `fs2_texgen.i` |
| 14 | **fs2_texbank_src** | Podprocedura modułu `fs2_texgen.i` |

## `fs2_game/fs2_title.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 23 | **fs2_show_title_screen** | Podprocedura modułu `fs2_title.i` |
| 103 | **fs2_check_victory** | Sprawdza warunki zwycięstwa lub porażki (`fs2_check_victory`) |

## `fs2_game/fs2_weapons.i` (7)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 10 | **fs2_add_hitscan_beam_ents** | Podprocedura modułu `fs2_weapons.i` |
| 33 | **fs2_draw_hitscan_beams** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_hitscan_beams`) |
| 139 | **fs2_draw_pbeam_seg** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_pbeam_seg`) |
| 195 | **fs2_spawn_player_bolts** | Podprocedura modułu `fs2_weapons.i` |
| 328 | **fs2_spawn_missile** | Podprocedura modułu `fs2_weapons.i` |
| 392 | **fs2_spawn_enemy_bolt** | Podprocedura modułu `fs2_weapons.i` |
| 541 | **fs2_update_and_draw_bolts** | Aktualizuje logikę, fizykę lub AI w bieżącej klatce (`fs2_update_and_draw_bolts`) |

## `fs2_game/fs2_world.i` (14)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 7 | **fs2_render_space_skybox** | Renderuje warstwę graficzną 3D w buforze chunky (`fs2_render_space_skybox`) |
| 100 | **fs2_update_and_draw_world** | Aktualizuje logikę, fizykę lub AI w bieżącej klatce (`fs2_update_and_draw_world`) |
| 666 | **fs2_cycle_next_enemy** | Podprocedura modułu `fs2_world.i` |
| 685 | **fs2_target_nearest_enemy** | Podprocedura modułu `fs2_world.i` |
| 736 | **fs2_draw_target_and_lead** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_target_and_lead`) |
| 916 | **fs2_project_pt_3d** | Podprocedura modułu `fs2_world.i` |
| 919 | **fs2_init_campaign_mission** | Inicjalizuje podsystem gry (`fs2_init_campaign_mission`) |
| 1002 | **fs2_mission_director** | Podprocedura modułu `fs2_world.i` |
| 1144 | **fs2_draw_subspace_vortex** | Renderuje element HUD lub sceny 2D/3D (`fs2_draw_subspace_vortex`) |
| 1260 | **fs2_starfield_3d** | Podprocedura modułu `fs2_world.i` |
| 1392 | **fs2_radar_ring_verts** | Podprocedura modułu `fs2_world.i` |
| 1409 | **fs2_radar_ring_tris** | Podprocedura modułu `fs2_world.i` |
| 1430 | **fs2_turret_verts** | Podprocedura modułu `fs2_world.i` |
| 1441 | **fs2_turret_tris** | Podprocedura modułu `fs2_world.i` |

## `fs2_game/solaris_ai.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 10 | **solaris_ai_step** | Podprocedura modułu `solaris_ai.i` |

## `fs2_game/solaris_events.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 10 | **solaris_events_reset** | Podprocedura modułu `solaris_events.i` |
| 15 | **solaris_events_step** | Podprocedura modułu `solaris_events.i` |

## `fs2_game/solaris_obj.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 41 | **solaris_sync_from_legacy** | Podprocedura modułu `solaris_obj.i` |
| 133 | **solaris_sync_to_legacy** | Podprocedura modułu `solaris_obj.i` |

## `fs2_game/solaris_physics.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 8 | **solaris_physics_step** | Podprocedura modułu `solaris_physics.i` |

## `fs2_game/solaris_techdemo.i` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 17 | **solaris_run_techdemo** | Podprocedura modułu `solaris_techdemo.i` |
| 591 | **td_fleet_tbl** | Podprocedura modułu `solaris_techdemo.i` |

## `fs2_game/solaris_tpp.i` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 10 | **solaris_tpp_enter** | Podprocedura modułu `solaris_tpp.i` |

## `tools/build_fs2.py` (5)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 4 | **write_lha_archive** | Funkcja narzędziowa `build_fs2.py` |
| 36 | **write_whdload_info** | Funkcja narzędziowa `build_fs2.py` |
| 45 | **pad_hunk_bodies** | Funkcja narzędziowa `build_fs2.py` |
| 73 | **build_fs2** | Funkcja narzędziowa `build_fs2.py` |
| 223 | **write_bootable_hdf** | Funkcja narzędziowa `build_fs2.py` |

## `tools/code_cop.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 4 | **run_audit** | Funkcja narzędziowa `code_cop.py` |

## `tools/code_police.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 44 | **scan** | Funkcja narzędziowa `code_police.py` |

## `tools/export_solaris_disk.py` (8)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 79 | **clean_txt** | Funkcja narzędziowa `export_solaris_disk.py` |
| 86 | **translate_to_pl** | Funkcja narzędziowa `export_solaris_disk.py` |
| 92 | **pad_cstr** | Funkcja narzędziowa `export_solaris_disk.py` |
| 96 | **parse_vn_lines** | Funkcja narzędziowa `export_solaris_disk.py` |
| 112 | **parse_xstr_list** | Funkcja narzędziowa `export_solaris_disk.py` |
| 130 | **parse_ships** | Funkcja narzędziowa `export_solaris_disk.py` |
| 180 | **get_campaign_mission_list** | Funkcja narzędziowa `export_solaris_disk.py` |
| 191 | **export_missions** | Funkcja narzędziowa `export_solaris_disk.py` |

## `tools/fetch_open_pack.py` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **http_get** | Funkcja narzędziowa `fetch_open_pack.py` |
| 14 | **fetch_pack** | Funkcja narzędziowa `fetch_open_pack.py` |

## `tools/fs2_ai_extract.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 8 | **parse_ai_tables** | Funkcja narzędziowa `fs2_ai_extract.py` |

## `tools/fs2_mission_parser.py` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 4 | **Odczytuje** | Funkcja narzędziowa `fs2_mission_parser.py` |
| 11 | **parse_fs2_mission** | Funkcja narzędziowa `fs2_mission_parser.py` |

## `tools/fs2_mod_builder.py` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 4 | **Uzycie** | Funkcja narzędziowa `fs2_mod_builder.py` |
| 13 | **run_step** | Funkcja narzędziowa `fs2_mod_builder.py` |
| 18 | **pack_lha** | Funkcja narzędziowa `fs2_mod_builder.py` |
| 32 | **main** | Funkcja narzędziowa `fs2_mod_builder.py` |

## `tools/fs2_pof_extract.py` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **list_vp_pofs** | Funkcja narzędziowa `fs2_pof_extract.py` |
| 17 | **read_vp_file** | Funkcja narzędziowa `fs2_pof_extract.py` |
| 29 | **parse_pof_full** | Funkcja narzędziowa `fs2_pof_extract.py` |
| 334 | **export_models** | Funkcja narzędziowa `fs2_pof_extract.py` |

## `tools/fs2_story_extract.py` (8)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 11 | **clean_line** | Funkcja narzędziowa `fs2_story_extract.py` |
| 18 | **wrap_lines** | Funkcja narzędziowa `fs2_story_extract.py` |
| 37 | **read_vp_entry** | Funkcja narzędziowa `fs2_story_extract.py` |
| 58 | **parse_tstrings** | Funkcja narzędziowa `fs2_story_extract.py` |
| 67 | **resolve_xstr** | Funkcja narzędziowa `fs2_story_extract.py` |
| 75 | **parse_campaign_missions** | Funkcja narzędziowa `fs2_story_extract.py` |
| 95 | **extract_mission_texts** | Funkcja narzędziowa `fs2_story_extract.py` |
| 127 | **build_story_assets** | Funkcja narzędziowa `fs2_story_extract.py` |

## `tools/fs2_tbl_extract.py` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 5 | **read_vp_text** | Funkcja narzędziowa `fs2_tbl_extract.py` |
| 17 | **extract_block** | Funkcja narzędziowa `fs2_tbl_extract.py` |
| 30 | **num_first** | Funkcja narzędziowa `fs2_tbl_extract.py` |
| 34 | **main** | Funkcja narzędziowa `fs2_tbl_extract.py` |

## `tools/gen_wiki.py` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 51 | **desc_of** | Funkcja narzędziowa `gen_wiki.py` |
| 57 | **generate** | Funkcja narzędziowa `gen_wiki.py` |

## `tools/import_mod_pack.py` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 8 | **clean_hud_str** | Funkcja narzędziowa `import_mod_pack.py` |
| 13 | **parse_fs2_mission** | Funkcja narzędziowa `import_mod_pack.py` |
| 58 | **collect_files** | Funkcja narzędziowa `import_mod_pack.py` |
| 81 | **import_pack** | Funkcja narzędziowa `import_mod_pack.py` |

## `tools/import_solaris_missions.py` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 57 | **parse_mission** | Funkcja narzędziowa `import_solaris_missions.py` |
| 170 | **main** | Funkcja narzędziowa `import_solaris_missions.py` |

## `tools/import_solaris_paks.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 66 | **main** | Funkcja narzędziowa `import_solaris_paks.py` |

## `tools/pof_reader.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 3 | **read_pof_metadata** | Funkcja narzędziowa `pof_reader.py` |

## `tools/qa_solaris_audit.py` (13)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 6 | **Sprawdza** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 27 | **ok** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 31 | **fail** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 36 | **warn** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 41 | **check_missions** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 77 | **check_paks** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 93 | **check_music** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 112 | **check_sfx** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 133 | **check_models** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 187 | **check_baremetal** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 214 | **check_releases** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 236 | **check_wiki** | Funkcja narzędziowa `qa_solaris_audit.py` |
| 246 | **main** | Funkcja narzędziowa `qa_solaris_audit.py` |

## `tools/solaris_audio_import.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 6 | **convert_wav_to_sfx16** | Funkcja narzędziowa `solaris_audio_import.py` |

## `tools/solaris_pof_exporter.py` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 27 | **_cluster_lod** | Funkcja narzędziowa `solaris_pof_exporter.py` |
| 103 | **export_all** | Funkcja narzędziowa `solaris_pof_exporter.py` |

## `tools/texbank_builder.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 3 | **build_texbank_128** | Funkcja narzędziowa `texbank_builder.py` |

## `tools/workbench/wb_importers.py` (3)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **list_pack_assets** | Funkcja narzędziowa `wb_importers.py` |
| 21 | **import_pof_to_slot** | Funkcja narzędziowa `wb_importers.py` |
| 42 | **import_image_to_bank** | Funkcja narzędziowa `wb_importers.py` |

## `tools/workbench/wb_io.py` (2)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 9 | **parse_models** | Funkcja narzędziowa `wb_io.py` |
| 25 | **save_state** | Funkcja narzędziowa `wb_io.py` |

## `tools/workbench/wb_server.py` (4)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 8 | **load_state** | Funkcja narzędziowa `wb_server.py` |
| 13 | **Handler** | Funkcja narzędziowa `wb_server.py` |
| 50 | **ReuseTCPServer** | Funkcja narzędziowa `wb_server.py` |
| 53 | **run_workbench** | Funkcja narzędziowa `wb_server.py` |

## `tools/workbench/wb_subobjects.py` (1)

| Linia | Procedura | Opis działania |
|---:|---|---|
| 3 | **build_subobject** | Funkcja narzędziowa `wb_subobjects.py` |

