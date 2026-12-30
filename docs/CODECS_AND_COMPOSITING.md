# Kodeki, Kompozytor Warstw i Audyt Funkcji — Astral Frontier: Solaris AGA (`v2.1.1+`)

> [README](README.md) | [Changelog](../CHANGELOG.md) | [Roadmap](../ROADMAP.md) | [Wiki](wiki/Home.md) | [Aura3D Engine](https://github.com/malek69/aura3d-aga-engine)

## 1. Streszczenie architektury
Silnik **Aura3D AGA** oraz gra **Astral Frontier: Solaris AGA** działają według modelu **„ciężkie kodowanie na PC, lekkie dekodery na Amidze”**:
- Na PC (`tools/`) mielimy i weryfikujemy roundtripem bit-do-bitu oryginalne zasoby z **`packs/` (`4,2 GB` modu Solaris)** oraz dane kampanii.
- Na Amidze 1200 / THEA1200 (`engine/`) pracują wyłącznie lekkie, **100% JIT-clean** dekodery M68k (zero zmiennych zapisywalnych w `section code`, zero SMC).
- Wszystkie warstwy graficzne rysują do wspólnego **`chunky_buf` (`640×480` 8-bit)** i **`zbuf_3d`**, dzięki czemu możemy dowolnie nakładać w jednej klatce efekty 3D, cutscenki `CDL1`, robaczki `UMF_WORM`, gadające głowy `HDC1` i sprzętowe sprite'y AGA.

## 2. Wielowarstwowy kompozytor klatki (`chunky_buf` + `zbuf_3d`)

| Warstwa | Moduł / funkcja | Rola w klatce |
|---|---|---|
| 0. Tło / Cutscenka | `fs2_sky_cache`, `CDL1` (`a3d_lz4_decode`) | Klonowanie fragmentu mgławicy do okna 3D lub streaming cutscenki `160×90 @ 10 FPS` |
| 1. Gwiazdy 3D | `aura3d_draw_starfield` (`engine/aura3d_mesh.i`) | Pełne 32-bitowe `mulu.w #640,d0` (brak 16-bitowego overflowu dla `Y = 56..415`) |
| 2. Rastrowane 3D | `draw_mesh_v2`, `fs2_sort_ships_f2b` | Modele `MSH1` z dysku + statki kampanii, sortowanie `front-to-back`, Z-bufor |
| 3. Wiązki i cząsteczki | `fs2_draw_pbeam_seg`, `aura3d_update_draw_particles` | Lasery wieżyczek (w Akcie III: 3 wiązki naraz), iskry, wybuchy tarcz |
| 4. Robaczki `UMF_WORM` | `a3d_worm_list_run` (`engine/aura3d_worm.i`) | Pakiety `14 B` (opcode 6): wyładowania plazmy w tunelu skoku i w Akcie III |
| 5. Głowy i HUD | `hud_draw_talking_face`, `solaris_hdc1_decode_frame`, `c2p_hud_split_to_aga` | Portrety `48×48` AGA (`HDC1`), podzielone C2P (`c2p_hud_now` naprawione na `slo`) |
| 6. Sprzęt AGA (`0%` CPU) | `bm_update_sprites`, `bm_cop_bplcon1_ptr` | `SPR0..SPR7` + subtelny `BPLCON1` Copper shake (`$0000/$0011`) |
| 7. Audio `14-bit` Paula | `paula14_mix_frame`, `solaris_adp1_play_clip` | Lockstep `AUD0/AUD3` (L) + `AUD1/AUD2` (P) @ `28 150 Hz`, tłumienie dystansu 3D (`-6/-12/-18 dB`) |

## 3. Formaty pakietów i wyniki kompresji

| Format | Plik wynikowy | Konwerter (PC) | Dekoder (M68k) | Wynik |
|---|---|---|---|---|
| **`HDC1`** | `data/faces_delta.lz4` | `tools/pack_heads_delta_lz4.py` | `solaris_hdc1_decode_frame` | `18` głów × `15` kl. (`270` kl.): `622 080 B → 294 999 B` (**`47.4%`**) |
| **`ADP1`** (SFX) | `data/solaris_sfx.adp` | `tools/pack_solaris_audio.py` | `solaris_adp1_play_clip` | `32` klipy Solarisa (`packs/`): `2,07 MB → 507 KB` (**`25.0%`**, `4:1`) |
| **`ADP1`** (Voice) | `data/solaris_voice.adp` | `tools/pack_solaris_audio.py` | `solaris_adp1_play_clip` | `24` klipy Solarisa (`packs/`): `2,90 MB → 710 KB` (**`25.0%`**, `4:1`) |
| **`CDL1`** | `data/intro_cut.cdl` | `tools/pack_cutscene_delta_lz4.py` | `a3d_lz4_decode` + `a3d_lz4_xor_apply` | `30` kl. `160×90 @ 10 FPS`: `432 000 B → 200 353 B` (**`46.4%`**) |
| **`MSH1`** | `data/models/*.msh` | `tools/export_solaris_msh_pack.py` | `draw_mesh_v2` | `10` nowych modeli Solarisa (`123 130 B`, `bad_idx = 0`) |

## 4. Tryb graficzny **`640×480` AGA `MULTISCAN:Productivity` NON-INTERLACED**
- Sterowniki `Devs/Monitors/Multiscan`, `Multiscan.info` i `VGAOnly` dołączone do HDF (`33 MB`, dynamicznie skalowany w `tools/build_fs2.py`).
- `OpenScreenTagList($00039024)` (`SA_Depth=8`, `SA_Quiet=1`, `SA_Exclusive=1`), paleta 24-bit przez `LoadRGB32`, synchronizacja `WaitTOF()`, zero `LACE`.
- Kotwica **`[7] GUARD KOTWICY TRYBU GRAFICZNEGO`** w `tools/qa_guards.py` pilnuje wszystkich 7 guardów (`0` błędów, `0` ostrzeżeń).

## 5. Audyt funkcji i nazw (2026-12-30)
- Przeskanowano `engine/aura3d_*.i`, `engine/solaris_*.i`, `engine/paula_*.i`:
  - **195 unikalnych etykiet globalnych**, **`0` duplikatów**.
- **`tools/code_police.py`:** `18` aktywnych plików M68k, **`0` błędów krytycznych, `0` ostrzeżeń**.
- **`tools/qa_guards.py`:** **`7/7` guardów**, `0` błędów, `0` ostrzeżeń.
- **`tools/solaris_pipeline.py`:** `29/29` misji `SLRM`, `3/3` siatki dyskowe `MSH1`, `3/3` portrety `48×48` AGA — OK.

## 6. Literatura i źródła techniczne
1. *Amiga Hardware Reference Manual (3rd Edition)* — rejestry AGA (`BPLCON0–4`, `FMODE`, `BEAMCON0`, `SPR0..7`, `AUD0..3`).
2. *AmigaOS 3.1 ROM Kernel Reference Manual: Libraries* — `OpenScreenTagList`, `LoadRGB32`, `WaitTOF`, `SA_DisplayID` (`$00039024` `MULTISCAN:Productivity`).
3. Linux kernel `drivers/video/fbdev/amifb.c` — makra i timingi `multiscan` / `dblscan` AGA.
4. *FreeSpace 2 Open* / *Solaris* (`packs/`) — specyfikacje `.fs2`, `.pof`, `.ani` (ver 2 delta-RLE `skip 0xFE`).
5. Specyfikacja **LZ4 Block Format** (Yann Collet) oraz **IMA ADPCM** (DVI 4-bit).
