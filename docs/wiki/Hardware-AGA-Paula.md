**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Układy AGA i Mikser Audio Paula

## Grafika Bare-Metal AGA (`640×480 PAL HIRES LACE`, 256 kolorów)
- **8 bitplanów (`BPLCON0 = $8215`, `BEAMCON0 = $0020`, `BPL1MOD = BPL2MOD = $0050`):** obraz `640×480` PAL HIRES LACE (`50 Hz` pól / `25 Hz` ramek, `LOF` przełączane w VBL IRQ) sterowany własną copperlistą **`bm_copper`** w `chip_gfx,bss_c` — działa bezpośrednio z Kickstart 3.1 / THEA1200 bez `DEVS:Monitors/*` i bez `Intuition`. *(Wcześniejsza próba `31.5 kHz` non-interlace `BEAMCON0=$1b88` dawała czarny ekran bez `Multiscan` — patrz `TIMEMACHINE.md` TM-013/014).*
- **64-bitowy transfer DMA (`FMODE = $0003`):** czterokrotne przyspieszenie odczytu bitplanów przez układ Lisa.
- **Banki kolorów `BPLCON3`:** 256 kolorów 24-bit ładowanych przez `load_aga_256_palette` bezpośrednio do 8 banków × 32 rejestry (`LOCT=0` górne nibble i `LOCT=1` dolne nibble) w `bm_copper`.
- **Podwójne buforowanie w Chip RAM:** `bm_bpl0` (`307 200` B) oraz `bm_bpl1` (`307 200` B), przełączane sprzętowo w `wait_vbl` (oczekiwanie na `VPOSR`, bez `WaitTOF()`).
- **C2P (`engine/c2p_chunky.i`) i rasteryzator UV/Z-buffer (`engine/aura3d_raster.i`):** konwersja `640×480` z `chunky_buf` do `draw_bpl1..8` oraz 14-rejestrowe czyszczenie `movem.l` (`engine/fast_clear.i`).

## Audio Stereo Paula (`28 150 Hz`, `signed 8-bit PCM` + SFX)
- **Format plików `data/mus_*.adp`:** 4-bajtowy nagłówek Big-Endian (długość payloadu) + czysty **`signed 8-bit PCM`** (28 150 Hz, bez ADPCM i bez offsetu `128`). Największy plik `mus_intro.adp` = `1 540 004` B (bufor `fs2_disk_mus_buf` = `1 600 000` B).
- **Kanały `AUD0` i `AUD1`:** stereofoniczna muzyka (`AUDxPER = 126`) z podwójnym buforowaniem DMA w prawdziwym **Chip RAM** (`section chip_mod,data_c`): `p14_mus_b0` / `p14_mus_b1` po **`32 768` B (`1.16 s` na półbufor)**, z 4-liniowym oczekiwaniem rastera na zatrzaśnięcie `Buf 0` w `paula14_init`.
- **Kanały `AUD2` i `AUD3`:** efekty dźwiękowe broni, eksplozji oraz komunikaty głosowe komputera pokładowego (*Betty*), również w `chip_mod,data_c` (`p14_sfx_b0` = `16 384` B).
- **Niezależność od FPS:** serwer przerwania `INTB_VERTB` (`vbl_music_server` → `pt_music` → `paula14_mix_frame`) pilnuje odświeżania muzyki niezależnie od głównej pętli 3D.
