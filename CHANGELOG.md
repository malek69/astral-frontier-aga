# Changelog — Astral Frontier: Solaris AGA

> [English (EN)](CHANGELOG_EN.md) | [README (PL)](README.md) | [Wiki](docs/wiki/Home.md)

## [v2.1.1] — 2026-12-30 (Prawdziwe `640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED, Zero `LACE`, Czyste Gadające Głowy `LZ4`, 7/7 Guardów)

### Uzupełnienie zawartości Solarisa, streamer i dokumentacja (po tagu `v2.1.1`)
- **Dynamiczny dysk HDF `33 MB` (`tools/build_fs2.py`):** skalowanie `max(32 MB, rozmiar_data + 16 MB)` + `1 MB` RDB.
- **Oryginalne audio Solarisa `ADP1` (`IMA ADPCM 4:1`):** `data/solaris_sfx.adp` (`32` klipy, `2,07 MB → 507 KB`) i `data/solaris_voice.adp` (`24` klipy, `2,90 MB → 710 KB`) przez `tools/pack_solaris_audio.py`.
- **`18` unikalnych głów × `15` klatek (`270` klatek `HDC1`):** `data/faces_delta.lz4` (`622 080 B → 294 999 B`, **`47.4%`**, roundtrip OK).
- **`10/10` nowych oryginalnych modeli 3D Solarisa (`MSH1`, `bad_idx = 0`):** `gate`, `astation`, `rocksta`, `arsenal`, `bcarrier`, `bship`, `bcruiser3/4/6`, `advfght` (`123 130 B`) przez `tools/export_solaris_msh_pack.py`.
- **Lekkie dekodery i streamer M68k (100% JIT-clean):** `engine/aura3d_lz4.i`, `engine/aura3d_adpcm.i`, `engine/solaris_stream.i`.
- **Wielowarstwowy Akt III + hangar + pomoc + mapa:** `3` wiązki laserowe z wieżyczek, `2×` gęstsze iskry 3D, `UMF_WORM`, subtelny `BPLCON1` shake; obniżona górna belka hangaru (`Y=20/38`), ekran pomocy **`H`**, podgląd mapy Solarisa **`M`**, legenda klawiszologii w techdemie.
- **Audyt funkcji i Wiki:** `195` unikalnych etykiet globalnych (`0` duplikatów), dodane [docs/CODECS_AND_COMPOSITING.md](docs/CODECS_AND_COMPOSITING.md) i [docs/wiki/Home.md](docs/wiki/Home.md).

### Najważniejsze zmiany
- **Prawdziwy tryb `640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED (`engine/gfx_engine.i`, `tools/build_fs2.py`, `data/monitors/`):**
  - dołączone oryginalne sterowniki monitora `Devs/Monitors/Multiscan`, `Multiscan.info` i `VGAOnly` do obrazów HDF oraz ZIP (`Run >NIL: Devs:Monitors/Multiscan` w `S/startup-sequence`, bez `C:Wait`);
  - systemowe otwarcie ekranu **`OpenScreenTagList($00039024)`** (`640×480`, 8 bitplanów, 256 kolorów AGA, **`SA_Quiet=1`**, **`SA_Exclusive=1`**, **zero `LACE`**, `BEAMCON0 = $1b88`, `NTSC mode dblscan 57.23 Hz / 29.07 kHz`);
  - ładowanie palety 24-bit przez **`LoadRGB32`** i synchronizacja **`WaitTOF()`** (zachowany bezpieczny fallback do `bm_copper` gdy brak `Multiscan`).
- **Naprawy migotania, artefaktów i logiki (`engine/aura3d_mesh.i`, `engine/gfx_engine.i`, `fs2_game/fs2_hud.i`, `fs2_game/fs2_prologue.i`):**
  - usunięty krytyczny **16-bitowy overflow `d0 * 640`** w `aura3d_draw_starfield` (`Y = 56..415` zapisywało gwiazdki przed `chunky_buf` i na górnej belce) → pełne 32-bitowe `mulu.w #640,d0`;
  - atomowy zapis `BPLxPTH/L` w `wait_vbl` (blokada IRQ `INTENA`), usunięte bezpośrednie nadpisywanie `$dff180` (`COLOR00`) i gaszenie `SPRTEN` (`$0020`), złagodzone drganie `BPLCON1`;
  - naprawiony bug logiczny **`c2p_hud_now`** (`slo` zamiast `shs` + `eor.b #1`);
  - poprawne nagłówki **`AKT I`..`AKT IV`**, równe linie `2 px` w intro, szybszy `clear_zbuffer_hud` w intro, poprawiony dolny panel hangaru `FNS Artemis` i margines `(A) POMIN INTRO` (`Y = 444`) pod `MULTISCAN`.
- **Gadające głowy `48×48` AGA + `LZ4` (`tools/import_fs2_heads.py`, `tools/pack_heads_lz4.py`):**
  - naprawiony dekoder `delta-RLE` FS2 `.ANI` ver 2 (pojedynczy bajt `254` / `0xFE` = `SKIP 1 px`, offset klatki `0` = `797`) — usunięte wszystkie niebieskie/zielone artefakty z klatek `f1`/`f2`;
  - bezstratny pakiet **`data/faces_pack.lz4`**: `20 736 B → 11 525 B` (**`55.6%`**, oszczędność `9 211 B`).
