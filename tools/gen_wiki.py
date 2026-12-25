#!/usr/bin/env python3
import pathlib, re

MOD_DESC = {
    "fs2_game/freespace2.s": "Główny punkt wejścia gry, sekwencja startowa i pętla główna (mainloop)",
    "fs2_game/fs2_boot.i": "Wczytywanie z dysku zapisu gry, ekranów prologu, misji (.pak) i siatek (.msh)",
    "fs2_game/fs2_prologue.i": "Intro 3D z przelotem nad krążownikiem FNS Artemis oraz plansze fabularne VN",
    "fs2_game/fs2_intro.i": "Animacja wektorowa 3D statków w intro oraz efekt skoku nadprzestrzennego",
    "fs2_game/fs2_title.i": "Ekran tytułowy gry z polem gwiazd i obsługą rozpoczęcia misji",
    "fs2_game/fs2_hud.i": "Kokpit myśliwca: celownik, radar 3D, wskaźniki tarcz, kadłuba i energii",
    "fs2_game/fs2_world.i": "Obiekty w przestrzeni 3D, AI eskadry, fizyka lotu 6DoF i kolizje",
    "fs2_game/fs2_weapons.i": "Obsługa dział Subach HL oraz rakiet samonaprowadzających MX-50",
    "fs2_game/fs2_audio.i": "Wywołania muzyki i efektów dźwiękowych (lasery, eksplozje, komunikaty)",
    "fs2_game/fs2_ptplayer.i": "Pomocniczy odtwarzacz modułów ProTracker dla przerywników",
    "engine/gfx_engine.i": "Bare-metal HAL AGA 640x480 @ 31.4 kHz Non-Interlace (bm_copper, 256 kol. BPLCON3, VPOSR VBL)",
    "engine/c2p_chunky.i": "32-bitowy C2P M68020 (32 piksele -> 8x move.l do bitplanow AGA)",
    "engine/fast_clear.i": "14-rejestrowe czyszczenie buforow chunky_buf i zbuf_3d (56 B/instr movem.l)",
    "engine/aura3d_raster.i": "Superskalarny rasteryzer skanlinii UV + 16-bit Z-Buffer (pre-shifted 68020)",
    "engine/vector_engine_unified.i": "Zunifikowany silnik 3D: transformacje macierzowe, rzutowanie, kokpit i siatki",
    "engine/paula14_dsp.i": "Modularny podsystem audio Paula 28 kHz (HAL + mikser)",
    "engine/math3d.i": "Matematyka 3D stałoprzecinkowa: sinusy, macierze i rzutowanie",
    "engine/rasterizer.i": "Rasteryzator trójkątów 3D z buforem Z-Buffer i teksturowaniem UV",
    "engine/paula_hal.i": "Warstwa sprzętowa HAL układu audio Paula (DMA Chip RAM, 32 KB półbufor)",
    "engine/paula_mixer.i": "Mikser 28 150 Hz łączący muzykę signed 8-bit PCM i efekty SFX/Betty",
    "engine/input_ctrl.i": "Odczyt klawiatury, myszy i joysticka (Port 1 / Port 2)",
    "engine/thea1200_hw.i": "Obsługa peryferiów i kursora myszy dla THEA1200",
    "engine/cinematic_fx.i": "Czcionki ekranowe 5x5 / 5x7, ramki dialogowe VN i przejścia",
    "tools/build_fs2.py": "Skrypt budujący binarkę M68k oraz paczki .hdf, .zip i .lha (PL/EN)",
    "tools/gen_wiki.py": "Generator dokumentacji Wiki w docs/wiki/ dla GitHuba i IDE",
    "tools/code_cop.py": "Audytor jakości kodu asemblera (wyrównanie adresów i sekcji)",
}

