# Architektura Modułowa i Dziennik Zmian Silnika (Aura 3D + Vector + Paula)

## Aktualna mapa wspólnych modułów (`engine/` — 5 podsystemów, 15 modułów)
1. **Potok 3D AGA (`Aura 3D`):**
   - `engine/aura3d_math.i` — macierze 3×3, transformacje do układu kamery i rzutowanie `640×480`.
   - `engine/aura3d_mesh.i` — potok siatek 3D, *Guard-Band Culling* oraz pole 128 gwiazd/pyłu 3D z testem Z-Buffera (`aura3d_draw_starfield`).
   - `engine/aura3d_raster.i` — superskalarny rasteryzer skanlinii UV z 16-bitowym Z-Bufferem (`614 400 B`).
   - `engine/aura3d_envmap.i` — *Environment Mapping* i stan `aura_bss` wyrównany pod cache MC68040/060.
   - `engine/aura3d_v2.i` — lekki plik zbiorczy (`include` powyższych 4 modułów).
2. **Podsystem Audio (`Paula Engine`):**
   - `engine/paula_hal.i` — sprzętowy HAL Amiga Paula (4 kanały DMA `28 kHz`, sprzętowe podwójne buforowanie `AUDxLC` bez konfliktów Level 4 IRQ).
   - `engine/paula_mixer.i` — strumieniowanie muzyki z synchronizacją `INTREQR` (`8192 B` na półbufor) + mikser SFX i priorytetowy kanał głosowy *Betty* (`AUD2/3`).
   - `engine/paula14_dsp.i` & `engine/pt_player.i` — interfejs zbiorczy DSP oraz odtwarzacz `.MOD`.
3. **Silnik Wektorowy (`Vector Engine`):**
   - `engine/vector_engine_unified.i`, `engine/vec3d_engine.i`, `engine/vec_cutscene_module.i`, `engine/hp_meshes.i`.
4. **Warstwa Sprzętowa AGA & C2P (`HAL`):**
   - `engine/gfx_engine.i`, `engine/c2p_chunky.i`, `engine/fast_clear.i`, `engine/thea1200_hw.i`.
5. **Komunikacja & I/O (`IPC / Loader`):**
   - `engine/engine_ipc.i` (`ABI v2.0`), `engine/disk_loader.i`.

## Ostatnio zweryfikowane poprawki
- Rozdzielono `aura3d_v2.i` na 4 moduły i `paula14_dsp.i` na 2 moduły bez zależności od symboli gry (`fs2_*`).
- Dodano pole 128 gwiazd/pyłu 3D w przestrzeni kamery (`aura3d_draw_starfield`).
- Wdrożono bezprzerwaniowe audio Paula (muzyka na `AUD0/1`, strzały i głos pilota/Betty na `AUD2/3`).
- Wdrożono 4-kwadrantowe tarcze (`Przód / Tył / Lewa / Prawa`) oraz ujednolicono osie sterowania lotem (`fs2_flight.i`).

## Aktualizacja 2026-12-15 (Wieczór)
- Rozbudowano potok 3D o hierarchiczne pod-obiekty (`draw_subobject_v2` — obracające się wieżyczki działowe i pierścienie radarowe) oraz iskry cząsteczkowe 3D przy trafieniach (`aura3d_spawn_particles`).
- Oczyszczono `engine/vector_engine_unified.i` do 0 symboli gry, przenosząc przerywniki i siatki fabularne do `fs2_game/fs2_intro.i`.
- Rozbito edytor `Solaris 3D & Texture Workbench` na 4 moduły w `tools/workbench/` (`wb_io.py`, `wb_importers.py`, `wb_subobjects.py`, `wb_server.py`) z generatorem i eksportem pod-obiektów 3D.
- Zaktualizowano 3-aktowe Intro 3D (`fs2_game/fs2_prologue.i`) oraz przywrócono pełny kokpit/HUD w Tech Demo.

## Aktualizacja 2026-12-25 (Audio Paula / THEA1200)
- Zweryfikowano format wszystkich plików `data/mus_*.adp`: 4-bajtowy nagłówek Big-Endian (długość payloadu) + czysty **signed 8-bit PCM** (28150 Hz, bez ADPCM i bez offsetu `128`).
- `engine/paula_hal.i` (`a2dd17d5` → `6aa940a8`): wydłużono oczekiwanie po włączeniu DMA `AUD0`/`AUD1` (`$8203`) z `1` do `4` linii rastera przed czyszczeniem `$0180` i kolejkowaniem `p14_mus_b1`, aby wyeliminować startowy wyścig podwójnego buforowania.

## Aktualizacja 2026-12-26 (TM-024 — Wyrównanie pętli pod cache M68020/040 JIT / Emu68)
- Dodano wyrównanie `cnop 0,4` przed krytycznymi pętlami w:
  - `engine/c2p_chunky.i` (`.c2p_lp:`, CRC32 `45295575`),
  - `engine/aura3d_raster.i` (`.px_lp:`, `scan_uvz_edge:`, CRC32 `2d0fdd87`),
  - `fs2_game/fs2_world.i` (`.nb_x:`, CRC32 `949816f4`).
- Przebudowano oba obrazy `.hdf` (`PL`/`EN`) z kodem `0` i zweryfikowano brak regresji na zrzucie Amiberry (`91 217` B).

## Aktualizacja 2026-12-26 (TM-025 — Optymalizacja pętli `scan_uvz_edge`)
- `engine/aura3d_raster.i` (`2d0fdd87` → `8b1aaf49`): wyniesiono obcinanie `cmp.w #479,d3` i wczesne wyjście `cmp.w d3,d1 / bgt.w .se_done` przed pętlę `.se_step` oraz wyrównano `.se_step:` do `cnop 0,4`.
- Eksperymenty z `engine/aura3d_mesh.i` (`mulu.w #6` → `add.w`) i `engine/aura3d_math.i` (próg `recip_table_32` `2048`) zostały wycofane po wykryciu regresji do czarnego ekranu na zrzutach Amiberry.

## Aktualizacja 2026-12-26 (TM-026 — Naprawa JIT w Amiberry = `50.0 FPS` w `640×480`!)
- Wykryto i naprawiono przyczynę `JIT: cache=0` w profilach `.uae` (brak `cycle_exact=false`, `cpu_cycle_exact=false`, `blitter_cycle_exact=false`, `cpu_compatible=false`).
- Po włączeniu prawdziwego `JIT=CPU=8192. fast` średni czas renderowania klatki `640×480` AGA (256 kol.) spadł z `766 ms` do **`8.16 ms`** (`skybox 1.87 ms`, `clear_z 0.11 ms`, `scena 3D 5.75 ms`, `c2p 0.43 ms`) — gra trzyma **zablokowane `50.0 FPS` (`20.01 ms`/VBL)** z ponad `55%` zapasu CPU!
- Zaktualizowano również profile THEA1200 (`releases/AstralFrontier_Solaris_AGA_{PL,EN}.cfg`).

## Aktualizacja 2026-12-26 (TM-027 — Szybszy skybox `2×1` i potwierdzone przejście do hangaru)
- `fs2_game/fs2_world.i` (`949816f4` → `d249013f`): dwukrotnie mniej odczytów tekstury mgławicy `fs2_sky_nebula` w `fs2_render_space_skybox` (`u_step = 204`, `320` próbek poziomo × `2`, bez widocznej utraty jakości, `-8 B` kodu).
- Zweryfikowano pełne przejście **intro (600 klatek, ~12 s przy `50 FPS`) → hangar `FNS Artemis`** (`Viper Defender` 3D, `/tmp/amiberry_tm027_16s.png`).

## Aktualizacja 2026-12-26 (TM-028 — Kampania Solaris: 10 unikalnych misji + pełne audio radiowe/Betty)
- `fs2_game/fs2_campaign_vp.i`: wszystkie 10 misji (*Eyes in the Dark* … *Survival*) mają teraz unikalne odprawy, komunikaty radiowe, różne formacje i eskalujący poziom HP przeciwników (`420` → `2150`).
- `fs2_game/fs2_audio.i`: dodano `fs2_play_radio_sfx` (`sfx16_radio.bin`, `28 000 B`).
- `fs2_game/fs2_flight.i` i `fs2_game/fs2_rules.i`: podpięto `fs2_play_betty_comms`, `fs2_play_radio_sfx` i `fs2_play_voice_alert` w rozkazach skrzydłowego (`V`), starcie misji i porażce; usunięto zbędne czyszczenie `chunky_buf` w `fs2_check_defeat` i dodano obsługę zatrzasków `lmb_latched`/`kbd_latched_raw` w `fs2_check_victory`.

