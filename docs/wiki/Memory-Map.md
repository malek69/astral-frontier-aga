**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Mapa Pamięci (Fast RAM i Chip RAM)

Silnik wymaga **2 MB Chip RAM** oraz **8 MB Fast RAM** (standardowa konfiguracja **THEA1200** i rozszerzonej **Amigi 1200**).

## Podsumowanie rzeczywistego pliku `AstralFrontier` (`HUNK_HEADER`, `19` hunków)
- **Rozmiar EXE na dysku:** **`1.46 MB`** (`1 527 980` B)
- **Chip RAM (`MEMF_CHIP` / `0x40000000`):** **`684.1 KB`** (`700 548` B z `2048 KB` — **~1.33 MB wolne**)
- **Łączna pamięć (Chip + Fast):** **`4.73 MB`** (`4 956 832` B)

| Hunk | Sekcja | Typ pamięci | Rozmiar | Zawartość |
| :--- | :--- | :--- | :---: | :--- |
| **#0** | `code` | `ANY/Fast` | `70 016` B | Kod M68020 silnika i gry |
| **#1** | `rom_p` | `ANY/Fast` | `916 844` B | Dane stałe, SFX, teksty i zasoby |
| **#2** | `fs2_meshes` | `ANY/Fast` | `136 464` B | Siatki 3D statków i obiektów |
| **#4** | `fastram_bss` | `ANY/Fast` | `2 071 800` B | `chunky_buf` (`307 200` B), `fs2_disk_mus_buf` (`1 600 000` B) i bufory robocze |
| **#5** | **`chip_mod`** | **`CHIP RAM`** | **`16 514` B** | Podwójne bufory `14-bit` DMA **Paula** (`p14_mus_b0/b1` + `p14_lo_b0/b1` po `4 096` B) |
| **#7** | `fastram_zbuf` | `ANY/Fast` | `654 080` B | 16-bitowy Z-Buffer (`640×480×2` = `614 400` B) |
| **#17** | `ipc_p` | `ANY/Fast` | `306 968` B | Dane IPC i palet |
| **#18** | **`chip_gfx`** | **`CHIP RAM`** | **`618 496` B** | Bare-metal copperlista **`bm_copper`** (`4 KB`) + podwójny bufor AGA **`bm_bpl0`/`bm_bpl1`** (`2× 307 200` B) |

## Główne bufory robocze
- **`chunky_buf` (Fast RAM):** liniowy bufor 8-bitowy (`640×480 = 307 200` B), w którym rysowane są wielokąty 3D i HUD przed konwersją C2P (`c2p_chunky.i`).
- **`zbuf_3d` (Fast RAM):** 16-bitowy bufor głębi (`640×480×2 = 614 400` B) eliminujący zasłanianie ścian w scenie 3D (`aura3d_raster.i`).
- **`bm_bpl0` / `bm_bpl1` (Chip RAM):** dwa ekrany po 8 bitplanów (`640×480 PAL HIRES LACE`, `BEAMCON0 = $0020`, `BPLCON0 = $8215`) przełączane atomowo po `VPOSR` w `wait_vbl`.
