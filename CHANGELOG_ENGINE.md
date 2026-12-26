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

## Aktualizacja 2026-12-26 (TM-049 — Eliminacja trzęsienia statków AI: inercja, LERP `roll`, martwe strefy)
- `fs2_game/fs2_ai.i` (`c9156c50`): złagodzono i sklamrowano separację `boids` (`< 1200`, `[-900..+900]`), dodano martwe strefy `±1` i limity skrętu (`yaw ±3`, `pitch ±2`), płynny LERP przechyłu skrzydeł `roll` (`/4`) oraz fizyczną inercję prędkości liniowej (`vel += (des - vel) / 4`).
- Zaktualizowano Wiki (`105` modułów, `987` procedur).
- `fs2_game/fs2_assets.i` (`abf5455a`) i `fs2_game/fs2_boot.i` (`ae27a243` → `1e0e3e2b`): powiększono `fs2_disk_mus_buf` i limit ładowania z `1250000` B na `1600000` B, dzięki czemu `mus_intro.adp` (`1540004` B), `mus_combat.adp` (`1400004` B) i `mus_hangar.adp` (`1260004` B) nie są już ucinane przy odczycie z dysku.
- `engine/paula_hal.i` (`6aa940a8` → `bd394d07`): powiększono półbufor muzyki `P14_MUS_BLK` z `8192` B (`291 ms`) do `32768` B (`1.16 s`), aby wyeliminować trzaski przy niskim FPS w intro 3D (`chip_mod` = `82050` B). Zregenerowano dokumentację Wiki (`103` modułów, `983` procedur).
- **KRYTYCZNY FIX AUDIO (`TM-004`)**: w `engine/paula_hal.i` (`00cb7fdd`), `fs2_game/fs2_assets.i` (`36944d4e`) i `engine/sys_amiga/main.s` (`b88cebfb`) przywrócono `section chip_mod,data_c` (`MEMF_CHIP` zamiast `data_p` wprowadzonego w `e5c3d37`), dzięki czemu bufory DMA Pauli (`p14_mus_b0`, `p14_mus_b1`, `p14_sfx_b0`) ponownie trafiają do prawdziwego **Chip RAM**.
- **Tryby `640×480` 31 kHz (`TM-006`)**: w `engine/gfx_engine.i` (`af04bb27` → `79db3a89`) dodano kaskadę `SA_DisplayID`: `$00039024` (`Multiscan Productivity 640×480 31 kHz`) → `$000a9004` (`DBLPAL Hires FF`) → `$00099004` (`DBLNTSC Hires FF`) → `$00008004` (fallback `PAL Hires Lace`). Zweryfikowano przez `SERIAL:` na czystym Kickstart 3.1 bez `DEVS:Monitors/*`.
- **Bare-Metal AGA `640×480 @ 31.5 kHz` (`TM-009`)**: przepisano `engine/gfx_engine.i` (`e694b03e`) na pełny bare-metal bez `Intuition`/`DEVS:Monitors/*`/`WaitTOF()` z podwójnym buforowaniem w `chip_gfx,bss_c` (`bm_bpl0`/`bm_bpl1`, `618 496` B Chip RAM), własną copperlistą `bm_copper` (8 banków `BPLCON3` 24-bit) oraz naprawionymi wg Amiga HRM rejestrami timingowymi (`BEAMCON0=$1b88`, `HTOTAL=$0071`, `VTOTAL=$020d`, `HCENTER=$0043`, `HSSTOP=$0015`, `VBSTRT=$020e`, `VBSTOP=$0016`). Audyt `AuraStudio-IDE`: `STATUS: OK - 100% ZGODNE Z THEA1200!`.
- **Pełny Bare-Metal + gotowa paczka THEA1200 (`TM-010`)**: przepisano `engine/thea1200_hw.i` (`8e1c25c7` → `4a7e5cae`) i `fs2_game/fs2_intro.i` (`d50180a8` → `7977da79`) na bezpośrednie `load_aga_256_palette` (`0` wywołań `LoadRGB32` w całym projekcie) oraz wygenerowano gotowe pliki `releases/AstralFrontier_Solaris_AGA_PL.uae` i `EN.uae`.
- **Boot `.hdf` RDB + okno DMA `31.5 kHz` (`TM-011`–`TM-012`)**: dodano `hardfile2=` do `~/.aura_hdf.uae` oraz `releases/*.uae` (boot z `DH0` `DOS\1` bez dyskietki) i poprawiono w `engine/gfx_engine.i` (`037150bf`) wartości `DIWSTRT=$1d48`, `DIWSTOP=$fd88`, `DIWHIGH=$2100`, `DDFSTRT=$0020`, `DDFSTOP=$0058` dopasowane do `HTOTAL=$0071`.
- **Pierwszy potwierdzony obraz bare-metal (`TM-013`)**: w `engine/gfx_engine.i` (`064c7d84`) ustawiono `BEAMCON0=$0020`, `DIWSTRT=$2c81`, `DIWSTOP=$2cc1`, `DDFSTRT=$0038`, `DDFSTOP=$00c0`, `BPLMOD=0` — na zrzucie `spectacle` (`/tmp/amiberry_full.png`) widoczny jest pełny `FNS Artemis` 3D z mgławicą, gwiazdami i 24-bitową paletą AGA bez `Intuition`/`LoadRGB32`.
- **Pełne `640×480` z `.hdf` RDB (`TM-014`)**: w `engine/gfx_engine.i` (`addb11f0`) włączono `BPLCON0=$8215`, `BPLMOD=80`, przełączanie pól `LOF` w `vbl_music_server`, start 1. klatki na `bm_bpl0` (brak czarnego bufora na starcie) oraz reset `BPLCON3=$0000` na końcu `bm_copper`. Potwierdzone zrzutem `/tmp/amiberry_tm014.png` (`92 404` B) prosto z `AstralFrontier_Solaris_AGA_PL.hdf`.
- **32-bitowy C2P Miki Kalmsa (`TM-015`)**: przepisano `engine/c2p_chunky.i` (`f04c8332` → `63b108b1`) na 1-przebiegowy `c2p1x1_8_c5` (zero tablic lookup i mnożeń, `1000/1000` bit-for-bit, `-708 B` kodu) oraz dodano gotowy profil `releases/AstralFrontier_Solaris_AGA_PL_Turbo040.uae` (`68040 JIT`). Potwierdzone zrzutem `/tmp/amiberry_040b.png` (`94 231` B).
- **Natywne `.cfg` THEA1200 (`TM-016`)**: na bazie pliku z pendrive'a (`/run/media/malek69/EBF6-F1CB/AstralFrontier_Solaris_AGA_PL.cfg`) wygenerowano zoptymalizowane `releases/AstralFrontier_Solaris_AGA_PL.cfg` i `EN.cfg` (`gfx_linemode=double`, `immediate_blits=true`, `fast_copper=true`, `amiberry.force_jit=true`, `cachesize=8192`).
- **Czysty ekran `640×480` bez paska (`TM-017`)**: w `engine/gfx_engine.i` (`310a88e0`) zmieniono `DIWSTOP` z `$2cc1` na `$1cc1` (dokładnie `480` linii, zero śmieci z następnego bitplanu) oraz wycięto zbędne `moveq #0,d6` z wewnętrznej pętli `.px_lp` w `engine/aura3d_raster.i` (`d6d115b8`). Potwierdzone zrzutem `/tmp/amiberry_tm017.png` (`91 374` B).
- **Sterowanie w VBL 50 Hz (`TM-018`)**: wydzielono `vbl_poll_kbd_lmb` w `fs2_game/fs2_input.i` (`134201b9`) z zatrzaskami `kbd_latched_raw` i `lmb_latched`, podpięto do `vbl_music_server` w `engine/gfx_engine.i` (`35acdbe1`) oraz użyto w `fs2_game/fs2_prologue.i` (`479f9260`) — krótkie kliknięcia LMB i klawiszy działają natychmiast niezależnie od FPS.
- **Fix IRQ Level 3 (`TM-019`) + Pomiar `SERIAL:` (`TM-020`) + Optymalizacja Skybox (`TM-021`)**: przeniesiono `vbl_poll_kbd_lmb` do `wait_vbl` (`47854ea0`), zmierzono `3.3×` przyspieszenie klatki (`c2p` `1288 ms` → `183 ms`, całość `2556 ms` → `766 ms` na `Turbo 68040 JIT`) oraz zoptymalizowano `fs2_render_space_skybox` w `fs2_game/fs2_world.i` (`4a080040`, `240` przeliczanych wierszy z kopiowaniem `move.l d3,640(a1)`, bez zbędnych `and.w #$ff,d0`).