## Aktualizacja 2026-12-26 (TM-029 — Audyt matematyki 3D/AI i naprawa 3 błędów)
- Zweryfikowano ortonormalność `build_rot_matrix_3d` w `engine/aura3d_math.i` (max błąd `2.2%`).
- `fs2_game/fs2_fx_beams.i` (`9471c141` → `5b32fceb`): naprawiono błąd FOV `2×` dla wiązek beam (`256` → `512`) i zamieniono `divs.w` na `divs.l`.
- `fs2_game/fs2_ai.i` (`eefe1ae5` → `0393f924`): zamieniono `divs.w d4,d0` na 32-bitowe `divs.l d4,d0` (eliminacja przepełnienia `V=1` i losowych skrętów AI).
- `fs2_game/fs2_world.i` (`d249013f` → `4b335592`): dodano `moveq #0,d6` przed `move.w #14000,d6` / `divs.w d5,d6` w wirze skoku podprzestrzennego.

## Aktualizacja 2026-12-26 (TM-030 — Cele odpraw `m00..m09.pak` i sterowanie hangar/odprawa)
- Naprawiono puste pole `goal1` (`+64`) i urwane 2-literowe śmieci w `goal2` (`+128`) we wszystkich 10 plikach misji `data/m00.pak` – `data/m09.pak` (pełne polskie cele operacji).
- `fs2_game/fs2_prologue.i` (`479f9260` → `2ae5db80`): dodano pełną obsługę zatrzasków `lmb_latched` i `kbd_latched_raw` w hangarze i odprawie (klawisze i LPM nie gubią już krótkich kliknięć) oraz `fs2_play_radio_sfx` przy otwarciu odprawy.

## Aktualizacja 2026-12-26 (TM-031 — Pełne 10-liniowe polskie odprawy fabularne Solaris)
- Wypełniono cały 10-liniowy blok odprawy (`+324..+963`) we wszystkich 10 misjach `data/m00.pak` – `data/m09.pak` spójnymi polskimi tekstami fabularnymi kampanii Solaris (zamiast 2 urwanych angielskich linii).

## Aktualizacja 2026-12-26 (TM-032 — Bezpośredni import z **Solaris v3.0.2** + fix konwertera audio)
- Pobrano z FSNebula do lokalnego `packs/` (ignorowanego w `.gitignore`) oryginalne pakiety `Slrs-Core` (`57` misji `.fs2`, tabele `ships.tbl`/`weapons.tbl`/`ai_profiles.tbl`/`rank.tbl`), `Slrs-Cockpits` i `Slrs-Scripts`.
- Naprawiono `NameError` (`RATF` → `RATE`) w `tools/solaris_audio_import.py`.
- Dodano `tools/import_solaris_missions.py` i wygenerowano `fs2_game/fs2_campaign_vp.i` bezpośrednio z oryginalnych misji `1.fs2` – `10.fs2` (`546` obiektów źródłowych).

## Aktualizacja 2026-12-26 (TM-033 — Misje 11–28, 10 rang z `rank.tbl` i stałe `ai_profiles.tbl`)
- Dodano `tools/import_solaris_paks.py` i wypełniono `data/m10.pak` – `data/m27.pak` oryginalnymi tytułami, celami i dialogami VN z `Solaris v3.0.2` (`11.fs2`–`28.fs2` + `m11_vn.txt`–`m28_vn.txt`).
- `fs2_game/fs2_tables.i` (`0d89d179`): dodano parametry AI/fizyki z `ai_profiles.tbl` *Solaris v3.0.2*.
- `fs2_game/fs2_prologue.i` (`e6b67d7c`): rozszerzono system rang pilota z 5 do pełnych 10 rang według `rank.tbl`.

## Aktualizacja 2026-12-26 (TM-034 — Oryginalne efekty SFX z **Solaris v3.0.2**)
- Przekonwertowano 6 głównych efektów dźwiękowych wprost z `packs/slrs-audio/data/sounds/*.ogg` (`cwlaser`, `cwlaser2`, `missilelaunch`, `Exp_Fighter`, `Comm_Voice_Start`, `bettycomms`) do `fs2_game/sfx16_*.bin` (`16-bit BE PCM @ 28 150 Hz`).

## Aktualizacja 2026-12-26 (TM-035 — Czytelny font `5×10` na intro, planszach odpraw i w HUD)
- `fs2_game/fs2_hud.i` (`26538195` → `825f0d3a`): podwojono wysokość znaków w `fs2_draw_mini_text` (`5×5` → **`5×10` px**) — eliminuje migotanie 1-pikselowych linii poziomych na przeplocie `640×480` `LACE` i znacząco poprawia czytelność napisów na intro, w hangarze i na odprawach.

## Aktualizacja 2026-12-26 (TM-036 — Stabilna niebieska ramka UI we wszystkich aktach intro)
- `fs2_game/fs2_prologue.i` (`e6b67d7c` → `7933e563`): dodano brakujące `move.w #36,d0` i `move.w #336,d1` przed `bsr.w ui_draw_panel` w `.iv_ui:`, co całkowicie wyeliminowało miganie i skakanie niebieskiego panelu pod napisami w Akcie III intro.

## Aktualizacja 2026-12-26 (TM-037 — Krytyczny fix: brak przeciwników w misjach)
- `fs2_game/fs2_world.i`: usunięto błędny odczyt statków z `fs2_disk_mis_buf+484` (który wskazywał w środek tekstu odprawy ASCII `+324..+963` i generował losowe pozycje/HP/frakcje!) — `fs2_init_campaign_mission` ładuje teraz zawsze prawdziwą tablicę `vp_camp_ships`.
- `fs2_game/fs2_campaign_vp.i`: w misji 0 ustawiono 2 skrzydłowych po bokach gracza oraz wrogie myśliwce, bombowce i korwetę prosto przed dziobem (`Z=1900..4800`).

## Aktualizacja 2026-12-26 (TM-038 — Kolizje gracz-statek, rozkład M0 i dynamiczne AI)
- `fs2_game/fs2_world.i` (`0a51f320`): dodano sprężystą kolizję sferyczną gracz ↔ statek (`R=360`/`680`) z odbiciem, obrażeniami tarczy/kadłuba, błyskiem trafienia i dźwiękiem `fs2_play_boom_sfx`.
- `fs2_game/fs2_campaign_vp.i` (`c299a3ef`): rozsunięto formacje misji M0 po całym sektorze (`Z=2750..6800`, skrzydłowi `Z=950..1050`).
- `fs2_game/fs2_ai.i` (`83732d76`): szybsze zwroty w `ATTACK_RUN` i zróżnicowany czas/kierunek `BREAK_OFF` (koniec identycznych kółek wszystkich statków).

## Aktualizacja 2026-12-26 (TM-039 — Fix autocelowania/kamery i punkty dział z `cwfighter.pof`)
- `fs2_game/fs2_world.i` (`58bfe577`): usunięto z `fs2_target_nearest_enemy` błędny kod `aura3d_update_draw_particles` i nadpisywanie `cam_x/y/z` z `fs2_cc_sx/y/z`.
- `fs2_game/fs2_math_fso.i` (`ef5dc34f`): wylot laserów `fso_calc_bolt_vectors` dopasowany do oryginalnych punktów `fs2_ship_guns` z `cwfighter.pof` (`±52, -56, +76`).

## Aktualizacja 2026-12-26 (TM-040 — Ciągłe rzutowanie 3D `Z < 512`, fix kamery `F2` i stabilny start DMA)
- `engine/aura3d_math.i` (`dfa98bdb`): usunięto zbędny drugi `asr.l #8` w `recip_table_32` i podniesiono próg do `2048` — wyeliminowano kurczenie się obiektów `256×` w stronę środka ekranu przy bliskim przelocie (`Z = 140..511`).
- `fs2_game/fs2_world.i` (`bb986785`): przywrócono `cam_x/y/z` z `fs2_cc_sx/y/z` po renderowaniu kamery 3. osoby (`F2`) oraz `aura3d_update_draw_particles` dokładnie raz na klatkę.
- `engine/gfx_engine.i` (`4bff054a`): dodano synchronizację z końcem ramki VBL przed `COPJMP1` i włączeniem DMA w `sys_takeover`.

## Aktualizacja 2026-12-26 (TM-041 — `2.5×` większy sektor M0 i płynniejsze łuki AI)
- `fs2_game/fs2_campaign_vp.i` (`45127dab`): powiększono sektor bojowy M0 (`X=-4800..+4650`, `Z=3400..13500`).
- `fs2_game/fs2_ai.i` (`32dd5fc5`): `BREAK_OFF` od dystansu `1800`, czas odlotu `60..91` klatek, offset szyku `950`/`650` i płynne łuki `asr #3` (koniec zbijania się wszystkich statków w środku).

## Aktualizacja 2026-12-26 (TM-042 — Twarda kolizja, `4×` częstsze lasery AI i radar `360°`)
- `fs2_game/fs2_world.i` (`71818a34`): wypchnięcie gracza i statku na pełny dystans `R+120` (`R=450`/`850`) + wyhamowanie `ship_throttle=42` przy zderzeniu.
- `fs2_game/fs2_ai.i` (`00059e26`): `4×` częstsze serie laserowe myśliwców i skrzydłowych (`and.w #15`) oraz `2×` częstszy ogień okrętów liniowych (`and.w #31`).
- `fs2_game/fs2_campaign_vp.i` (`fa7c3b2b`): rozmieszczenie wrogów M0 w pełnym pierścieniu `360°` wokół sektora.

