**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)

---

# Mapa Pamieci

## Chip RAM (`$000000-$1FFFFF`, 2 MB)
- `$001C00`: wektory `DOS_B`/`GFX_B`/`INT_B`/`EXEC_B`
- `$020000`: Copperlista `COP_B`
- `$080000`: `BPL0_B` (307 200 B)
- `$0D0000`: `BPL1_B` (307 200 B)
- `$120000`: `chip_mod` (bufory DMA audio Paula)

## Fast RAM (`ws_ExpMem = $00780000`, 7.5 MB)
- `code` (~70 KB), `rom_p` (~916 KB), `fs2_meshes` (~136 KB), `fastram_bss` (`chunky_buf` 307 KB + `fs2_disk_mus_buf` 1.25 MB), `fastram_zbuf` (654 KB).