- **Audio, `UMF_WORM` i narzędzia (`engine/paula_mixer.i`, `engine/paula_hal.i`, `tools/qa_guards.py`, `run_fs2.sh`):**
  - opcjonalne tłumienie SFX 3D od dystansu (`p14_trigger_sfx_dist`, domyślnie `-6 dB` — 100% kompatybilne z mikserem `14-bit` z `v2.1.0`) + czysty reset w `paula14_init`;
  - proceduralne robaczki **`UMF_WORM`** w tunelu skoku (`fs2_ssc_worms`);
  - nowy **`[7] GUARD KOTWICY TRYBU GRAFICZNEGO`** w `tools/qa_guards.py` (`7/7` guardów: `0` błędów, `0` ostrzeżeń);
  - naprawiony `run_fs2.sh` (świeży `*_FSUAE.zip`, pełny JIT) i wyczyszczone przestarzałe wpisy z plików `.uae` pod Amiberry 8.6.1 oraz `/run/media/malek69/AGS/AstralFrontier_Solaris_AGA_PL.cfg`.

## [v2.1.0] — 2026-12-29 (Prawdziwy Mikser `14-bit` Paula `28 150 Hz`, Atomowy `wait_vbl`, `-136,7 KB` Chip RAM)

### Zweryfikowane na fizycznym THEA1200
- **Nowy programowy mikser `14-bit` Paula (`engine/paula_hal.i`, `engine/paula_mixer.i`):**
  - sprzętowe parowanie **`AUD0` (`vol=64`) + `AUD3` (`vol=1`) = L**, **`AUD1` (`vol=64`) + `AUD2` (`vol=1`) = P** (`DMACON = $820f`, wszystkie 4 kanały w lockstepie @ `28 150 Hz`);
  - miksowanie w CPU do buforów `P14_MUS_BLK = 4096` (`~145 ms`, niska latencja): muzyka (pętla + auto-ducking `-6 dB`), **2 niezależne głosy SFX `16-bit BE`** prosto z Fast/ROM RAM oraz **głos/radio Betty `16-bit BE` @ `16 kHz`** z resamplingiem `16.16` (`step = 37249`) i twardą saturacją `[-32768..+32767]`;
  - oszczędność **`-136,7 KB` Chip RAM** (`chip_mod`: `153 252 B` → **`16 514 B`**), przy zaledwie `+12 B` kodu.
- **Atomowy `wait_vbl` (`engine/gfx_engine.i`):** podmiana `bm_bpl0 ↔ bm_bpl1` przeniesiona **po** wejściu w VBL (`VPOSR`), co eliminuje tearing podczas lotu i walki.
- **Dokumentacja Wiki i README:** poprawiono nieaktualne wpisy `31.4 kHz Non-Interlaced` na faktyczny działający tryb **`640×480 PAL HIRES LACE` (`BEAMCON0 = $0020`, `BPLCON0 = $8215`, `LOF` w VBL)** — powrót z wcześniejszych prób `31 kHz` (`BEAMCON0 = $1b88`/`$5bb0`, czarny ekran bez `DEVS:Monitors/Multiscan`, patrz `TIMEMACHINE.md` TM-013/014) oraz zaktualizowano `chip_mod` (`16 514 B`).

## [v2.0.9] — 2026-12-28 (Skok FPS: Techdemo `5–8 → 12–16 FPS` THEA1200, Pełne `LODM` 3 Myśliwców, Bloki `2×2`, Stabilność)

### Wyniki na fizycznym THEA1200 (`640×480`, 256 kolorów AGA, `50 Hz` PAL)
- **Techdemo w grze:** skok z **`5–8 FPS`** → **stabilne `12 FPS`** (`16 FPS` na czerwonym myśliwcu, `10 FPS` na niebieskim, `08` tylko na starcie / przy ciężkim ujęciu).
- **Samo tło (cache mgławicy + C2P + HUD):** **`49 FPS`** sufitu (`20,4 ms`).
- **Powiązane demo silnika (`Aura3D Battle Cinematic`):** z **`9–12 FPS`** → **średnio `17 FPS`** (w Amiberry pełne **`50 FPS`**).

### Optymalizacje i poprawki
- **Cache mgławicy (`fs2_sky_cache`):** bufor `640×384` z szybką liniową kopią `12-reg movem.l` (próg przeliczania obniżony z `4` na **`2`** dla płynniejszego obrotu tła).
- **Matematyka wierzchołków (`engine/aura3d_math.i`):**
  - `transform_and_project_verts`: zero operacji stosu w pętli `.tp_lp` (`vx, vy, vz` trzymane w `a4/a5/a6` z bezpiecznym `movem.l d0-d7/a0-a6`);
  - wcześniejszy test `Z_NEAR` (`rz >= 220`) przed liczeniem `rx/ry`;
  - zero `divs.w`/`divs.l` dla całego zakresu `rz = 220..8190` (`recip_table_32` + przesunięcie `rz >> 2` dla `rz > 2048`).
- **Potok trójkątów (`engine/aura3d_mesh.i`):**
  - usunięte `6× muls.w` oświetlenia kierunkowego per-triangle oraz martwe `aura3d_calc_cam_sun` (zostaje `base_shade` z modelu + `a3d_flash_boost` + przyciemnianie odległościowe `4200/6500`);
  - usunięte zdublowane ciężkie testy wycinania, zostawiony lekki `unsigned guard-band` (`[-64..703]×[-64..447]`) + `guard (0,0)`;
  - naprawione brakujące `lea v2_tri_pkt,a4` (przyczyna chwilowego czarnego ekranu po wywaleniu oświetlenia).
- **Rasteryzator (`engine/aura3d_raster.i`):**
  - **rysuje dalekie obiekty blokami `2×2` z teksturą UV** (`sz0 >= 12000`, `rz >= 3000`: `2×` mniej linii, `2×` mniej Z-testów i odczytów tekstury na wiersz);
  - `lea recip_table_32,a6` wyciągnięte przed pętlę `.span_y`;
  - bezpieczne `tst.w v2_uv_anim_u` / `tst.w v2_uv_anim_v` zamiast ryzykownego `tst.l`.
