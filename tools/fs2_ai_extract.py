#!/usr/bin/env python3
"""
Uniwersalny ekstraktor tabel AI (ai.tbl, ai_profiles.tbl, *-aic.tbm) dla silnika OpenSpace AGA.
Parsuje parametry dowolnego moda FreeSpace 2 Open i przelicza je na stale silnika 68000.
"""
import os, re

def parse_ai_tables(packs_root, skill_idx=2):
    cfg = {
        "accuracy": 0.35,
        "evasion": 50.0,
        "courage": 10.0,
        "patience": 50.0,
        "friendly_fire_scale": 1.0,
        "hostile_fire_scale": 1.0,
        "circle_strafe": 15.0,
        "sidethrust": 10.0,
        "missile_chance": 6.0,
    }
    key_map = {
        "$accuracy:": "accuracy",
        "$evasion:": "evasion",
        "$courage:": "courage",
        "$patience:": "patience",
        "$friendly ai fire delay scale:": "friendly_fire_scale",
        "$hostile ai fire delay scale:": "hostile_fire_scale",
        "$circle strafe percent:": "circle_strafe",
        "$random sidethrust percent:": "sidethrust",
        "$chance ai has to fire missiles at player:": "missile_chance",
    }

    for r, _, fs in os.walk(packs_root):
        for fn in sorted(fs):
            lo = fn.lower()
            if not (lo.endswith(".tbl") or lo.endswith(".tbm")):
                continue
            if "ai" not in lo:
                continue
            txt = open(os.path.join(r, fn), encoding="latin1", errors="ignore").read()
            for raw_line in txt.splitlines():
                line = raw_line.split(";")[0].strip()
                if not line.startswith("$"):
                    continue
                low = line.lower()
                for prefix, dst_key in key_map.items():
                    if low.startswith(prefix):
                        vals_str = line[len(prefix):].strip()
                        nums = [float(x) for x in re.findall(r"[-+]?\d*\.?\d+", vals_str)]
                        if nums:
                            cfg[dst_key] = nums[min(skill_idx, len(nums) - 1)]

    # Przelicz wartosci z moda na stale silnika 68k
    spread = max(6, min(48, int((1.0 - cfg["accuracy"]) * 28.0)))
    evade_dist = max(450, min(950, int(450 + cfg["evasion"] * 4.5)))
    # Maski czestotliwosci strzalu (potegi 2 minus 1: 31, 63, 127)
    f_mask = 31 if cfg["friendly_fire_scale"] <= 0.8 else (63 if cfg["friendly_fire_scale"] <= 1.5 else 127)
    h_mask = 31 if cfg["hostile_fire_scale"] <= 0.8 else (63 if cfg["hostile_fire_scale"] <= 1.5 else 127)
    strafe_amp = max(4, min(28, int((cfg["circle_strafe"] + cfg["sidethrust"]) * 0.55)))

    inc = [
        "; --- AI PARAMETERS EXTRACTED FROM MOD TABLES (tools/fs2_ai_extract.py) ---",
        f"TBL_AI_ACCURACY_SPREAD  equ {spread}",
        f"TBL_AI_EVASION_DIST     equ {evade_dist}",
        f"TBL_AI_FRIENDLY_MASK    equ {f_mask}",
        f"TBL_AI_HOSTILE_MASK     equ {h_mask}",
        f"TBL_AI_STRAFE_AMP       equ {strafe_amp}",
        f"TBL_AI_MISSILE_CHANCE   equ {int(cfg['missile_chance'])}",
    ]
    return "\n".join(inc) + "\n", cfg

if __name__ == "__main__":
    base = os.path.expanduser("~/freespace2-thea1200")
    inc_txt, raw_cfg = parse_ai_tables(os.path.join(base, "packs"))
    print("Wyekstrahowane parametry AI z moda:", raw_cfg)
    print(inc_txt)
    tbl_p = os.path.join(base, "fs2_game/fs2_tables.i")
    t_old = open(tbl_p, encoding="utf-8").read()
    marker = "; --- AI PARAMETERS EXTRACTED"
    if marker in t_old:
        t_old = t_old[:t_old.find(marker)]
    open(tbl_p, "w", encoding="utf-8").write(t_old.rstrip() + "\n\n" + inc_txt)
    print("[OK] Zapisano stale AI do fs2_game/fs2_tables.i!")
