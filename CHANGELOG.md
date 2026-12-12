# Changelog — Astral Frontier: OpenSpace AGA

## [v2.0.0] — 2026-12-12 (Generacja OpenSpace AGA / Solaris Edition)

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

---

## v1.16.0 — Integracja Silnika Wektorowego & Narratora (`EngineIPCBlock` `VECT`) (2026-11-29)

- **Moduł przerywników wektorowych (`engine/vec_cutscene_module.i`, `engine/engine_ipc.i`, `engine/eon_poly_player.i`, `engine/narrator_fx.i`):** bezszwowe wywoływanie intr i odpraw wektorowych z gry 3D przez 64-bajtowy blok `EngineIPCBlock` (`VECT`) ze współdzieleniem `chunky_buf`, płynnym wjazdem Letterboxa, ciągłością `.MOD` i zwrotem decyzji gracza (`` / ``).
- **Generator fabuły z ziarna (`tools/story_seed_gen.py`):** proceduralne generowanie sektorów, frakcji i rozgałęzień dialogowych pod ziarno świata.

---

## [v1.15.1] - 2026-11-28
- **Synchronizacja z *Aether Falcon: Vanguard v0.3.0.0* (`engine/thea1200_hw.i`, `engine/flight_ctrl.i`):**
  - Pełna 8-bitowa rozdzielczość liczników myszy `$DFF00A` bez obcinania małych ruchów oraz akumulator ułamkowy precyzyjnego celowania.
  - Pełny 3-osiowy wektor lotu 3D `(cam_x, cam_y, cam_z)` powiązany z pochyleniem dziobu (`user_pitch`) i kursem (`cam_yaw`).

# Changelog

## [v1.15.0] - 2026-11-27

| <img src="docs/shot_v1150_1.png" width="240"> | <img src="docs/shot_v1150_2.png" width="240"> | <img src="docs/shot_v1150_3.png" width="240"> |
|:---:|:---:|:---:|
| **1. Kinowy Letterbox & 24-Bit AGA Fade** | **2. Moduł Narracyjny & Portret (`cinematic_fx.i`)** | **3. Voxel Space 360°, Woda & Bryły 3D Gouraud** |

- **Teren Voxel Space 3D 360° pod MC68040 (`engine/voxel_space.i`):** przyrostowy raymarching bez mnożenia `muls.w` w wewnętrznej pętli promienia, szybka tablica wierszy `vx_row_lut`, pochylenie horyzontu `cam_pitch`, 320-kolumnowy bufor głębokości `vx_ybuf` oraz falujące odbicia nieba na tafli wody.
- **Obiekty 3D Gouraud, Cienie na Terenie i Cząsteczki (`engine/vec3d_engine.i`, `engine/aura3d_v2.i`):** rzutowanie siatek wielokątnych 3D z testem Z-bufora (`movem.l`), cienie rzucane pod obiektami na zbocza gór (`vec3d_draw_ground_shadow`), słońce 360° z poświatą (*Corona*), warstwa chmur 360°, system 32 cząsteczek 3D oraz rasteryzer linii Bresenhama.
- **Silnik Filmowy i Narracyjny (`engine/cinematic_fx.i`):** płynnie wysuwane i chowane pasy panoramiczne letterbox, okno dialogowe z ramką portretu, efektem maszyny do pisania i animacją ust postaci oraz płynny choreograf kamery.
- **Warstwa Sprzętowa THEA1200 i 32-Bit C2P (`engine/thea1200_hw.i`, `engine/flight_ctrl.i`, `engine/c2p_chunky.i`):** pełny potok 32-bitowy C2P dla profilu `FULL_RES` (`320×256 AGA`), 24-bitowy fader i oświetlenie nastroju na 8 bankach palety AGA (`BPLCON3`), obsługa myszy (`$DFF00A` + LPM) oraz 2-przyciskowego pada (`$DFF016`), a także kontroler lotu 360° z przechyłem skrzydeł i ochroną przed kolizją z terenem.

## [v1.14.5] - 2026-11-25
- **Silnik Terenu Wokselowego 3D i Chmur Wolumetrycznych (`engine/voxel_space.i`):** raycaster *Voxel Space* (Y-buffer horyzontu) przeniesiony z *Aether Falcon: Vanguard* z 3 biomami (archipelag, kanion górski, cytadela wulkaniczna) oraz 16 formacjami chmur 3D.
- **Zunifikowany WHDLoad Slave dla MC68060 (`engine/whdload_slave.s`):** flaga `$0026`, **7.5 MB Fast RAM** (`$00780000`) oraz 32-bitowy rejestr **`CACR = $A0808000`** (*Superscalar*, *Branch Target Cache*, *Instruction/Data Cache*).

