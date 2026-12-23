**Nawigacja:** [Strona Główna](Home.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md) | [Architektura](Architecture.md) | [WHDLoad (`whdload.i`)](WHDLoad-HAL.md)

---

# Stałe i rejestry (`equ`) (123)

| Plik | Linia | Stała | Wartość | Opis |
|---|---:|---|---|---|
| `engine/aura3d_particles.i` | [6](code://engine/aura3d_particles.i:6) | **A3D_MAX_PART** | `64` |  |
| `engine/aura3d_particles.i` | [7](code://engine/aura3d_particles.i:7) | **A3D_PART_SIZE** | `24` | x.l(0), y.l(4), z.l(8), vx.w(12), vy.w(14), vz.w(16), life.w(18), col.b(20), pad.b(21) |
| `engine/copper_sky.i` | [1](code://engine/copper_sky.i:1) | **BPLCON3** | `$106` |  |
| `engine/copper_sky.i` | [2](code://engine/copper_sky.i:2) | **COLOR00** | `$180` |  |
| `engine/copper_sky.i` | [12](code://engine/copper_sky.i:12) | **SKY_LINES** | `256` | pelne 256 linii PAL od $2c (44) do $12b (299) |
| `engine/copper_sky.i` | [13](code://engine/copper_sky.i:13) | **SKY_VSTART** | `$2c` |  |
| `engine/copper_sky.i` | [15](code://engine/copper_sky.i:15) | **SKY_LINES** | `228` | od $38 (56) do $11b (283) |
| `engine/copper_sky.i` | [16](code://engine/copper_sky.i:16) | **SKY_VSTART** | `$38` |  |
| `engine/engine_ipc.i` | [7](code://engine/engine_ipc.i:7) | **IPC_MAGIC_ID** | `$56454354` | "VECT" - sygnatura kontrolna protokolu |
| `engine/engine_ipc.i` | [8](code://engine/engine_ipc.i:8) | **IPC_ABI_VER** | `$0002` | Wersja 2.0 (640x480 + wyrownanie 4B) |
| `engine/engine_ipc.i` | [10](code://engine/engine_ipc.i:10) | **IPC_MODE_HI** | `0` | Planarny + 64-bitowy Blitter AA / Hi-Res |
| `engine/engine_ipc.i` | [11](code://engine/engine_ipc.i:11) | **IPC_MODE_COLOR** | `1` | Wielokolorowy Eon C2P + Dynamiczny Copper |
| `engine/engine_ipc.i` | [12](code://engine/engine_ipc.i:12) | **IPC_MODE_640X480** | `2` | Zunifikowany tryb 640x480 Non-Interlaced 256c |
| `engine/engine_ipc.i` | [14](code://engine/engine_ipc.i:14) | **IPC_F_STANDALONE** | `0` | Pelne przejecie sprzetu przez silnik |
| `engine/engine_ipc.i` | [15](code://engine/engine_ipc.i:15) | **IPC_F_EMBEDDED** | `1` | Wspoldzieli bufory Chip/Fast RAM i VBL |
| `engine/engine_ipc.i` | [16](code://engine/engine_ipc.i:16) | **IPC_F_KEEP_AUDIO** | `2` | Nie resetuje DMA audio / kontynuuje .MOD |
| `engine/engine_ipc.i` | [17](code://engine/engine_ipc.i:17) | **IPC_F_ALLOW_SKIP** | `4` | Zezwala na przerwanie przez Fire / LMB / ESC |
| `engine/engine_ipc.i` | [19](code://engine/engine_ipc.i:19) | **IPC_ST_OK** | `0` | Odtworzono do konca |
| `engine/engine_ipc.i` | [20](code://engine/engine_ipc.i:20) | **IPC_ST_SKIPPED** | `1` | Przerwane przez uzytkownika |
| `engine/engine_ipc.i` | [21](code://engine/engine_ipc.i:21) | **IPC_ST_CHOICE** | `2` | Uzytkownik wybral opcje (IPC_CHOICE_OUT = 1 lub 2) |
| `engine/engine_ipc.i` | [22](code://engine/engine_ipc.i:22) | **IPC_ST_ERR_MAGIC** | `-1` | Nieprawidlowy naglowek "VECT" |
| `engine/engine_ipc.i` | [23](code://engine/engine_ipc.i:23) | **IPC_ST_ERR_VER** | `-2` | Niezgodna wersja ABI |
| `engine/engine_ipc.i` | [26](code://engine/engine_ipc.i:26) | **IPC_MAGIC** | `0` | .l musi wynosic "VECT" ($56454354) |
| `engine/engine_ipc.i` | [27](code://engine/engine_ipc.i:27) | **IPC_VERSION** | `4` | .w musi wynosic IPC_ABI_VER ($0002) |
| `engine/engine_ipc.i` | [28](code://engine/engine_ipc.i:28) | **IPC_MODE** | `6` | .w IPC_MODE_HI / COLOR / 640X480 |
| `engine/engine_ipc.i` | [29](code://engine/engine_ipc.i:29) | **IPC_FLAGS** | `8` | .w maska bitowa IPC_F_* |
| `engine/engine_ipc.i` | [30](code://engine/engine_ipc.i:30) | **IPC_FRAME_CNT** | `10` | .w liczba klatek do odtworzenia |
| `engine/engine_ipc.i` | [31](code://engine/engine_ipc.i:31) | **IPC_AUDIO_TYPE** | `12` | .w 0=brak, 1=ProTracker .MOD, 2=Strumien PCM |
| `engine/engine_ipc.i` | [32](code://engine/engine_ipc.i:32) | **IPC_ACTIVE_BUF** | `14` | .w indeks aktywnego bufora ekranu (0 lub 1) |
| `engine/engine_ipc.i` | [35](code://engine/engine_ipc.i:35) | **IPC_SCENE_PTR** | `16` | .l wskaznik na tablice klatek (0 = wbudowana) |
| `engine/engine_ipc.i` | [36](code://engine/engine_ipc.i:36) | **IPC_PAL_PTR** | `20` | .l wskaznik na palete 24-bit AGA (0 = domyslna) |
| `engine/engine_ipc.i` | [37](code://engine/engine_ipc.i:37) | **IPC_AUDIO_PTR** | `24` | .l wskaznik na dane .MOD lub bufor PCM (0 = brak) |
| `engine/engine_ipc.i` | [38](code://engine/engine_ipc.i:38) | **IPC_SCRIPT_PTR** | `28` | .l wskaznik na tablice napisow/cue_table |
| `engine/engine_ipc.i` | [39](code://engine/engine_ipc.i:39) | **IPC_TEXTS_PTR** | `32` | .l wskaznik na tablice tekstow |
| `engine/engine_ipc.i` | [40](code://engine/engine_ipc.i:40) | **IPC_CHUNKY_PTR** | `36` | .l wspoldzielony bufor chunky 640x480 (307200 B) |
| `engine/engine_ipc.i` | [41](code://engine/engine_ipc.i:41) | **IPC_BPL0_PTR** | `40` | .l wspoldzielony ekran Chip RAM #0 (307200 B) |
| `engine/engine_ipc.i` | [42](code://engine/engine_ipc.i:42) | **IPC_BPL1_PTR** | `44` | .l wspoldzielony ekran Chip RAM #1 (307200 B) |
| `engine/engine_ipc.i` | [43](code://engine/engine_ipc.i:43) | **IPC_SEED_IN** | `48` | .l 32-bitowe ziarno / kontekst swiata od gry |
| `engine/engine_ipc.i` | [46](code://engine/engine_ipc.i:46) | **IPC_STATUS_OUT** | `52` | .w kod zakonczenia (IPC_ST_*) |
| `engine/engine_ipc.i` | [47](code://engine/engine_ipc.i:47) | **IPC_CHOICE_OUT** | `54` | .w decyzja gracza (0=brak, 1=Opcja 1, 2=Opcja 2) |
| `engine/engine_ipc.i` | [48](code://engine/engine_ipc.i:48) | **IPC_LAST_FRAME** | `56` | .w numer ostatniej wyswietlonej klatki |
| `engine/engine_ipc.i` | [49](code://engine/engine_ipc.i:49) | **IPC_MOD_POS_OUT** | `58` | .w pozycja utworu .MOD przy wyjsciu |
| `engine/engine_ipc.i` | [50](code://engine/engine_ipc.i:50) | **IPC_PARAM_OUT** | `60` | .l wynik / zaktualizowany stan zwracany do gry |
| `engine/engine_ipc.i` | [51](code://engine/engine_ipc.i:51) | **IPC_BLOCK_SIZE** | `64` | Dokladnie 4 linie cache MC68040 (4 * 16B) |
| `engine/gfx_engine.i` | [2](code://engine/gfx_engine.i:2) | **CUSTOM** | `$dff000` |  |
| `engine/gfx_engine.i` | [3](code://engine/gfx_engine.i:3) | **INTENA** | `$09a` |  |
| `engine/gfx_engine.i` | [4](code://engine/gfx_engine.i:4) | **INTREQR** | `$01e` |  |
| `engine/gfx_engine.i` | [5](code://engine/gfx_engine.i:5) | **INTREQ** | `$09c` |  |
| `engine/gfx_engine.i` | [6](code://engine/gfx_engine.i:6) | **DMACON** | `$096` |  |
| `engine/gfx_engine.i` | [7](code://engine/gfx_engine.i:7) | **CIAAPRA** | `$bfe001` |  |
| `engine/hp_meshes.i` | [4](code://engine/hp_meshes.i:4) | **hp_coriolis_vcount** | `122` |  |
| `engine/hp_meshes.i` | [370](code://engine/hp_meshes.i:370) | **hp_falcon_vcount** | `86` |  |
| `engine/hp_meshes.i` | [592](code://engine/hp_meshes.i:592) | **hp_lucifer_vcount** | `78` |  |
| `engine/hp_meshes.i` | [804](code://engine/hp_meshes.i:804) | **hp_tunnel_vcount** | `100` |  |
| `engine/particle_trail.i` | [7](code://engine/particle_trail.i:7) | **PTRAIL_MAX** | `64` | potega 2 (64 czasteczki * 16B = 1024B) |
| `engine/particle_trail.i` | [8](code://engine/particle_trail.i:8) | **PTRAIL_MASK** | `(PTRAIL_MAX-1)` |  |
| `engine/particle_trail.i` | [9](code://engine/particle_trail.i:9) | **PTRAIL_LIFE** | `32` | czas zycia pojedynczej czasteczki |
| `engine/paula_hal.i` | [5](code://engine/paula_hal.i:5) | **P14_BUF_SMP** | `16384` | bufor dla efektow SFX / glosow (585 ms) |
| `engine/paula_hal.i` | [6](code://engine/paula_hal.i:6) | **P14_MUS_BLK** | `8192` | 8192 bajtow = 292 ms na polbufor muzyki (zero nadpisywania!) |
| `engine/sys_amiga/main.s` | [21](code://engine/sys_amiga/main.s:21) | **BPL_SIZE** | `40*256` |  |
| `engine/sys_amiga/net_obj_mesh.i` | [3](code://engine/sys_amiga/net_obj_mesh.i:3) | **netobj3d_vert_count** | `507` |  |
| `engine/sys_amiga/shuttle_mesh.i` | [3](code://engine/sys_amiga/shuttle_mesh.i:3) | **shuttle3d_vert_count** | `282` |  |
| `engine/sys_amiga/torus_mesh.i` | [3](code://engine/sys_amiga/torus_mesh.i:3) | **torus3d_vert_count** | `504` |  |
| `engine/terrain_3d.i` | [6](code://engine/terrain_3d.i:6) | **TER_COLS** | `20` |  |
| `engine/terrain_3d.i` | [7](code://engine/terrain_3d.i:7) | **TER_ROWS** | `16` |  |
| `engine/terrain_3d.i` | [9](code://engine/terrain_3d.i:9) | **TER_COLS** | `16` |  |
| `engine/terrain_3d.i` | [10](code://engine/terrain_3d.i:10) | **TER_ROWS** | `13` |  |
| `engine/thea1200_hw.i` | [146](code://engine/thea1200_hw.i:146) | **CD32B_RED** | `0` |  |
| `engine/thea1200_hw.i` | [147](code://engine/thea1200_hw.i:147) | **CD32B_BLUE** | `1` |  |
| `engine/thea1200_hw.i` | [148](code://engine/thea1200_hw.i:148) | **CD32B_GREEN** | `2` |  |
| `engine/thea1200_hw.i` | [149](code://engine/thea1200_hw.i:149) | **CD32B_YELLOW** | `3` |  |
| `engine/thea1200_hw.i` | [150](code://engine/thea1200_hw.i:150) | **CD32B_FORWARD** | `4` |  |
| `engine/thea1200_hw.i` | [151](code://engine/thea1200_hw.i:151) | **CD32B_REVERSE** | `5` |  |
| `engine/thea1200_hw.i` | [152](code://engine/thea1200_hw.i:152) | **CD32B_PLAY** | `6` |  |
| `engine/utility/tagitem.i` | [4](code://engine/utility/tagitem.i:4) | **TAG_DONE** | `0` |  |
| `engine/utility/tagitem.i` | [5](code://engine/utility/tagitem.i:5) | **TAG_END** | `0` |  |
| `engine/utility/tagitem.i` | [6](code://engine/utility/tagitem.i:6) | **TAG_IGNORE** | `1` |  |
| `engine/utility/tagitem.i` | [7](code://engine/utility/tagitem.i:7) | **TAG_MORE** | `2` |  |
| `engine/utility/tagitem.i` | [8](code://engine/utility/tagitem.i:8) | **TAG_SKIP** | `3` |  |
| `engine/utility/tagitem.i` | [9](code://engine/utility/tagitem.i:9) | **TAG_USER** | `1<<31` |  |
| `engine/whdload_slave.s` | [24](code://engine/whdload_slave.s:24) | **EXEC_B** | `$1000` |  |
| `engine/whdload_slave.s` | [25](code://engine/whdload_slave.s:25) | **GFX_B** | `$1400` |  |
| `engine/whdload_slave.s` | [26](code://engine/whdload_slave.s:26) | **INT_B** | `$1800` |  |
| `engine/whdload_slave.s` | [27](code://engine/whdload_slave.s:27) | **DOS_B** | `$1C00` |  |
| `engine/whdload_slave.s` | [28](code://engine/whdload_slave.s:28) | **COP_B** | `$20000` |  |
| `engine/whdload_slave.s` | [29](code://engine/whdload_slave.s:29) | **BPL0_B** | `$80000` |  |
| `engine/whdload_slave.s` | [30](code://engine/whdload_slave.s:30) | **BPL1_B** | `$D0000` |  |
| `fs2_game/freespace2.s` | [1](code://fs2_game/freespace2.s:1) | **BPL_SIZE** | `40*256` |  |
| `fs2_game/fs2_cockpit_3d.i` | [4](code://fs2_game/fs2_cockpit_3d.i:4) | **fs2_cockpit_vert_count** | `421` |  |
| `fs2_game/fs2_cockpit_mesh.i` | [4](code://fs2_game/fs2_cockpit_mesh.i:4) | **fs2_cockpit_vert_count** | `421` |  |
| `fs2_game/fs2_hp_models.i` | [4](code://fs2_game/fs2_hp_models.i:4) | **g_fs2_hercules_vcount** | `77` |  |
| `fs2_game/fs2_hp_models.i` | [199](code://fs2_game/fs2_hp_models.i:199) | **g_fs2_mara_vcount** | `71` |  |
| `fs2_game/fs2_hp_models.i` | [376](code://fs2_game/fs2_hp_models.i:376) | **g_fs2_fenris_vcount** | `85` |  |
| `fs2_game/fs2_hp_models.i` | [591](code://fs2_game/fs2_hp_models.i:591) | **g_fs2_capital_vcount** | `87` |  |
| `fs2_game/fs2_intro.i` | [329](code://fs2_game/fs2_intro.i:329) | **g_fs2_hercules_vcount** | `264` |  |
| `fs2_game/fs2_intro.i` | [685](code://fs2_game/fs2_intro.i:685) | **g_fs2_mara_vcount** | `264` |  |
| `fs2_game/fs2_intro.i` | [1041](code://fs2_game/fs2_intro.i:1041) | **g_fs2_fenris_vcount** | `264` |  |
| `fs2_game/fs2_intro.i` | [1397](code://fs2_game/fs2_intro.i:1397) | **g_fs2_capital_vcount** | `264` |  |
| `fs2_game/fs2_intro.i` | [1753](code://fs2_game/fs2_intro.i:1753) | **g_af_coriolis_vcount** | `264` |  |
| `fs2_game/fs2_intro.i` | [2109](code://fs2_game/fs2_intro.i:2109) | **g_af_jumpgate_vcount** | `264` |  |
| `fs2_game/fs2_models.i` | [4](code://fs2_game/fs2_models.i:4) | **fs2_hercules_vert_count** | `527` |  |
| `fs2_game/fs2_models.i` | [1702](code://fs2_game/fs2_models.i:1702) | **fs2_mara_vert_count** | `451` |  |
| `fs2_game/fs2_models.i` | [3078](code://fs2_game/fs2_models.i:3078) | **fs2_fenris_vert_count** | `607` |  |
| `fs2_game/fs2_models.i` | [4915](code://fs2_game/fs2_models.i:4915) | **fs2_capital_vert_count** | `510` |  |
| `fs2_game/fs2_models.i` | [6637](code://fs2_game/fs2_models.i:6637) | **fs2_nephilim_vert_count** | `446` |  |
| `fs2_game/fs2_models.i` | [8171](code://fs2_game/fs2_models.i:8171) | **fs2_deimos_vert_count** | `540` |  |
| `fs2_game/fs2_tables.i` | [2](code://fs2_game/fs2_tables.i:2) | **TBL_HERC_MAX_VEL** | `14` |  |
| `fs2_game/fs2_tables.i` | [3](code://fs2_game/fs2_tables.i:3) | **TBL_HERC_HULL** | `112` |  |
| `fs2_game/fs2_tables.i` | [4](code://fs2_game/fs2_tables.i:4) | **TBL_MARA_MAX_VEL** | `14` |  |
| `fs2_game/fs2_tables.i` | [5](code://fs2_game/fs2_tables.i:5) | **TBL_MARA_HULL** | `214` |  |
| `fs2_game/fs2_tables.i` | [6](code://fs2_game/fs2_tables.i:6) | **TBL_VALKYRIE_HULL** | `1000` |  |
| `fs2_game/fs2_tables.i` | [7](code://fs2_game/fs2_tables.i:7) | **TBL_SUBACH_WAIT** | `12` |  |
| `fs2_game/fs2_tables.i` | [8](code://fs2_game/fs2_tables.i:8) | **TBL_SUBACH_DMG** | `28` |  |
| `fs2_game/fs2_tables.i` | [11](code://fs2_game/fs2_tables.i:11) | **TBL_AI_ACCURACY_SPREAD** | `6` |  |
| `fs2_game/fs2_tables.i` | [12](code://fs2_game/fs2_tables.i:12) | **TBL_AI_EVASION_DIST** | `855` |  |
| `fs2_game/fs2_tables.i` | [13](code://fs2_game/fs2_tables.i:13) | **TBL_AI_FRIENDLY_MASK** | `63` |  |
| `fs2_game/fs2_tables.i` | [14](code://fs2_game/fs2_tables.i:14) | **TBL_AI_HOSTILE_MASK** | `63` |  |
| `fs2_game/fs2_tables.i` | [15](code://fs2_game/fs2_tables.i:15) | **TBL_AI_STRAFE_AMP** | `22` |  |
| `fs2_game/fs2_tables.i` | [16](code://fs2_game/fs2_tables.i:16) | **TBL_AI_MISSILE_CHANCE** | `2` |  |
| `fs2_game/fs2_world.i` | [2](code://fs2_game/fs2_world.i:2) | **FS2_MAX_SHIPS** | `14` |  |
| `fs2_game/fs2_world.i` | [3](code://fs2_game/fs2_world.i:3) | **FS2_SHIP_SIZE** | `32` |  |
| `fs2_game/fs2_world.i` | [4](code://fs2_game/fs2_world.i:4) | **FS2_MAX_BOLTS** | `16` |  |
| `fs2_game/fs2_world.i` | [5](code://fs2_game/fs2_world.i:5) | **FS2_BOLT_SIZE** | `24` |  |
