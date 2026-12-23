**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)

---

# Sprzet AGA (Lisa/Alice) & Paula 8364

## Tryb wideo: Multiscan 640x480 Non-Interlace (31.44 kHz / 60 Hz)
Silnik renderuje obraz w natywnej rozdzielczosci **640x480 bez przeplotu** (8 bitplanow = 256 kolorow, `DisplayID = $00039024`). Przy zegarze poziomym `HTOTAL = $0071` (114 cykli CCK na linie) standardowe wartosci PAL (`DDFSTOP = $00C8`) wykraczaja poza zakres linii i blokuja DMA bitplanow.

| Rejestr | Adres | Wartosc | Opis techniczny |
|---|---:|---:|---|
| **BPLCON0** | `$DFF100` | `$8211` | `HIRES` + `COLOR` + `BPU3` (8 bitplanow) + `ECSENA`, bez `LACE` |
| **BPLCON3** | `$DFF106` | `$0C00` | `PF2OF=6`, `BRDRBLNK=0` (brak wymuszania czarnej ramki) |
| **BPLCON4** | `$DFF10C` | `$0011` | Mapowanie kolorow 1:1 (`BPLAM=0`), offset sprite'ow `16..31` |
| **FMODE** | `$DFF1FC` | `$0003` | 64-bitowy odczyt DMA dla bitplanow (4x fetch) |
| **BEAMCON0** | `$DFF1DC` | `$0B88` | `VARVSYNC` + `VARHSYNC` + `VARBEAM` + `LOLDIS` (31 kHz) |
| **HTOTAL** | `$DFF1C0` | `$0071` | 114 cykli CCK na linie (31.44 kHz) |
| **VTOTAL** | `$DFF1C8` | `$020C` | 525 linii na klatke (60.00 Hz non-interlace) |
| **DDFSTRT / STOP** | `$DFF092/94` | `$0018 / $0060` | Pobieranie 80 bajtow/linie wewnatrz zakresu `< $0071` |
| **DIWSTRT / STOP** | `$DFF08E/90` | `$1A41 / $FA91` | Okno 640x480 linii (`VSTART=26`, `VSTOP=506`) |
| **DIWHIGH** | `$DFF1E4` | `$0100` | Bit `V8=1` dla `VSTOP=506`, `H10=0` dla `HSTOP=$91` |
| **BPL1MOD / 2MOD** | `$DFF108/0A` | `$0000 / $0000` | Liniowy uklad pamieci (80 bajtow x 480 linii = 38 400 B) |

## Paleta 24-bit AGA (`LoadRGB32`)
* Przed ladowaniem skladowych RGB z tablicy `rgb32_dyn_buf` rejestry robocze (`d0..d2`) musza zostac wyzerowane (`moveq #0`), aby starsze bity slowa nie znieksztalcaly wartosci kolorow w rejestrach `$DFF180..$DFF1BE`.
* Najpierw zapisywane sa gorne 4 bity (`LOCT=0`), a nastepnie dolne 4 bity (`LOCT=1`, bit 9 w `BPLCON3`) dla kazdego z 8 bankow (`BANK2..0` w bitach `15..13`).
