# Kronika Projektów: Vector Engine → Aura3D AGA → Astral Frontier: Solaris AGA

> Taki dokument w inżynierii oprogramowania nazywa się **Kroniką projektu / Retrospektywą** (w architekturze: **ADR — *Architecture Decision Record*** lub ***Engineering Post-Mortem***).
>
> Zobacz też: [README](../README.md) | [Changelog](../CHANGELOG.md) | [Kodeki i Kompozytor](CODECS_AND_COMPOSITING.md) | [Wiki](wiki/Home.md) | [TIMEMACHINE](TIMEMACHINE.md)

---

## 1. Jak projekty do siebie prowadziły

```mermaid
flowchart LR
    A["Vector Engine (UMF2 / UMF_WORM)"] --> B["Aura3D AGA Engine (C2P, Z-buf, Paula 14-bit)"]
    B --> C["Astral Frontier: Solaris AGA (port modu Solaris)"]
    C --> D["Wspolny potok PC -> Amiga (HDC1, ADP1, CDL1, MSH1)"]
    D --> B
```

1. **Etap 1 — Vector Engine (`amiga1200-vector-engine`):**
   - Punkt wyjścia: idea „**ciężkie kodowanie na PC, lekkie dekodery na Amidze**”.
   - Stworzone koncepcje strumieniowania blokowego i proceduralnych „robaczków” **`UMF_WORM`** (`opcode 6`, pakiety `14 B`).
2. **Etap 2 — Aura3D AGA Engine (`aura3d-aga-engine`):**
   - Zbudowanie własnego, czysto asemblerowego (M68k) silnika 3D na Amigę 1200 / THEA1200:
     - 1-przebiegowy 32-bitowy C2P Miki Kalmsa (`engine/c2p_chunky.i`),
     - bufor `chunky_buf` (`640×480` 8-bit) + `zbuf_3d` + sortowanie `front-to-back`,
     - `8` sprzętowych sprite'ów AGA (`SPR0..SPR7`),
     - **14-bitowy programowy mikser Pauli @ `28 150 Hz`** (`engine/paula_hal.i`, `engine/paula_mixer.i`, `-136,7 KB` Chip RAM w `v2.1.0`),
     - dema `demo_v1` oraz `demo_battle` (`Aura3D_Battle_AGA_THEA1200.hdf`).
3. **Etap 3 — Astral Frontier: Solaris AGA (`freespace2-thea1200`):**
   - Przeniesienie oryginalnego modu **Solaris** (`packs/` — `4,2 GB`: `370` modeli `.pof`, `117` utworów muzycznych, `258` SFX, `3425` plików głosowych, `57` misji `.fs2`, `34` teksty VN/fiction) na silnik **Aura3D AGA**.
   - **Rozdzielenie ról:** *OpenFreeSpace / FSO* = otwarty silnik/mechaniki, **Solaris** = zawartość gry.
   - Zrealizowano **`29` grywalnych misji `SLRM`**, mapę 9 układów Solarisa, intro 4-aktowe, hangar `FNS Artemis` (`H` pomoc, `M` mapa), techdemo z legendą klawiszologii, oraz wydano **`v2.1.1`**.

---

## 2. Co zostało i działa (stan obecny)

