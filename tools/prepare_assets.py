#!/usr/bin/env python3
import argparse, glob, math, os, random, struct, subprocess, sys

DEFAULT_FS2_DIR = "/home/malek69/Games/Heroic/Freespace 2"

def generate_fallback_models():
    """Generuje autorskie, proceduralne bryly 3D statkow (bez uzycia plikow gry)."""
    def make_wedge(rx, ry, rz, tex_id, shade_base=9):
        verts = [
            (0, 0, rz),                 # 0: dziob
            (-rx, 0, -rz),              # 1: lewe skrzydlo
            (rx, 0, -rz),               # 2: prawe skrzydlo
            (0, -ry, -rz // 2),         # 3: gora kadluba
            (0, ry, -rz // 2),          # 4: dol kadluba
            (0, 0, -rz),                # 5: rufa
        ]
        tris = [
            (0, 1, 3, tex_id, shade_base + 3),
            (0, 3, 2, tex_id, shade_base + 2),
            (0, 4, 1, tex_id, shade_base - 2),
            (0, 2, 4, tex_id, shade_base - 1),
            (1, 5, 3, tex_id, shade_base),
            (3, 5, 2, tex_id, shade_base),
            (1, 4, 5, tex_id, shade_base - 3),
            (4, 2, 5, tex_id, shade_base - 3),
        ]
        return verts, tris

    specs = [
        ("fs2_hercules", make_wedge(360, 110, 520, 1, 10)),
        ("fs2_mara",     make_wedge(390, 95,  500, 2, 9)),
        ("fs2_fenris",   make_wedge(420, 240, 960, 0, 9)),
        ("fs2_capital",  make_wedge(560, 310, 1320, 3, 8)),
        ("fs2_nephilim", make_wedge(460, 150, 620, 2, 9)),
        ("fs2_deimos",   make_wedge(490, 270, 1080, 0, 9)),
    ]
    out = [
        "; PROCEDURALNE MODELE ZASTEPCZE (CLEAN-ROOM FALLBACK)",
        "        section fs2_meshes,data_p",
        "        even",
    ]
    for label, (verts, tris) in specs:
        out.append(f"{label}_vert_count equ {len(verts)}")
        out.append(f"{label}_verts:")
        for x, y, z in verts:
            out.append(f"        dc.w    {x},{y},{z}")
        out.append(f"{label}_mesh:")
        out.append(f"        dc.w    {len(tris)}")
        for i0, i1, i2, tex_id, shade in tris:
            out.append(f"        dc.w    {i0},{i1},{i2},$0404,$3c04,$203c,{tex_id},{shade}")
    with open("fs2_game/fs2_models.i", "w") as f:
        f.write("\n".join(out) + "\n")

def generate_fallback_tables():
    out = [
        "; PROCEDURALNE PARAMETRY BALANSU (CLEAN-ROOM FALLBACK)",
        "TBL_HERC_MAX_VEL    equ 30",
        "TBL_HERC_HULL       equ 135",
        "TBL_MARA_MAX_VEL    equ 34",
        "TBL_MARA_HULL       equ 110",
        "TBL_FENRIS_HULL     equ 600",
        "TBL_SUBACH_WAIT     equ 12",
        "TBL_SUBACH_DMG      equ 16",
    ]
    with open("fs2_game/fs2_tables.i", "w") as f:
        f.write("\n".join(out) + "\n")

def generate_fallback_audio():
    """Syntezuje czyste 8-bitowe efekty PCM dla ukladu Paula (laser, rakieta, wybuch, glos)."""
    sr = 22050
    # 1. Laser: szybki opadajacy impuls FM
    lz = bytearray()
    phase = 0.0
    for i in range(3600):
        t = i / float(sr)
        freq = 1450.0 * math.exp(-t * 14.0) + 180.0
        phase += 2.0 * math.pi * freq / sr
        env = math.exp(-t * 18.0)
        val = int(115 * env * math.sin(phase))
        lz.append(val & 0xFF)
    lz.extend(b"\x00" * 64)
    open("fs2_game/sfx_laser.pcm", "wb").write(lz)
    open("fs2_game/sfx_prom.pcm", "wb").write(lz)

    # 2. Rakieta: narastajacy szum silnika odrzutowego
    rng = random.Random(42)
    ms = bytearray()
    lp = 0.0
    for i in range(6400):
        t = i / float(sr)
        env = min(1.0, t * 25.0) * math.exp(-t * 5.0)
        lp = 0.7 * lp + 0.3 * rng.uniform(-120, 120)
        ms.append(int(lp * env) & 0xFF)
    ms.extend(b"\x00" * 64)
    open("fs2_game/sfx_msl.pcm", "wb").write(ms)

    # 3. Wybuch: gleboka eksplozja niskotonowa
    bm = bytearray()
    lp = 0.0
    for i in range(11000):
        t = i / float(sr)
        env = math.exp(-t * 4.5)
        lp = 0.88 * lp + 0.12 * rng.uniform(-127, 127)
        bm.append(int(lp * env) & 0xFF)
    bm.extend(b"\x00" * 64)
    open("fs2_game/sfx_boom.pcm", "wb").write(bm)

    # 4. Sygnaly radiowe
    beep = bytearray()
    for i in range(3200):
        t = i / 11025.0
        tone = 880.0 if (i // 800) % 2 == 0 else 1180.0
        val = int(70 * math.sin(2.0 * math.pi * tone * t))
        beep.append(val & 0xFF)
    beep.extend(b"\x00" * 64)
    open("fs2_game/sfx_v_eng.pcm", "wb").write(beep)
    open("fs2_game/sfx_v_kil.pcm", "wb").write(beep)

    asm = f"""        section code,code
fs2_audio_init:
        clr.w   fs2_sfx_timer
        move.w  #$0008,$dff096
        rts

fs2_paula_latch_wait:
        move.b  $dff006,d0
.pw1:   cmp.b   $dff006,d0
        beq.s   .pw1
        move.b  $dff006,d0
.pw2:   cmp.b   $dff006,d0
        beq.s   .pw2
        rts

fs2_play_laser_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_laser,$d0(a6)
        move.w  #{len(lz)//2},$d4(a6)
        move.w  #161,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$d0(a6)
        move.w  #2,$d4(a6)
        move.w  #16,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_msl_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_msl,$d0(a6)
        move.w  #{len(ms)//2},$d4(a6)
        move.w  #240,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$d0(a6)
        move.w  #2,$d4(a6)
        move.w  #24,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_boom_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_boom,$d0(a6)
        move.w  #{len(bm)//2},$d4(a6)
        move.w  #161,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$d0(a6)
        move.w  #2,$d4(a6)
        move.w  #34,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_engage:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_v_eng,$d0(a6)
        move.w  #{len(beep)//2},$d4(a6)
        move.w  #322,$d6(a6)
        move.w  #56,$d8(a6)
        move.w  #$8008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$d0(a6)
        move.w  #2,$d4(a6)
        move.w  #20,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_kill:
        bra.s   fs2_play_voice_engage
fs2_play_voice_victory:
        bra.s   fs2_play_voice_engage
fs2_play_voice_alert:
        bra.s   fs2_play_voice_engage

fs2_audio_tick:
        tst.w   fs2_sfx_timer
        ble.s   .au_dn
        subq.w  #1,fs2_sfx_timer
        bne.s   .au_dn
        move.w  #$0008,$dff096
        clr.w   $dff0d8
.au_dn: rts

        even
fs2_sfx_timer:  dc.w 0

        section fs2_sfx_c,data_c
        even
fs2_sfx_silence:dc.l 0
        even
fs2_sfx_laser:  incbin "sfx_laser.pcm"
        even
fs2_sfx_prom:   incbin "sfx_prom.pcm"
        even
fs2_sfx_msl:    incbin "sfx_msl.pcm"
        even
fs2_sfx_boom:   incbin "sfx_boom.pcm"
        even
fs2_sfx_v_eng:  incbin "sfx_v_eng.pcm"
        even
fs2_sfx_v_kil:  incbin "sfx_v_kil.pcm"
"""
    open("fs2_game/fs2_audio.i", "w").write(asm)

def generate_fallback_mission():
    asm = """
; PROCEDURALNE DANE MISJI (CLEAN-ROOM FALLBACK)
fs2_ext_mission_title:  dc.b "SEKTOR CAPELLA OBRONA GTVA",0
fs2_ext_mission_brief:  dc.b "ESKADRY SHIVAN ATAKUJA KRAZOWNIK",0
fs2_ext_mission_obj:    dc.b "CEL ZNISZCZ ZWIADOWCOW SHIVAN",0
        even
"""
    open("fs2_game/fs2_mission_data.i", "w").write(asm)

def main():
    ap = argparse.ArgumentParser(description="Przygotowuje zasoby: z oryginalu (.vp) lub jako zamienniki proceduralne")
    ap.add_argument("--fs2-dir", default=os.environ.get("FS2_DATA_DIR", DEFAULT_FS2_DIR))
    ap.add_argument("--force-fallback", action="store_true", help="Wymus uzycie darmowych zamiennikow proceduralnych")
    args = ap.parse_args()

    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    os.chdir(root)

    vp_files = glob.glob(os.path.join(args.fs2_dir, "*.vp")) if (not args.force_fallback and os.path.isdir(args.fs2_dir)) else list()
    from fs2_music_gen import build_fs2_mod
    build_fs2_mod()
    if vp_files:
        print(f"TRYB ORYGINALNY: Wykryto {len(vp_files)} archiwow .vp w {args.fs2_dir!r} -> ekstrahuje zasoby...")
        for sc in ("tools/fs2_pof_extract.py", "tools/fs2_tbl_extract.py", "tools/fs2_dpcm_pack.py", "tools/fs2_mission_gen.py", "tools/fs2_story_extract.py", "tools/fs2_gfx_extract.py"):
            subprocess.run([sys.executable, sc], check=True)
    else:
        print("TRYB CLEAN-ROOM FALLBACK: Brak plikow .vp -> generuje autorskie zamienniki 3D, audio i tabele...")
        generate_fallback_models()
        generate_fallback_tables()
        generate_fallback_audio()
        generate_fallback_mission()
        from fs2_story_extract import build_story_assets
        build_story_assets(force_fallback=True)
        from fs2_gfx_extract import extract_ui_screens
        extract_ui_screens(force_fallback=True)
        print("GOTOWE: Zamienniki proceduralne wygenerowane.")

if __name__ == "__main__":
    main()
