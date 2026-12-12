# Historia Zmian — Astral Frontier: OpenSpace AGA

## — 2026-12-12 (Generacja OpenSpace AGA / Solaris Edition)
### Silnik 3D AGA i Grafika (`engine/aura3d_v2.i`, `engine/c2p_chunky.i`, `tools/fs2_pof_extract.py`)
- **Natywny tryb pełnoekranowy `640×480` Non-Interlaced (256 kolorów AGA):** przejście z `320×256` na wysoką rozdzielczość `640×480` z 16-bitowym buforem głębokości Z-Buffer (`614 400 B`) i sprzętowym C2P.
- **Zamknięte bryły 3D bez dziur (Vertex Welding):** dodano spawanie bliskich wierzchołków w `tools/fs2_pof_extract.py` oraz dwustronny Z-Buffer w `draw_mesh_v2`, dzięki czemu okręty *FNS Artemis* (`battlecruiser3.pof`) i *Viper Defender* (`advfighter.pof`) posiadają lite poszycie (`1000–1150` trójkątów).
- **Fraktalna mgławica fBm (`fs2_game/fs2_world.i`):** bezszwowe tło kosmiczne 360° w palecie 256 kolorów AGA.

### Sprzętowy Silnik Audio Paula 28 kHz (`engine/paula14_dsp.i`, `fs2_game/fs2_audio.i`)
- **Double-Buffering na przerwaniu Audio Level 4 IRQ:** przełączanie buforów w fizycznym ChipRAM (`dcb.b`) z częstotliwością `28 000 Hz` niezależnie od liczby klatek 3D na sekundę, z wyłączeniem analogowego filtra dolnoprzepustowego CIA (`$bfe201`/`$bfe001`).
- **6-kanałowy mikser programowy SFX + ścieżka muzyczna `.ogg`:** automatyczna konwersja muzyki i efektów broni/rakiet/eksplozji z paczek FSNebula (*Solaris*) przez `ffmpeg`.

### Kampania, Rozgrywka i Wydania THEA1200 (`fs2_game/`, `tools/`)
- **Automatyczny potok FSNebula / KnossosNET (`tools/fetch_open_pack.py`, `tools/import_mod_pack.py`):** pobieranie i konwersja otwartych kampanii (10 operacji z *Solaris*: *Eyes in the Dark*, *Force Your Way*, *Red Revolution* itd.).
- **Nowa sekwencja otwierająca (`fs2_game/fs2_prologue.i`):** przelot 3D wokół *FNS Artemis*, hangar z obrotnicą 3D, terminal *Fleet Communique* oraz zapis postępu (`data/pilot.sav`) przez `dos.library`.
- **Walka 360° (`fs2_game/fs2_flight.i`, `fs2_game/fs2_world.i`):** precyzyjne sterowanie przyrostowe myszą/padem USB/klawiaturą, celownik z ramką namierzania i rzutowaniem 32-bitowym `divs.l`.
- **Paczki wydawnicze THEA1200:** ujednolicone archiwa `AstralFrontier_OpenSpace_AGA.lha` (karuzela THEA1200 / WHDLoad) oraz `AstralFrontier_OpenSpace_AGA_THEA1200.zip` (FS-UAE).