## Aktualizacja 2026-12-26 (TM-043/TM-044 — **KONIEC losowego czarnego ekranu przy starcie: `4/4 = 100%`**)
- `engine/gfx_engine.i` (`c944b674`): poprawna sekwencja HRM (`INTREQ` → `COP1LC` → `DMACON=$83c0` → `COPJMP1` → `BPL1DAT=0`).
- `fs2_game/fs2_boot.i` (`81fb9556`): **główny bug całej sesji** — w `fs2_load_file_dos` wywoływano `Permit()` 7× bez `Forbid()`, co obniżało `ExecBase->TDNestCnt` do `-8` i zawieszało DOS w `75%` startów. Zabezpieczono warunkiem `tst.b 295(a6) / bmi.s .lf_no_perm` → **`4/4` pewnych startów!**

## Aktualizacja 2026-12-26 (TM-045 — Kolizja w pełnej skali `>> 14` i dystans walki `2600`)
- `fs2_game/fs2_world.i` (`121c1b3f`): promień `R=680`/`1150`, pełna skala wypychania (`asl.l #6`), natychmiastowe odświeżenie `d4`/`d6` przed rysowaniem w tej samej klatce, usunięto stałe wyhamowanie `ship_throttle=42`.
- `fs2_game/fs2_ai.i` (`d9209216`): `BREAK_OFF` od dystansu `2600` (`70..101` klatek), offset szyku `1200`/`800`.

## Aktualizacja 2026-12-26 (TM-046 — Przepisanie `fs2_game/fs2_ai.i` od nowa + Wiki)
- `fs2_game/fs2_ai.i` (`2d4f6c23`): przepisano całkowicie od nowa na wzór *Solaris `ai_profiles.tbl`* — dodano limit `TBL_SLRS_MAX_PLAYER_ATK = 3` jednoczesnych atakujących gracza, separację boids (`< 1500`) między wszystkimi żywymi statkami oraz czyste stany `ATTACK_RUN` / `EVADE` / `CAPITAL`.
- Odświeżono Wiki projektu (`105` modułów, `987` procedur).

## Aktualizacja 2026-12-26 (TM-047 — Balans prędkości dogfight Solaris i ciaśniejsze łuki AI)
- `fs2_game/fs2_flight.i` (`f4e4e67a`): `asl.l #7` → `asl.l #6` (gracz przy `throttle=75`: `9.0` jedn./kl. zamiast `18.0`, idealnie zbalansowane z myśliwcami AI `8.0`; `100%` → `12.0`, dopalacz → `22.0`).
- `fs2_game/fs2_world.i` (`cc4fefc5`): startowy `ship_throttle = 55` (płynne wejście w bitwę).
- `fs2_game/fs2_weapons.i` (`3c563331`): usunięto duplikat `move.w #100,player_hull`, reset `ship_throttle = 55`.
- `fs2_game/fs2_ai.i` (`9c66f75f`): `EVADE` od `1600`, timer `36..51` klatek (`0.7–1.0 s`), łuk boczny `±2200` / `±850` (szybki powrót do walki kołowej).
- Zdeduplikowano i posortowano `docs/TIMEMACHINE.md`, zaktualizowano Wiki (`105` modułów, `987` procedur).

## Aktualizacja 2026-12-26 (TM-048 — **KRYTYCZNY FIX: `180°` błędu znaków `yaw`/`pitch` w AI i fizyczne odbicie kolizji**)
- `fs2_game/fs2_ai.i` (`bf63a78a`): naprawiono odwrotne znaki `vx = -sin(yaw)*cos(pitch)` i `vy = +sin(pitch)` niezgodne z `build_rot_matrix_3d` (wcześniej statki leciały bokiem/tyłem i kręciły się w kółko!), wdrożono dokładny 8-oktantowy `atan2_256(-dx, dz)` (`max err 4.69°` na `360°`) oraz poprawiono `.ai_capital:`.
- `fs2_game/fs2_world.i` (`77b19dcd`): kolizja gracz ↔ statek odpycha wyłącznie w dominującej osi `self - cam` (koniec teleportu) i fizycznie odbija prędkość gracza (`ship_vx`, `ship_vz`).
- Zaktualizowano Wiki (`105` modułów, `987` procedur).

## Aktualizacja 2026-12-26 (TM-050 — Nowy świat 3D OpenFreeSpace / Solaris i nowy moduł `aura3d_clip.i`)
- `engine/aura3d_clip.i` (`06dd6d6e`) + `engine/aura3d_v2.i` (`e252efd1`): dodano czyste funkcje wektorowe 3D (`a3d_atan2_256`, `a3d_rot_forward`, `a3d_approx_dist3`, `a3d_vec3_dot`).
- `fs2_game/solaris_obj.i` (`fb21573b`): nowa 64-bajtowa struktura obiektów FSO (`solaris_objs`, `14` slotów) z jednokierunkową synchronizacją do legacy `fs2_ships`.
- `fs2_game/solaris_physics.i` (`f4ee1598`): pełna fizyka ciał sztywnych — kolizje sfera ↔ sfera między wszystkimi parami statków oraz gracz ↔ statek.
- `fs2_game/solaris_ai.i` (`96ea6478`): czyste AI FSO (zero skokowego `boids`, martwe strefy `±2`, LERP `roll /4`, inercja prędkości `/8`, limit `3` atakujących gracza, ogień w przednim stożku).
- `fs2_game/fs2_world.i` (`52e8daa3`) & `fs2_game/freespace2.s` (`2e7d9201`): podpięto nową 4-fazową pętlę świata.
- Zaktualizowano Wiki (`109` modułów, `995` procedur).

## Aktualizacja 2026-12-26 (TM-051 — Dual-Bus Audio Paula, hierarchia `.pof` i izotropowe misje Solaris 1:1)
- `engine/paula_hal.i` (`96874c87`) + `engine/paula_mixer.i` (`5dbaecc5`): oddzielne bufory DMA `AUD2` (`22 050` B SFX) i `AUD3` (`65 536` B = `2.33 s` głos), dokładny timer trwania próbki — lasery nie przerywają i nie ucinają skrzydłowych.
- `fs2_game/fs2_audio.i` (`751cd53a`): pełna długość `#64000` próbek dla `sfx16_v_*` na dedykowanej szynie `AUD3`.
- `tools/fs2_pof_extract.py` (`3c6d059d`): akumulacja offsetów submodeli po drzewie `parent` i delikatniejsze spawanie wierzchołków (`grid = 14..64`, przebudowane `fs2_game/fs2_models.i`, `172 788 B`).
- `tools/import_solaris_missions.py` (`5f446182`) + `fs2_game/fs2_campaign_vp.i` (`e14b5b33`): skalowanie izotropowe `1:1` i priorytet okrętów liniowych z `1.fs2`–`10.fs2`.
- Zaktualizowano Wiki (`109` modułów, `995` procedur).

## Aktualizacja 2026-12-26 (TM-052 — Duży sektor bojowy i `MIN_DIST >= 2198` w każdej misji)
- `tools/import_solaris_missions.py` (`845f7b75`) + `fs2_game/fs2_campaign_vp.i` (`798f586b`): powiększono sektor do `span → 11 000` (`Z = 1500..11 800`) i dodano relaksację sfer (wcześniej statki w `M0` startowały w odległości `36` jedn. przy `r_sum = 840`!). Wszystkie 10 misji mają teraz `MIN_DIST = 2198..2200`.
- `fs2_game/solaris_ai.i` (`48a1b105`): szersze naloty i odejścia (`EVADE` od `1900`, `70` klatek = `1.4 s`, łuk `±2400` / `±700`).

## Aktualizacja 2026-12-26 (TM-053 — Oryginalne głosy z `packs/slrs-audio` i prawdziwy ekran porażki)
- Przekonwertowano 6 oryginalnych głosów/alarmów z `packs/slrs-audio` (`bettyhull.ogg`, `bettysubspace.ogg`, `CWPilotM-engage.ogg`, `CWPilotM-attack.ogg`, `Weapons_Missile_Warning.ogg`, `Directive_Complete.ogg`) do `fs2_game/sfx16_*.bin` w pełnej długości (`45 102` / `64 000` próbek @ `28 150 Hz`) na szynie `AUD3`.
- `fs2_game/fs2_audio.i` (`86bb0525`): zaktualizowano długości `b_hull` (`#45102`) i `b_sub` (`#64000`).
- `fs2_game/fs2_weapons.i` (`7dbc7bb3`): usunięto cichy reset `player_hull = 100` — teraz po utracie kadłuba włącza się prawdziwy ekran porażki `fs2_check_defeat` (`fs2_rules.i`).

## Aktualizacja 2026-12-26 (TM-054 — Koniec dziur w poszyciu modeli 3D z bliska)
- `engine/aura3d_mesh.i` (`3f08c9d5`): poszerzono Guard-band w `draw_mesh_v2` z `[-320..960] × [-240..720]` na `[-640..1280] × [-480..960]` oraz limit trójkątów-igieł z `320×240` na `640×480` px, dzięki czemu duże płyty poszycia kadłubów nie znikają z bliska.

