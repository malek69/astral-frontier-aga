#!/usr/bin/env python3
import glob, io, os, re, struct, wave

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"

def wav_to_normalized_pcm8(raw_wav, target_hz=28000, max_samples=14000):
    with wave.open(io.BytesIO(raw_wav), "rb") as wf:
        ch, sw, sr = wf.getnchannels(), wf.getsampwidth(), wf.getframerate()
        frames = wf.readframes(wf.getnframes())
    step = max(1, int(round(sr / float(target_hz))))
    raw_vals = []
    for i in range(0, len(frames), sw * ch * step):
        val = (next(iter(struct.unpack_from("<h", frames, i))) >> 8) if sw == 2 else (frames[i] - 128)
        raw_vals.append(val)
        if len(raw_vals) >= max_samples - 64:
            break
    peak = max((abs(v) for v in raw_vals), default=1) or 1
    gain = min(4.2, 125.0 / float(peak))
    out = bytearray()
    for v in raw_vals:
        sv = int(round(v * gain))
        sv = max(-127, min(127, sv))
        if -2 <= sv <= 2:
            sv = 0
        out.append(sv & 0xff)
    out.extend(b"\x00" * 64)
    if len(out) % 2 == 1:
        out.append(0)
    return bytes(out)

def build_clean_audio():
    wavs = {}
    sounds_tbl = ""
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
                name = next(iter(nb.split(b"\x00"))).decode("ascii", "ignore")
                nl = name.lower()
                if nl == "sounds.tbl":
                    f.seek(off)
                    sounds_tbl = f.read(sz).decode("latin-1", "ignore")
                elif nl.endswith(".wav") and 1200 <= sz <= 240000:
                    wavs[nl] = (vp, off, sz, name)

    tbl_wavs = []
    for line in sounds_tbl.splitlines():
        m = re.search(r"([a-z0-9_\-]+\.wav)", line, re.I)
        if m:
            tbl_wavs.append((line.strip(), m.group(1).lower()))

    def pick_tbl(keywords, direct_names, allow_voice=False):
        for dn in direct_names:
            if dn.lower() in wavs:
                return dn.lower()
        for kw in keywords:
            for full_line, fn in tbl_wavs:
                if kw in full_line.lower() and fn in wavs:
                    return fn
        for k in sorted(wavs.keys()):
            if any(kw in k for kw in keywords):
                if allow_voice or not k.startswith(("sm", "1_", "2_", "3_", "tc_")):
                    return k
        return next(iter(wavs.keys()))

    k_lz = pick_tbl(("subach", "laser", "primary"), ("l_subach.wav", "l_vasmid.wav", "laser_1.wav"))
    k_pr = pick_tbl(("prometh", "kayser", "plasma", "heavy"), ("l_prometh.wav", "l_kayser.wav", "l_subach.wav"))
    k_ms = pick_tbl(("missile launch", "mx-50", "tempest", "harpoon", "rocket"), ("m_mx50.wav", "m_wasp.wav", "m_tempest.wav"))
    k_bm = pick_tbl(("ship explosion", "explosion 1", "boom"), ("boom_4.wav", "boom_3.wav", "boom_1.wav"))
    k_vc = pick_tbl(("comm", "beep", "chirp", "1_"), ("comm_1.wav", "beep_1.wav", "1_yes.wav"), allow_voice=True)

    def load_wav(key):
        vp, off, sz, orig = wavs[key]
        with open(vp, "rb") as f:
            f.seek(off)
            return orig, f.read(sz)

    n_lz, raw_lz = load_wav(k_lz)
    n_pr, raw_pr = load_wav(k_pr)
    n_ms, raw_ms = load_wav(k_ms)
    n_bm, raw_bm = load_wav(k_bm)
    n_vc, raw_vc = load_wav(k_vc)

    pcm_lz = wav_to_normalized_pcm8(raw_lz, 28000, 8400)
    pcm_pr = wav_to_normalized_pcm8(raw_pr, 28000, 9600)
    pcm_ms = wav_to_normalized_pcm8(raw_ms, 28000, 12800)
    pcm_bm = wav_to_normalized_pcm8(raw_bm, 28000, 18000)
    pcm_vc = wav_to_normalized_pcm8(raw_vc, 22050, 11000)

    open("fs2_game/sfx_laser.pcm", "wb").write(pcm_lz)
    open("fs2_game/sfx_prom.pcm", "wb").write(pcm_pr)
    open("fs2_game/sfx_msl.pcm", "wb").write(pcm_ms)
    open("fs2_game/sfx_boom.pcm", "wb").write(pcm_bm)
    open("fs2_game/sfx_v_eng.pcm", "wb").write(pcm_vc)

    print(f"PAULA 28kHz OK: SUBACH={n_lz} | PROMETH={n_pr} | MSL={n_ms} | BOOM={n_bm} | VOICE={n_vc}")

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
        tst.w   fs2_wpn_primary
        bne.s   .pl_prm
        move.l  #fs2_sfx_laser,$d0(a6)
        move.w  #{len(pcm_lz)//2},$d4(a6)
        move.w  #126,$d6(a6)            ; 28 kHz krystaliczny dzwiek Paula!
        bra.s   .pl_go
.pl_prm:move.l  #fs2_sfx_prom,$d0(a6)
        move.w  #{len(pcm_pr)//2},$d4(a6)
        move.w  #134,$d6(a6)            ; ciezki basowy strzal Prometheus R
.pl_go: move.w  #64,$d8(a6)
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
        move.w  #{len(pcm_ms)//2},$d4(a6)
        move.w  #126,$d6(a6)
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
        move.w  #{len(pcm_bm)//2},$d4(a6)
        move.w  #126,$d6(a6)
        move.w  #64,$d8(a6)
        move.w  #$8008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$d0(a6)
        move.w  #2,$d4(a6)
        move.w  #36,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_engage:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_v_eng,$d0(a6)
        move.w  #{len(pcm_vc)//2},$d4(a6)
        move.w  #161,$d6(a6)
        move.w  #60,$d8(a6)
        move.w  #$8008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$d0(a6)
        move.w  #2,$d4(a6)
        move.w  #24,fs2_sfx_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_kill:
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
"""
    with open("fs2_game/fs2_audio.i", "w") as f:
        f.write(asm)

if __name__ == "__main__":
    build_clean_audio()
