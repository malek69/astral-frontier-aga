#!/usr/bin/env python3
"""Kompleksowe guardy Astral Frontier: Solaris AGA (THEA1200 640x480 PAL).

Sprawdza 4 obszary jednym uruchomieniem:
  1. [LOAD]       - incbin, pakiety SLRM, modele MSH1/SL3D i rozmiary buforow, portrety 48x48
  2. [DISPLAY]    - spojnosc widescreen 16:9 (Y=56..415, belka 64 px), SPR0..SPR6, Dirty-Check
  3. [AUDIO]      - wszystkie wywolania fs2_play_*/fs2_audio_* i pliki audio incbin
  4. [FLOW/STORY] - przejscia gry, narrator se_stage_timer, ochrona poligonu, M0..M9 i sloty fal
"""
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def read(rel):
    p = os.path.join(ROOT, rel)
    with open(p, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def guard_load():
    errs = 0
    warns = 0
    print("=== [1] GUARD WCZYTYWANIA ===")

    # 1a. Sprawdz incbin w fs2_game/ i engine/
    inc_checked = 0
    inc_missing = []
    for folder in ("fs2_game", "engine"):
        dpath = os.path.join(ROOT, folder)
        if not os.path.isdir(dpath):
            continue
        for root_dir, _, files in os.walk(dpath):
            for fn in files:
                if not fn.endswith((".s", ".i", ".asm")):
                    continue
                fp = os.path.join(root_dir, fn)
                with open(fp, "r", encoding="utf-8", errors="ignore") as f:
                    for lineno, line in enumerate(f, 1):
                        s = line.split(";", 1)[0]
                        m = re.search(r'\bincbin\s+"([^"]+)"', s, re.I)
                        if not m:
                            continue
                        target = m.group(1)
                        inc_checked += 1
                        c1 = os.path.join(root_dir, target)
                        c2 = os.path.join(ROOT, target)
                        found = c1 if os.path.exists(c1) else (c2 if os.path.exists(c2) else None)
                        if not found or os.path.getsize(found) == 0:
                            inc_missing.append(f"{os.path.relpath(fp, ROOT)}:{lineno} -> {target}")
    if inc_missing:
        errs += len(inc_missing)
        for item in inc_missing:
            print(f"  [BAD] brak/pusty incbin: {item}")
    else:
        print(f"  [OK] incbin: {inc_checked}/{inc_checked} plikow istnieje i nie jest pustych")

    # 1b. Pakiety misji data/m00..m28.pak
    slrm_ok = 0
    for i in range(29):
        p = os.path.join(ROOT, "data", f"m{i:02d}.pak")
        if os.path.exists(p) and os.path.getsize(p) == 1024 and open(p, "rb").read(4) == b"SLRM":
            slrm_ok += 1
        else:
            print(f"  [BAD] data/m{i:02d}.pak")
            errs += 1
    print(f"  [OK] SLRM misje: {slrm_ok}/29" if slrm_ok == 29 else f"  [BAD] SLRM: {slrm_ok}/29")

    # 1c. Rozmiary modeli dyskowych wzgledem buforow w fs2_assets.i
    assets = read("fs2_game/fs2_assets.i")
    for label, rel, magic, bufsym in (
        ("shp_6", "data/shp_6.msh", b"MSH1", "fs2_disk_msh6_buf"),
        ("shp_7", "data/shp_7.msh", b"MSH1", "fs2_disk_msh7_buf"),
        ("intro_station", "data/intro_station.msh", b"MSH1", "fs2_disk_msh8_buf"),
    ):
        p = os.path.join(ROOT, rel)
        if not os.path.exists(p):
            print(f"  [BAD] brak {rel}")
            errs += 1
            continue
        raw = open(p, "rb").read()
        if raw[:4] != magic:
            print(f"  [BAD] {rel}: magic={raw[:4]!r}")
            errs += 1
            continue
        nv, nt = struct.unpack(">HH", raw[4:8])
        m = re.search(rf"{bufsym}:\s*ds\.b\s+(\d+)", assets)
        if m:
            bsz = int(m.group(1))
            if len(raw) > bsz:
                print(f"  [BAD] {rel} ({len(raw)} B) > bufor {bufsym} ({bsz} B)!")
                errs += 1
            else:
                print(f"  [OK] {label}: {nv}w/{nt}t, {len(raw)} B <= {bufsym} ({bsz} B)")
        else:
            print(f"  [WARN] nie znaleziono bufora {bufsym} w fs2_assets.i")
            warns += 1

    # 1d. Portrety face_*.raw 48x48 i zgodnosc data/ vs fs2_game/data/
    faces_ok = 0
    for fn in ("face_alpha.raw", "face_artemis.raw", "face_betty.raw"):
        p1 = os.path.join(ROOT, "data", fn)
        p2 = os.path.join(ROOT, "fs2_game", "data", fn)
        if os.path.exists(p1) and os.path.exists(p2) and os.path.getsize(p1) == 2304 and open(p1, "rb").read() == open(p2, "rb").read():
            faces_ok += 1
        else:
            print(f"  [BAD] rozjazd lub brak {fn} (wymagane 2304 B w data/ i fs2_game/data/)")
            errs += 1
    if faces_ok == 3:
        print("  [OK] portrety 48x48 AGA (data/ == fs2_game/data/): 3/3")

    return errs, warns


def guard_display():
    errs = 0
    warns = 0
    print("\n=== [2] GUARD WYSWIETLANIA (16:9 WIDESCREEN + SPRITES) ===")

    checks = [
        ("engine/aura3d_scene.i", r"moveq\s+#56,d1", "a3d_clip_ymin bazowo 56 (+ a3d_win_scale)"),
        ("engine/aura3d_scene.i", r"move\.w\s+#415,d1", "a3d_clip_ymax bazowo 415 (- a3d_win_scale)"),
        ("engine/aura3d_scene.i", r"a3d_win_scale:", "zmienna rozmiaru okna 3D Doom/Wolf (+/-)"),
        ("engine/fast_clear.i", r"move\.w\s+a3d_clip_ymin,d1", "clear_zbuffer_hud dynamiczne okno a3d_clip_ymin..ymax"),
        ("engine/fast_clear.i", r"move\.w\s+a3d_clip_ymax,d0", "clear_zbuffer_hud dynamiczny koniec okna"),
        ("engine/c2p_chunky.i", r"add\.l\s+#33280,d0", "c2p split Y=0..415 (33280 B)"),
        ("engine/c2p_chunky.i", r"add\.l\s+#5120,d0", "c2p split Y=416..479 (5120 B)"),
        ("fs2_game/fs2_world.i", r"fs2_sky_cache:\s*ds\.b\s+640\*416", "fs2_sky_cache 640x416"),
        ("fs2_game/fs2_world.i", r"sub\.w\s+d0,d4", "kopia sky_cache dynamiczna do okna 3D"),
        ("fs2_game/fs2_hud.i", r"chunky_buf\+416\*640,a0", "dolna linia ramki HUD Y=416"),
        ("fs2_game/fs2_hud.i", r"hud_tb_lspk", "Dirty-Check gornej belki sprawdza mowce"),
        ("fs2_game/fs2_hud.i", r"hud_tb_lwave", "Dirty-Check gornej belki sprawdza fale"),
        ("fs2_game/fs2_prologue.i", r"chunky_buf\+416\*640,a0", "letterbox prologue Y=416"),
        ("fs2_game/solaris_techdemo.i", r"chunky_buf\+416\*640,a0", "pas dolny techdemo Y=416"),
    ]
    for rel, pat, desc in checks:
        txt = read(rel)
        if re.search(pat, txt):
            print(f"  [OK] {desc}")
        else:
            print(f"  [BAD] {rel}: brak wzorca dla: {desc}")
            errs += 1

    # Zakazane wzorce
    hud = read("fs2_game/fs2_hud.i")
    for bad_pat, desc in (
        (r"OCZY W CIEMNOSCI", "stary napis OCZY W CIEMNOSCI na belce"),
        (r"\.rp_sh:", "dubel programowej strzalki PRAWO w chunky_buf"),
        (r"\.lp_sh:", "dubel programowej strzalki LEWO w chunky_buf"),
        (r"\.up_sh:", "dubel programowej strzalki GORA w chunky_buf"),
        (r"\.dn_sh:", "dubel programowej strzalki DOL w chunky_buf"),
    ):
        if re.search(bad_pat, hud):
            print(f"  [BAD] fs2_hud.i zawiera: {desc}")
            errs += 1
        else:
            print(f"  [OK] brak: {desc}")

    # Zakazane tst.l v2_uv_anim_u w calym fs2_game/ i engine/
    for folder in ("fs2_game", "engine"):
        for root_dir, _, files in os.walk(os.path.join(ROOT, folder)):
            for fn in files:
                if not fn.endswith((".s", ".i")):
                    continue
                fp = os.path.join(root_dir, fn)
                txt = open(fp, "r", encoding="utf-8", errors="ignore").read()
                if re.search(r"tst\.l\s+v2_uv_anim_u", txt):
                    print(f"  [BAD] zakazane tst.l v2_uv_anim_u w {os.path.relpath(fp, ROOT)}")
                    errs += 1

    # Pozycje SPR0..SPR6 w engine/gfx_engine.i (VSTRT >= $48 -> Y >= 56, VSTOP <= $fc -> Y <= 416)
    gfx = read("engine/gfx_engine.i")
    for label, sym in (
        ("SPR0 celownik", "bm_spr0_crosshair"),
        ("SPR1 hitmark", "bm_spr1_hitmark"),
        ("SPR2 lock", "bm_spr2_lock"),
        ("SPR3 lewo", "bm_spr3_left"),
        ("SPR4 prawo", "bm_spr4_right"),
        ("SPR5 gora", "bm_spr5_up"),
        ("SPR6 dol", "bm_spr6_down"),
    ):
        m = re.search(rf"{sym}:\s*\n\s*dc\.w\s+\$([0-9a-f]{{4}}),\$([0-9a-f]{{4}})", gfx, re.I)
        if not m:
            print(f"  [BAD] brak definicji {sym}")
            errs += 1
            continue
        vstrt = int(m.group(1)[:2], 16)
        vstop = int(m.group(2)[:2], 16)
        y1 = (vstrt - 0x2C) * 2
        y2 = (vstop - 0x2C) * 2
        if y1 < 56 or y2 > 416:
            print(f"  [BAD] {label}: Y={y1}..{y2} wychodzi poza okno 3D (56..415)!")
            errs += 1
        else:
            print(f"  [OK] {label}: V=${vstrt:02x}..${vstop:02x} (Y={y1}..{y2})")

    return errs, warns


def guard_audio():
    errs = 0
    warns = 0
    print("\n=== [3] GUARD OPRAWY DZWIEKOWEJ ===")

    defs = set()
    calls = []
    for folder in ("fs2_game", "engine"):
        for root_dir, _, files in os.walk(os.path.join(ROOT, folder)):
            for fn in files:
                if not fn.endswith((".s", ".i")):
                    continue
                fp = os.path.join(root_dir, fn)
                with open(fp, "r", encoding="utf-8", errors="ignore") as f:
                    for lineno, line in enumerate(f, 1):
                        s = line.split(";", 1)[0]
                        md = re.match(r"^\s*((?:fs2_play|fs2_audio|solaris_audio)_[a-z0-9_]+):", s, re.I)
                        if md:
                            defs.add(md.group(1).lower())
                        mc = re.search(r"\b(?:jsr|bsr(?:\.[ws])?)\s+((?:fs2_play|fs2_audio|solaris_audio)_[a-z0-9_]+)", s, re.I)
                        if mc:
                            calls.append((mc.group(1).lower(), os.path.relpath(fp, ROOT), lineno))

    missing = [c for c in calls if c[0] not in defs]
    if missing:
        for sym, rel, ln in missing:
            print(f"  [BAD] brakujaca procedura audio {sym} wywolana w {rel}:{ln}")
        errs += len(missing)
    else:
        print(f"  [OK] procedury audio: {len(defs)} definicji, {len(calls)} wywolan (0 brakow)")

    ev = read("fs2_game/solaris_events.i")
    for fn in ("fs2_play_voice_engage", "fs2_play_betty_subspace", "fs2_play_betty_comms", "fs2_play_voice_victory"):
        if fn in ev:
            print(f"  [OK] narrator podpina: {fn}")
        else:
            print(f"  [BAD] narrator nie podpina: {fn}")
            errs += 1

    return errs, warns


def guard_flow_story():
    errs = 0
    warns = 0
    print("\n=== [4] GUARD PRZEJSCIA GRY I FABULY ===")

    main_s = read("fs2_game/freespace2.s")
    title = read("fs2_game/fs2_title.i")
    events = read("fs2_game/solaris_events.i")
    camp = read("fs2_game/fs2_campaign_vp.i")

    checks = [
        (main_s, r"solaris_events_step", "freespace2.s wywoluje solaris_events_step"),
        (main_s, r"fs2_check_victory", "freespace2.s wywoluje fs2_check_victory"),
        (title, r"cmp\.b\s+#4,se_stage", "fs2_check_victory sprawdza se_stage == 4"),
        (events, r"se_stage_timer", "solaris_events.i uzywa se_stage_timer per fala"),
        (events, r"fs2_is_polygon", "solaris_events.i chroni tryb poligonu"),
        (events, r"move\.b\s+#1,se_wave", "solaris_events.i ustawia Fale 2"),
        (events, r"move\.b\s+#2,se_wave", "solaris_events.i ustawia Fale 3"),
        (events, r"move\.b\s+#4,se_stage", "solaris_events.i ustawia final se_stage = 4"),
    ]
    for txt, pat, desc in checks:
        if re.search(pat, txt):
            print(f"  [OK] {desc}")
        else:
            print(f"  [BAD] brak: {desc}")
            errs += 1

    # Misje M0..M9: tytul, brief, radio, tablica statkow (14 slotow, wrogowie + rezerwy fal)
    for i in range(10):
        for suffix in ("title", "brief", "radio"):
            sym = f"vp_m{i}_{suffix}:"
            if sym not in camp:
                print(f"  [BAD] brak {sym} w fs2_campaign_vp.i")
                errs += 1

    # Parsowanie tablic vp_m0..vp_m9_ships i vp_polygon_ships
    cur = None
    rows = []

    def flush(name, items):
        nonlocal errs, warns
        if len(items) != 14:
            print(f"  [BAD] {name}: {len(items)} statkow (wymagane 14)")
            errs += 1
            return
        live_ene = sum(1 for team, hull in items if team == 1 and hull > 0)
        res_ene = sum(1 for team, hull in items if team == 1 and hull == 0)
        if live_ene == 0:
            print(f"  [BAD] {name}: brak zywych wrogow!")
            errs += 1
        elif name != "vp_polygon_ships" and res_ene < 2:
            print(f"  [WARN] {name}: malo slotow rezerwowych pod Fale 2/3 ({res_ene})")
            warns += 1
        else:
            print(f"  [OK] {name}: 14 slotow (wrogowie={live_ene}, rezerwy fal={res_ene})")

    for line in camp.splitlines():
        m = re.match(r"^(vp_(?:m\d+|polygon)_ships):", line)
        if m:
            if cur:
                flush(cur, rows)
            cur = m.group(1)
            rows = []
        elif line.startswith("vp_camp_"):
            if cur:
                flush(cur, rows)
            cur = None
        elif cur and line.strip().startswith("dc.w "):
            vals = [int(x.strip()) for x in line.split(";", 1)[0].strip()[5:].split(",")]
            if len(vals) >= 6:
                rows.append((vals[4], vals[5]))
    if cur:
        flush(cur, rows)

    return errs, warns


def guard_math_engine():
    import hashlib
    errs = 0
    warns = 0
    print("\n=== [5] GUARD SILNIKA MATEMATYKI 3D ===")

    math_path = os.path.join(ROOT, "engine", "aura3d_math.i")
    math_raw = open(math_path, "rb").read()
    math_sha = hashlib.sha256(math_raw).hexdigest()
    math_txt = math_raw.decode("utf-8", errors="ignore")
    ref_sha = "95135310907ed02fe1555c2039f839ea2dfcf625f7692a897868d8260a5bca17"
    if math_sha == ref_sha:
        print(f"  [OK] engine/aura3d_math.i nietkniety (SHA-256 == referencja v2.0.9)")
    else:
        print(f"  [WARN] engine/aura3d_math.i zmieniony ({math_sha[:12]} != {ref_sha[:12]})")
        warns += 1

    for sym in (
        "build_rot_matrix_3d:",
        "aura3d_set_camera_angles:",
        "aura3d_isqrt32:",
        "aura3d_camera_lookat:",
        "transform_and_project_verts:",
    ):
        if sym in math_txt:
            print(f"  [OK] aura3d_math.i zawiera {sym[:-1]}")
        else:
            print(f"  [BAD] brak {sym[:-1]} w engine/aura3d_math.i!")
            errs += 1

    raster = read("engine/aura3d_raster.i")
    for pat, desc in (
        (r"cmp\.w\s+a3d_clip_ymin", "rasterizer przycina gore do a3d_clip_ymin"),
        (r"cmp\.w\s+a3d_clip_ymax", "rasterizer przycina dol do a3d_clip_ymax"),
    ):
        if re.search(pat, raster):
            print(f"  [OK] {desc}")
        else:
            print(f"  [BAD] brak: {desc}")
            errs += 1

    # Guard na jednolita skale << 14 i bezpieczny culling
    flight = read("fs2_game/fs2_flight.i")
    for sym in (
        "fs2_flight_init_6dof:",
        "fs2_flight_update_360:",
        "fs2_orthonormalize_cam:",
        "fs2_equalize_shields:",
    ):
        if sym in flight:
            print(f"  [OK] fs2_flight.i zawiera {sym[:-1]}")
        else:
            print(f"  [BAD] brak {sym[:-1]} w fs2_flight.i!")
            errs += 1

    # Sprawdz czy w aura3d_raster.i nie ma groznego jednostronnego backface cullingu
    if re.search(r"backface_cull\s+equ\s+1", raster, re.I):
        print("  [BAD] wlaczony jednostronny backface culling (siatki non-manifold!)")
        errs += 1
    else:
        print("  [OK] brak jednostronnego backface cullingu (bezpieczne siatki non-manifold)")

    return errs, warns


def guard_space_physics():
    import math
    errs = 0
    warns = 0
    print("\n=== [6] GUARD PRZESTRZENI KOSMICZNEJ I FIZYKI ===")

    # 6a. Sprawdz wszystkie pozycje 3D statkow w kampanii i na poligonie
    camp = read("fs2_game/fs2_campaign_vp.i")
    cur = None
    rows = []

    def check_space(name, items):
        nonlocal errs, warns
        seen = set()
        max_r = 0.0
        min_ene_d = 1e9
        overlaps = 0
        oob = 0
        for x, y, z, stype, team, hull in items:
            if hull <= 0:
                continue  # martwy slot rezerwowy poza arena
            if abs(x) > 16000 or abs(y) > 8000 or abs(z) > 20000:
                print(f"  [BAD] {name}: statek poza zakresem 16.14 ({x},{y},{z})")
                oob += 1
            key = (x, y, z)
            if key in seen:
                print(f"  [BAD] {name}: dwa statki w tym samym punkcie ({x},{y},{z})!")
                overlaps += 1
            seen.add(key)
            d = math.sqrt(x * x + y * y + z * z)
            if d > max_r:
                max_r = d
            if team == 1 and d < min_ene_d:
                min_ene_d = d
        errs += oob + overlaps
        if name != "vp_polygon_ships" and min_ene_d < 1000.0:
            print(f"  [BAD] {name}: wrog za blisko spawnu gracza (min_d={min_ene_d:.0f} < 1000)")
            errs += 1
        elif oob == 0 and overlaps == 0:
            ene_str = f"{min_ene_d:.0f}" if min_ene_d < 1e8 else "brak"
            print(f"  [OK] {name}: min_wrog={ene_str}, max_promien={max_r:.0f}, kolizje_spawnu=0")

    for line in camp.splitlines():
        m = re.match(r"^(vp_(?:m\d+|polygon)_ships):", line)
        if m:
            if cur:
                check_space(cur, rows)
            cur = m.group(1)
            rows = []
        elif line.startswith("vp_camp_"):
            if cur:
                check_space(cur, rows)
            cur = None
        elif cur and line.strip().startswith("dc.w "):
            vals = [int(x.strip()) for x in line.split(";", 1)[0].strip()[5:].split(",")]
            if len(vals) >= 6:
                rows.append(tuple(vals[:6]))
    if cur:
        check_space(cur, rows)

    # 6b. Sprawdz pozycje fal posilkow Fali 2 i Fali 3 w solaris_events.i
    ev = read("fs2_game/solaris_events.i")
    for tbl_name in (".se_wave_tbl:", ".se_wave3_tbl:"):
        idx = ev.find(tbl_name)
        if idx < 0:
            print(f"  [BAD] brak tablicy fal {tbl_name[:-1]} w solaris_events.i")
            errs += 1
            continue
        block = ev[idx + len(tbl_name):]
        end_m = re.search(r"\n(?:\.[a-z0-9_]+|[a-z0-9_]+):", block, re.I)
        if end_m:
            block = block[:end_m.start()]
        cnt = 0
        for m in re.finditer(r"dc\.w\s+(-?\d+),\s*(-?\d+),\s*(-?\d+),\s*(\d+)", block):
            x, y, z, hull = map(int, m.groups())
            cnt += 1
            if abs(x) > 16000 or abs(y) > 8000 or z < 1500 or z > 20000 or hull <= 0:
                print(f"  [BAD] {tbl_name[:-1]}: niebezpieczny spawn ({x},{y},{z}, hull={hull})")
                errs += 1
        if cnt == 4:
            print(f"  [OK] {tbl_name[:-1]}: 4/4 bezpiecznych punktow skoku (Z=1500..20000, hull>0)")
        else:
            print(f"  [WARN] {tbl_name[:-1]}: wykryto {cnt} wpisow (oczekiwano 4)")
            warns += 1

    # 6c. Sprawdz podstawowe granice fizyki w fs2_flight.i
    fl = read("fs2_game/fs2_flight.i")
    for sym in ("ship_vx:", "ship_vy:", "ship_vz:", "cam_x:", "cam_y:", "cam_z:", "fs2_shd_q0:", "fs2_shd_q1:", "fs2_shd_q2:", "fs2_shd_q3:"):
        if sym not in fl:
            print(f"  [BAD] brak zmiennej fizyki {sym[:-1]} w fs2_flight.i")
            errs += 1
    print("  [OK] zmienne wektora predkosci, pozycji kamery 32-bit i 4 kwadrantow tarcz obecne")

    return errs, warns


def guard_gfx_anchor():
    print("\n=== [7] GUARD KOTWICY TRYBU GRAFICZNEGO (640x480 AGA MULTISCAN NON-INTERLACED) ===")
    errs = warns = 0
    gx = read("engine/gfx_engine.i")
    anchors = [
        ("$00039024", "SA_DisplayID = MULTISCAN:Productivity (640x480 NON-INTERLACED)"),
        ("OpenScreenTagList", "OpenScreenTagList (systemowe timingi VGA/MULTISCAN)"),
        ("LoadRGB32", "LoadRGB32 (256 kolorow 24-bit AGA)"),
        ("last_vbl_seen", "nieblokujacy wait_vbl na hw_vbl_cnt (zero busy-wait VPOSR)"),
        ("bm_copper", "fallback bare-metal bm_copper obecny"),
    ]
    for pat, label in anchors:
        if pat not in gx:
            print(f"  [BAD] naruszona kotwica {label}: brak {pat} w engine/gfx_engine.i")
            errs += 1
        else:
            print(f"  [OK] {label}")
    mon = os.path.join(ROOT, "data", "monitors", "Multiscan")
    if not os.path.exists(mon) or os.path.getsize(mon) == 0:
        print("  [BAD] brak data/monitors/Multiscan")
        errs += 1
    else:
        print(f"  [OK] data/monitors/Multiscan ({os.path.getsize(mon)} B)")
    return errs, warns


def guard_perf_safety():
    print("\n=== [8] GUARD WYDAJNOSCI I BEZPIECZENSTWA M68K ===")
    errs = warns = 0
    # 1. Zakaz 16-bitowego add.w a3d_clip_xmin po mulu.w #640
    for sub in ("engine", "fs2_game"):
        d = os.path.join(ROOT, sub)
        for fn in sorted(os.listdir(d)):
            if not fn.endswith((".i", ".s")):
                continue
            txt = read(f"{sub}/{fn}")
            lines = txt.splitlines()
            for i, line in enumerate(lines):
                if "add.w" in line and "a3d_clip_xmin" in line:
                    ctx = "\n".join(lines[max(0, i - 3):i + 1])
                    if "mulu.w" in ctx and "640" in ctx:
                        print(f"  [BAD] 16-bit przepelnienie add.w a3d_clip_xmin po mulu.w #640 w {sub}/{fn}:{i+1}")
                        errs += 1
    if errs == 0:
        print("  [OK] zero 16-bit przepelnien add.w a3d_clip_xmin po mulu.w #640")

    # 2. Brak busy-waitu VPOSR ($dff004) w galezi MULTISCAN wait_vbl (bez komentarzy)
    gx = read("engine/gfx_engine.i")
    m = re.search(r"wait_vbl:(.*?)\.wv_bm:", gx, re.S)
    code_only = "\n".join(ln.split(";", 1)[0] for ln in (m.group(1).splitlines() if m else []))
    if not m or "$dff004" in code_only:
        print("  [BAD] wait_vbl MULTISCAN nadal robi busy-wait na $dff004!")
        errs += 1
    else:
        print("  [OK] wait_vbl MULTISCAN bez busy-waitu $dff004")

    # 3. Symetria Forbid()/Permit() i SPRTEN ($0020/$8020)
    for lo, hi, lbl in [
        ("-132(a6)", "-138(a6)", "Forbid()/Permit()"),
        ("#$0020,$dff096", "#$8020,$dff096", "SPRTEN off/on ($0020/$8020)"),
        ("#$0008,$dff09a", "#$c008,$dff09a", "PORTS IRQ off/on ($0008/$c008)"),
    ]:
        if (lo in gx) != (hi in gx):
            print(f"  [BAD] brak symetrii {lbl} w engine/gfx_engine.i")
            errs += 1
        else:
            print(f"  [OK] symetria {lbl}")

    # 4. Techdemo uzywa dynamicznego c2p_win_range_to_aga
    td = read("fs2_game/solaris_techdemo.i")
    if "c2p_win_range_to_aga" not in td:
        print("  [BAD] solaris_techdemo.i nie uzywa dynamicznego c2p_win_range_to_aga")
        errs += 1
    else:
        print("  [OK] solaris_techdemo.i uzywa dynamicznego c2p_win_range_to_aga")
    return errs, warns


def main():
    e1, w1 = guard_load()
    e2, w2 = guard_display()
    e3, w3 = guard_audio()
    e4, w4 = guard_flow_story()
    e5, w5 = guard_math_engine()
    e6, w6 = guard_space_physics()
    e7, w7 = guard_gfx_anchor()
    e8, w8 = guard_perf_safety()
    te = e1 + e2 + e3 + e4 + e5 + e6 + e7 + e8
    tw = w1 + w2 + w3 + w4 + w5 + w6 + w7 + w8
    print(f"\n=== PODSUMOWANIE GUARDOW: bledy={te}, ostrzezenia={tw} ===")
    sys.exit(1 if te else 0)


if __name__ == "__main__":
    main()
