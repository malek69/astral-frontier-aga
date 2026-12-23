**Nawigacja:** [Strona Główna](Home.md) | [Moduły](Modules.md) | [Stałe & Rejestry](Constants.md) | [Struktura](Structure.md) | [Indeks API](API-Reference.md) | [Architektura](Architecture.md) | [WHDLoad (`whdload.i`)](WHDLoad-HAL.md)

---

# freespace2-thea1200 — Encyklopedia Techniczna

| Statystyka | Wartość |
|---|---|
| **Katalog projektu** | `/home/malek69/freespace2-thea1200` |
| **Pliki projektu** | **4629** |
| **Moduły kodu** | **100** |
| **Funkcje / Etykiety API** | **981** |
| **Stałe sprzętowe (`equ`)** | **123** |

## Spis rozdziałów Wiki
* **[Przegląd modułów kodu (`Modules.md`)](Modules.md)** — opis każdego pliku źródłowego i jego roli
* **[Stałe i adresy sprzętowe (`Constants.md`)](Constants.md)** — definicje `equ` i rejestrów
* **[Pełny Indeks API (`API-Reference.md`)](API-Reference.md)** — wszystkie 981 procedur z podglądem kodu
* **[Drzewo plików (`Structure.md`)](Structure.md)** — kompletna lista plików
* **[Architektura Silnika (`Architecture.md`)](Architecture.md)** — tryby AmigaOS 3.1 / WHDLoad i potok klatki
* **[WHDLoad & Standard `whdload.i` (`WHDLoad-HAL.md`)](WHDLoad-HAL.md)** — `SLAVE_HEADER`, relokacja `HUNK_EXE`, paczki `.lha`

---

| Wersja językowa | Opis projektu | Historia zmian | Modowanie | Mapa drogowa |
| :---: | :---: | :---: | :---: | :---: |
| **Polski (PL)** | **README (PL)** | [Changelog (PL)](CHANGELOG.md) | [Modding (PL)](MODDING.md) | [Roadmap (PL)](ROADMAP.md) |
| **English (EN)** | [README (EN)](README_EN.md) | [Changelog (EN)](CHANGELOG_EN.md) | [Modding (EN)](MODDING_EN.md) | [Roadmap (EN)](ROADMAP_EN.md) |

<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: OpenSpace AGA v2.0.3"></p>


## O projekcie — Konwersja gry *Solaris* na THEA1200 / Amiga AGA

**Astral Frontier: OpenSpace AGA** to dedykowany silnik 3D oraz konwersja pełnometrażowej gry kosmicznej **Solaris** napisana od podstaw w **czystym asemblerze Motorola M68k** (`vasmm68k_mot`) — bez warstw pośrednich C++/SDL — z myślą o konsoli **THEA1200 (Retro Games Ltd)** oraz rozbudowanych komputerach **Amiga AGA (MC68040/060 + Fast RAM)** w pełnej rozdzielczości **`640×480` (256 kolorów, Non-Interlaced)**.

### Czym jest *Solaris* i skąd pochodzą zasoby?
- **Co to jest *Solaris*:** *Solaris* (autorstwa *0rph3u5* i społeczności *Hard Light Productions*) to uznana, darmowa produkcja typu *total conversion / standalone mod* zbudowana na otwartym silniku **FreeSpace 2 Open (SCP)**. Gra przenosi gracza do **XXV wieku**, w sam środek konfliktu między Federacją (*Commonwealth / Federation*) a *Qahtadnan Union*. Wcielasz się w porucznika Rossa, pilota myśliwca **Viper Defender** stacjonującego na pokładzie krążownika lotniskowca **FNS Artemis** (*Task Force 55*) w układzie Durius.
- **Gdzie znajduje się oryginalny *Solaris*:** Oficjalna wersja PC gry *Solaris* jest dystrybuowana za darmo poprzez platformę **FSNebula / KnossosNET** (`fsnebula.org` — pakiet `solaris`) oraz społeczność **Hard Light Productions** (`hard
