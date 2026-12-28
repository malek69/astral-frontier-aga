**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Wydajność & Zasoby](Performance-Budget.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md)

---

# Astral Frontier: Solaris AGA — Encyklopedia Techniczna (`v2.0.9`)

| Statystyka | Wartość |
|---|---|
| **Wersja projektu** | **`v2.0.9`** (silnik **[Aura3D AGA Engine v2.0.9](https://github.com/malek69/aura3d-aga-engine)**) |
| **Moduły kodu (`engine/` + `fs2_game/` + `tools/`)** | **119** |
| **Funkcje / Etykiety API** | **1 062** |
| **Audyt QA (`tools/qa_solaris_audit.py`)** | **0 błędów, 0 ostrzeżeń** |

## Spis rozdziałów Wiki
* **[Architektura Silnika i Gry (`Architecture.md`)](Architecture.md)** — tryby THEA1200 Bare-Metal AGA i potok klatki
* **[Budżet Wydajności, Zasobów i Zależności (`Performance-Budget.md`)](Performance-Budget.md)** — co ile procent zjada, co i jak robi, co od czego zależy, budżet pamięci i zasady stabilności
* **[AGA & Paula (`Hardware-AGA-Paula.md`)](Hardware-AGA-Paula.md)** — `640×480` bare-metal, `BPLCON3`, bezprzerwaniowe DMA `AUD0–AUD3`
* **[Mapa Pamięci (`Memory-Map.md`)](Memory-Map.md)** — rozkład hunków Fast RAM / Chip RAM
* **[Dystrybucja `.HDF` (`Distribution-HDF.md`)](Distribution-HDF.md)** — bootowalne obrazy FFS/RDB dla THEA1200 (PL/EN; budowanie `.lha` wstrzymane)
* **[Przegląd modułów kodu (`Modules.md`)](Modules.md)** — opis każdego pliku źródłowego i jego roli
* **[Stałe i adresy sprzętowe (`Constants.md`)](Constants.md)** — definicje `equ` i rejestrów
* **[Pełny Indeks API (`API-Reference.md`)](API-Reference.md)** — wszystkie 1 062 procedury
* **[Drzewo plików (`Structure.md`)](Structure.md)** — kompletna lista plików

## Szybkie linki projektu
* [README (PL)](../../README.md) | [README (EN)](../../README_EN.md)
* [CHANGELOG (PL)](../../CHANGELOG.md) | [CHANGELOG (EN)](../../CHANGELOG_EN.md)
* [ROADMAP (PL)](../../ROADMAP.md) | [ROADMAP (EN)](../../ROADMAP_EN.md)
* [MODDING (PL)](../../MODDING.md) | [MODDING (EN)](../../MODDING_EN.md)
* [Wiki silnika Aura3D](https://github.com/malek69/aura3d-aga-engine/tree/main/docs/wiki)