## [v1.14.4.2] - 2026-11-24
- **Nowa plansza startowa `320×256` AGA (`F1` w `assets_raw/splash_v114.png` -> `demo_v1/splash_bpl.rle`):** odświeżona grafika tytułowa z Boing Ballem i aktualnym opisem silnika `v1.14.4.2` (`PAL 320x256 + 060 C2P + PHONG`).
- **Naprawa hierarchii Z-Buffera cieni i odbić lustrzanych (`planar_shadow.i`, `mirror_reflect.i`, `ground_grid.i`):** zrównano skalę głębi (`rz << 4`) dla cieni (`+4`), odbić (`+5`) i tafli wody (`+8`) oraz dopasowano perspektywiczny skrót odbić względem `shadow_ground_y`.
- **96-gwiazdowe wielowarstwowe niebo (`draw_256_starfield` w `demo_v1/demo_scenes.i`):** 3× więcej gwiazd na pełnej szerokości ekranu (`320 px`) z 3 prędkościami paralaksy i 3 poziomami jasności.

## [v1.14.4.1] - 2026-11-24
- **Poprawki zgodności dla profilu `standard` / `020` (`320×128`):** wyrównano poziome kadrowanie DMA/Copper (`DIWSTRT=$3891`, `DIWSTOP=$1CD1`, `DDFSTRT=$0038`, `DDFSTOP=$00D0` — pełny napis na dolnym pasku HUD bez przycięcia z lewej) oraz włączono 16× precyzję Z-Buffera tafli wody (`rz << 4`) w trybie `320×128`.
- **Superskalarny konwerter C2P dla `MC68060` (`-DM68060` w `engine/c2p_chunky.i`):** rozpleciony potok `pOEP/sOEP` z parowaniem rejestrów (`a6 = $0f0f0f0f`), eliminacją hazardów RAW i wyrównanymi zapisami 32-bitowymi do Chip RAM w trybie `320×256` dla profilu `060`.
- **Rozbudowany teren 3D (`F7` w `engine/terrain_3d.i`):** zwiększona siatka kanionu `20×16` (`532` trójkąty w trybie `FULL_RES`) oraz dynamiczne odbicia motywu nieba Coppera (`1–4`) w jeziorach z falowaniem lustrzanym.

## [v1.14.4] - 2026-11-24
- **Pełny ekran PAL `320×256` 256 kolorów AGA (`-DFULL_RES`) dla profili `thea1200` i `060`:** 2× wyższa rozdzielczość pionowa C2P (`81 920 B` Chunky + `163 840 B` 16-bit Z-Buffer, pełne kadrowanie `DIWSTRT=$2C91` / `DIWSTOP=$2CD1`, `DDFSTRT=$0038` / `DDFSTOP=$00D0` bez czarnych pasów) dla wszystkich scen 3D, wody, odbić, cieni, terenu, flar, gwiazd i dolnego paska HUD (`Y=246`), przy zachowaniu szybkiego `320×128` dla profilu `standard` (`68EC020` / Android).
- **16× precyzja Z-Buffera tafli wody, mgła horyzontu i symetryczne odbicia (`FULL_RES`):** zrównano skalę głębi wody (`rz << 4`) z rasteryzerem brył 3D (bryły unoszą się wyraźnie nad wodą), dodano zanikanie kafelków we mgle przy horyzoncie (`214/206` → `204/198` → `196/192`), symetryczne odbicia względem `shadow_ground_y` oraz 32-bitowe adresowanie wierszy (`add.l`) w `draw_uv_tri` dla pełnej postaci w scenie finałowej `F8`.
- **Galeria zrzutów ekranu `320×256` (`docs/shot_v1144_*.png`):** dodano rzeczywiste zrzuty ekranu z profilu `THEA1200` w pełnej rozdzielczości PAL `320×256`.

<p>
  <img src="docs/shot_v1144_1.png" width="180" />
  <img src="docs/shot_v1144_2.png" width="180" />
  <img src="docs/shot_v1144_3.png" width="180" />
  <img src="docs/shot_v1144_4.png" width="180" /><br/>
  <img src="docs/shot_v1144_5.png" width="180" />
  <img src="docs/shot_v1144_6.png" width="180" />
  <img src="docs/shot_v1144_7.png" width="180" />
  <img src="docs/shot_v1144_8.png" width="180" />
</p>

## [v1.14.3] - 2026-11-24
- **Trzy obozy wydawnicze (`--profile standard|thea1200|060`):** dedykowane paczki `.lha` i `*_FSUAE.zip` dla bazowej A1200 (`020`), konsoli THEA1200 oraz kart turbo `MC68060`, z hybrydowym startem WHDLoad + `S/startup-sequence`.

<p align="right"><a href="README.md">Polski</a> | <a href="README_EN.md">English</a> | <strong>Historia Zmian (PL)</strong> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

