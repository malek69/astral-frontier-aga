**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Układy AGA i Mikser Audio Paula

## Grafika Bare-Metal AGA (`640×480 PAL HIRES LACE`, 256 kolorów)
- **8 bitplanów (`BPLCON0 = $8215`, `BEAMCON0 = $0020`, `BPL1MOD = BPL2MOD = $0050`):** obraz `640×480` PAL HIRES LACE (`50 Hz` pól / `25 Hz` ramek, `LOF` przełączane w VBL IRQ) sterowany własną copperlistą **`bm_copper`** w `chip_gfx,bss_c` — działa bezpośrednio z Kickstart 3.1 / THEA1200 bez `DEVS:Monitors/*` i bez `Intuition`. *(Wcześniejsza próba `31.5 kHz` non-interlace `BEAMCON0=$1b88` dawała czarny ekran bez `Multiscan` — patrz `TIMEMACHINE.md` TM-013/014).*
- **64-bitowy transfer DMA (`FMODE = $0003`):** czterokrotne przyspieszenie odczytu bitplanów przez układ Lisa.
- **Banki kolorów `BPLCON3`:** 256 kolorów 24-bit ładowanych przez `load_aga_256_palette` bezpośrednio do 8 banków × 32 rejestry (`LOCT=0` górne nibble i `LOCT=1` dolne nibble) w `bm_copper`.
- **Podwójne buforowanie w Chip RAM:** `bm_bpl0` (`307 200` B) oraz `bm_bpl1` (`307 200` B), przełączane sprzętowo w `wait_vbl` (oczekiwanie na `VPOSR`, bez `WaitTOF()`).
- **C2P (`engine/c2p_chunky.i`) i rasteryzator UV/Z-buffer (`engine/aura3d_raster.i`):** konwersja `640×480` z `chunky_buf` do `draw_bpl1..8` oraz 14-rejestrowe czyszczenie `movem.l` (`engine/fast_clear.i`).

## Audio `14-bit` Paula (`28 150 Hz`, programowy mikser CPU w stylu UNZ / *R4aCPC*)
- **Format plików `data/mus_*.adp`:** 4-bajtowy nagłówek Big-Endian (długość payloadu) + czysty **`signed 8-bit PCM`** (28 150 Hz, bez ADPCM i bez offsetu `128`).
- **Sprzętowe parowanie `14-bit` (`engine/paula_hal.i`):** **`AUD0` (`vol=64`, hi) + `AUD3` (`vol=1`, lo) = L**, **`AUD1` (`vol=64`, hi) + `AUD2` (`vol=1`, lo) = P** (`AUDxPER = 126`, `DMACON = $820f`). Podwójne bufory DMA w Chip RAM (`section chip_mod,data_c`): `p14_mus_b0/b1` + `p14_lo_b0/b1` po **`4 096 B` (`~145 ms`)** — **`chip_mod = 16 514 B`** (`-136,7 KB` Chip RAM).
- **Mikser CPU (`engine/paula_mixer.i`):** sumuje w `32-bit` z saturacją `[-32768..+32767]` muzykę (pętla + auto-ducking `-6 dB` podczas głosu), **2 niezależne głosy SFX `16-bit BE`** prosto z Fast/ROM RAM oraz **głos/radio Betty `16-bit BE` (`16 kHz → 28 150 Hz`, resampling `16.16`, `step = 37249`)**.
