**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Dystrybucja .HDF (THEA1200 Bare-Metal)

Projekt **Astral Frontier: Solaris AGA** jest budowany i uruchamiany **wyłącznie jako bootowalny obraz dysku `.hdf`** dla platformy **THEA1200 (M68020 + AGA + 8 MB Fast RAM)**.

## Budowanie obrazów `.hdf` (PL / EN)

```bash
python3 tools/build_fs2.py --profile thea1200 --lang all
```

Skrypt generuje gotowe obrazy partycji FFS (`DOS\1`, 12 MB, `stack 65536` w `S/startup-sequence`):
- `releases/AstralFrontier_Solaris_AGA_PL.hdf` (wersja polska)
- `releases/AstralFrontier_Solaris_AGA_EN.hdf` (wersja angielska)
