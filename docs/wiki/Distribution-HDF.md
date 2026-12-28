**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)

---

# Dystrybucja `.HDF` i Paczki `v2.0.9`

**Astral Frontier: Solaris AGA** dystrybuowany jest w **[GitHub Releases](https://github.com/malek69/astral-frontier-aga/releases/tag/v2.0.9)** jako **4 czyste paczki**:

- **`AstralFrontier_Solaris_AGA_PL_THEA1200.zip`** — gotowa paczka **PL** na pendrive USB (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_EN_THEA1200.zip`** — gotowa paczka **EN** na pendrive USB (`.hdf` + `.cfg`)
- **`AstralFrontier_Solaris_AGA_PL_FSUAE_WinUAE.zip`** — paczka **PL** pod **FS-UAE / WinUAE**
- **`AstralFrontier_Solaris_AGA_EN_FSUAE_WinUAE.zip`** — paczka **EN** pod **FS-UAE / WinUAE**

## Budowanie lokalne (`PL` / `EN`)

```bash
python3 tools/build_fs2.py
```

Skrypt generuje bootowalne obrazy RDB FFS (`9 MB`, partycja `8 MB` `DOS\1`, `stack 65536`) oraz archiwa `_FSUAE.zip` w katalogu `releases/`:
- `releases/AstralFrontier_Solaris_AGA_PL.hdf` / `_FSUAE.zip`
- `releases/AstralFrontier_Solaris_AGA_EN.hdf` / `_FSUAE.zip`

Paczki `.cfg` dla THEA1200 (`cpu_model=68020`, `cpu_speed=max`, `force_jit=true`, `cachesize=16384`, `4 MB Chip + 8 MB Fast + 16 MB Z3`, `50 Hz PAL`) leżą obok obrazów `.hdf` w `releases/`.
