# Budżet Wydajności, Zasobów i Zależności (`v2.0.9`)

> Dokumentacja oparta na **rzeczywistych pomiarach na fizycznym THEA1200 (`640×480`, 256 kolorów AGA, `50 Hz` PAL)** oraz na aktualnym kodzie `engine/aura3d_*.i`, `fs2_game/fs2_world.i` i `fs2_game/solaris_techdemo.i`.

---

## 1. Zmierzone wyniki (punkty odniesienia)

| Scenariusz | Czas klatki | FPS (THEA1200) | Uwagi |
| :--- | ---: | ---: | :--- |
| **Samo tło** (`fs2_sky_cache` + Z-clear + HUD + C2P) | **`20,4 ms`** | **`49 FPS`** | Twardy sufit `50 Hz` PAL |
| Tło + 2 lasery (przed usunięciem `divs.l` w `a63c8ce`) | `40,0 ms` | `25 FPS` | Same lasery brały wtedy `~19,6 ms` |
| Tło + 1 czerwony myśliwiec (przed `LODM`/`aura3d_math.i`) | `66,7 ms` | `15 FPS` | 1 statek brał wtedy `~46,3 ms` |
| Tło + statek gracza w TPP (przed optymalizacjami) | `100,0 ms` | `10 FPS` | Sam model `LOD0` brał wtedy `~79,6 ms` |
| **`Aura3D Battle Cinematic` (`v2.0.9-battle`)** | **`~58,8 ms`** | **śr. `17 FPS`** | Chwilowe `10 FPS`; **`50 FPS` w Amiberry** |
| **`Astral Frontier` Techdemo (`v2.0.9`)** | **`~83,3 ms`** | **śr. `12 FPS`** | `16` czerwony / `10` niebieski / `08` start |
| `Aura3D Battle Cinematic` w `FS-UAE` (`68040 JIT`) | `~83–100 ms` | `10–12 FPS` | Stary `v2.0.8`: `08–10 FPS` |

---

## 2. Budżet jednej klatki — co ile procent zjada

> Czasy całkowite (`20,4 ms`, `40 ms`, `66,7 ms`, `100 ms`, `58,8 ms`, `83,3 ms`) są **zmierzone na THEA1200**. Rozbicie *wewnątrz* bazy i *wewnątrz* potoku 3D jest **szacunkiem** wynikającym z różnic między pomiarami i liczby instrukcji w kodzie.

| Kolejność | Moduł / etap | Co robi | Typowy udział (klatka `~83–100 ms`) | Od czego zależy |
| :---: | :--- | :--- | ---: | :--- |
| **1.** | `solaris_ai_step`, `solaris_physics_step`, `paula14` | AI (`1×`/klatkę), fizyka (max `2` podkroki), miksowanie SFX | **~2%** (`1–3 ms`) | Liczba żywych statków (`<= 14`), `fs2_dt` |
| **2.** | `fs2_render_space_skybox` (`fs2_sky_cache`) | Kopia `640×384` `12-reg movem.l` (lub przeliczenie przy obrocie `>= 2`) | **~5%** (`4–6 ms`) | Szybkość obrotu kamery (`cam_yaw`, `cam_pitch`) |
| **3.** | `clear_zbuffer_hud` / `clear_zbuf_win` | Czyszczenie `zbuf_3d` tylko w oknie 3D (`384` linii) | **~5%** (`4–6 ms`) | Stała (`-20%` względem `480` linii) |
| **4.** | **Potok 3D (`aura3d_math.i` + `mesh.i` + `raster.i`)** | Transformacja wierzchołków, testy, edge-scan, Z-test, tekstura UV / `2×2` | **~70–80%** (`55–80 ms`) | Liczba trójkątów, `LOD`, pokrycie ekranu, overdraw |
| **5.** | Wiązki laserów i cząsteczki (`aura3d_beams.i`, `fs2_weapons.i`) | Rysowanie wiązek 3D / podwójnego lasera gracza (`128` kroków, bez `divs.l`) | **~3–5%** (`2–5 ms`) | Liczba aktywnych strzałów na klatkę |
| **6.** | HUD 2D (`fs2_hud.i`) | Ramki, celownik, ikona 2D `48×32`, napisy | **~2–3%** (`2–3 ms`) | Stała (brak mini-renderu 3D!) |
| **7.** | `c2p_hud_split_to_aga` / `c2p_win_384_to_aga` | Konwersja chunky → 8 bitplanów AGA (`384` linii + brudny HUD) | **~7–9%** (`6–9 ms`) | Stała (`-20%` względem pełnego `640×480`) |

### Rozbicie samego bloku 3D (~70–80% klatki)