## Aktualizacja 2026-12-26 (TM-055 — Nowa kamera trzeciej osoby TPP `solaris_tpp.i`)
- `fs2_game/solaris_tpp.i` (`e14d21cd`) + `fs2_game/fs2_world.i` (`82f369b7`) + `fs2_game/freespace2.s` (`60f3727c`): kamera cofnięta `-1450` (`-1710` z dopalaczem) i uniesiona `+340`, dynamiczny `yaw/pitch/roll` modelu gracza w zakręcie.
- `fs2_game/fs2_flight.i` (`33e19ae1`): przełączanie `FPP ↔ TPP` na zatrzasku `kbd_latched_raw` dla `F2` (`$51`) i `F3` (`$52`) z dźwiękiem radia.
- `fs2_game/fs2_hud.i` (`b84ab6f7`): ukrycie rozpórek szyby kokpitu w widoku `TPP`.
- Zaktualizowano Wiki (`110` modułów, `996` procedur).

## Aktualizacja 2026-12-26 (TM-056 — Wylot laserów z działek `fs2_ship_guns` w TPP i z dziobu wrogów)
- `fs2_game/fs2_math_fso.i` (`652a6180`): usunięto błędny podwójny offset `+1150 / -220` w trybie `TPP` — w obu widokach (`FPP` i `TPP`) lasery gracza wylatują dokładnie z `fs2_ship_guns` (`±52, -56, +76`) z `cwfighter.pof`.
- `fs2_game/fs2_weapons.i` (`d6fcb752`): lasery wrogów startują z dziobu / luf (`pos + vel * 6`) zamiast ze środka kadłuba.

## Aktualizacja 2026-12-26 (TM-057 — Sprężynowa kamera TPP i kolejność `AI → Fizyka → TPP`)
- `fs2_game/solaris_tpp.i` (`8c6810ec`): dodano sprężynowe opóźnienie kamery (`tpp_lag_yaw`, `tpp_lag_pitch`, `tpp_lag_roll`, `LERP /4`) — statek płynnie ucieka po ekranie w zakręcie i odskakuje do przodu przy dopalaczu.
- `fs2_game/fs2_world.i` (`9bcf5032`): przeniesiono `solaris_tpp_enter` **po** `solaris_physics_step`, dzięki czemu kolizje liczą się zawsze w rzeczywistej pozycji statku gracza.

## Aktualizacja 2026-12-26 (TM-058 — Synchronizacja laserów TPP z przesunięciem modelu `fs2_hercules`)
- `fs2_game/fs2_math_fso.i` (`47cb3cde`): w trybie `TPP` `fso_calc_bolt_vectors` uwzględnia teraz `tpp_lag_yaw * 2` (right), `tpp_lag_pitch * 2 + 100` (up) oraz `boost_held` (`+200` fwd), dzięki czemu oba lasery wylatują spod gondoli poruszającego się statku także w ostrym zakręcie.

## Aktualizacja 2026-12-26 (TM-059 — Lufy przed dziobem `fs2_hercules` `(±165, -40, +420)`)
- `fs2_game/fs2_math_fso.i` (`62582e35`): przesunięto wylot laserów z wnętrza kadłuba (`Z=+76`, przy dziobie `Z=+388`!) na **`(±165, -40, +420)`** przed dziobem statku.
- `fs2_game/fs2_weapons.i` (`e371f209`): w trybie `TPP` długość ogona smugi skrócona do `1 * vel` (zero cofania się wiązki do pulpitu/kokpitu).

## Aktualizacja 2026-12-26 (TM-060 — Audyt `EYE`/`TGUN`/`FUEL` i naprawa `tools/pof_reader.py`)
- `tools/pof_reader.py` (`bdb6488a`): naprawiono odczyt `EYE ` (specyfikacja POF: `num_eyes + sobj_number + sobj_parent` = `12` B) oraz `TGUN` (`24` B nagłówka z `vec3d norm`, `12` B/lufa zamiast `24` B) — `corvette2.pof` zwraca teraz **26 prawdziwych luf wieżyczek** zamiast śmieci `2.8e-45`.
- Wyeksportowano na nowo `fs2_game/fs2_models.i` (`a1d348f8`) z poprawnymi tablicami `fs2_ship_guns` i `fs2_ship_eyes`.

## Aktualizacja 2026-12-26 (TM-061 — Re-eksport `.pof`, `fs2_ship_guns` w walce i oryginalna muzyka `Solaris v3.0.2`)
- `tools/solaris_pof_exporter.py` (`ce908d74`) + `fs2_game/fs2_models.i` (`8c95b01a`): poprawiona skala `GUNS` dla modeli bez `FUEL` (`bomber3.pof`) i ponowny eksport wszystkich 6 statków.
- `fs2_game/fs2_weapons.i` (`554bfde6`): każdy statek strzela ze swoich wyeksportowanych punktów luf `fs2_ship_guns` wg typu `28(a4)` i fazy `31(a4)`.
- Przekonwertowano 4 oryginalne utwory z `packs/slrs-audio/data/music/` (`greatempires.ogg`, `emeraldisle.ogg`, `delendaest_2025.ogg`, `devilcalls.ogg`) do `data/mus_{intro,hangar,combat,battle}.adp` (`28 150 Hz` s8 PCM).

## Aktualizacja 2026-12-26 (TM-062 — Realistyczny balans `M0` i progresja `M0..M9`)
- `tools/import_solaris_missions.py` (`71dfba43`) + `fs2_game/fs2_campaign_vp.i` (`83797a53`): zamiast `2 vs 12` na starcie kampanii wprowadzono progresję (`M0`: `3 vs 4`, `M1`: `3 vs 3`, `M2`: `3 vs 6`, `M3..M5`: `2 vs 8`, `M6..M9`: `2 vs 12`) w czytelnym korytarzu `Z = 1400..7800`.
- `fs2_game/solaris_ai.i` (`f9d81b5c`): szybkostrzelność wrogów `and.w #15` → `and.w #31` (`1.6` strzału/s).

## Aktualizacja 2026-12-26 (TM-063 — Tool QA `tools/qa_solaris_audit.py`, porządki i test końcowy)
- Dodano `tools/qa_solaris_audit.py` sprawdzający 8 bloków (misje, `.pak`, `.adp`, `.bin`, modele `.pof`, bare-metal, `.hdf` RDB, Wiki) → **`0 bledow, 0 ostrzezen`**.
- Posprzątano tymczasowe pliki testowe z `/tmp/` i zweryfikowano start Amiberry (`JIT=8192 KB`, brak `Exception` / `Guru` / `Alert`).
- Zaktualizowano Wiki (`111` modułów, `1009` procedur).

## Aktualizacja 2026-12-26 (TM-064 — Naprawa `Tech Demo` pod klawiszem `4`)
- `fs2_game/fs2_prologue.i` (`ab9d074b`): wyczyszczono `kbd_held_raw`/`kbd_latched_raw` przy wejściu do `Tech Demo` (resztka `$04` natychmiast je wyłączała) i ustawiono `M2` (`3 vs 6`).
- `fs2_game/fs2_flight.i` (`924e9d31`): dodano tolerancję na `$04` oraz `F2`/`F3` (`FPP ↔ TPP` działa teraz w `Tech Demo`) i usunięto nadpisywanie `fs2_ships+28 = 2`.

## Aktualizacja 2026-12-26 (TM-065 — Płynny filmowy autopilot `Tech Demo`)
- `fs2_game/fs2_flight.i` (`9cf55ed8`): zmniejszono gain autopilota `.td_run` z `asr.w #3` (`±24`) na `asr.w #6` (`±6` / `±5`), dodano proporcjonalny przechył skrzydeł i łagodny nawrót `6/2/3`.

## Aktualizacja 2026-12-26 (TM-066 — Bezpieczny Guard-band w `draw_mesh_v2`)
- `engine/aura3d_mesh.i` (`33e5c066`): zacieśniono Guard-band z `[-640..1280] × [-480..960]` na bezpieczne `[-240..880] × [-180..660]` oraz limit rozpiętości trójkąta z `640×480` na `380×280` px — eliminuje trójkąty przyciągane do rogu `(0, 0)`.

## Aktualizacja 2026-12-26 (TM-067 — Prawdziwa epicka skala okrętów `10.9×` vs myśliwce i czyszczenie `freespace2.s`)
- `tools/solaris_pof_exporter.py` (`9ccea9ef`) + `fs2_game/fs2_models.i` (`29f5b22b`): przeskalowano flotę do proporcji *FreeSpace 2* (`fs2_hercules` `Z=436`, `fs2_fenris` `Z=3358`, `fs2_deimos` `Z=2679`, `fs2_capital` `Z=4759` — **`10.9×` dłuższy od myśliwca!**).
- `fs2_game/solaris_obj.i` (`9c738117`): dopasowane `SLRS_RADIUS` (`240` myśliwce, `1550` okręty liniowe).
- `fs2_game/fs2_math_fso.i` (`0b2a2475`): dopasowane lufy gracza `(±80, -20, +210)`.
- `fs2_game/freespace2.s` (`f13d8133`): usunięto martwe `include "fs2_ai.i"` (`-1276 B` kodu).

