**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Architektura Silnika 3D i Gry

Projekt dzieli się na trzy warstwy:
1. **`engine/`** — niskopoziomowy silnik sprzętowy AGA, C2P, matematyka 3D, rasteryzator trójkątów UV/Z-buffer, obsługa wejścia oraz 14-bitowy mikser audio Paula.
2. **`fs2_game/`** — logika gry, maszyna stanów kampanii, prolog VN, ekran tytułowy, AI myśliwców i krążowników, uzbrojenie oraz kokpit HUD.
3. **`tools/`** — narzędzia offline (Python) do konwersji modeli `.pof`, tekstur, dźwięków ADPCM, generowania paczek `.hdf`/`.zip`/`.lha` oraz audytu kodu.

## Sekwencja uruchomienia (`fs2_game/freespace2.s`)
1. **Odczyt zasobów (`fs2_boot.i`):** wczytanie przez `dos.library` zapisu gry, ekranów prologu, misji (`m00.pak`), siatek 3D (`shp_*.msh`) oraz podsystemów (`hp_*.bin`). Wymaga min. `stack 65536`.
2. **Przejęcie ekranu (`sys_takeover` w `engine/gfx_engine.i`):** otwarcie ekranu 640x480x8 (`$00039024` Multiscan lub fallback `$00008004` PAL Hires) i włączenie układu **AGA** (`SetChipRev`).
3. **Inicjalizacja sprzętu i audio (`thea1200_init_hw`, `fs2_audio_init`):** konfiguracja wejść myszy/joysticka, rejestrów DMA Pauli (`paula14_init`) oraz załadowanie 256-kolorowej palety AGA.
4. **Prolog 3D (`fs2_run_full_prologue`):** przelot kamery nad krążownikiem *FNS Artemis*, skok nadprzestrzenny oraz plansze odprawy taktycznej VN.
5. **Główna pętla klatki (`mainloop`):** `wait_vbl` -> odczyt sterowania -> fizyka lotu `6DoF` -> rysowanie gwiazd -> rasteryzacja świata 3D (`Z-Buffer`) -> rysowanie kokpitu `HUD` -> mikser audio `fs2_audio_tick` -> konwersja `C2P`.
