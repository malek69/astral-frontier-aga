**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# WHDLoad i Dystrybucja Paczek

Skrypt `tools/build_fs2.py` buduje trzy formaty dystrybucyjne dla języków **PL** i **EN**:

1. **Obraz dysku `.hdf` (Działa — PL i EN):** partycja FFS (`DOS\1`) 12 MB z `stack 65536` w `S/startup-sequence`. Uruchamia się w **Amiberry** oraz **FS-UAE**.
2. **Archiwum `_FSUAE.zip` (Działa — PL i EN):** gotowa struktura katalogów do uruchomienia w **FS-UAE**.
3. **Paczka WHDLoad `.lha` (W trakcie naprawy):** korzysta z `engine/whdload_slave.s` i warstw emulacji `whd_*_emu.i`. Wymaga dokończenia relokacji 2 hunków (`Fast` + `Chip` pod `$00040000`), obsługi przerwań VBL/CIA-A oraz optymalizacji `ExpMem` (`$00600000`) dla **THEA1200**.