## Aktualizacja 2026-12-26 (TM-068 — `Lead Indicator`, `LOD1` `-87%` tris, `mflash` i `armor`/`iff_defs`)
- `tools/solaris_pof_exporter.py` (`75ffa2dc`) + `fs2_game/fs2_models.i` (`e2542884`): dodano 2-poziomowy `LOD1` (`220` trójkątów, **`-87%`**) dla `fs2_fenris`, `fs2_capital` i `fs2_deimos`.
- `fs2_game/fs2_world.i` (`f5a1e58d`): przełączanie `LOD0 → LOD1` przy `rz >= 4500` oraz cyjanowy wskaźnik wyprzedzenia **`Lead Indicator`** w `fs2_draw_target_and_lead`.
- `fs2_game/fs2_tables.i` (`99b38866`) + `fs2_game/fs2_weapons.i` (`c47bfe15`): stałe `iff_defs.tbl` / `armor.tbl` / `mflash.tbl` oraz błyski wylotowe `mflash` na lufach.
- Zaktualizowano Wiki (`111` modułów, `1015` procedur).

## Aktualizacja 2026-12-26 (TM-069 — Nowy, samodzielny moduł `Tech Demo` `solaris_techdemo.i`)
- `fs2_game/solaris_techdemo.i` (`63726ef3`) + `fs2_game/fs2_prologue.i` (`2ff0aa40`) + `fs2_game/freespace2.s` (`da74e411`): przepisane od zera **Tech Demo** jako płynny Showcase 3D wszystkich `6` statków (lotniskowiec, fregata, korweta, 2 myśliwce, bombowiec) bez zależności od AI/fizyki. Sterowanie: `SPACJA`/`LPM` = następny statek, `ESC`/`PPM` = powrót do hangaru.
- Zaktualizowano Wiki (`112` modułów, `1016` procedur).

## Aktualizacja 2026-12-26 (TM-070 — Silniki i szyby zachowane w `LOD1`)
- `tools/solaris_pof_exporter.py` (`7a8aa0b9`) + `fs2_game/fs2_models.i` (`08eb2618`): `LOD1` zachowuje teraz **wszystkie** trójkąty dysz silników (`slot=3`) i szyb (`slot=2`) — `fs2_fenris` (`16`), `fs2_capital` (`32`), `fs2_deimos` (`32`), zachowując **`-87%`** oszczędności geometrii.

## Aktualizacja 2026-12-26 (TM-071 — Kinowy samograj wielookrętowy + autostart w hangarze)
- `fs2_game/solaris_techdemo.i` (`8fdc5f86`): `6` wielookrętowych scen kinowych (w tym **Panorama floty**: `FNS Artemis` + `Fregata` + `Korweta` naraz!) z automatyczną zmianą co `4.5 s`.
- `fs2_game/fs2_prologue.i` (`1efbbfef`): autostart kinowego samograja po `10 s` (`500` kl.) bezczynności w hangarze (oraz ręcznie pod klawiszem `4`).

## Aktualizacja 2026-12-26 (TM-072 — Naprawa dysz silników `fs2_nephilim` i rozstawu floty w `Tech Demo`)
- `tools/solaris_pof_exporter.py` + `fs2_game/fs2_models.i`: przeskalowano `FALLBACK_NOZZLES` dla `fs2_nephilim` z `Z=-425` na `Z=-210` (koniec lewitujących dysz za bombowcem; `Z ∈ [-270..+232]`).
- `fs2_game/solaris_techdemo.i`: rozstawiono okręty w Scenie 5 na `X = ±3200, Z = 7600` (lotniskowiec `Z = 8800`), eliminując przenikanie się kadłubów.

## Aktualizacja 2026-12-26 (TM-073 — Filmowy trailer 3D z przelotami, laserami, wybuchami i głosami)
- `fs2_game/solaris_techdemo.i` (`7b94615f`): przepisano na dynamiczny **filmowy trailer 3D** (`6` ujęć co `4.0 s`): przeloty orbitalne `sin/cos`, eskadry w locie, krzyżujące się wiązki laserowe, wybuchy cząsteczkowe `aura3d_spawn_particles`, głosy skrzydłowych i efekty Paula `28 150 Hz` (`AUD2`/`AUD3`) oraz dyskretny kinowy podpis u dołu ekranu.

## Aktualizacja 2026-12-26 (TM-049 — Eliminacja trzęsienia statków AI: inercja, LERP `roll`, martwe strefy)
- `fs2_game/fs2_ai.i` (`c9156c50`): złagodzono i sklamrowano separację `boids` (`< 1200`, `[-900..+900]`), dodano martwe strefy `±1` i limity skrętu (`yaw ±3`, `pitch ±2`), płynny LERP przechyłu skrzydeł `roll` (`/4`) oraz fizyczną inercję prędkości liniowej (`vel += (des - vel) / 4`).
- Zaktualizowano Wiki (`105` modułów, `987` procedur).

## TM-074: Prawdziwy filmowy trailer bitwy 3D AI vs AI (zero udawanych 2D kresek)
- Przepisano `fs2_game/solaris_techdemo.i` na pelna symulacje bitwy w silniku Aura3D:
  - laduje prawdziwa misje `M0` + doklada *FNS Artemis* (`type=3`), korwete *Qahtadnan* (`type=5`) i bombowiec *Nephilim* (`type=4`) -> 10 zywych obiektow w `solaris_objs`,
  - `solaris_ai_step` + `solaris_physics_step` + `solaris_sync_to_legacy` w kazdej klatce (zywa walka AI vs AI),
  - prawdziwe pociski laserowe 3D z luf `fs2_ship_guns` (`fs2_update_and_draw_bolts`) oraz blyski wylotowe `mflash` i eksplozje 3D (`aura3d_update_draw_particles`),
  - automatyczny `LOD1` dla okretow liniowych przy `rz >= 4500`,
  - 4 kinowe kamery 3D (`orbita`, `boczny przelot`, `poscig za Viperem`, `panorama floty`), przelaczane co `5.0 s` lub SPACJA/LPM.
- Weryfikacja: `PL` 73 408 B, `EN` 73 360 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-075: Wolna kamera 3D w silniku Aura3D (`aura3d_set_camera_angles`)
- Zidentyfikowano przyczyne bledu wolnej kamery w `solaris_techdemo.i`: `cam_m00` w `transform_and_project_verts` to macierz widoku (`R_cam^T`, wiersze = `Right/Up/Forward`), a trailer kopiowal nietransponowane `rot_m00`, przez co os `Forward` miala odwrotny znak `sin(yaw)` i cel uciekal z kadru.
- Dodano do `engine/aura3d_math.i` oficjalna procedure `aura3d_set_camera_angles` (transpozycja `3x3` z `build_rot_matrix_3d` -> `cam_m00..cam_m22`).
- Przepieto `fs2_game/solaris_techdemo.i` na `aura3d_set_camera_angles` i zblizono dystanse kamer (`3400` orbita, `-2600` przelot boczny, `780` poscig za Viperem).
- Weryfikacja: `PL` 73 480 B, `EN` 73 432 B, Wiki 112 modulow / 1017 procedur, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-076: Ortonormalna filmowa kamera `aura3d_camera_lookat` (plaski horyzont!) i ciagle ujecie bez ciec
- Wykryto blad techniczny w konwersji Eulera (`aura3d_set_camera_angles`): `Right = (cy, sy*sx, sy*cx)` przekrzywial horyzont przy jednoczesnym `yaw != 0` i `pitch != 0`, a przyblizony `pitch = dy/(|dx|+|dz|)` powodowal kolysanie obrazu.
- Dodano do `engine/aura3d_math.i` `aura3d_isqrt32` oraz `aura3d_camera_lookat(dx,dy,dz)` budujaca ortonormalna baze widoku (`F = norm(target-eye)`, `R = norm(Fz,0,-Fx)` -> `Ry == 0` zawsze!, `U = F x R`).
- `fs2_game/solaris_techdemo.i`: usunieto automatyczne ciecia co 5 s na rzecz jednego dlugiego, plynnego filmowego lotu orbitalnego (oddychajacy promien `2500..3900` i wysokosc `160..680`) + reczne przelaczenie `SPACJA`/LPM na kamere na skrzydle *Vipera*.
- Weryfikacja: `PL` 73 524 B, `EN` 73 476 B, Wiki 112 modulow / 1019 procedur, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-077: Filmowe intro / showreel 3D (4 rezyserowane akty, zero kolizji, letterbox)
- Przepisano `fs2_game/solaris_techdemo.i` na 4-aktowe filmowe intro na silniku Aura3D (4 x 240 klatek = 19.2 s):
  - Akt I: *FNS Artemis* + eskorta 2x *Viper Defender* w formacji V (przejazd wzdluz burty, powitanie kpt. Cavilla),
  - Akt II: Fregata *Commonwealth* + przelot bombowca *Nephilim* (wolna orbita z lewej burty),
  - Akt III: Czysty poscig *Viper Defender* vs *Qahtadnan Raider* przed korweta *Qahtadnan* (bez kolizji, SFX laserow i wybuchow),
  - Akt IV: Majestatyczne oddalenie od dziobu *FNS Artemis* + tytul *Astral Frontier: Solaris*.
