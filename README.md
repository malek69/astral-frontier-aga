<p align="center"><img src="docs/logo.png" alt="ASTRAL FRONTIER: OPENSPACE AGA" width="520"></p>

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

## Zalecana konfiguracja w menu THEA1200

- **Taktowanie procesora (CPU):** Maksymalne / Turbo (`MC68040` / `MC68060`)
- **Pamięć Fast RAM:** `8 MB – 16 MB+` (pełny preload zasobów bez doczytywania)
- **Tryb obrazu:** `640×480` Non-Interlaced AGA (256 kolorów, skalowanie 720p HDMI)

---

## Co nowego w generacji `v2.0.0`

- **Natywny tryb pełnoekranowy `640×480` Non-Interlaced AGA (`engine/aura3d_v2.i`, `engine/c2p_chunky.i`):**
  - Rzutowanie 32-bitowe `divs.l`, 16-bitowy **Z-Buffer (`614 400 B`)**, mapowanie tekstur `128×128` UV z cieniowaniem kierunkowym oraz bezszwowa fraktalna mgławica fBm (`256×256`).
- **Zamknięte bryły 3D bez dziur (`tools/fs2_pof_extract.py`, `tools/import_mod_pack.py`):**
  - Algorytm spawania wierzchołków (*vertex welding*) i dwustronny Z-Buffer w `draw_mesh_v2` zapewniające lite kadłuby okrętów *FNS Artemis* (`battlecruiser3.pof`) oraz *Viper Defender* (`advfighter.pof`) w budżecie `1000–1150` trójkątów na model.
- **Sprzętowy silnik audio Paula 28 kHz na przerwaniu Level 4 IRQ (`engine/paula14_dsp.i`, `fs2_game/fs2_audio.i`):**
  - Podwójne buforowanie w fizycznym ChipRAM (`dcb.b`) sterowane przerwaniem `AUD0 IRQ` niezależnie od FPS, wyłączenie filtra CIA (`$bfe201`/`$bfe001`), strumień ścieżki `.ogg` oraz 6-kanałowy mikser SFX.
- **Automatyczny potok FSNebula / KnossosNET i kampania *Solaris* (`tools/fetch_open_pack.py`, `fs2_game/fs2_prologue.i`):**
  - Pobieranie i konwersja otwartych kampanii (10 operacji z *Solaris*), przelot 3D wokół *FNS Artemis*, hangar z obrotnicą 3D, *Fleet Communique* oraz zapis postępu (`data/pilot.sav`) przez `dos.library`.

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

### 1. Hangar *FNS Artemis* & Odprawa
- **`Spacja` / `LPM` / `Enter`:** Przejście do *Fleet Communique* / Start misji bojowej
- **`1` / `2`:** Wybór operacji kampanii *Solaris* / Zmiana uzbrojenia (*Maxim / Vulcan*, *Rapier / Phalanx*)
- **`3`:** Powtórzenie przelotu 3D nad *FNS Artemis*
- **`Esc`:** Wyjście do AmigaOS / WHDLoad

### 2. Kokpit bojowy 3D
- **Mysz / Pad USB / Strzałki:** Sterowanie lotem 360° (Pitch / Yaw)
- **`LPM` / `Spacja`:** Ogień z działek głównych | **`PPM` / `Tab`:** Dopalacz | **`M` / `Lewy Alt`:** Rakieta samonaprowadzająca
- **`E` / `T`:** Najbliższy / kolejny cel | **`C`:** Wycentrowanie kursu | **`S`:** Podsystem celu | **`R`:** Wyrównanie tarcz
- **`Q` / `A` / `F` / `Backspace` / `\`:** Regulacja ciągu silników (`0%–100%`)
- **`1` / `2` / `3` / `4`:** Energia `ETS` (Broń / Tarcze / Silniki / Reset) | **`V`:** Rozkazy eskadry | **`Esc`:** Powrót do hangaru i zapis postępu
