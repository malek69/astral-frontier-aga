**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)

---

# Mapa Pamieci Chip RAM (2 MB) i ExpMem (6 MB)

## Chip RAM (`$000000 - $1FFFFF`)
Wszystkie bufory DMA sa odseparowane w 2 MB Chip RAM, aby wykluczyc kolizje miedzy Copperlista, podwójnym buforowaniem ekranu a kanalami audio Paula:

| Zakres adresow | Rozmiar | Przeznaczenie |
|---|---:|---|
| `$001000 - $001FFF` | 4 KB | Tablice skokow emulowanych bibliotek (`EXEC_B`, `GFX_B`, `INT_B`, `DOS_B`) |
| `$020000 - $0200A4` | 164 B | Glowna Copperlista AGA (`COP_B`), wskazniki `BPL1PTH..8PTL` pod `COP_B + 96` |
| `$080000 - $0CAFFF` | 307 200 B | Bufor ekranu 0 (`BPL0_B`: 8 bitplanow x 38 400 B) |
| `$0D0000 - $11AFFF` | 307 200 B | Bufor ekranu 1 (`BPL1_B`: 8 bitplanow x 38 400 B) |
| `$120000 - $128000` | 32 KB | Bufory DMA audio Paula 14-bit (`p14_mus_b0..p14_zero_b0`) |

## ExpMem Fast RAM (`$00220000+`, pula 6.00 MB)
* Plik wykonywalny `AstralFrontier` (~3.94 MB z sekcjami `BSS` i buforem Z-Buffer) jest linkowany w jedna sekcje `MEMF_ANY` (`0x000F06BB`, bez flagi `MEMF_CHIP`), dzieki czemu laduje sie w calosci do `ExpMem`.
* Struktury `ScreenBuffer` (`sb0_st`, `sb1_st`) sa wiazaane ze strukturami `BitMap` (`bm0_st`, `bm1_st`) podczas startu slave'a, co gwarantuje, ze konwerter `c2p_640x480_to_aga` zapisuje dane wylacznie do `$080000` / `$0D0000`.
