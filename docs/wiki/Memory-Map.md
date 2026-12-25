**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Mapa Pamięci (Fast RAM i Chip RAM)

Silnik wymaga **2 MB Chip RAM** oraz **8 MB Fast RAM** (standardowa konfiguracja **THEA1200** i rozszerzonej **Amigi 1200**).

## Podział pliku wykonywalnego `AstralFrontier` na hunki

| Hunk | Typ pamięci | Rozmiar | Zawartość |
| :--- | :--- | :---: | :--- |
| **Hunk 0 (`.text`)** | `Fast RAM` (`MEMF_ANY`) | ~3.90 MB | Kod 68020, tablice trygonometryczne, siatki 3D, tekstury źródłowe, `chunky_buf` oraz 16-bitowy `zbuf_3d` |
| **Hunk 1 (`.chip`)** | `Chip RAM` (`MEMF_CHIP` / `0x40000000`) | ~32.9 KB | Podwójne bufory DMA układu audio **Paula** (`p14_mus_b0`, `p14_mus_b1`, `p14_sfx_b0`, `p14_sfx_b1`) |

## Główne bufory robocze
- **`chunky_buf` (Fast RAM):** liniowy bufor 8-bitowy, w którym rysowane są wielokąty 3D i HUD przed konwersją C2P.
- **`zbuf_3d` (Fast RAM):** 16-bitowy bufor głębi eliminujący zasłanianie ścian w scenie 3D.
- **`sb_buf0` / `sb_buf1` (Chip RAM):** dwa ekrany po 8 bitplanów (640x480) przełączane naprzemiennie w VBL.
