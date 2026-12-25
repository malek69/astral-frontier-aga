**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Układy AGA i 14-bitowy Mikser Audio Paula

## Grafika AGA (640x480, 256 kolorów)
- **8 bitplanów (`BPLCON0 = $8211`):** jednoczesne wyświetlanie 256 kolorów z palety 24-bitowej.
- **64-bitowy transfer DMA (`FMODE = $0003`):** czterokrotne przyspieszenie odczytu bitplanów przez układ Lisa.
- **Banki kolorów `BPLCON3`:** 256 kolorów ładowanych jest w 8 bankach po 32 rejestry (`LOCT=0` dla górnych 12 bitów RGB oraz `LOCT=1` `$0200` dla dolnych 12 bitów precyzji).
- **Konwersja C2P (`engine/c2p_aga.i`):** przelicza piksele z `chunky_buf` na 8 płaszczyzn bitowych w Chip RAM.

## 14-bitowe Audio Stereo Paula (28 kHz)
- **Kanały `AUD0` i `AUD1`:** stereofoniczna muzyka ADPCM (28 kHz, okres `126`) z podwójnym buforowaniem w Hunku 1 (`Chip RAM`).
- **Kanały `AUD2` i `AUD3`:** efekty dźwiękowe broni, eksplozji oraz komunikaty głosowe komputera pokładowego (*Betty*).