- Dodano kinowe pasy letterbox (`36 px` gora / `56 px` dol), polska narracje oparta o `m1_vn.txt`, prawdziwe glosy Paula 28 kHz i muzyke `pt_music`.
- Zero modyfikacji `fs2_ships` (nie narusza stanu misji gracza). Kamera `aura3d_camera_lookat` (`Ry = 0`).
- Weryfikacja: `PL` 73 812 B, `EN` 73 764 B, Wiki 112 modulow / 1019 procedur, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-078: Fix uciekania trojkatow do rogu (0,0) - Z_NEAR=220, ciasny Guard-band i dystanse FNS Artemis
- Audyt wszystkich 6 modeli w `fs2_game/fs2_models.i`: `OUT_OF_RANGE=0`, `bad_lines=0` (stride dokladnie 16 B/trojkat).
- `engine/aura3d_math.i`: podniesiono `Z_NEAR` ze `140` do `220` i zastapiono zapis `sx=0, sy=0` wartoscia sentinela `$7fff7fff` przy odrzuceniu wierzcholka za kamera.
- `engine/aura3d_mesh.i`: zawężono Guard-band z `[-240..880]x[-180..660]` do `[-32..671]x[-32..511]` oraz limit rozpietosci do `260x200 px` (eliminacja trojkatow obcinanych do lewego gornego rogu `0,0`).
- `fs2_game/solaris_techdemo.i`: odsunięto kamery w Aktach I i IV przed dziob `FNS Artemis` (`Z=-2433`): Akt I `ez=-4200`, Akt IV `ez=-3800..-5720` (wczesniej Akt IV startowal przy `ez=-2200`, czyli wewnatrz kadluba!).
- Weryfikacja: `PL` 73 816 B, `EN` 73 768 B, Wiki 112 modulow / 1019 procedur, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-079: Audyt #4 - naprawa 4 krytycznych bugow AI, fizyki, rasteryzera i kadrowania
- `fs2_game/solaris_ai.i`: **KRYTYCZNY FIX** - ani mysliwce, ani okrety liniowe nigdy nie ustawialy `fs2_ai_tx/ty/tz` przed `fs2_spawn_enemy_bolt`, przez co wszystkie lasery AI lecialy w `(0,0,0)`! Teraz kazdy mysliwiec zapisuje swoj cel w `.sai_tgt_ok`, a kazdy okret liniowy skanuje najblizszego zyw. wroga.
- `fs2_game/solaris_physics.i`: **KRYTYCZNY FIX** - w kolizji gracz<->okret liniowy odpychalo caly lotniskowiec zamiast gracza (`cam_x/y/z`); dodano rowniez os `Y` przy wyznaczaniu dominujacej osi odbicia.
- `engine/aura3d_raster.i`: dodano `v2_uv_anim_u/v` w galezi przycinania lewej krawedzi `xl < 0`.
- `fs2_game/solaris_techdemo.i`: odsunieto orbite fregaty *Commonwealth* w Akcie II z `2900` na `3200`, aby caly dziob miescil sie w `0..639`.
- Weryfikacja: `PL` 74 080 B, `EN` 74 032 B, Wiki 112 modulow / 1019 procedur, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-081: Krytyczna naprawa sprzetowego miksera Paula (AUD2/AUD3) + ABI czasteczek 3D
- `engine/paula_mixer.i`:
  - **KRYTYCZNY FIX**: usunieto natychmiastowe nadpisywanie `AUD2LC`/`AUD3LC` adresem `p14_zero_b0` w tej samej mikrosekundzie po wlaczeniu DMA (ktore ucinalo glosy i strzaly!). Teraz `p14_sfx_qzero`/`p14_vox_qzero` kolejkuja `p14_zero_b0` dopiero po 1 pelnej ramce VBL (`20 ms` >> 2 linie rastra Paula).
  - Zamieniono 16-bitowe `mulu.w #50`/`divu.w #28150` na `32-bitowe` `mulu.l`/`divu.l` (brak przepelnienia dla 65536 probek).
  - Dodano faktyczna ochrone trwajacego glosu na `AUD3` (`d1 < 5` nie przerywa komunikatu w pol slowa).
- `fs2_game/fs2_weapons.i`: naprawiono ABI `mflash` (`aura3d_spawn_particles` wymaga 32-bit `<<14 + cam_x/y/z`, `d7=ilosc`, `d6=kolor`, wczesniej bylo `d3` bez skali!).
- `fs2_game/solaris_techdemo.i`: szerszy przelot kamery w Aktach I (`-2800..+2936`) i III (`-2100..+2200`) oraz zsynchronizowane eksplozje czasteczkowe 3D (`d7=18, d6=191`).
- Weryfikacja: `PL` 74 260 B, `EN` 74 212 B, Wiki 113 modulow / 1020 procedur, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-082: Audyt i normalizacja wszystkich 12 plikow audio `fs2_game/sfx16_*.bin`
- Przebadano wszystkie 12 plikow `sfx16_*.bin` (wszystkie poprawnie 16-bit Big-Endian `>h`).
- Wykryto surowe ucinanie koncowki (`tail_active=303..495/500`) w 7 plikach (`b_com`, `b_hull`, `b_sub`, `boom`, `laser`, `msl`, `prom`) powodujace trzaski oraz zbyt ciche glosy (`v_vic` peak=2449, `v_alr` peak=9793, `radio` peak=10170).
- Znormalizowano wszystkie 12 plikow do `peak=29500` (bez przesteru, max gain `4x`) oraz dodano gladki `fade-out` na ostatnich `400` probkach (`~14 ms`) do `0`.
- Weryfikacja: `PL` 74 260 B, `EN` 74 212 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-083: Epickie igrzyska - 14-statkowa zywa bitwa 3D AI vs AI pod klawiszem 4
- Przepisano `fs2_game/solaris_techdemo.i` na pelna 14-statkowa bitwe 3D AI vs AI (`SLRS_MAX_OBJS = 14`):
  - Sojusznicy (7): 5x *Viper Defender*, *FNS Artemis* (`type=3`), fregata *Commonwealth* (`type=2`),
  - Wrogowie (7): 4x *Qahtadnan Raider*, 2x bombowiec *Nephilim* (`type=4`), korweta *Qahtadnan* (`type=5`),
  - Co klatke: `solaris_ai_step` (z fixem `fs2_ai_tx/ty/tz` z TM-079!) + `solaris_physics_step` + `solaris_sync_to_legacy` + `fs2_update_and_draw_bolts` (lasery Bresenhama 3D z luf `fs2_ship_guns`!) + `aura3d_update_draw_particles` (mflash + wybuchy),
  - Auto-odradzanie nowej fali gdy wszyscy wrogowie zostana zniszczeni.
- Filmowa kamera `aura3d_camera_lookat` (`Ry=0`): szeroki oddychajacy lot orbitalny (`2800..4400`, `y=220..860`) + przelaczenie `SPACJA`/LPM na kamere na skrzydle *Vipera*.
- Weryfikacja: `PL` 74 100 B, `EN` 74 052 B, Wiki 113 modulow / 1021 procedur, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-084: Obrot mglawicy 360 st. z kamera LookAt + pelne glosy Solaris 16 kHz (do 4.01 s, -457 KB!)
- `engine/aura3d_math.i`: `aura3d_camera_lookat` aktualizuje teraz `cam_yaw` (`a3d_atan2_256(-Fx, Fz)`) i `cam_pitch` (`Fy >> 2`), dzieki czemu panoramiczna mglawica kosmiczna (`fs2_render_space_skybox`) obraca sie plynnie razem z kamera zamiast stac w miejscu!
- Przerobiono przez `ffmpeg` 7 oryginalnych glosow z `packs/slrs-audio/` na `16 000 Hz` `s16be` (`period=222` na `AUD3` -> do `4.01 s` bez ucinania w tym samym buforze `65 536 B` Chip RAM!), z normalizacja `peak=29500` i fade-in/out:
  - `sfx16_v_eng.bin` `18 198` smp (`1.14 s`), `sfx16_v_kil.bin` `13 402` smp (`0.84 s`), `sfx16_v_alr.bin` `3 702` smp (`0.23 s`), `sfx16_v_vic.bin` `31 155` smp (`1.95 s`),
  - `sfx16_b_hull.bin` `25 635` smp (`1.60 s`), `sfx16_b_sub.bin` `53 499` smp (`3.34 s`), `sfx16_b_com.bin` `4 779` smp (`0.30 s`).