- **Pełne 3 poziomy `LOD` dla wszystkich 6 statków (`fs2_game/fs2_models.i`):**
  - audyt siatek: usunięte `136` duplikatów (`DUP = 0`) i rozjaśnione `7 774` ciemne trójkąty (`shade < 6 → 6`);
  - wygenerowane brakujące siatki średnie **`LODM`** (vertex clustering): `fs2_hercules_lodm` (`336` tr.), `fs2_mara_lodm` (`330` tr.), `fs2_nephilim_lodm` (`494` tr.) — usunięte dziurawe `fs2_mara_lod1` (`94` tr., `37%` otwartych krawędzi);
  - w TPP nasz `VIPER DEFENDER` na pełnym **`LOD0`** (`fs2_hercules`); w techdemie **`LOD0`** (`<= 2200`), **`LODM`** (`> 2200`), a dla dużych okrętów próg `LODM → LOD1` obniżony z `7500` na **`5000`**.
- **Lasery, AI i stabilność:**
  - koniec spirali śmierci `fs2_dt` (`solaris_ai_step` `1×`/klatkę, `solaris_physics_step` max `2` podkroki);
  - lasery gracza `fs2_draw_pbeam_seg` (`128` kroków, zero `divs.l`);
  - w `solaris_techdemo.i`: pełne czyszczenie `fire_held`, `fs2_pbeam_timer`, `fs2_laser_was_held`, `fs2_hbeams`, `fs2_sky_cache_ok`, `a3d_flash_boost` (koniec z „strzelającym starym laserem z misji” i wywalaniem do intra); usunięte czerwone kropki (`kolor 191`);
  - bezpiecznik **`pt_ready`** w `fs2_game/fs2_ptplayer.i` (wyścig `AddIntServer` ↔ `pt_init`).

### Rozterki i wnioski techniczne
- **Nie włączać jednostronnego backface cullingu** na obecnych siatkach: audyt pokazał, że modele z konwersji są *non-manifold* (`30–335` krawędzi współdzielonych przez `> 2` trójkąty), a symulacja BFS windingu zwiększyła liczbę błędów — dwustronny Z-Buffer zostaje celowo, żeby nie otwierać dziur.
- **Zbyt agresywne wycinanie w `draw_mesh_v2` też kosztuje CPU:** zdublowany `guard-band` + `6×` test igieł + `trivial frustum reject` dawały ~`96` instrukcji per-triangle jeszcze przed liczeniem pola; na widocznych obiektach to czysty narzut.
- **Ścieżka `.flat_span_y` została tymczasowo wyłączona (`a3d_flat_dist = 32767`):** po jej wyłączeniu oraz zastąpieniu `tst.l v2_uv_anim_u` bezpiecznymi `tst.w` (zgodnie ze starą notatką w `TIMEMACHINE.md` o `JIT=8192`) resety zniknęły.
- **Po wywaleniu gry ciężko wyjść do karuzeli THEA1200 nie przez wyciek RAM-u:** w pętli głównej nie ma `AllocMem`; dzieje się tak wyłącznie dlatego, że `sys_takeover` przejmuje sprzęt (`Forbid()`, `PORTS IRQ`, `COP1LC`), więc po nagłym wyjątku `68k` nie wykonuje się `sys_restore`.
- **`fs-uae` vs `Amiberry`:** w `fs-uae` `68040/JIT` demo osiągało `10–12 FPS` (stary build `08–10 FPS`), podczas gdy w **Amiberry 8.6.1** ten sam obraz leci na pełnym **`50 FPS` PAL**.

## [v2.0.8] — 2026-12-27 (Konsola HUD `Y=384` + Ikona 2D, Zegar `50 Hz`, Płynne TPP, Wiązki & Audio)

### Dodano
- **Odcięta konsola HUD na `Y = 384` z ikoną taktyczną 2D (`fs2_hud.i`):**
  - usunięty mini-render 3D celu w lewym MFD (zero `zbuf_3d` / `draw_mesh_v2` w HUD-zie), zastąpiony szybką ikoną 2D `48×32 px` (myśliwiec / bombowiec / okręt liniowy);
  - czyszczenie całego pasa `Y = 384..479` jednym szybkim `movem.l` z podwójną linią ramki `#146/#144`;
  - krótszy skybox mgławicy (`y = 0..383`, `-20%`), krótsze czyszczenie Z-bufora (`clear_zbuffer_hud`, `-122 880 B`/klatkę) oraz podzielony C2P (`c2p_hud_split_to_aga` — okno 3D co klatkę, pas HUD-a co drugą parę klatek).
- **Wspólny fizyczny model 3D działek gracza i płynne TPP (`solaris_tpp.i`, `fs2_weapons.i`):**
  - płynny odlot i powrót kamery FPP ↔ TPP (`tpp_cam_dist` `0 ↔ 1700`, wysokość `420`, rufa i silniki do kamery, czysty celownik);
  - rakiety `MX-50` startują spod dziobu statku gracza (`fs2_cc_sx/y/z` w TPP, `fwd * 320`, `up * -60`);
  - **smukłe lasery myśliwców** (`a3d_beam_thin = 1`, `1 px` rdzeń + obwódka) vs **grube działa `CAPITAL` `4×4`**, przycinanie wiązek 3D do ekranu (`aura3d_beams.i`, zero kropek), **stożek autoaima `±96 px`**, krótkie błyski trafień (`asr.w #3`, `life = 6`) i rzadsza smuga rakiety (co `8.` klatkę).
- **Dwuczęściowy laser `sfx16_laser.bin` & balans audio (`fs2_audio.i`, `paula_mixer.i`):**
  - pierwsze wciśnięcie spustu odpala atak *piuuu*, a trzymanie podtrzymuje **samo ciągłe buczenie cewek** (`fs2_play_laser_hum`, `+16000 B`, `f_coil = 111.83 Hz`);
  - kanał głosowy `AUD3` obniżony z `64` → **`32`**, żeby komunikaty nie zagłuszały laserów (`AUD2 = 64`).
