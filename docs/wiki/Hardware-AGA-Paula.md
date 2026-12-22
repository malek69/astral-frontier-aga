**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)

---

# Sprzet AGA & Paula

- `BPLCON0 ($dff100) = $8211` (HIRES + 8 bitplanes + COLOR)
- `BPLCON3 ($dff106) = $0C20` (banki palety AGA 24-bit)
- `FMODE ($dff1fc) = $0003` (64-bit burst DMA)
- `BEAMCON0 ($dff1dc) = $0B88` (31 kHz Multiscan Non-Interlaced)
- `Paula DMA ($dff0a0-$dff0df)`: 14-bit muzyka ADPCM (glosnosc `#26`) + SFX 28 kHz.