- `engine/paula_hal.i` & `engine/paula_mixer.i`: `AUD3` przestawiony na `period=222` (`16 kHz`) i timer `divu.l #16000`. `AUD2` SFX nadal ostre `28 150 Hz` (`period=126`).
- Bonus: `rom_p` spadl z `1 067 048 B` do `609 584 B` (**-457 KB**!).
- Weryfikacja: `PL` 74 124 B, `EN` 74 076 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-085: Spokojna kinowa kamera obserwacyjna w bitwie 3D (koniec z "pralka")
- `fs2_game/solaris_techdemo.i`: zastapiono szybki obrot 360 st. co 10 s spokojnym punktem obserwacyjnym z boku pola bitwy (`cam_x = -2200 +/- 600`, `cam_y = 680`, `cam_z = 1100`, 16x wolniejszy dryf boczny `td_timer >> 4`).
- Kosmos, mglawica i wielkie okrety liniowe (*FNS Artemis*, *Commonwealth*, *Qahtadnan*) sa stabilne i majestatyczne, a cala akcja 14 statkow AI vs AI dzieje sie przed obiektywem!
- Weryfikacja: `PL` 74 068 B, `EN` 74 020 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-086: Paula DMA 2-line wait + priorytet SFX na AUD2 + pelne bryly LOD0 do rz=7500
- `engine/paula_mixer.i`:
  - dodano sprzetowe czekanie `2` linii rastra `VHPOSR` (`$dff006`) pomiedzy zatrzymaniem DMA (`$0004/$0008`) a ponownym uruchomieniem (`$8204/$8208`) na `AUD2` i `AUD3` (wymaganie sprzetowe Amiga Paula!),
  - dodano priorytet `p14_sfx_prio` na `AUD2` (laser `d1=0` nie ucina trwajacego wybuchu/rakiety `d1>=1`!),
  - obnizono glosnosc muzyki `AUD0/1` z `26` do `18` (wyrazniejsze glosy zalogi i SFX przy pelnym `64`).
- `fs2_game/solaris_techdemo.i` & `fs2_game/fs2_world.i`: przesunieto prog `LOD1` z `4500` na `7500` (pelne, lite bryly `LOD0` dla *FNS Artemis*, *Commonwealth* i *Qahtadnan* bez szpar!) + cykliczny glos `fs2_play_voice_kill` co `~5 s` w bitwie.
- Weryfikacja: `PL` 74 144 B, `EN` 74 096 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-087: KRYTYCZNY FIX AI (`a3d_atan2_256(-dx, dz)`) + dzwiek strzalow laserowych AI i wybuchow
- `fs2_game/solaris_ai.i`:
  - **KRYTYCZNY FIX**: przed `jsr a3d_atan2_256` w `.sai_steer` brakowalo `move.w d1,d0 / neg.w d0 / move.w d3,d1`! Przez to `a3d_atan2_256` dostawal smieci w `d0` i `dx` w `d1`, wiec **wszystkie male mysliwce krecily sie w kolko jak pileczki i zderzaly**!
  - Wydluzono dystans odejscia `EVADE` z `1900` na `2400` i czas z `70` na `90` klatek (`1.8 s` szerokich nalotow jak we *FreeSpace 2*).
  - Dodano `jsr fs2_play_laser_sfx` przy strzalach AI (mysliwce i wiezyczki okretow liniowych).
- `fs2_game/solaris_techdemo.i`: dodano okresowe `fs2_play_boom_sfx` co `~5 s`.
- Weryfikacja: `PL` 74 168 B, `EN` 74 120 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-088: Fix 8x bledu wylotu laserow z luf (`asr #8`), plynne EVADE AI i rotacja glosow
- `fs2_game/fs2_weapons.i`: **KRYTYCZNY FIX** - w `fs2_spawn_enemy_bolt` transformacja `gun_z * fwd` uzywala `asr.l #5,d0` (dzielenie przez 32 zamiast 256!), przez co lasery spawnowaly sie **8x za daleko** przed dziobem okretu (na lewej krawedzi ekranu!). Zmieniono na `asr.l #8,d0`.
- `fs2_game/solaris_ai.i`:
  - usunieto sztywne `move.w #2400,d1 / #700,d2` w `.st_evade` na rzecz plynnego odejscia w przeciwnym kierunku (`neg.w d1 / neg.w d3`),
  - ograniczono SFX lasera AI (`vbl_tick+2 & 31 == 0`) -> brak terkotu karabinu maszynowego!
- `fs2_game/solaris_techdemo.i`: rotacja 4 roznych glosow/alarmow (`v_kill`, `v_alert`, `v_victory`) i wybuchow (`boom`) co `~5-6 s`.
- Weryfikacja: `PL` 74 220 B, `EN` 74 172 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-089: KRYTYCZNY FIX podwojnego ticku miksera Paula (`pt_music` + `fs2_audio_tick`)
- Zidentyfikowano glowna przyczyne ucinania glosow i SFX w polowie czasu: `pt_music` to alias tej samej funkcji `paula14_mix_frame` co `fs2_audio_tick`, wiec `solaris_techdemo.i`, `fs2_rules.i` i `fs2_title.i` wywolywaly mikser **2x w kazdej klatce VBL** (przez co timery `p14_vox_active` i `p14_dma_active` odliczaly sie 2x za szybko!).
- `engine/paula_mixer.i`: dodano pancerna deduplikacje po `vbl_tick` (`p14_last_vbl`) -> mikser nie wykona sie nigdy wiecej niz raz na ramke VBL.
- Usunieto zduplikowane `jsr pt_music` w `fs2_game/solaris_techdemo.i`, `fs2_game/fs2_rules.i`, `fs2_game/fs2_title.i`.
- Weryfikacja: `PL` 74 224 B, `EN` 74 176 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-090: Nowy modularny rdzen Aura3D (aura3d_scene.i, aura3d_physics.i, aura3d_camera.i)
- Utworzono 3 niezalezne od gry i kamery moduly silnika **Aura3D** w `engine/` i podpieto je w `engine/aura3d_v2.i`:
  - `engine/aura3d_scene.i`: generyczny rejestr bytow 3D (`A3D_MAX_ENTS=16`, `64 B/byt`, `mass`, `radius`, `flags` `ALIVE/CAPITAL/PLAYER`) + `a3d_scene_local_to_world` (pelna transformacja macierza `3x3` dla luf, szyb i dysz!).
  - `engine/aura3d_physics.i`: czysta fizyka cial sztywnych **0% zaleznosci od `cam_x/y/z`** — integracja `pos += vel`, prawdziwe kolizje sfera<->sfera z normalna 3D w **3 osiach `X/Y/Z`** i rozdzialem wg masy (`A3D_ENT_F_CAPITAL`).
  - `engine/aura3d_camera.i`: niezalezna wolna kamera-obserwator (`a3d_cam_look_at_pos` z `Ry=0` + synchronizacja skyboxa 360 st. oraz `a3d_cam_follow_entity` dla dowolnego bytu).
- Weryfikacja: `PL` 74 992 B, `EN` 74 944 B, Wiki **116 modulow / 1026 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-091: Generyczny `aura3d_ai.i` + pelna rotacja 3x3 luf + oryginalne SFX Solaris
- Nowy modul `engine/aura3d_ai.i` podpiety w `engine/aura3d_v2.i`: **0% zaleznosci od gry i kamery `cam_x/y/z`** — wyszukiwanie najblizszego wroga w `a3d_ents`, `a3d_atan2_256(-dx, dz)`, plynne `ATTACK_RUN <-> EVADE`, LERP roll `/4`, martwe strefy i 32-bitowa inercja predkosci.
- `fs2_game/fs2_weapons.i`: `fs2_spawn_enemy_bolt` obraca teraz caly wektor lufy `(gun_x, gun_y, gun_z)` **pelna macierza 3x3 obiektu** (`build_rot_matrix_3d`) — lasery wylatuja scisle z luf modelu pod kazdym katem!
- Podmieniono pozostale 5 SFX na **oryginalne pliki z `packs/slrs-audio/data/sounds/`** (`ffmpeg`, normalizacja `peak=29500`, fade-in/out do `0`):
  - `sfx16_laser.bin` <- `cwlaser.ogg` (`22 000` smp @ `28 150 Hz`)
  - `sfx16_prom.bin`  <- `cannon.ogg` (`9 796` smp @ `28 150 Hz`)
  - `sfx16_msl.bin`   <- `missilelaunch.ogg` (`22 000` smp @ `28 150 Hz`)
  - `sfx16_boom.bin`  <- `ExplosionDeep.ogg` (`22 000` smp @ `28 150 Hz`)
  - `sfx16_radio.bin` <- `Comm_Voice_Start.ogg` (`2 717` smp @ `16 000 Hz`)
