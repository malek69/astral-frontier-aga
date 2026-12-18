#!/usr/bin/env python3
import argparse, os, struct, wave

RATE = 28150

def convert_wav_to_sfx16(src_wav, dst_bin, max_samples=14000, gain=0.85):
    with wave.open(src_wav, "rb") as wf:
        ch, sw, fr = wf.getnchannels(), wf.getsampwidth(), wf.getframerate()
        raw = wf.readframes(wf.getnframes())
    if sw == 1:
        smp = [(s - 128) * 256 for s in raw]
    elif sw == 2:
        smp = list(struct.unpack(f"<{len(raw)//2}h", raw))
    else:
        raise ValueError("Obslugwane tylko WAV 8-bit lub 16-bit")
    if ch > 1:
        smp = [(smp[i] + smp[i+1]) // 2 for i in range(0, len(smp) - ch + 1, ch)]
    if fr != RATE and smp:
        n = int(len(smp) * RATE / fr)
        smp = [smp[int(i * fr / RATF)] for i in range(n)]
    smp = [max(-32768, min(32767, int(s * gain))) for s in smp]
    if max_samples:
        smp = smp[:max_samples]
    if len(smp) % 2:
        smp.append(0)
    out = struct.pack(f">{len(smp)}h", *smp)
    os.makedirs(os.path.dirname(os.path.abspath(dst_bin)), exist_ok=True)
    with open(dst_bin, "wb") as f:
        f.write(out)
    print(f"OK: {src_wav} -> {dst_bin} ({len(smp)} smp, {len(out)} B)")

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("input")
    ap.add_argument("output")
    ap.add_argument("--samples", type=int, default=14000)
    ap.add_argument("--gain", type=float, default=0.85)
    args = ap.parse_args()
    convert_wav_to_sfx16(args.input, args.output, args.samples, args.gain)