- **Prawdziwy tryb `640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED (zero `LACE`):**
  - Sterowniki `Devs/Monitors/Multiscan`, `Multiscan.info`, `VGAOnly` w HDF/ZIP (`data/monitors/`).
  - `OpenScreenTagList($00039024)` + `LoadRGB32` (256 kolorów 24-bit) + `WaitTOF()`.
  - Potwierdzone na żywo w Amiberry 8.6.1: `BEAMCON0 = $1b88`, `Buffer 0 size (816*483) Native`, `dblscan 57.23 Hz / 29.07 kHz`, brak `No signal: No VSYNC`.
- **Dynamiczny dysk HDF (`33 MB`):** rośnie automatycznie (`max(32 MB, data + 16 MB)` + `1 MB` RDB) w `tools/build_fs2.py`.
- **Wspólny potok kodeków PC → M68k (oba repozytoria):**
  - `engine/aura3d_lz4.i` — `a3d_lz4_decode`, `a3d_lz4_decode_xor`, `a3d_lz4_xor_apply` (JIT-clean).
  - `engine/aura3d_adpcm.i` — `a3d_adpcm_decode` (`IMA ADPCM 4:1`, JIT-clean).
  - `engine/solaris_stream.i` — `solaris_adp1_find_clip`, `solaris_adp1_play_clip`, `solaris_hdc1_decode_frame`.
  - `engine/aura3d_worm.i` — `a3d_worm_run`, `a3d_worm_list_run` (w tunelu skoku i w Akcie III).
- **Spakowane, zweryfikowane roundtripem dane:**
  - `data/faces_delta.lz4` (**`HDC1`**): `18` unikalnych głów × `15` klatek = **`270` klatek** (`622 080 B → 294 999 B`, **`47.4%`**).
  - `data/solaris_sfx.adp` (**`ADP1`**): **`32` oryginalne SFX Solarisa** (`2,07 MB → 507 KB`, **`25.0%`**).
  - `data/solaris_voice.adp` (**`ADP1`**): **`24` oryginalne głosy Solarisa** (`2,90 MB → 710 KB`, **`25.0%`**).
  - `data/intro_cut.cdl` (**`CDL1`**): `30` klatek `160×90 @ 10 FPS` (`432 000 B → 200 353 B`, **`46.4%`**).
  - `data/models/*.msh` (**`MSH1`**): **`10` nowych oryginalnych modeli 3D Solarisa** (`123 130 B`, `bad_idx = 0`).
- **Wielowarstwowa kompozycja sceny:** Akt III intra łączy 3D (`draw_mesh_v2`), gwiazdy 3D (`mulu.w #640,d0`), `3` wiązki laserowe, `2×` gęstsze cząsteczki, `UMF_WORM` i subtelny `BPLCON1` shake.
- **Kontrola jakości:**
  - `tools/qa_guards.py`: **`7/7` guardów** (w tym `[7]` kotwica `640×480` `MULTISCAN` NON-INTERLACED) — `0` błędów, `0` ostrzeżeń.
  - `tools/code_police.py`: `18` aktywnych plików M68k — `0` błędów krytycznych, `0` ostrzeżeń.
  - Audyt etykiet globalnych: **`195` unikalnych, `0` duplikatów**.

---

## 3. Co zostało usunięte / wycofane i dlaczego

| Co usunięto / wycofano | Powód |
|---|---|
| Ręczne programowanie `BEAMCON0 = $0b88 / $1b88 / $5be0` w `sys_takeover` | W Amiberry dawało `No signal: No VSYNC` lub `Buffer 0 size (680*1)` (czarny ekran). Zastąpione oficjalnym `Devs/Monitors/Multiscan` + `OpenScreenTagList($00039024)`. |
| `C:Wait 1` w `S/startup-sequence` | Goły ROM Kickstart 3.1 nie zawiera komendy `C:Wait` (`returncode 10`). |
| `data/fs2_sfx_pack.adp` (z `sparky_fs2.vp`) | Zastąpione w 100% oryginalnym audio modu **Solaris** (`data/solaris_sfx.adp` i `data/solaris_voice.adp` z `packs/`). |
| Bezpośrednie `move.w #$0400/$0000,$dff180` w `bm_update_sprites` | Powodowało miganie całego tła kosmosu (`COLOR00`) na czerwono/czarno poza Copperlistą. |
| `move.w #$0020,$dff096` w `wait_vbl` | Wyłączało DMA sprite'ów (`SPRTEN`) co klatkę. |
| 16-bitowe `lsl.w #7 / lsl.w #2 / add.w / ext.l` w `aura3d_draw_starfield` | Przepełnienie dla `Y > 51` — gwiazdki zapisywały się przed `chunky_buf` i na górnej belce. Zamienione na 32-bitowe `mulu.w #640,d0`. |
| `shs` + `eor.b #1` na `c2p_hud_now` (`fs2_hud.i`) | `$FF ^ 1 = $FE` i `$00 ^ 1 = $01` (zawsze prawda!). Zamienione na `slo c2p_hud_now`. |
| Brak obsługi pojedynczego bajtu `254` (`0xFE`) w `tools/import_fs2_heads.py` | Wpisanie koloru kluczowego `254` powodowało zielony/niebieski szum na klatkach `f1`/`f2` gadających głów. Naprawione + offset klatki `0` zmieniony z `796` na `797`. |
| `fast_copper`, `comp_fpu`, `comp_optimize`, `ppcpu_cycle_exact`, `gfx_lace`, `gfx_deinterlace` w `.uae` | Przestarzałe/nieznane opcje w Amiberry 8.6.1. |
| `gfx_linemode=none`, `gfx_auto_crop=true`, `cachesize=0`, `chipmem=16/fastmem=0` w `.cfg` na USB | Nadpisane przez launcher THEA1200 — wyłączały deinterlacer, ucinały obraz i wyłączały cache JIT. |
| `bsr.w pt_init` w `aura3d-aga-engine/demo_v1/main.s` | `error 2029` po rozrośnięciu się `engine/` za `32 KB`. Zamienione na `jsr pt_init`. |
| Stary komentarz `31.4 kHz progressive` przy `BPLCON0 = $01008215` | Mylący opis przy dawnym trybie `LACE`; wyczyszczony, a potem wdrożony prawdziwy `MULTISCAN` NON-INTERLACED. |
| Stary `AstralFrontier_Solaris_AGA_PL_THEA1200.zip` w `run_fs2.sh` | Uruchamiał przestarzałą paczkę zamiast świeżego `*_FSUAE.zip` i bez jawnego `--accuracy=-1 --uae_cpu_speed=max`. |

---

## 4. Najważniejsze wnioski (dawniej i teraz)

1. **Nie wolno wierzyć komentarzom w kodzie — liczą się tylko rzeczywiste bity rejestrów i zrzut ekranu.** Dlatego w `tools/qa_guards.py` powstała kotwica `[7]`.
2. **Testowanie na żywo w docelowym emulatorze (Amiberry / THEA1200) jest niezastąpione** — FS-UAE potrafi po cichu wyłączyć JIT na `68020`, a flatpaka `Amiberry` trzeba zamykać przez `flatpak kill com.blitterstudio.amiberry`.
3. **Systemowe sterowniki AmigaOS (`Devs/Monitors/Multiscan`) wygrywają z ręcznym zgadywaniem `HTOTAL/VTOTAL/VBSTOP`.**
4. **Dysk HDF nie jest wąskim gardłem** — `33+ MB` pozwala trzymać pełne, oryginalne zasoby **Solarisa** z `packs/`, skompresowane na PC (`4:1` audio `ADPCM`, `~2:1` głowy/cutscenki `delta + LZ4`) i dekodowane lekko w M68k.
5. **Jeden wspólny `chunky_buf` + `zbuf_3d` daje pełną modułowość** — pozwala dowolnie mieszać 3D, cutscenki, cząsteczki, robaczki `UMF_WORM`, gadające głowy i sprzętowe sprite'y AGA w jednej klatce.
6. **Jasny podział:** *OpenFreeSpace / FSO* = mechaniki silnika, **Solaris** = zawartość gry z `packs/`.