- **Zegar sprzętowy `50 Hz` (`hw_vbl_cnt`) dla `dt` (`fs2_world.i`, `fs2_audio.i`, `paula_mixer.i`):**
  - realny krok czasowy `fs2_dt` (`1..5`) napędza cooldowny broni (`fs2_fire_cd`, `fs2_msl_cd`), podkroki `solaris_ai_step` + `solaris_physics_step` i bramkę cooldownu SFX lasera — koniec spowolnienia 10× na THEA1200.

### Poprawiono
- **Techdemo w grze (`solaris_techdemo.i`):** pełny pas rozpiski `Y = 384..479` (zero śmieci), `clear_zbuffer_hud`, wzajemny ogień myśliwców (`Slot 0 ↔ Slot 7`) i torpeda bombowca (`Slot 4 → Slot 13`).
- **Wydajność (`engine/aura3d_raster.i`, `engine/aura3d_beams.i`, `engine/aura3d_particles.i`):** usunięte `mulu.w #640` (`(y << 7) + (y << 9)`), nowe `LOD1` dla myśliwców/bombowców (`50`/`47`/`54` wierzch.).
- **Naprawa `tpp_cam_dist` (`solaris_tpp.i`):** dodane brakujące `bra.s .tpp_ret` przed `.tpp_ret_clr:` oraz usunięte zbędne `add.w #128,d0`.
- Build `PL` (`76 206 B`) i `EN` (`76 180 B`): **`0` błędów, `0` ostrzeżeń**.

---

## [v2.0.7] — 2026-12-26 (8 Sprite'ów AGA `SPR0..7`, Naprawa AI/Audio `AUD2`, Kampania Eskadra vs Eskadra & Szczelne `LOD`-y)

### Dodano
- **Szczelne `LOD_MID` i `LOD1` metodą *Rossignac–Borrel Vertex Clustering*** (`tools/solaris_pof_exporter.py` + automatyczna weryfikacja szczelności w `tools/qa_solaris_audit.py`): `fs2_fenris_lodm` (`286` verts, `850` tris, `open=9.7%`), `fs2_capital_lodm` (`321` verts, `850` tris, `open=9.8%`), `fs2_deimos_lodm` (`389` verts, `848` tris, `open=16.5%`), zachowany oryginalny `fs2_texbank.bin` i dysze silników.
- **Pełna obsługa wszystkich 8 sprzętowych sprite'ów AGA (`SPR0`–`SPR7`, `50 Hz`, `BPLCON4=$00ff`)** (`engine/gfx_engine.i`):
  - `SPR0` celownik środkowy, `SPR1` hit marker `X`, `SPR2` migający wskaźnik `LOCK`, `SPR3`–`SPR6` strzałki `← → ↑ ↓`, `SPR7` pulsacyjny `ALERT` przy 2. fali oraz watchdog `spr_hud_timeout`.
- **Usprawnienia walki, AI i efektów:**
  - rakiety **homing** ze smugą 3D, `22` odłamki 3D, błysk **`a3d_flash_boost`**, wstrząs kamery, aim-assist laserów (`±24`) oraz **3-strzałowe salwy okrętów `CAPITAL`** z grubą żółto-białą plazmą **`7 px` (`48 DMG`)**;
  - **filmowy przechył skrzydeł `~45°`** (`roll LERP /8`), łukowe odejście `EVADE`, większa bezwładność silników (`asr.l #5`), bezpiecznik areny przed ucieczką na `999 km` (`±9500`, `Z: -3500..14500`) i prędkości myśliwców **`14`** / `CAPITAL` **`2`**;
  - **kampania *eskadra vs eskadra* (`M0`–`M9`):** `M0`/`M1` czyste pojedynki myśliwców, `M2`–`M9` max **`1` flagowiec na stronę** w tle (`MIN_DIST = 1981–2023`);
  - **wielka żółta strzałka (`#25 = #FFFF00`)** poza ekranem (`48 px` od celownika), większy i wygładzony **EMA celownik wyprzedzenia** z resetem przy zmianie celu;
  - profil **`Emu68` / `PiStorm32` / `AGAStorm`** (`releases/*_Emu68.uae`) oraz aktualizacja dokumentacji sterowania padem THEA1200 i Wiki (`docs/wiki/`).

### Poprawiono
- **Krytyczna naprawa AI i kamery (`a3d_atan2_256`):** oba wywołania w `engine/aura3d_ai.i` i `engine/aura3d_math.i` miały pomylone rejestry `(d0, d1)` zamiast **`(d1=dx, d3=dz)`**!
- **Naprawa dźwięku strzałów `AUD2` (`engine/paula_mixer.i`):** usunięta blokada `p14_sfx_running`, która po 1. strzale zostawiała `AUD2` na buforze ciszy `p14_zero_b0`.
- **Naprawa sprite'ów DMA (`fs2_game/fs2_hud.i`):** usunięte `clr.l $dff140..$dff14c` i `move.w #$0020,$dff096`, które co klatkę ubijały `DMAF_SPRITE`.
- **Spójność modeli, kokpitu i kampanii `M0`–`M28`:**
  - **wrogie okręty liniowe (`team=1, type>=2`)** renderowane jako czerwono-pomarańczowy **`fs2_deimos` (bank `1`)** zamiast niebieskiego `fs2_capital` (bank `0`), oraz poprawione `22` pomieszane modele w `fs2_campaign_vp.i`;
  - dwustronna synchronizacja HP `fs2_ships ↔ a3d_ents` (koniec statków-widm), prawdziwe etykiety frakcji w MFD (`SOJUSZNIK GTVA` / `BRAK WROGOW` / `QAHTADNAN DESTROYER`);
  - naprawiony klawisz **`T` (`fs2_cycle_next_enemy`)**, walidacja `team == 1`, klamry `vp_camp_titles` / `fs2_camp_vic_ptrs` (`cmp #9`), `fs2_load_disk_mission` dla `M1`–`M28`, usunięcie martwego `m29.pak`, usunięcie samoniszczenia sojuszników co 32/64 klatki w `fs2_mission_director`, spawn 2. fali przed nosem gracza;
  - filtr igieł `(0, 0)` i krawędzi `> 180 px` w `draw_mesh_v2`;
  - `code_police.py`: **`0 błędów krytycznych, 0 ostrzeżeń`**, `qa_solaris_audit.py`: **`0 błędów, 0 ostrzeżeń`**.

