**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Astral Frontier: Solaris AGA — Dokumentacja Techniczna

Silnik grafiki 3D w czasie rzeczywistym oraz kosmiczny symulator akcji napisany w czystym asemblerze **Motorola 68020** dla **Amigi 1200 (AGA)** i **THEA1200**.

## Stan pakietów dystrybucyjnych

| Format | Języki | Status | Środowisko | Opis |
| :--- | :---: | :---: | :--- | :--- |
| **`.hdf`** | PL / EN | **Działa** | Amiberry, FS-UAE | Bootowalny dysk FFS (`stack 65536`, hunk `MEMF_CHIP` dla audio) |
| **`_FSUAE.zip`** | PL / EN | **Działa** | FS-UAE | Pełne intro, prolog VN, muzyka 14-bit i misja 3D |
| **`.lha`** | PL / EN | **Do naprawy** | THEA1200, Amiberry | Punkt startowy do naprawy relokacji WHDLoad i optymalizacji |

## Kluczowe podsystemy
- **Grafika AGA 640x480 (256 kolorów):** podwójne buforowanie 8 bitplanów oraz szybka konwersja Chunky-to-Planar (`C2P`).
- **Silnik 3D 6DoF:** transformacje macierzowe w 3 osiach, przycinanie do ostrosłupa widzenia, 16-bitowy `Z-Buffer` oraz teksturowanie UV.
- **Audio Paula 14-bit (28 kHz):** strumieniowanie muzyki ADPCM na kanałach `AUD0/AUD1` oraz efekty SFX i głos na `AUD2/AUD3`.