HINTS = [
    ("fs2_load_", "Wczytuje zasób gry z dysku"),
    ("fs2_draw_", "Renderuje element HUD lub sceny 2D/3D"),
    ("fs2_render_", "Renderuje warstwę graficzną 3D w buforze chunky"),
    ("fs2_update_", "Aktualizuje logikę, fizykę lub AI w bieżącej klatce"),
    ("fs2_init_", "Inicjalizuje podsystem gry"),
    ("fs2_play_", "Odtwarza efekt dźwiękowy lub komunikat"),
    ("fs2_check_", "Sprawdza warunki zwycięstwa lub porażki"),
    ("paula14_", "Procedura 14-bitowego podsystemu audio Paula"),
    ("p14_", "Wewnętrzna procedura buforowania audio 14-bit"),
    ("vec_", "Procedura wektorowa 3D lub efektów kosmicznych"),
    ("cine_", "Procedura scenek i paneli dialogowych VN"),
    ("c2p_", "Konwersja obrazu z Chunky na 8 bitplanów AGA"),
    ("whd_", "Emulacja funkcji systemowych dla WHDLoad"),
    ("thea1200_", "Obsługa sprzętu i wejść THEA1200"),
    ("pt_", "Procedura odtwarzacza ProTracker"),
]

def desc_of(name, comment, path):
    if comment: return comment
    for p, d in HINTS:
        if name.startswith(p): return f"{d} (`{name}`)"
    return f"Funkcja narzędziowa `{pathlib.Path(path).name}`" if path.endswith(".py") else f"Podprocedura modułu `{pathlib.Path(path).name}`"

def generate():
    root = pathlib.Path(__file__).resolve().parent.parent
    wiki = root / "docs" / "wiki"
    wiki.mkdir(parents=True, exist_ok=True)
    nav = "**Nawigacja:** [Strona Główna](Home.md) | [Architektura](Architecture.md) | [Mapa Pamięci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [Dystrybucja .HDF](Distribution-HDF.md) | [Moduły](Modules.md) | [API](API-Reference.md)\n\n---\n\n"
    skip = {".git", "__pycache__", "releases", "build", "demo_v1", "archive"}
    cat, mods, tot = {}, [], 0
    for p in sorted(root.rglob("*")):
        if any(x in skip for x in p.parts) or p.suffix not in (".s", ".i", ".py"): continue
        rel = str(p.relative_to(root))
        lines = p.read_text(encoding="utf-8", errors="ignore").splitlines()
        mods.append((rel, len(lines), MOD_DESC.get(rel, "Moduł pomocniczy lub narzędzie konwersji danych")))
        it = []
        for idx, l in enumerate(lines, 1):
            m = re.match(r"^(?:def\s+|class\s+)?([a-zA-Z_][a-zA-Z0-9_]*)\s*(?:\([^)]*\))?:\s*(?:(?:#|;)\s*(.*))?$", l)
            if m and not m.group(1).startswith("."):
                it.append((idx, m.group(1), desc_of(m.group(1), (m.group(2) or "").strip(), rel)))
        if it: cat[rel] = it; tot += len(it)
    (wiki / "Modules.md").write_text(nav + f"# Przegląd Modułów Kodu ({len(mods)})\n\n| Plik | Linie | Rola w projekcie |\n|---|---:|---|\n" + "".join(f"| `{r}` | {ln} | {d} |\n" for r, ln, d in mods), encoding="utf-8")
    api = [nav, f"# Indeks Procedur API ({tot})\n\n"]
    for r, it in cat.items():
        api.append(f"## `{r}` ({len(it)})\n\n| Linia | Procedura | Opis działania |\n|---:|---|---|\n" + "".join(f"| {ln} | **{nm}** | {ds.replace('|', '/')} |\n" for ln, nm, ds in it) + "\n")
    (wiki / "API-Reference.md").write_text("".join(api), encoding="utf-8")
    print(f"WIKI OK: {len(mods)} modulow, {tot} procedur w {wiki}")

if __name__ == "__main__":
    generate()