# Historia Zmian — AURA-3D AGA Engine

Chronologiczny rejestr rozwoju silnika **AURA-3D AGA Engine** dla Commodore Amiga 1200 (M68020+ / AGA / 256 kolorów).

---

## v1.14.3 — Experimental Hi-Res 320x128 (2026-11-24)

<p>
  <img src="docs/shot_v1143_1.png" width="180" />
  <img src="docs/shot_v1143_2.png" width="180" />
  <img src="docs/shot_v1143_3.png" width="180" />
  <img src="docs/shot_v1143_4.png" width="180" /><br/>
  <img src="docs/shot_v1143_5.png" width="180" />
  <img src="docs/shot_v1143_6.png" width="180" />
  <img src="docs/shot_v1143_7.png" width="180" />
  <img src="docs/shot_v1143_8.png" width="180" />
</p>
- **Zwiększenie rozdzielczości renderowania 3D do `320x128` (1x2):** 2x większa ostrość pozioma wszystkich brył 3D, wody, cieni, flar i terenu z natywnym 32-bitowym konwerterem C2P (`32 px/iteracja`) oraz podwojonymi buforami Chunky (`40 KB`) i Z-Buffer (`80 KB`).
- **16-krotnie wyższa precyzja Z-Buffera (`sz << 4`):** wyeliminowano błędy zaokrągleń głębi na krzywiznach Torusa w scenach System Planetarny (`F4`) i Przelot przez Torus (`F5`).
- **Kompensacja proporcji `2:1` dla cząsteczek, Lens Flare i terenu 3D:** zachowano okrągły kształt spalin, proporcje anamorficznych promieni flary oraz odświeżono napisy na planszy tytułowej (`F1`).

## v1.14.2 (2026-11-24)

<p>
  <img src="docs/shot_v114_1.png" width="180" />
  <img src="docs/shot_v114_2.png" width="180" />
  <img src="docs/shot_v114_3.png" width="180" />
  <img src="docs/shot_v114_4.png" width="180" /><br/>
  <img src="docs/shot_v114_5.png" width="180" />
  <img src="docs/shot_v114_6.png" width="180" />
  <img src="docs/shot_v114_7.png" width="180" />
  <img src="docs/shot_v114_8.png" width="180" />
</p>
- **Nowy efekt 3D — Animowane tekstury UV (`v2_uv_anim_u/v`)**: płynące tekstury energetyczne na satelitach w Systemie Planetarnym z zerowym narzutem w pętli pikseli scanline.
- **Nowy efekt 3D — Fresnel Rim-Edge Glow**: poświata krawędziowa na sylwetkach modeli 3D zintegrowana z cieniowaniem Phonga i mapą normalnych.
- **Optymalizacja C2P (`c2p_chunky.i`)**: 32-bitowe maskowanie półbajtów (`and.l #$0f0f0f0f`) we wszystkich 8 grupach konwersji Chunky-to-Planar (wzrost do 22–25 FPS).
- **Naprawa błędów**: eliminacja artefaktów („zębów piły”) przy dolnej krawędzi terenu 3D, poprawa trajektorii przelotu i smugi spalin wahadłowca nad terenem oraz separacja statycznego EnvMap Torusa od animowanych UV satelitów.

## v1.14.1
- **Shader Phonga z Mapą Normalnych (`[P]`):** generator `tools/gen_phong_lut.py` + tablica `engine/phong_norm_lut.bin` (ostre rozbłyski lustrzane i mikro-perturbacja normalnych).
- **Dynamiczne Światło Punktowe na Terenie 3D (`engine/terrain_3d.i`):** ruchome źródło światła krążące nad kanionem i rozświetlające zbocza w czasie rzeczywistym.
- **Animowane Tekstury UV (`engine/aura3d_v2.i`):** płynne przesunięcie fazowe współrzędnych `(U, V)` w rasteryzatorze `draw_uv_z_tri`.
- **Dwujęzyczny HUD i Pasek Opisu Sceny (`[H]` / `[L]` / `[I]`):** stałe etykiety `H HELP` i `L LANG` pod licznikiem FPS, okno pomocy (`H`), przełącznik języka `PL <-> ENG` (`L`) oraz przełącznik widoczności HUD (`I`).
- **Optymalizacja Potoku M68020+:** dwuprzebiegowy 32-bitowy C2P (`c2p_chunky.i`), 14-rejestrowe czyszczenie buforów `movem.l` (`fast_clear.i`), 2048-wpisowa tablica odwrotności `1/x` zamiast `divs.l` (`gen_recip_table.py`), 4 MB `ExpMem` w WHDLoad Slave.

---