| Etap w potoku 3D | Szac. udział w 3D | Co robi i co kosztuje |
| :--- | ---: | :--- |
| `transform_and_project_verts` (`aura3d_math.i`) | **~15–25%** | Macierz obiektu (`27` mnożeń raz na statek) + pętla per-vertex (`a4/a5/a6` bez stosu, wczesny `Z_NEAR`, `recip_table_32` bez `divs.w`). |
| `draw_mesh_v2` (`aura3d_mesh.i`) | **~20–30%** | Pętla per-triangle: `Z-near`, `unsigned guard-band [-64..703]×[-64..447]`, `guard (0,0)`, pole 2D (`muls.w`), `base_shade` + odległość `4200/6500` (zero `6× muls.w` oświetlenia). |
| `scan_uvz_edge` (`aura3d_raster.i`) | **~10–15%** | Interpolacja krawędzi `dx/dy`, `dz/dy`, `du/dy`, `dv/dy` dla widocznych trójkątów. |
| Fillrate `.px_lp` / `.s2_px_lp` (`aura3d_raster.i`) | **~35–45%** | Z-test + odczyt tekstury `128×128` + `shade_lut_v2` + zapis pikseli (dla `sz0 >= 12000` bloki **`2×2`** = `2×` mniej linii i `2×` mniej Z-testów na wiersz). |

---

## 3. Co od czego zależy (łańcuch krytyczny)

```mermaid
flowchart LR
    A["Liczba statkow i LOD\n(LOD0 / LODM / LOD1)"] --> B["Liczba wierzcholkow\n(transform_and_project_verts)"]
    A --> C["Liczba trojkatow\n(draw_mesh_v2, dwustronny Z-Buffer)"]
    B --> C
    C --> D["Powierzchnia na ekranie + overdraw\n(scan_uvz_edge + .px_lp / 2x2)"]
    E["Obrot kamery\n(prog >= 2 -> fs2_sky_cache)"] --> F["Baza 2D + Z-clear + C2P\n(~20 ms = sufit 49 FPS)"]
    D --> G["Calkowity czas klatki\n(FPS = 1000 / ms)"]
    F --> G
```

- **Chcesz wyższy FPS na dużych okrętach (`fenris`, `capital`, `deimos`)?** Najbardziej działa: niższy próg **`LODM → LOD1` (`5000`)** i mniejsze pokrycie ekranu (odległość kamery).
- **Chcesz płynniejszą walkę myśliwców?** Najbardziej działa: **`LOD0` tylko z bliska (`<= 2200`)**, **`LODM`** (`330–494` tris) na średnim dystansie i **bloki `2×2`** od `sz0 >= 12000`.
- **Chcesz płynniejsze tło?** Zmniejszenie progu `fs2_sky_cache` (`#4 → #2`) poprawia płynność obrotu kosztem częstszego przeliczania mgławicy przy szybkim skręcie.
- **Przerwanie `50 Hz VBL` (`hw_vbl_cnt`, `pt_music`):** jest niezależne od FPS — wymaga bezpiecznika **`pt_ready`**, żeby nie uruchomić odtwarzacza przed zakończeniem `pt_init`.

---

## 4. Budżet pamięci (z buildów `vasm`)

| Sekcja / bufor | Astral Frontier (`PL`) | Aura3D Battle | Przeznaczenie |
| :--- | ---: | ---: | :--- |
| `code` | `~77 KB` | `~36 KB` | Kod maszynowy M68k |
| `fs2_meshes` | `~353 KB` | `~343 KB` | Siatki 3D (6 statków × `LOD0`/`LODM`/`LOD1`) |
| `fastram_zbuf` (`zbuf_3d`) | `~654 KB` | `~654 KB` | 16-bitowy Z-Buffer `640×480` |
| `chip_spr` | `~615 KB` | `~615 KB` | Bitplany / sprite'y AGA w ChipRAM |
| `chip_mod` | `~153 KB` | `~201 KB` | Muzyka ProTracker `.MOD` w ChipRAM |
| `fs2_sky_cache` | `~246 KB` | — | Cache mgławicy `640×384` w FastRAM |
| `chunky_buf` | `~307 KB` | `~307 KB` | Bufor chunky `640×480` |
| `v2_edge_buf` | `~19 KB` | `~19 KB` | Bufory krawędzi rasteryzatora (`480×40` B) |
| `fs2_proj_verts` / `v2_proj_buf` | `16 KB` (`2730` w.) | `12 KB` (`2048` w.) | Zrzutowane wierzchołki bieżącego obiektu |

---

## 5. Twarde ograniczenia i zasady (czego nie łamać)

1. **Brak jednostronnego backface cullingu** — siatki są *non-manifold* (`30–335` krawędzi współdzielonych przez `> 2` trójkąty); dwustronny Z-Buffer zostaje celowo.
2. **Nie wracać do `fs2_mara_lod1`** (`94` tr., `37%` otwartych krawędzi = „prostokąt z dziurą”) — zamiast tego używamy `fs2_mara_lodm` (`330` tr.).
3. **Zachować `lea v2_tri_pkt,a4`** przed `jsr draw_uv_z_tri` — brak tej linii daje czarny ekran.
4. **Zachować `pt_ready` oraz bezpieczne `tst.w v2_uv_anim_u/v`** — eliminują wyścig `AddIntServer` ↔ `pt_init` i problem pod `JIT=8192`.
5. **`.flat_span_y` pozostaje wyłączona** (`a3d_flat_dist = 32767`) do czasu osobnego testu stabilności.
6. **Brak wycieków RAM-u** — w pętli głównej nie ma `AllocMem`; trudne wyjście do karuzeli po crashu wynika z przejęcia sprzętu przez `sys_takeover` przed `sys_restore`.