### Usunięto i posprzątano
- Usunięte `429` linii martwego `.init_m0..m5` (`fs2_world.i`) i `155` linii nieużywanych tablic/tekstów (`fs2_story_data.i`).
- Usunięte stare GitHub Releases (`v2.0.5`, `v2.0.3`, `v2.0.2`), zostawione **`v2.0.6` (`Latest`)** i historyczne **`v1.0.0`**.

---

## [v2.0.6] — 2026-12-26 (100% JIT-Clean `section code`, Turbo Rasteryzator, Prawdziwy Licznik FPS & Wyważony `LOD`)

### Zmieniono i przyspieszono
- **100% czyste `section code` pod JIT (`WRITABLE labels in code section: 0 []`):** przeniesiono wszystkie pozostałe zapisywalne zmienne do `data_p`/`bss_p` (`c2p_end`, `vbl_tick`, `hw_vbl_cnt`, `draw_bpl1..8`, `disp_bpl1..8`, `cop_bpl1..8_ptr`, `cam_*`, `g_*`, `fs2_ai_tx/ty/tz`, `fs2_campaign_mission`, `hud_*`, `sky_current_theme`, `ptrail_*`, `zfog_*`, `vec_ipc_active_ptr`).
- **Prawdziwy sprzętowy licznik FPS (`hw_vbl_cnt`, `50 Hz INTB_VERTB`)** w `engine/gfx_engine.i` i `fs2_game/solaris_techdemo.i` (`cnt * 50 / elapsed_hw_vbl`).
- **Rasteryzator i potok 3D:**
  - `flat-shaded textured` + `unroll 4×` (`A3D_FLAT_PX`) w `draw_uv_gouraud_z_tri` (`engine/aura3d_envmap.i`).
  - `scan_gouraud_edge` bez `mulu.w #40`, bez clippingu w pętli, kroki w rejestrach `d0/a0/a1/a2`.
  - `draw_mesh_v2` bez `3× mulu.w #6` na trójkąt (`engine/aura3d_mesh.i`) oraz usunięte `mulu.w #40/#640` i `divs.w #3`.
  - `12-reg movem.l` w `clear_chunky` i `clear_zbuffer_v2` (`engine/fast_clear.i`).
  - `fs2_dup4_lut` w `fs2_render_space_skybox` (`fs2_game/fs2_world.i`).
- **Wyważony `LOD`:** pełne **`LOD0`** (`4027`/`3633`/`2804` tris) zostaje w intro i prologu; **`LOD_MID` (`1 100` tris)** w walce i techdemo (`rz = 2200..7499`); **`LOD1` (`220` tris)** od `rz >= 7500`.
- **Konfiguracja THEA1200 `1.0.5`:** `cpu_model=68020` (zero FPU/040), `cachesize=16384`, `force_jit=true`, `comp_trustbyte=indirect`, `chip=4`, `fast=8`, `z3=16`, bypass `manhattan`, `use_gui=no`.
- **Zmierzona wydajność (`640×480`, 256 kol., `50 Hz`):** PC **`25–50 FPS`**, fizyczny THEA1200 **`2–5 FPS`** w pełnej bitwie (z `LOD_MID`), do **`12 FPS`** przy samych myśliwcach.

---

## [v2.0.5] — 2026-12-26 (Silnik Aura3D v2.0.5, Bitwa 14 Bytów AI vs AI, Realne Audio Solaris)

### Dodano
- **Migracja na modularny rdzeń silnika `Aura3D v2.0.5`** (`TM-090 → TM-100`):
  - `solaris_obj.i` → cienki adapter na `engine/aura3d_scene.i` (`a3d_ents`; `fs2_bss` spadł z `918 B` do **`50 B`**).
  - `solaris_physics.i` → `jmp a3d_phys_step` (`0%` zależności od kamery, kolizje 3-sferowe `CAPITAL` w 3 osiach `X/Y/Z`).
  - `solaris_ai.i` → cienki adapter na `engine/aura3d_ai.i` + wąski stożek dziobu **`~±38°`** + test **Line of Sight 3D** przeciwko dużym okrętom liniowym.
  - `solaris_events.i` → lekki interpreter zdarzeń i komunikatów `#Events` dla misji `M0..M9`.
  - `engine/aura3d_clip.i` — przycinanie trójkątów Sutherland–Hodgman przy `A3D_Z_NEAR = 220`.
- **Broń i efekty:**
  - Pełna rotacja macierzą **`3×3`** punktów luf `fs2_ship_guns` (`fs2_weapons.i`).
  - Znormalizowana, stała prędkość wylotowa pocisków AI (`~38` jedn./kl.) i blokada przelatywania przez własne duże okręty liniowe.
  - **3 różne sylwetki broni:** smukły **laser** (myśliwce), ciężka **kula plazmy `5×5`** (okręty liniowe), **rakieta/torpeda** z ognistą smugą (bombowce).
  - **Screen-space culling** laserów i wiązek poza ekranem (`16..623 × 12..468`) — zero rysowania po krawędziach.
