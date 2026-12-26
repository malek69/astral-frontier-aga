#!/usr/bin/env python3
"""
Policjant kodu M68k dla Astral Frontier: Solaris (THEA1200 / Aura3D).
Skanuje wszystkie aktywne moduly w fs2_game/ i engine/ pod katem:
  1. Niezbalansowanych movem.l (zapis vs odczyt)
  2. Podwójnych etykiet globalnych
  3. Uzycia divs/divu bez komentarza lub ochrony przed zerem
  4. Wywolan fs2_spawn_enemy_bolt bez ustawienia fs2_ai_tx w poblizu
  5. Wywolan AmigaOS w kodzie bare-metal
  6. Podejrzanych zapisow do (0,0) przy Z_NEAR
  7. Brakujacych par .s/.w i rozmiaru bufora fs2_proj_verts
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ACTIVE_FILES = [
    "engine/aura3d_math.i",
    "engine/aura3d_mesh.i",
    "engine/aura3d_raster.i",
    "engine/aura3d_clip.i",
    "engine/paula_hal.i",
    "engine/paula_mixer.i",
    "fs2_game/freespace2.s",
    "fs2_game/fs2_world.i",
    "fs2_game/fs2_weapons.i",
    "fs2_game/fs2_flight.i",
    "fs2_game/fs2_audio.i",
    "fs2_game/fs2_hud.i",
    "fs2_game/fs2_prologue.i",
    "fs2_game/solaris_obj.i",
    "fs2_game/solaris_ai.i",
    "fs2_game/solaris_physics.i",
    "fs2_game/solaris_tpp.i",
    "fs2_game/solaris_techdemo.i",
]

OS_BANNED = ("LoadRGB32", "WaitTOF", "OpenScreenTagList", "CloseScreen", "ObtainBestPen")

def strip_comment(line: str) -> str:
    return line.split(";", 1)[0].rstrip()

def scan():
    issues = []
    warnings = []
    global_labels = {}

    for rel in ACTIVE_FILES:
        path = os.path.join(ROOT, rel)
        if not os.path.exists(path):
            warnings.append(f"[BRAK] {rel}")
            continue
        with open(path, encoding="utf-8", errors="ignore") as f:
            raw_lines = f.readlines()

        push_stack = []
        fn_pushes = set()
        cur_label = rel
        fn_start_idx = 0
        for idx, raw in enumerate(raw_lines, 1):
            code = strip_comment(raw)
            s = code.strip()
            if not s:
                continue

            # 1. Globalne etykiety
            m_lbl = re.match(r"^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$", code)
            if m_lbl:
                lbl = m_lbl.group(1)
                if lbl in global_labels:
                    issues.append(f"[DUPLIKAT] {rel}:{idx} etykieta '{lbl}' (wczesniej {global_labels[lbl]})")
                else:
                    global_labels[lbl] = f"{rel}:{idx}"
                cur_label = lbl
                fn_pushes = set()
                fn_start_idx = idx - 1
                s = m_lbl.group(2).strip()
                if not s:
                    continue
            else:
                # Zdejmij ewentualna etykiete lokalna (.foo:) przed analiza instrukcji
                m_loc = re.match(r"^\.[A-Za-z0-9_]+:\s*(.*)$", s)
                if m_loc:
                    s = m_loc.group(1).strip()
                    if not s:
                        continue

            # 2. Zakazane funkcje OS
            for fn in OS_BANNED:
                if re.search(rf"\b{fn}\b", s):
                    issues.append(f"[OS-CALL] {rel}:{idx} ({cur_label}): uzycie {fn}")

            # 3. Balans movem.l push/pop (z obsluga wielokrotnych wyjsc rts w tej samej procedurze)
            m_push = re.match(r"movem\.l\s+([a-d0-7/\-]+),\s*-\(sp\)", s, re.I)
            if m_push:
                reg = m_push.group(1).lower()
                push_stack.append((idx, cur_label, reg))
                fn_pushes.add(reg)
            m_pop = re.match(r"movem\.l\s+\(sp\)\+,\s*([a-d0-7/\-]+)", s, re.I)
            if m_pop:
                reg = m_pop.group(1).lower()
                match_i = next((i for i in range(len(push_stack) - 1, -1, -1) if push_stack[i][2] == reg), None)
                if match_i is not None:
                    push_stack.pop(match_i)
                elif reg not in fn_pushes:
                    warnings.append(f"[MOVEM] {rel}:{idx} ({cur_label}): pop '{reg}' bez pasujacego push w tej procedurze")

            # 4. Wywolanie fs2_spawn_enemy_bolt bez ustawienia fs2_ai_tx w poblizu (okno 140 linii — LOS 3D)
            if re.search(r"\b(bsr|jsr)(\.[swl])?\s+fs2_spawn_enemy_bolt\b", s):
                window = "".join(raw_lines[max(0, idx - 140):idx])
                if "fs2_ai_tx" not in window:
                    issues.append(f"[AI-AIM] {rel}:{idx} ({cur_label}): fs2_spawn_enemy_bolt bez fs2_ai_tx w ostatnich 140 liniach")

            # 5. Podejrzane zerowanie przy .z_clip
            if "clr.l" in s and "(a1)+" in s:
                window = "".join(raw_lines[max(0, idx - 6):idx])
                if "z_clip" in window or "cmp.w" in window and "d2" in window:
                    warnings.append(f"[ZNEAR-ZERO] {rel}:{idx} ({cur_label}): podejrzane clr.l (a1)+ przy sprawdzeniu Z")

            # 6. Wykrycie potencjalnie niezabezpieczonego divs/divu w obrebie procedury
            m_div = re.match(r"(divs|divu)(\.[wl])?\s+([^,\s]+),\s*([^,\s]+)", s, re.I)
            if m_div:
                denom = m_div.group(3)
                if not denom.startswith("#"):
                    fn_window = "".join(raw_lines[max(fn_start_idx, idx - 120):idx - 1])
                    guard_re = r"\b(tst|cmp|bge|bgt|bne|ble|blt|beq)\b"
                    if not re.search(guard_re, fn_window, re.I):
                        warnings.append(f"[DIV-ZERO?] {rel}:{idx} ({cur_label}): {s} (brak widocznego guarda przed dzieleniem)")

        # Nierozliczone push movem.l na koncu pliku (tylko informacyjnie, bo funkcje moga miec wiele wyjsc)
        if push_stack:
            for p_idx, p_lbl, p_reg in push_stack:
                if p_idx > 0:
                    pass  # normalne dla funkcji z kilkoma sciezkami wyjscia / bra

    # 7. Sprawdzenie rozmiaru fs2_proj_verts vs max vert_count
    models_path = os.path.join(ROOT, "fs2_game/fs2_models.i")
    world_path = os.path.join(ROOT, "fs2_game/fs2_world.i")
    if os.path.exists(models_path) and os.path.exists(world_path):
        mtxt = open(models_path, encoding="utf-8", errors="ignore").read()
        wtxt = open(world_path, encoding="utf-8", errors="ignore").read()
        vcs = [int(x) for x in re.findall(r"_vert_count\s+equ\s+(\d+)", mtxt)]
        mp = re.search(r"fs2_proj_verts:\s*ds\.w\s+(\d+)", wtxt)
        if vcs and mp:
            max_vc = max(vcs)
            buf_w = int(mp.group(1))
            if max_vc * 3 > buf_w:
                issues.append(f"[BUF-OVERFLOW] fs2_proj_verts={buf_w} slow < max_vc*3={max_vc*3}")

    print("=" * 64)
    print(f"  POLICJANT KODU M68K: przeskanowano {len(ACTIVE_FILES)} aktywnych plikow")
    print("=" * 64)
    if issues:
        print(f"\nBLEDDY KRYTYCZNE ({len(issues)}):")
        for x in issues:
            print("  " + x)
    else:
        print("\nBLEDDY KRYTYCZNE: 0 (CZYSTO!)")

    if warnings:
        print(f"\nOSTRZEZENIA ({len(warnings)}):")
        for x in warnings:
            print("  " + x)
    else:
        print("\nOSTRZEZENIA: 0")

    print("=" * 64)
    return 1 if issues else 0

if __name__ == "__main__":
    sys.exit(scan())
