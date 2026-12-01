import glob, os, struct, wave, io

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"

def find_and_convert():
    wavs = []
    for vp in sorted(glob.glob(os.path.join(VP_DIR, "*.vp"))):
        with open(vp, "rb") as f:
            hdr = f.read(16)
            if hdr[:4] != b"VPVP":
                continue
            _, _, diroff, num = struct.unpack("<4sIII", hdr)
            f.seek(diroff)
            for _ in range(num):
                ent = f.read(44)
                if len(ent) < 44:
                    break
                off, sz, nb, _ = struct.unpack("<II32sI", ent)
                name = nb.split(b"\x00")[0].decode("ascii", "ignore")
                if name.lower().endswith(".wav") and 1500 <= sz <= 90000:
                    wavs.append((vp, off, sz, name))

    print(f"Znaleziono {len(wavs)} plikow WAV w archiwach .vp")
    for _, _, sz, n in wavs[:20]:
        print(" -", n, sz)

    def pick_wav(keywords, fallback_idx):
        for vp, off, sz, n in wavs:
            if any(k in n.lower() for k in keywords):
                with open(vp, "rb") as f:
                    f.seek(off)
                    return n, f.read(sz)
        vp, off, sz, n = wavs[min(fallback_idx, len(wavs) - 1)]
        with open(vp, "rb") as f:
            f.seek(off)
            return n, f.read(sz)

    def wav_to_paula_pcm(raw_wav, max_bytes):
        with wave.open(io.BytesIO(raw_wav), "rb") as wf:
            ch = wf.getnchannels()
            sw = wf.getsampwidth()
            sr = wf.getframerate()
            frames = wf.readframes(wf.getnframes())
        step = max(1, int(round(sr / 11025.0)))
        out = bytearray()
        for i in range(0, len(frames), sw * ch * step):
            if sw == 2:
                val = struct.unpack_from("<h", frames, i)[0] >> 8
            else:
                val = frames[i] - 128
            out.append(val & 0xff)
            if len(out) >= max_bytes:
                break
        if len(out) % 2 == 1:
            out.append(0)
        return bytes(out)

    n_lz, raw_lz = pick_wav(("laser", "subach", "gun", "fire", "l_"), 0)
    n_bm, raw_bm = pick_wav(("boom", "exp", "ship", "bang", "hit"), 1)
    pcm_lz = wav_to_paula_pcm(raw_lz, 4096)
    pcm_bm = wav_to_paula_pcm(raw_bm, 8192)
    print(f"Wybrano LASER: {n_lz} -> {len(pcm_lz)} B | BOOM: {n_bm} -> {len(pcm_bm)} B")

    with open("fs2_game/sfx_laser.pcm", "wb") as f:
        f.write(pcm_lz)
    with open("fs2_game/sfx_boom.pcm", "wb") as f:
        f.write(pcm_bm)

    asm = f"""        section code,code
fs2_audio_init:
        clr.w   fs2_sfx_timer
        rts

fs2_play_laser_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        move.l  #fs2_sfx_laser,$d0(a6)
        move.w  #{len(pcm_lz)//2},$d4(a6)
        move.w  #322,$d6(a6)
        move.w  #60,$d8(a6)
        move.w  #$8008,$96(a6)
        move.w  #18,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_boom_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        move.l  #fs2_sfx_boom,$d0(a6)
        move.w  #{len(pcm_bm)//2},$d4(a6)
        move.w  #322,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        move.w  #35,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_audio_tick:
        tst.w   fs2_sfx_timer
        ble.s   .au_dn
        subq.w  #1,fs2_sfx_timer
        bne.s   .au_dn
        move.w  #$0008,$dff096
.au_dn: rts

        even
fs2_sfx_timer:  dc.w 0

        section fs2_sfx_c,data_c
        even
fs2_sfx_laser:  incbin "sfx_laser.pcm"
        even
fs2_sfx_boom:   incbin "sfx_boom.pcm"
"""
    with open("fs2_game/fs2_audio.i", "w") as f:
        f.write(asm)

if __name__ == "__main__":
    find_and_convert()