- `engine/gfx_engine.i`: zamiana `bsr.w vbl_poll_kbd_lmb` na `jsr` (po przekroczeniu 32 KB zasiegu).
- Weryfikacja: `PL` 75 624 B, `EN` 75 576 B, Wiki **117 modulow / 1027 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-092: Pelna integracja Solaris z modularnym rdzeniem Aura3D (`a3d_ents`, `a3d_phys_step`, `a3d_ai_step`)
- `fs2_game/solaris_obj.i`: przepisany jako cienki adapter `fs2_ships <-> a3d_ents` (dane zyja w `engine/aura3d_scene.i`; `fs2_bss` spadl z `918 B` do **`22 B`**!).
- `fs2_game/solaris_physics.i`: uproszczony do **`jmp a3d_phys_step`** (`9` linii, **0% kamery**, kolizje 3D z masa w 3 osiach `X/Y/Z`).
- `fs2_game/solaris_ai.i`: uproszczony do cienkiego adaptera na **`a3d_ai_step`** (**0% kamery**!) + ogien z obracanych macierza `3x3` luf `fs2_ship_guns` z ograniczonym SFX.
- Oszczednosc kodu: `75 624 B -> 74 060 B` (**-1 564 B**!).
- Weryfikacja: `PL` 74 060 B, `EN` 74 012 B, Wiki **117 modulow / 1027 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-093: Wszystkie 4 zalecane rozszerzenia Aura3D (clipping, 3-sfery, mikser 2-glosowy, beams + events)
- `engine/aura3d_clip.i`: dodano przycinanie trojkatow **Sutherland-Hodgman** do plaszczyzny `A3D_Z_NEAR = 220` (`a3d_clip_tri_znear`, interpolacja `x, y, z, u, v` dla 0/3/4 wierzcholkow).
- `engine/aura3d_physics.i`: dodano wstepne dopasowanie 3-sferowe (`r=820` wzdluz osi kadluba) dla dlugich okretow liniowych `A3D_ENT_F_CAPITAL`.
- `engine/paula_mixer.i`: **2-glosowe miksowanie addytywne z saturacja `[-127..+127]`** na `AUD2` (`p14_sfx_running`) — jednoczesne strzaly i wybuchy sumuja sie bez przerywania DMA.
- `engine/aura3d_beams.i` (nowy modul podpiety w `engine/aura3d_v2.i`): generyczny renderer wiazek energetycznych 3D z otoczka (`a3d_draw_beam_3d`, 0% zaleznosci od gry).
- `fs2_game/solaris_events.i` (nowy modul podpiety w `fs2_game/freespace2.s`): lekki interpreter zdarzen i komunikatow `#Events` dla misji `M0..M9`.
- Weryfikacja: `PL` 74 864 B, `EN` 74 816 B, Wiki **119 modulow / 1031 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-094: Prawdziwe demo Aura3D Showcase (14 bytow, beams 3D, events, follow_entity)
- Podpieto wszystkie nowe moduly **Aura3D** bezposrednio do `fs2_game/solaris_techdemo.i`:
  - `a3d_ents` + `a3d_phys_step` (kolizje 3-sferowe `CAPITAL`, 0% kamery) + `a3d_ai_step` (0% kamery),
  - `a3d_draw_beam_3d` (`engine/aura3d_beams.i`): pulsujaca glowna wiazka energetyczna miedzy *FNS Artemis* a korweta *Qahtadnan* (`rdzen 255 + otoczka 154`),
  - `a3d_cam_follow_entity` (`engine/aura3d_camera.i`): przycisk `SPACJA`/LPM przelacza kamere ze spokojnego punktu obserwacyjnego na sledzenie zywego *Vipera*,
  - `solaris_events_reset` / `solaris_events_step`: naturalny cykl glosow `16 kHz` na `AUD3` + 2-glosowy mikser addytywny SFX na `AUD2`.
- Weryfikacja: `PL` 74 904 B, `EN` 74 856 B, Wiki **119 modulow / 1031 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-095: Screen-space culling laserow i wiazek poza ekranem (zamiast clampowania do krawedzi!)
- `fs2_game/fs2_weapons.i`: zastapiono `.clamp_scr` (ktore przyklejalo strzaly spoza kamery do krawedzi `x=16/623`, `y=12/468`!) przez `.chk_scr_ok` — pociski spoza widocznego obszaru sa natychmiast odrzucane (`bra.w .bl_nx`), co usuwa artefakty na brzegach i oszczedza CPU!
- `engine/aura3d_beams.i`: dodano szybkie odrzucenie wiazki jesli oba konce sa po tej samej stronie poza ekranem (`16..623 x 12..468`).
- Weryfikacja: `PL` 74 984 B, `EN` 74 936 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-096: Filtr zrozumialosci mowy pilotow (EQ + kompresor) i auto-ducking muzyki
- Przetworzono wszystkie 7 glosow z `packs/slrs-audio/` przez `ffmpeg` z lancuchem dla radia kokpitowego (`highpass=220 Hz, lowpass=5200 Hz, acompressor 4:1, EQ +4 dB @ 2.8 kHz`, `peak=31000`, `RMS=5281..10518`, fade-in/out do `0`).
- `engine/paula_mixer.i`: dodano **auto-ducking muzyki** (`AUD0/1` obnizane z `18` do **`10`** podczas trwania glosu pilota `p14_vox_active > 0`).
- Weryfikacja: `PL` 74 992 B, `EN` 74 944 B, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-097: 3-ujeciowa kamera rezyserska (po 6 s), gladsze luki AI i 64-krokowe wiazki 3D
- `fs2_game/solaris_techdemo.i`: zastapiono statyczna kamere **3 plynnymi ujeciami rezyserskimi po `6.0 s`** (`0..299`: najazd od lewej burty *FNS Artemis*, `300..599`: sledzenie zywego *Vipera* przez `a3d_cam_follow_entity`, `600..899`: panorama znad linii ognia z prawej strony *Qahtadnan*).
- `engine/aura3d_ai.i`: lagodniejsza krzywa skretu (`asr.w #4,d0` zamiast `#3`) -> plynniejsze, bardziej filmowe luki mysliwcow.
- `engine/aura3d_beams.i`: zwiekszono rozdzielczosc interpolacji glownej wiazki 3D z `32` do **`64` krokow** -> ciagla, gladka linia bez przerw.
- Weryfikacja: `PL` 75 068 B, `EN` 75 020 B, Wiki **119 modulow / 1031 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-098: Fizyka pociskow (stala predkosc wylotowa), 3 rozne bronie i brak strzelania w bok / przez okrety liniowe
- `fs2_game/fs2_weapons.i`:
  - **Znormalizowana, stala predkosc wylotowa** pocisku AI (`~38` jedn./kl.) przez `a3d_approx_dist3` niezalezna od odleglosci celu!
  - **Blokada przelatywania przez duze okrety liniowe wlasnej frakcji** (`type >= 2`, po krotkiej ochronie wylotu `18(a1) > 120`).
  - **3 wyraznie rozne sylwetki broni** (`21(a1)`):
    - `0` = smukly **laser** (mysliwce: cyjan `154` / czerwien `188`),
    - `1` = **ciezka kula plazmy 5x5** (okrety liniowe: zloto/pomarancz `191` + biale jadro `255`),
    - `2` = **rakieta/torpeda** (bombowce: bialy rdzen + gruba ognista smuga `190`).
- `fs2_game/solaris_ai.i`: mysliwce i bombowce strzelaja **wylacznie w przednim stozku dziobu** (`a3d_vec3_dot(to_target, fwd) > 0`) — zero strzelania w bok i do tylu!
- Weryfikacja: `PL` 75 300 B, `EN` 75 252 B, Wiki **119 modulow / 1031 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-099: Test linii strzalu (Line of Sight 3D) przeciwko duzym okretom liniowym
- `fs2_game/solaris_ai.i`: dodano szybki geometryczny test **Line of Sight** (nierownosc trojkata 3D: `dist(S,C) + dist(C,T) <= dist(S,T) + 520` bez dzieleń i mnożeń!) dla kazdego duzego okretu liniowego (`A3D_ENT_F_CAPITAL`).
- Mysliwiec/bombowiec wstrzymuje ogien, gdy na linii `strzelec -> cel` stoi kadlub duzego okretu liniowego (zero strzelania "na slepo" przez giganta!).
- Weryfikacja: `PL` 75 480 B, `EN` 75 432 B, Wiki **119 modulow / 1031 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.

## TM-100: Czyste klucze mysliwcow ponad okretami liniowymi + waski stozek dziobu (~+-38 st.)
- `fs2_game/solaris_ai.i`: zawezono przedni stozek ognia mysliwcow i bombowcow z `+-90 st.` (`dot > 0`) do **`~+-38 st.` (`dot >= dist * 200`)** — zero strzelania w bok!
- `engine/aura3d_ai.i`: w stanie `.aa_evade` zwiekszono odchylenie pionowe z `+-360` do **`+-680`** -> mysliwce omijaja duze okrety lukiem gora/dol zamiast chowac sie za kadlubem!
- `fs2_game/solaris_techdemo.i`: rozstawiono eskadry w **2 czystych kluczach** (5x *Viper* po lewej `Y=+420..+580`, 4x *Raider* + 2x *Nephilim* po prawej `Y=+440..+660`) ponad linia okretow liniowych (`Y=-260..-140`).
- Weryfikacja: `PL` 75 496 B, `EN` 75 448 B, Wiki **119 modulow / 1031 procedur**, `qa_solaris_audit.py` -> 0 bledow, 0 ostrzezen.
