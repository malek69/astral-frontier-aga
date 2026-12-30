# Wiki — Astral Frontier: Solaris AGA (`v2.1.1`)

## Spis treści i indeks dokumentacji
- [Architektura silnika i gry](Architecture.md)
- [Dokumentacja API (M68k)](API-Reference.md)
- [Stałe i adresy sprzętowe AGA](Constants.md)
- [Kodeki, Kompozytor Warstw i Audyt Funkcji (`HDC1`, `ADP1`, `CDL1`, `UMF_WORM`, `MSH1`)](../CODECS_AND_COMPOSITING.md)
- [Kronika Projektów (`Vector Engine → Aura3D AGA → Astral Frontier: Solaris AGA`)](../PROJECT_CHRONICLE.md)
- [README projektu](../../README.md) | [Changelog](../../CHANGELOG.md) | [Roadmap](../../ROADMAP.md) | [Modding](../../MODDING.md)
- [Historia techniczna (TIMEMACHINE)](../TIMEMACHINE.md)
- [Repozytorium silnika Aura3D AGA](https://github.com/malek69/aura3d-aga-engine)

## Najważniejsze fakty (`v2.1.1`)
- **Tryb wideo:** prawdziwe **`640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED** (`256` kolorów 24-bit `LoadRGB32`, zero `LACE`).
- **Dysk HDF:** dynamiczny **`33 MB` RDB** (`Devs/Monitors/Multiscan`, `29` misji `SLRM`, `10` nowych modeli `MSH1`, `56` klipów audio Solarisa `ADP1`, `270` klatek głów `HDC1`, `intro_cut.cdl`).
- **Audio:** 14-bitowy programowy mikser Pauli @ `28 150 Hz` + tłumienie dystansu 3D (`p14_trigger_sfx_dist`) + dekoder `IMA ADPCM 4:1`.
- **Walidacja:** `qa_guards.py` (**7/7** = `0/0`), `code_police.py` (`0/0`), audyt etykiet (`195` unikalnych, **`0` duplikatów**).