- **Aura3D Showcase (`klawisz 4` lub autostart po `10 s`):**
  - 14 żywych statków w **2 czystych kluczach** ponad linią okrętów (*Artemis*, *Commonwealth*, *Qahtadnan*).
  - **3 płynne ujęcia reżyserskie po `6.0 s`** (`najazd wzdłuż Artemis` → `a3d_cam_follow_entity` na *Viperze* → `panorama znad Qahtadnan`).
  - Pulsująca główna wiązka `64`-krokowa (`engine/aura3d_beams.i`).
- **Audio Paula Dual-Bus:**
  - Wszystkie **12** plików `sfx16_*.bin` podmienione na oryginalne nagrania z `packs/slrs-audio/`.
  - Głosy `16 kHz` (do `4.01 s`, EQ `+4 dB @ 2.8 kHz`, kompresor `4:1`), **auto-ducking muzyki** (`18 → 10`), **2-głosowy mikser addytywny SFX** z saturacją `[-127..+127]` na `AUD2`.
  - Zużycie `rom_p` spadło z `1 067 048 B` do **`617 610 B` (`-449 KB`)**.
- **QA i Wiki:** `tools/code_police.py`, `tools/qa_solaris_audit.py` (**0 błędów, 0 ostrzeżeń**), Wiki **119 modułów / 1031 procedur**.

### Poprawiono
- Usunięto podwójny tick miksera Paula (`p14_last_vbl`), dodano 2-liniowy odstęp rastra `VHPOSR` przed restartem DMA `AUD2/AUD3`, naprawiono błąd `asr.l #5 → #8` w wylotach laserów AI oraz dodano `d0=-dx, d1=dz` przed `a3d_atan2_256` w `solaris_ai.i`.
- Kamera `aura3d_camera_lookat` utrzymuje płaski horyzont (`Ry = 0`) i aktualizuje `cam_yaw`/`cam_pitch` dla mgławicy 360°.

---

## [v2.0.4] — 2026-12-25 (Bare-Metal AGA 640×480, Audio Paula Chip RAM, 32-bit C2P Kalms & THEA1200 .HDF/.CFG)

### Dodano
- **Pełny Bare-Metal AGA `640×480` (`engine/gfx_engine.i`):** własna copperlista `bm_copper` (256 kolorów, 24-bitowa paleta w 8 bankach `BPLCON3`, `0× LoadRGB32`), podwójne buforowanie w `chip_gfx,bss_c` (`bm_bpl0`/`bm_bpl1`), przełączanie pól `LOF` w `vbl_music_server`, start 1. klatki na `bm_bpl0`, `DIWSTOP=$1cc1` (dokładnie `480` linii bez paska pod spodem) oraz sprzętowy `wait_vbl` (`VPOSR`, bez `Intuition`/`WaitTOF()`).
- **Zoptymalizowane pliki konfiguracyjne THEA1200 (`releases/*.cfg`, `releases/*.uae`):** natywny format Manhattan (`force_jit=true`, `cachesize=8192`, `immediate_blits=true`, `fast_copper=true`, `gfx_linemode=double`), poprawione `hardfile2=` pod bootowanie RDB `.hdf` (`DOS\1`) oraz profil `Turbo040.uae` (`68040 JIT`).
- **Dziennik Time Machine (`docs/TIMEMACHINE.md`):** wpisy **TM-001**–**TM-021** z sumami CRC32, wynikami profilowania `SERIAL:` i dowodami ze zrzutów `spectacle`.

### Poprawiono
- **Krytyczny fix Audio Paula (`engine/paula_hal.i`, `fs2_game/fs2_assets.i`, `engine/sys_amiga/main.s`):** przywrócono `section chip_mod,data_c` (`MEMF_CHIP`), powiększono półbufor muzyki `P14_MUS_BLK` z `8192` na **`32 768` B (`1.16 s`)**, wydłużono startowe oczekiwanie DMA do `4` linii rastra oraz zwiększono bufor `fs2_disk_mus_buf` z `1.25 MB` na `1.60 MB` (wszystkie `data/mus_*.adp` = `signed 8-bit PCM` @ `28 150 Hz`).
- **32-bitowy C2P Miki Kalmsa (`engine/c2p_chunky.i`):** przepisano na 1-przebiegowy `c2p1x1_8_c5` (zero tablic lookup i mnożeń, `1000/1000` bit-for-bit, `-708 B` kodu, **`1288 ms` → `183 ms` = `7.0×` szybciej** na `Turbo 68040 JIT`).
- **Optymalizacja skyboxa (`fs2_game/fs2_world.i`) i rasteryzera (`engine/aura3d_raster.i`):** `240` przeliczanych wierszy mgławicy z `move.l d3,640(a1)`, usunięte zbędne `and.w #$ff,d0` i `moveq #0,d6`. Łączny czas klatki: `2556 ms` (`0.39 FPS`) → `766 ms` (`1.31 FPS`) = **`3.3×` szybciej**.
- **Sterowanie i palety bare-metal (`fs2_game/fs2_input.i`, `fs2_game/fs2_prologue.i`, `engine/thea1200_hw.i`, `fs2_game/fs2_intro.i`):** zatrzaski `kbd_latched_raw`/`lmb_latched` w `wait_vbl` (poza IRQ Level 3) oraz przepisanie `aga_apply_24bit_fade` i `vec_play_intro` na bezpośrednie `load_aga_256_palette`.

---

## [2026-12-15] — Architektura Modułowa Silnika i Narzędzi (THEA1200 / A1200 AGA)

