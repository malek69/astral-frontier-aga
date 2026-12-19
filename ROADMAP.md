# Roadmapa Rozwoju: Astral Frontier — Operacja Solaris & Wspólny Rdzeń Silników (THEA1200 / A1200 AGA)

## Faza 1: Fundamenty & Architektura Modułowa (UKOŃCZONE)
- [x] **Natywny tryb AGA `640×480` Non-Interlaced (256 kolorów)** z 16-bitowym Z-Bufferem (`614 400 B`) i podwójnym buforowaniem VBL (`engine/gfx_engine.i`, `engine/c2p_chunky.i`).
- [x] **Podział Aura 3D na 5 hermetycznych modułów (`engine/aura3d_*.i`):**
  - `aura3d_math.i` (macierze 3×3, rzutowanie perspektywiczne),
  - `aura3d_mesh.i` (potok siatek 3D, oświetlenie kierunkowe 3D z wektora słońca `aura3d_calc_cam_sun`, hierarchiczne pod-obiekty `draw_subobject_v2`, pole 128 gwiazd/pyłu 3D `aura3d_draw_starfield`),
  - `aura3d_raster.i` (rasteryzer skanlinii UV + 16-bit Z-Buffer),
  - `aura3d_envmap.i` (*Environment Mapping* + stan `aura_bss`),
  - `aura3d_particles.i` (system 64 cząsteczek 3D z testem Z-Buffera).
- [x] **Autorski bootloader WHDLoad (`engine/whdload_slave.s`) i dualne paczki PL/EN (`tools/build_fs2.py`):** czysty `.slave` bez `HUNK_RELOC32` mieszczący się w `7.5 MB` (`$00780000`) ExpMem THEA1200 v1.0.5 (`.lha` dla WHDBoot/Amiberry oraz `_THEA1200.zip` z `S/startup-sequence` dla FS-UAE).
- [x] **Bezprzerwaniowy podsystem audio Paula (`engine/paula_hal.i` + `engine/paula_mixer.i`):**
  - Strumieniowanie muzyki stereo `28 kHz` (`AUD0/1`) z synchronizacją sprzętową `INTREQR` (`8192 B` na półbufor),
  - Kanały SFX i priorytetowy kanał głosowy *Betty* / pilotów (`AUD2/3`) bez konfliktów Level 4 IRQ.
- [x] **Rozbicie logiki gry na czyste moduły (`fs2_game/`):**
  - `fs2_flight.i` (fizyka 6DoF `360°` z re-ortonormalizacją + ujednolicone osie sterowania),
  - `fs2_ai.i` (stanowe AI walki kołowej: przelot, unik boczny, odejście, nawrót),
  - `fs2_weapons.i` (lasery Subach/Prometheus, rakiety MX-50, kolizje `ray-sphere`, 4-kwadrantowe tarcze `Przód/Tył/Lewa/Prawa`),
  - `fs2_fx_beams.i` (eksplozje 3D, fale uderzeniowe, wiązki energetyczne `Beam Cannons`),
  - `fs2_hud.i` & `fs2_cockpit_mesh.i` (kokpit 3D, radar, celownik wyprzedzenia, 4 łuki tarcz MFD, ETS).

## Faza 2: Domknięcie Nowości Silnika w Grze (W TRAKCIE)
- [x] **Iskry cząsteczkowe 3D przy trafieniach (`aura3d_spawn_particles`):** wyzwalanie iskier w kolorze tarcz (cyjan) i pancerza (złoto-pomarańczowy) przy każdym trafieniu laserem w `fs2_weapons.i` (obecnie tylko przy wybuchu).
- [x] **Hierarchiczne podsystemy 3D (`draw_subobject_v2`):** podpięcie obracającego się radaru/pierścienia 3D na okręcie liniowym *FNS Artemis* oraz stacji orbitalnej *Durius*.
- [ ] **Oczyszczenie `engine/vector_engine_unified.i`:** wydzielenie zakodowanych tekstów i siatek prologu gry (`fs2_in_a*`, `g_fs2_*`) z powrotem do `fs2_game/`, aby cały katalog `engine/` (16 modułów) był w 100% niezależnym rdzeniem.
- [ ] **Synchronizacja wspólnego rdzenia `engine/`** z repozytoriami `aura3d-aga-engine`, `amiga1200-vector-engine` oraz `aether-falcon-vanguard` po pełnej weryfikacji w grze.

- [ ] **Naprawa i reżyseria 3-aktowego Intro 3D oraz Tech Demo (`KLAWISZ 4`):** poprawa wektorów ruchu statków (lot dziobem do przodu zamiast na wstecznym), synchronizacja 3 scen fabularnych z napisami oraz prezentacja wieżyczek 3D, radaru i iskier trafień w Tech Demo.

## Faza 3: Funkcje Gry & Rozbudowa Kampanii *Operacja Solaris* (PLANOWANE)
- [ ] **Moduł Opcji (`fs2_game/fs2_options.i`):** ekran konfiguracji dostępny z Menu Głównego (odwrócenie osi Y / osi X, czułość sterowania myszą/padem, głośność muzyki oraz efektów SFX/głosu).
- [ ] **Tryb *AI Fleet Battle / Spectator*:** dynamiczna kamera obserwująca bitwę okrętów liniowych z wiązkami `Beam Cannons` i eskadrami myśliwców.
- [ ] **Rozbudowa fabuły i odpraw VN (`fs2_story_data.i`):** pełne dialogi przed misjami, cele taktyczne eskorty i skoki nadprzestrzenne między sektorami.