## v1.14
- **8-Bitplanowy Ekran Startowy AGA (`320x256`, 256 kolorów):** strumieniowa dekompresja RLE planszy tytułowej (`F1`).
- **Falująca Tafla Wody i Lustrzane Odbicia (`M`):** perspektywiczna woda z modulacją sinusoidalną oraz odbicia obiektów sortowane w 16-bitowym Z-Bufferze.
- **Rozbłyski Soczewkowe 3D / Lens Flare (`L`):** promienie anamorficzne i 3 krążki dyfrakcyjne z testem zasłonięcia w Z-Bufferze + błyski lustrzane (Specular Highlights).
- **Przelot nad Terenem 3D (`engine/terrain_3d.i`):** proceduralny teren `64x64` z mapy wysokości z cieniowaniem stoków, jeziorami i szczytami (`F7`).
- **Wielomateriałowy Wahadłowiec (`576` tris, `F3`) i Model `.OBJ` Suzanne (`968` tris, `F6`).**
- **Przełącznik Scen (`F1`–`F8`, `Tab`) oraz ekranowy panel pomocy.**

---

## v1.13
- Pełnoekranowa perspektywiczna podłoga szachownicowa 3D z Z-Bufferem i optymalizacją pętli `dbf` na M68020.
- Wielomateriałowy wahadłowiec (`576` trójkątów) oraz potok siatek `1008` trójkątów (Torus / Vertex Morphing).
- Konwerter `tools/png_to_aga.py` dla tekstur UV `64x64` oraz pełnoekranowych obrazów 8-bitplanowych AGA.
- Licznik FPS HUD, cienie rzucane 3D (Planar Shadows), satynowy chrom i mgła głębi Z-Fog.

---

## v1.3

<p>
  <img src="docs/shot_v13_1.png" width="180" />
  <img src="docs/shot_v13_2.png" width="180" />
  <img src="docs/shot_v13_3.png" width="180" />
  <img src="docs/shot_v13_4.png" width="180" />
</p>
- **Perspektywiczna Podłoga 3D (`engine/ground_grid.i`):** raycasting płaszczyzny na `Y=62` z pełnym sortowaniem głębi w 16-bitowym Z-Bufferze, cieniowaniem horyzontu i przełącznikiem `G`.
- **Siatki High-Poly i Potok 2048 Wierzchołków (`engine/aura3d_v2.i`, `tools/mesh_conv.py`):** powiększenie buforów wierzchołków do 2048 oraz generowanie siatek Torus/Morph (`1008` tris) i wahadłowca (`576` tris).
- **Konwerter PNG do Amiga AGA (`tools/png_to_aga.py`):** konwersja plików `.png` na tekstury UV `64x64`, 24-bitowe palety 256 kolorów + 16-poziomową tablicę `shade_lut_v2.bin` oraz surowe bitplany `320x256`.

---

## v1.2
- **Natywny Licznik FPS HUD (`engine/hud_fps.i`):** ostry licznik `FPS:XX` na 8 bitplanach `320x256` w prawym górnym rogu.
- **Cienie Rzucane 3D (`engine/planar_shadow.i`):** rzutowanie geometrii w czasie rzeczywistym na płaszczyznę podłoża z testem 16-bitowego Z-Buffera (`C`).
- **Satynowa Mapa Środowiskowa (`demo_v1/chrome_tex.bin`):** płynne metaliczne odbicia stali, srebrnego horyzontu i piaskowca na bryłach 3D.

---

## v1.1
- **System Cząsteczek 3D (`engine/particle_trail.i`):** emiter spalin z podwójnych dysz wahadłowca w przestrzeni świata z sortowaniem głębi w 16-bitowym Z-Bufferze.
- **24-Bitowy Gradient Nieba Coppera AGA (`engine/copper_sky.i`):** sprzętowa modulacja `COLOR00` dla 228 linii okna PAL przy **0 cykli CPU** (4 motywy atmosferyczne `1`–`4`).
- **Mgła Głębi Z-Fog (`engine/aura3d_v2.i`):** tłumienie jasności wierzchołków zależne od odległości `sz` (`F`).
- **Sterowanie w Czasie Rzeczywistym (`engine/input_ctrl.i`):** obsługa joysticka w Porcie 2 (`JOY1DAT` + Fire) oraz klawiatury CIA-A (`$BFEC01`).

---

## v1.0 — Baseline Release

<p>
  <img src="docs/demo_v1_preview.jpg" width="360" />
</p>
- **Architektura M68020+ / AGA:** potok zablokowany na `50.00 Hz PAL` (`wait_vbl`), podwójne buforowanie ekranów, wypełnianie wielokątów z tablicą prefiksów XOR (`fill_lut`) oraz sprzętowy antyaliasing Blitterem (`BLTCON0=$1dfc`).
- **Dźwięk Paula 4CH DMA i WHDLoad Slave v17:** odtwarzanie audio bez zależności od plików Kickstart ROM (`ws_KickSize=0`).