- **Silnik (`engine/` — 16 modułów):** rozbito potok 3D na `aura3d_math.i`, `aura3d_mesh.i`, `aura3d_raster.i`, `aura3d_envmap.i`, `aura3d_particles.i`, a audio na `paula_hal.i` i `paula_mixer.i` (bezprzerwaniowe DMA `28 kHz` z synchronizacją `INTREQR`).
- **Nowe funkcje 3D w grze:** oświetlenie kierunkowe 3D z wektora słońca, pole 128 gwiazd/pyłu 3D z testem Z-Buffera, hierarchiczne pod-obiekty 3D (`draw_subobject_v2` — obracające się wieżyczki i pierścienie radarowe) oraz iskry cząsteczkowe 3D przy trafieniach i eksplozjach.
- **Rozgrywka i UI:** ujednolicono osie sterowania 6DoF, wdrożono 4-kwadrantowe tarcze MFD, przywrócono pełny HUD w Tech Demo oraz wydzielono przerywniki do `fs2_game/fs2_intro.i`.
- **Edytor (`tools/workbench/`):** rozbito *Solaris 3D & Texture Workbench* na 4 moduły (`wb_io.py`, `wb_importers.py`, `wb_subobjects.py`, `wb_server.py`) z generatorem wieżyczek i radarów 3D.

---

## [v2.0.3] — 2026-12-14 (Uniwersalny silnik FS2 Open + Solaris 3D Workbench)

### Dodano
- **Przeglądarkowy edytor 3D i tekstur (`tools/solaris_workbench.py` / `start_workbench.sh`):** rasteryzer UV w palecie AGA 256 kolorów, malowanie owiewek kabin (`Bank 2`) i poszycia z symetrią lustrzaną `X ↔ -X`, znaczniki pozycji pilota `PILOT (EYE)` oraz luf działek `GPNT`, automatyczne przeliczanie światłocienia 3D, łatanie dziur i wygładzanie siatki oraz edycja stożków silników (`Bank 3`) na żywo.
- **Uniwersalny potok modowania (`tools/fs2_mod_builder.py` + `MODDING.md`):** automatyczny eksport parametrów AI z tabel `ai.tbl` (`tools/fs2_ai_extract.py`), modeli `.pof` wraz z dyszami `FUEL` i punktami działek (`tools/solaris_pof_exporter.py`), konwersja audio `.ogg` na 14-bitowy mikser Paula (`tools/solaris_audio_import.py`) oraz parser misji `.fs2` i kampanii `.fc2` (`tools/fs2_mission_parser.py`).
- **Pełna lokalizacja PL i audio z moda *Solaris*:** polskie tłumaczenie odpraw VN, celów operacji i komunikatów radiowych z zachowaniem nazw własnych oraz oryginalne odgłosy broni (`cwlaser`, `maxim`), muzyka i nagrania głosowe pilotów.

### Poprawiono
- **Wyloty laserów gracza (`fs2_math_fso.i`):** skorygowano wektory gondol działek, dzięki czemu wiązki *Subach HL-7* wychodzą z dolnego lewego i dolnego prawego skrzydła wprost do celownika.
- **Walka 3D AI i balans starć (`fs2_world.i`, `freespace2.s`):** rozdzielono kolory laserów (cyjan *Solaris* vs karmazyn *Qahtadnan*), dodano rozproszenie szyku bojowego eskadr, poprawiono odczyt pakietów dyskowych misji (`data/m00.pak .. m28.pak`) oraz wyeliminowano przedwczesne katapultowanie po spadku samych tarcz.

### Galeria v2.0.3 — Nowe sceny & Solaris 3D Workbench

| Hangar *Viper Defender* | Polska odprawa VN | Walka 3D & Działka *Subach HL-7* | Solaris 3D & Texture Workbench |
| :---: | :---: | :---: | :---: |
| ![Hangar](docs/v203_shot1.png) | ![Odprawa PL](docs/v203_shot2.png) | ![Walka 3D](docs/v203_shot3.png) | ![Workbench](docs/v203_workbench.png) |

---

## [v2.0.2] — 2026-12-13 (Ulepszenia i poprawki — Solaris Edition)

- **Konwersja tekstur i modeli 3D (`.pof` / `.dds` → AGA):** dopracowany potok `tools/fs2_tex_conv.py` z odwzorowaniem tekstur `128×128` oraz pełną geometrią jednostek *Solaris* (*Viper Defender*, *FNS Artemis*, *Sinarus*, *Qahtadnan Raider*).
- **Płomienie silników i wiązki bojowe 3D:** dodane symetryczne stożki wylotowe silników 3D, ciągłe wiązki laserowe z celowaniem z wyprzedzeniem (*Lead Target Prediction*) oraz nieprzezroczyste tła paneli konsoli MFD.
- **Optymalizacja dolnej konsoli HUD:** szybkie wypełnianie tła paneli MFD po 16 bajtów na cykl oraz poprawione wyrównanie ramek celownika, radaru i telemetrii.

---

## [v2.0.1] — 2026-12-13 (Solaris 6DoF & Pure M68k 3D Math Update)

| <img src="docs/v201_shot1.png" width="210"> | <img src="docs/v201_shot2.png" width="210"> | <img src="docs/v201_shot3.png" width="210"> | <img src="docs/v201_shot4.png" width="210"> |
|:---:|:---:|:---:|:---:|
| **1. Przelot 3D — *FNS Artemis*** | **2. Hangar 3D — *Viper Defender*** | **3. Odprawa VN — *Task Force 55*** | **4. Walka 360° & MFD 3D** |

