#!/usr/bin/env python3
import argparse, os, shutil, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mod_synth import generate_mod

def prepare_audio(input_path, out_dir, paula_period=328, default_mood="briefing"):
    os.makedirs(out_dir, exist_ok=True)
    src = str(input_path or "").strip()
    if not src:
        mod_out = os.path.join(out_dir, "music.mod")
        generate_mod(mod_out, mood=default_mood)
        return ("mod", mod_out, paula_period)

    ext = os.path.splitext(src)[1].lower()
    if ext == ".mod":
        mod_out = os.path.join(out_dir, "music.mod")
        shutil.copy2(src, mod_out)
        return ("mod", mod_out, paula_period)

    hz = int(round(3546895.0 / paula_period))
    pcm_out = os.path.join(out_dir, "stream_audio.raw")
    subprocess.run(
        ("ffmpeg", "-y", "-i", src, "-vn", "-ac", "1", "-ar", str(hz), "-f", "s8", "-acodec", "pcm_s8", pcm_out),
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True
    )
    return ("pcm", pcm_out, paula_period)

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", default="")
    ap.add_argument("--out-dir", default="/tmp/_audio_conv")
    ap.add_argument("--mood", default="briefing")
    args = ap.parse_args()
    print("OK:", prepare_audio(args.input, args.out_dir, default_mood=args.mood))
