#!/usr/bin/env python3
import pathlib, re

def generate():
    root = pathlib.Path(__file__).resolve().parent.parent
    wiki = root / "docs" / "wiki"
    wiki.mkdir(parents=True, exist_ok=True)
    nav = "**Wiki:** [Home](Home.md) | [Architektura](Architecture.md) | [Mapa Pamieci](Memory-Map.md) | [AGA & Paula](Hardware-AGA-Paula.md) | [WHDLoad](WHDLoad-HAL.md) | [API](API-Reference.md)\n\n---\n\n"
    skip = {".git", "__pycache__", "releases", "build"}
    cat, tot = {}, 0
    for p in sorted(root.rglob("*")):
        if any(x in skip for x in p.parts) or p.suffix not in (".s", ".i", ".py"): continue
        rel = str(p.relative_to(root))
        it = []
        for idx, l in enumerate(p.read_text(errors="ignore").splitlines(), 1):
            m = re.match(r"^(?:def\s+|class\s+)?([a-zA-Z_][a-zA-Z0-9_]*)\s*(?:\([^)]*\))?:\s*(?:(?:#|;)\s*(.*))?$", l)
            if m and not m.group(1).startswith("."):
                it.append((idx, m.group(1), (m.group(2) or "Procedura modulu").strip()))
        if it: cat[rel] = it; tot += len(it)
    api = [nav, f"# Indeks Funkcji API ({tot})\n\n"]
    for r, it in cat.items():
        api.append(f"## {r} ({len(it)})\n\n| Linia | Funkcja | Opis |\n|---:|---|---|\n" + "".join(f"| [{ln}](code://{r}:{ln}) | **{nm}** | {ds.replace(chr(124), chr(47))} |\n" for ln, nm, ds in it) + "\n")
    (wiki / "API-Reference.md").write_text("".join(api), encoding="utf-8")
    print(f"WIKI OK: {tot} procedur w {wiki}")

if __name__ == "__main__":
    generate()
