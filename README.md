<p align="center"><img src="docs/logo.png" alt="AURA-3D AGA ENGINE" width="520"></p>

<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

<div align="center">
  <h1>ASTRAL FRONTIER: OPENSPACE AGA — v2.0.0</h1>
  <p><strong>Otwarty klient i natywny silnik 3D w asemblerze MC68040 dla kampanii oraz modów FreeSpace Open / FSNebula na THEA1200 i Amiga 1200 AGA (640×480, 256 kolorów)</strong></p>
</div>

---

## Pobieranie (`v2.0.0` — THEA1200)

- **WHDLoad / Karuzela THEA1200 (.LHA):** `releases/AstralFrontier_OpenSpace_AGA.lha`
- **Emulator FS-UAE / WinUAE (.ZIP):** `releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip`

---

## Architektura silnika (`engine/` & `fs2_game/`)

- **`engine/aura3d_v2.i`:** Rasteryzer 3D UV (`640×480` non-interlaced, 256 kolorów, tekstury `128×128`), 32-bitowe rzutowanie perspektywiczne `divs.l` oraz 16-bitowy bufor głębokości **Z-Buffer (`614 400 B`)**.
- **`engine/c2p_chunky.i`:** Sprzętowy konwerter Chunky-to-Planar 8-bitplanowy dla układów AGA pod 720p HDMI w konsoli THEA1200.
- **`engine/paula14_dsp.i`:** Sprzętowy silnik audio Paula `28 kHz` z podwójnym buforowaniem w fizycznym ChipRAM sterowanym przerwaniem **Audio Level 4 IRQ**, wyłączeniem filtra CIA oraz 6-kanałowym mikserem SFX.
- **`engine/thea1200_hw.i` & `engine/whdload_slave.s`:** Obsługa urządzeń THEA1200 (mysz delta, pad USB, klawiatura) oraz samodzielny slave WHDLoad v17.
- **`fs2_game/fs2_prologue.i` & `fs2_game/fs2_world.i`:** Przelot 3D nad okrętem flagowym, hangar z obrotnicą 3D, terminal *Fleet Communique*, walka 360° z ramką namierzania oraz zapis stanu gry (`data/pilot.sav`) przez `dos.library`.

---

## Narzędzia konwersji modów (`tools/`)

- **`tools/fetch_open_pack.py`:** Pobiera automatycznie otwarte paczki kampanii, modeli `.pof` i dźwięku `.ogg` z repozytorium **FSNebula / KnossosNET** (np. `python3 tools/fetch_open_pack.py solaris`).
- **`tools/import_mod_pack.py`:** Główny importer modów — skanuje rozpakowane archiwa `.7z`/`.vp`, generuje tablicę misji, siatki 3D oraz konwertuje ścieżki `.ogg`/`.mp3` przez `ffmpeg` do strumienia audio Pauli `28 kHz`.
- **`tools/fs2_pof_extract.py`:** Ekstraktor geometrii z plików `.pof` z algorytmem spawania wierzchołków (*vertex welding*), tworzący zamknięte, lite bryły 3D (`1000–1150` trójkątów na okręt).
- **`tools/fs2_vp_convert.py`:** Parser plików kampanii `.fc2` i misji `.fs2` (pozycje eskadr, typy okrętów, cele operacji oraz odprawy tekstowe).
- **`tools/build_fs2.py`:** Kompiluje kod asemblera M68k (`vasmm68k_mot`) i buduje gotowe paczki wydawnicze `.lha` (THEA1200 / WHDLoad) oraz `.zip` (FS-UAE).

---

## Galeria `v2.0.0` (`640×480` Non-Interlaced AGA)

<table>
  <tr>
    <td align="center"><img src="docs/v2_shot1.png" width="280"><br><b>1. Przelot 3D — <i>FNS Artemis</i> &amp; <i>Viper Defender</i></b></td>
    <td align="center"><img src="docs/v2_shot2.png" width="280"><br><b>2. Walka 360° — Eskadra <i>Solaris</i></b></td>
    <td align="center"><img src="docs/v2_shot3.png" width="280"><br><b>3. Kokpit 3D &amp; Ramka Namierzania</b></td>
  </tr>
</table>

---

## Sterowanie

- **Mysz / Pad USB / Strzałki:** Sterowanie lotem 360° (Pitch / Yaw)
- **`LPM` / `Spacja`:** Działka główne / Zatwierdzenie | **`PPM` / `Tab`:** Dopalacz | **`M` / `Lewy Alt`:** Rakieta samonaprowadzająca
- **`E` / `T`:** Najbliższy / kolejny cel | **`C`:** Wycentrowanie kursu | **`S`:** Podsystem celu | **`R`:** Wyrównanie tarcz
- **`Q` / `A` / `F` / `Backspace` / `\`:** Regulacja ciągu silników (`0%–100%`)
- **`1` / `2` / `3` / `4`:** Energia `ETS` (Broń / Tarcze / Silniki / Reset) | **`V`:** Rozkazy eskadry | **`Esc`:** Hangar i zapis postępu
