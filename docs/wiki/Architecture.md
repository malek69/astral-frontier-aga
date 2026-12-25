**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Architektura Silnika 3D i Gry

Projekt dzieli się na trzy warstwy przeznaczone dla **THEA1200 (M68020 + AGA + 2 MB Chip + 8 MB Fast RAM)**, uruchamiane z bootowalnego obrazu **`.hdf` FFS**:

1. **`engine/`** — w pełni **bare-metal** silnik sprzętowy AGA (`640×480 @ 31.4 kHz` Non-Interlace, własna copperlista `bm_copper`), **32-bitowy C2P M68020** (`c2p_chunky.i`), matematyka 3D i kokpit (`vector_engine_unified.i`), rasteryzator trójkątów UV/Z-buffer (`aura3d_raster.i`), szybkie czyszczenie buforów (`fast_clear.i`) oraz mikser audio Paula 28 150 Hz (`paula_hal.i`, `paula_mixer.i`).
2. **`fs2_game/`** — logika gry, maszyna stanów kampanii, prolog VN, ekran tytułowy, AI myśliwców i krążowników, uzbrojenie oraz kokpit HUD.
3. **`tools/`** — narzędzia offline (Python) do konwersji modeli `.pof`, tekstur, audio `signed 8-bit PCM`, budowania bootowalnych obrazów `.hdf` (`build_fs2.py --profile thea1200 --lang all`), generowania Wiki (`gen_wiki.py`) oraz audytu kodu (`code_cop.py`).

## Sekwencja uruchomienia (`fs2_game/freespace2.s`)
1. **Odczyt zasobów z `.hdf` (`fs2_boot.i`):** wczytanie przez `dos.library` zapisu gry, ekranów prologu, misji (`m00.pak`), siatek 3D (`shp_*.msh`), podsystemów (`hp_*.bin`) oraz ścieżki muzycznej (`data/mus_intro.adp` do bufora `fs2_disk_mus_buf` = `1 600 000` B).
2. **Przejęcie sprzętu bare-metal (`sys_takeover` w `engine/gfx_engine.i`):** otwarcie `graphics.library` v39+ (`SetChipRev`), `LoadView(NULL)`, `OwnBlitter()`, wyczyszczenie podwójnego bufora `bm_bpl0`/`bm_bpl1` (`614 400` B w Chip RAM), uruchomienie własnej copperlisty **`bm_copper`** (`640×480 @ 31.4 kHz` Non-Interlace, `BEAMCON0 = $0b88`, `VTOTAL = 524`, `FMODE = $0003`) — **zero `Intuition OpenScreenTagList`, zero `DEVS:Monitors/*`, zero `WaitTOF()`**.
3. **Paleta i audio (`load_aga_256_palette`, `thea1200_init_hw`, `fs2_audio_init`):** wpisanie 256 kolorów 24-bit wprost do 8 banków `BPLCON3` w `bm_copper` oraz konfiguracja DMA Pauli (`paula14_init`, 28 150 Hz, `signed 8-bit PCM`, podwójny bufor `32 768` B w `chip_mod,data_c`).
4. **Prolog 3D (`fs2_run_full_prologue`):** przelot kamery nad krążownikiem *FNS Artemis*, skok nadprzestrzenny oraz plansze odprawy taktycznej VN.
5. **Główna pętla klatki (`mainloop`):** sprzętowy `wait_vbl` (`VPOSR`) -> czyszczenie `chunky_buf` i `zbuf_3d` (`fast_clear.i`) -> odczyt sterowania -> fizyka lotu `6DoF` -> rysowanie gwiazd -> rasteryzacja świata 3D (`aura3d_raster.i`) -> kokpit `HUD` -> mikser audio `paula14_mix_frame` -> C2P (`c2p_640x480_to_aga`).
