#!/usr/bin/env python3
"""
Uniwersalny konwerter dzwiekow, muzyki i gadek glosowych z paczki moda FS2 Open
na 14-bitowy mikser Amiga Paula (sfx16_*.bin oraz data/mus_*.adp).
"""
import os, subprocess

BASE = os.path.expanduser("~/freespace2-thea1200")
AUDIO_PACK = os.path.join(BASE, "packs/slrs-audio/data")
GAME_DIR = os.path.join(BASE, "fs2_game")
DATA_DIR = os.path.join(BASE, "data")

def find_ogg(folder, keywords):
    root_dir = os.path.join(AUDIO_PACK, folder)
    if not os.path.isdir(root_dir):
        return None
    all_files = sorted(os.path.join(r, f) for r, _, fs in os.walk(root_dir) for f in fs if f.lower().endswith(".ogg"))
    for kw in keywords:
        for fp in all_files:
            if kw in os.path.basename(fp).lower():
                return fp
    return all_files[0] if all_files else None

def ogg_to_s16be(ogg_path, out_bin, n_samples, sr=28000):
    if not ogg_path:
        return
    tmp_raw = "/tmp/_paula_s16.raw"
    subprocess.run([
        "ffmpeg", "-y", "-loglevel", "error", "-i", ogg_path,
        "-ac", "1", "-ar", str(sr), "-f", "s16be",
        "-af", "acompressor=threshold=-14dB:ratio=3:makeup=4dB,volume=1.35",
        tmp_raw
    ], check=True)
    raw = bytearray(open(tmp_raw, "rb").read())
    os.remove(tmp_raw)
    target_bytes = n_samples * 2
    if len(raw) < target_bytes:
        raw.extend(b"\x00" * (target_bytes - len(raw)))
    else:
        raw = raw[:target_bytes]
    open(out_bin, "wb").write(raw)
    print(f"[SFX/VOICE] {os.path.basename(out_bin):18s} <- {os.path.basename(ogg_path)} ({n_samples} probek)")

def ogg_to_adp(ogg_path, out_adp, target_bytes):
    if not ogg_path or not os.path.exists(out_adp):
        return
    # Zachowaj naglowek 4B istniejacego pliku .adp (czestotliwosc/rozmiar) i wypelnij strumieniem 8-bit PCM
    old_hdr = open(out_adp, "rb").read(4)
    tmp_u8 = "/tmp/_paula_s8.raw"
    subprocess.run([
        "ffmpeg", "-y", "-loglevel", "error", "-i", ogg_path,
        "-ac", "1", "-ar", "28000", "-f", "s8",
        "-af", "acompressor=threshold=-16dB:ratio=2.5:makeup=3dB",
        tmp_u8
    ], check=True)
    pcm = bytearray(open(tmp_u8, "rb").read())
    os.remove(tmp_u8)
    body_len = target_bytes - 4
    while len(pcm) < body_len:
        pcm.extend(pcm[:min(len(pcm), body_len - len(pcm))])
    open(out_adp, "wb").write(old_hdr + pcm[:body_len])
    print(f"[MUSIC]     {os.path.basename(out_adp):18s} <- {os.path.basename(ogg_path)} ({target_bytes} B)")

def run():
    if not os.path.isdir(AUDIO_PACK):
        print("[WARN] Brak katalogu packs/slrs-audio/data")
        return

    # 1. Efekty broni i wybuchow z moda
    ogg_to_s16be(find_ogg("sounds", ["subach", "laser", "alienbeam"]), os.path.join(GAME_DIR, "sfx16_laser.bin"), 10500)
    ogg_to_s16be(find_ogg("sounds", ["maxim", "prom", "mass"]),        os.path.join(GAME_DIR, "sfx16_prom.bin"),  12000)
    ogg_to_s16be(find_ogg("sounds", ["missile", "rocket", "m_"]),     os.path.join(GAME_DIR, "sfx16_msl.bin"),   16000)
    ogg_to_s16be(find_ogg("sounds", ["boom", "exp", "destroy"]),      os.path.join(GAME_DIR, "sfx16_boom.bin"),  22000)

    # 2. Gadki glosowe pilotow z voice/personas/ (4 rozne odzywki: walka, zestrzelenie, alarm, zwyciestwo!)
    ogg_to_s16be(find_ogg("voice/personas", ["engage", "attack"]),    os.path.join(GAME_DIR, "sfx16_v_eng.bin"), 18000)
    ogg_to_s16be(find_ogg("voice/personas", ["allclear", "death"]),   os.path.join(GAME_DIR, "sfx16_v_kil.bin"), 18000)
    ogg_to_s16be(find_ogg("voice/personas", ["incoming", "help"]),    os.path.join(GAME_DIR, "sfx16_v_alr.bin"), 18000)
    ogg_to_s16be(find_ogg("voice/personas", ["allclear", "backup"]),  os.path.join(GAME_DIR, "sfx16_v_vic.bin"), 18000)
    ogg_to_s16be(find_ogg("voice/personas", ["engage"]),              os.path.join(GAME_DIR, "sfx16_radio.bin"), 14000)

    # 3. Oryginalna muzyka z moda Solaris (Intro, Hangar, Walka, Bitwa)
    ogg_to_adp(find_ogg("music", ["openingtheme", "hikariprime"]), os.path.join(DATA_DIR, "mus_intro.adp"),  1540004)
    ogg_to_adp(find_ogg("music", ["ambient1", "aniron"]),          os.path.join(DATA_DIR, "mus_hangar.adp"), 1260004)
    ogg_to_adp(find_ogg("music", ["battle1", "ambushfed"]),        os.path.join(DATA_DIR, "mus_combat.adp"), 1400004)
    ogg_to_adp(find_ogg("music", ["devilcalls", "evilways"]),      os.path.join(DATA_DIR, "mus_battle.adp"),  700004)

if __name__ == "__main__":
    run()
