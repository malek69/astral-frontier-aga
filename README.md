<p align="center"><img src="docs/banner_v2.png" alt="Astral Frontier: OpenSpace AGA v2.0.1"></p>

<p align="right"><strong>Polski</strong> | <a href="README_EN.md">English</a> | <a href="CHANGELOG.md">Changelog (PL)</a> | <a href="CHANGELOG_EN.md">Changelog (EN)</a></p>

## Pobieranie (`v2.0.1` — THEA1200 / Amiga AGA)

| Platforma | Paczka | Opis |
| :--- | :--- | :--- |
| **THEA1200 / WHDLoad** | [AstralFrontier_OpenSpace_AGA.lha](releases/AstralFrontier_OpenSpace_AGA.lha) | Gotowe archiwum na pendrive USB (FAT32/exFAT) do karuzeli THEA1200 oraz AmigaOS |
| **FS-UAE / WinUAE** | [AstralFrontier_OpenSpace_AGA_THEA1200.zip](releases/AstralFrontier_OpenSpace_AGA_THEA1200.zip) | Gotowy dysk twardy `DH0:` pod emulator z profilem `MC68040 + AGA` |

---

## Szybki start (Import dowolnego moda z FSNebula)

```bash
python3 tools/fetch_open_pack.py solaris   # pobiera kampanie, modele .pof i audio .ogg z FSNebula
python3 tools/import_mod_pack.py           # konwertuje zasoby i buduje paczki .lha oraz .zip
./run_fs2.sh                               # uruchamia gre w FS-UAE (profil THEA1200)
```

---

## Galeria `v2.0.1` (`640×480` Non-Interlaced AGA)

<table>
  <tr>
    <td align="center"><img src="docs/v2_shot1.png" width="280"><br><b>1. Przelot 3D — <i>FNS Artemis</i> &amp; <i>Viper Defender</i></b></td>
    <td align="center"><img src="docs/v2_shot2.png" width="280"><br><b>2. Walka 360° — Eskadra <i>Solaris</i></b></td>
    <td align="center"><img src="docs/v2_shot3.png" width="280"><br><b>3. Kokpit 3D &amp; Ramka Namierzania</b></td>
  </tr>
</table>

---

## Architektura silnika i narzędzi

| Plik | Rola | Szczegóły techniczne |
| :--- | :--- | :--- |
| `engine/aura3d_v2.i` | Rasteryzer 3D UV | `640×480` (256 kolorów), tekstury `128×128`, rzutowanie `divs.l`, 16-bitowy Z-Buffer (`614 400 B`) |
| `engine/c2p_chunky.i` | Konwerter C2P AGA | 8-bitplanowy potok Chunky-to-Planar zoptymalizowany pod 720p HDMI w THEA1200 |
| `engine/paula14_dsp.i` | Silnik audio Paula | `28 kHz`, podwójne buforowanie w ChipRAM na przerwaniu **Audio Level 4 IRQ**, 6 kanałów SFX + muzyka |
| `fs2_game/fs2_prologue.i` | Prolog i zapis stanu | Przelot 3D nad *FNS Artemis*, hangar 3D, *Fleet Communique*, zapis `data/pilot.sav` (`dos.library`) |
| `fs2_game/fs2_world.i` | Bitwa kosmiczna 360° | Eskadry 14 okrętów, AI, ramka namierzania celu + wskaźnik wyprzedzenia, rakiety samonaprowadzające |
| `tools/fetch_open_pack.py` | Importer FSNebula | Automatyczne pobieranie otwartych paczek kampanii, modeli `.pof` i dźwięku `.ogg` |
| `tools/fs2_pof_extract.py` | Konwerter `.pof` | Spawanie wierzchołków (*vertex welding*) dające zamknięte, lite bryły 3D (`1000–1150` trójkątów) |
| `tools/import_mod_pack.py` | Główny konwerter modów | Skanuje paczki `.7z`/`.vp`, dopasowuje statki `.pof`, konwertuje audio `.ogg` przez `ffmpeg` i buduje grę |
| `tools/fs2_vp_convert.py` | Parser `.vp` / `.fc2` / `.fs2` | Wyciąga strukturę kampanii, pozycje eskadr, typy jednostek oraz odprawy tekstowe misji |
| `tools/build_fs2.py` | Skrypt budujący i pakujący | Kompiluje asembler M68k (`vasmm68k_mot`) i tworzy paczki `.lha` (THEA1200 / WHDLoad) oraz `.zip` (FS-UAE) |
| `tools/fs2_gfx_extract.py` | Konwerter grafiki AGA | Konwertuje obrazy i palety do 256-kolorowego formatu planarnego / chunky AGA |
| `tools/blender_obj2vec.py` | Eksporter Blender -> 68k | Eksportuje modele `.obj` z Blendera do wektorowych przerywników filmowych (`cutscenes_vec3d/`) |

---

## Sterowanie

| Klawisz / Kontroler | Akcja |
| :--- | :--- |
| **Mysz / Pad USB / Strzałki** | Lot 360° (Pitch / Yaw) |
| **`LPM` / `Spacja`** | Działka główne / Zatwierdzenie |
| **`PPM` / `Tab`** | Dopalacz (Afterburner) |
| **`M` / `Lewy Alt`** | Rakieta samonaprowadzająca |
| **`E` / `T`** | Najbliższy / kolejny cel |
| **`F2`** | Przełączenie kamery 3D: Kokpit ↔ Widok zewnętrzny (Chase Cam) |
| **`C`** | Wycentrowanie kursu na eskadrę |
| **`Q` / `A` / `F` / `Backspace` / `\`** | Ciąg silników (`0%–100%`) |
| **`1`–`4` / `S` / `R` / `V`** | Energia `ETS` / Podsystemy / Wyrównanie tarcz / Rozkazy eskadry |
| **`Esc`** | Powrót do hangaru i zapis postępu (`data/pilot.sav`) |