- **Jednolity potok macierzowy `vm_angles_2_matrix` + `g3_start_instance_matrix` (`engine/aura3d_v2.i`):** przeniesiono transformację macierzy instancji z *FreeSpace 2 Open* do czystego asemblera M68k (`M_inst = M_cam · M_obj` obliczane raz na obiekt), naprawiono zakres tablicy odwrotności `recip_table_32` (`Z >= 512` przełączane na sprzętowe dzielenie 32-bitowe `divs.l`) oraz dodano pełny `guard-band` ekranowy `X/Y` eliminujący zniekształcenia siatki 3D.
- **Fizyka bezwładnościowa 6DoF i sferyczna kolizja statek–statek (`fs2_game/fs2_flight.i`, `fs2_game/fs2_world.i`):** wprowadzono rzeczywisty wektor pędu statku (`ship_vx/vy/vz`) z poślizgiem w zakrętach (*drift*), sprężyste odbicie przy przekroczeniu promienia kolizji kadłubów oraz usunięto zatrzaskiwanie spustu (*autofire*) przy wychodzeniu z odprawy.
- **Autentyczne jednostki i tekstury kampanii *Solaris* (`fs2_game/fs2_models.i`, `fs2_game/fs2_texbank.bin`, `data/m00.pak`..`m28.pak`):** zaimportowano 6 oryginalnych modeli `.pof` z paczki *Solaris* (`cwfighter`, `hunter`, `bomber3`, `cwfrigate`, `cwcarrier` jako flagowy *FNS Artemis*, `corvette2`) z filtrowaniem pod-obiektów, wielowarstwowym teksturowaniem płyt pancernych, wyraźnym podziałem barw stron konfliktu oraz kompletem 29 misji kampanii.
- **Nowa plansza odprawy VN *Solaris*, kamera `F2` Chase Cam i holoprojektor MFD (`fs2_game/fs2_prologue.i`, `fs2_game/fs2_hud.i`):** przebudowano ekran odprawy komunikatora floty (*Cavill / Ramly*, cele `#Goals`, wybór uzbrojenia), dodano widok zewnętrzny 3D za myśliwcem *Viper Defender* pod klawiszem **`F2`** oraz obracający się model 3D namierzonego celu w lewym panelu MFD.

---

## [v2.0.0-alpha.1] — 2026-12-12 (Generacja OpenSpace AGA / Solaris Edition)

| <img src="docs/v2_shot1.png" width="240"> | <img src="docs/v2_shot2.png" width="240"> | <img src="docs/v2_shot3.png" width="240"> |
|:---:|:---:|:---:|
| **1. Przelot 3D — *FNS Artemis* & *Viper Defender*** | **2. Walka 360° — Eskadra *Solaris*** | **3. Kokpit 3D & Ramka Namierzania Celu** |

- **Natywny tryb pełnoekranowy `640×480` Non-Interlaced AGA (`engine/aura3d_v2.i`, `engine/c2p_chunky.i`, `fs2_game/freespace2.s`):** przejście z `320×256` na wysoką rozdzielczość `640×480` (256 kolorów, 8 bitplanów) z 16-bitowym buforem głębokości Z-Buffer (`614 400 B`), rzutowaniem 32-bitowym `divs.l` oraz bezszwową fraktalną mgławicą fBm (`256×256`).
- **Zamknięte bryły 3D bez dziur — Vertex Welding (`tools/fs2_pof_extract.py`, `tools/import_mod_pack.py`):** dodano algorytm spawania bliskich wierzchołków oraz dwustronny Z-Buffer w `draw_mesh_v2`, dzięki czemu okręty liniowe *FNS Artemis* (`battlecruiser3.pof`) i myśliwce *Viper Defender* (`advfighter.pof`) posiadają pełne, lite poszycie (`1000–1150` trójkątów na model).
- **Sprzętowy silnik audio Paula 28 kHz na przerwaniu Level 4 IRQ (`engine/paula14_dsp.i`, `fs2_game/fs2_audio.i`):** podwójne buforowanie w fizycznym ChipRAM (`dcb.b`) sterowane przerwaniem `AUD0 IRQ` (`28 000 Hz` niezależnie od FPS), wyłączenie analogowego filtra CIA (`$bfe201`/`$bfe001`), dedykowany strumień ścieżki muzycznej `.ogg` oraz 6-kanałowy mikser programowy SFX.
- **Automatyczny potok FSNebula / KnossosNET i kampania *Solaris* (`tools/fetch_open_pack.py`, `tools/fs2_vp_convert.py`, `fs2_game/fs2_prologue.i`):** automatyczne pobieranie i konwersja otwartych kampanii (10 operacji z *Solaris*: *Eyes in the Dark*, *Force Your Way*, *Red Revolution* itd.), przelot 3D nad *FNS Artemis*, hangar 3D, *Fleet Communique* oraz zapis postępu pilota (`data/pilot.sav`) przez `dos.library`.
- **Walka 360° i wydania THEA1200 (`fs2_game/fs2_flight.i`, `fs2_game/fs2_world.i`, `tools/build_fs2.py`):** precyzyjne sterowanie przyrostowe myszą/padem USB/klawiaturą, celownik z białą ramką namierzania (`E`/`T`) i wskaźnikiem wyprzedzenia ognia, rakiety samonaprowadzające oraz ujednolicone archiwa `AstralFrontier_OpenSpace_AGA.lha` (karuzela THEA1200 / WHDLoad) i `AstralFrontier_OpenSpace_AGA_THEA1200.zip` (FS-UAE).

---

## [v1.0.0] — 2026-12-02 (Classic AGA 320×256 Edition)

| <img src="docs/fs2_screen_1.png" width="210"> | <img src="docs/fs2_screen_2.png" width="210"> | <img src="docs/fs2_screen_3.png" width="210"> | <img src="docs/fs2_screen_4.png" width="210"> |
|:---:|:---:|:---:|:---:|
| **1. Hala główna v1.0** | **2. Odprawa v1.0** | **3. Walka 3D v1.0** | **4. Kokpit HUD v1.0** |

- Pierwsza pełna wersja symulatora 3D AGA (`320×256`, 256 kolorów) z obsługą oryginalnych archiwów `.vp` oraz trybu Clean-Room z muzyką ProTracker `.MOD`.
