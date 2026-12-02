#!/usr/bin/env python3
import glob, io, os, re, struct, wave

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"

def wav_to_normalized_pcm8(raw_wav, target_hz=28000, max_samples=16000):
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
                elif nl.endswith(".wav") and 1200 <= sz <= 260000:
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

    # Prawdziwe polskie glosy pilotow GTVA z Stu_fs2.vp!
    k_v_eng = pick_tbl(("attack", "engage"), ("1_attack.wav", "1_engage.wav", "2_attack.wav"), allow_voice=True)
    k_v_kil = pick_tbl(("praise", "kill"), ("1_praise.wav", "2_praise.wav", "1_yes.wav"), allow_voice=True)
    k_v_vic = pick_tbl(("allclear", "victory"), ("1_allclear.wav", "2_allclear.wav"), allow_voice=True)
    k_v_alr = pick_tbl(("check6", "help"), ("1_check6.wav", "1_help.wav", "2_check6.wav"), allow_voice=True)

    def load_wav(key):
        vp, off, sz, orig = wavs[key]
        with open(vp, "rb") as f:
            f.seek(off)
            return orig, f.read(sz)

    n_lz, raw_lz = load_wav(k_lz)
    n_pr, raw_pr = load_wav(k_pr)
    n_ms, raw_ms = load_wav(k_ms)
    n_bm, raw_bm = load_wav(k_bm)
    n_ve, raw_ve = load_wav(k_v_eng)
    n_vk, raw_vk = load_wav(k_v_kil)
    n_vv, raw_vv = load_wav(k_v_vic)
    n_va, raw_va = load_wav(k_v_alr)

    pcm_lz = wav_to_normalized_pcm8(raw_lz, 28000, 8400)
    pcm_pr = wav_to_normalized_pcm8(raw_pr, 28000, 9600)
    pcm_ms = wav_to_normalized_pcm8(raw_ms, 28000, 12800)
    pcm_bm = wav_to_normalized_pcm8(raw_bm, 28000, 18000)

    pcm_ve = wav_to_normalized_pcm8(raw_ve, 11025, 32000)
    pcm_vk = wav_to_normalized_pcm8(raw_vk, 11025, 24000)
    pcm_vv = wav_to_normalized_pcm8(raw_vv, 11025, 32000)
    pcm_va = wav_to_normalized_pcm8(raw_va, 11025, 26000)

    open("fs2_game/sfx_laser.pcm", "wb").write(pcm_lz)
    open("fs2_game/sfx_prom.pcm", "wb").write(pcm_pr)
    open("fs2_game/sfx_msl.pcm", "wb").write(pcm_ms)
    open("fs2_game/sfx_boom.pcm", "wb").write(pcm_bm)
    open("fs2_game/sfx_v_eng.pcm", "wb").write(pcm_ve)
    open("fs2_game/sfx_v_kil.pcm", "wb").write(pcm_vk)
    open("fs2_game/sfx_v_vic.pcm", "wb").write(pcm_vv)
    open("fs2_game/sfx_v_alr.pcm", "wb").write(pcm_va)

    print(f"PAULA SFX+VOICES OK: {n_lz}/{n_pr}/{n_ms}/{n_bm} | GLOSY: {n_ve}, {n_vk}, {n_vv}, {n_va}")

    asm = f"""        section code,code
fs2_audio_init:
        clr.w   fs2_sfx_timer
        clr.w   fs2_vox_timer
        move.w  #$000c,$dff096          ; wylacz DMA AUD2 (glosy) i AUD3 (SFX)
        rts

fs2_paula_latch_wait:
        move.b  $dff006,d0
.pw1:   cmp.b   $dff006,d0
        beq.s   .pw1
        move.b  $dff006,d0
.pw2:   cmp.b   $dff006,d0
        beq.s   .pw2
        rts

; --- KANAL 3 (AUD3 $dff0d0): EFEKTY BRONI, RAKIET I EKSPLOZJI 28 kHz ---
fs2_play_laser_sfx:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0008,$96(a6)
        bsr.w   fs2_paula_latch_wait
        tst.w   fs2_wpn_primary
        bne.s   .pl_prm
        move.l  #fs2_sfx_laser,$d0(a6)
        move.w  #{len(pcm_lz)//2},$d4(a6)
        move.w  #126,$d6(a6)
        bra.s   .pl_go
.pl_prm:move.l  #fs2_sfx_prom,$d0(a6)
        move.w  #{len(pcm_pr)//2},$d4(a6)
        move.w  #134,$d6(a6)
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

; --- KANAL 2 (AUD2 $dff0c0): DEDYKOWANY KANAL GLOSOW PILOTOW GTVA 22 kHz ---
fs2_play_voice_engage:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_v_eng,$c0(a6)
        move.w  #{len(pcm_ve)//2},$c4(a6)
        move.w  #322,$c6(a6)
        move.w  #64,$c8(a6)
        move.w  #$8004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$c0(a6)
        move.w  #2,$c4(a6)
        move.w  #125,fs2_vox_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_kill:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_v_kil,$c0(a6)
        move.w  #{len(pcm_vk)//2},$c4(a6)
        move.w  #322,$c6(a6)
        move.w  #64,$c8(a6)
        move.w  #$8004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$c0(a6)
        move.w  #2,$c4(a6)
        move.w  #95,fs2_vox_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_victory:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_v_vic,$c0(a6)
        move.w  #{len(pcm_vv)//2},$c4(a6)
        move.w  #322,$c6(a6)
        move.w  #64,$c8(a6)
        move.w  #$8004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$c0(a6)
        move.w  #2,$c4(a6)
        move.w  #125,fs2_vox_timer
        movem.l (sp)+,d0/a6
        rts

fs2_play_voice_alert:
        movem.l d0/a6,-(sp)
        lea     $dff000,a6
        move.w  #$0004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_v_alr,$c0(a6)
        move.w  #{len(pcm_va)//2},$c4(a6)
        move.w  #322,$c6(a6)
        move.w  #64,$c8(a6)
        move.w  #$8004,$96(a6)
        bsr.w   fs2_paula_latch_wait
        move.l  #fs2_sfx_silence,$c0(a6)
        move.w  #2,$c4(a6)
        move.w  #105,fs2_vox_timer
        movem.l (sp)+,d0/a6
        rts

fs2_audio_tick:
        tst.w   fs2_sfx_timer
        ble.s   .au_vx
        subq.w  #1,fs2_sfx_timer
        bne.s   .au_vx
        move.w  #$0008,$dff096
        clr.w   $dff0d8
.au_vx: tst.w   fs2_vox_timer
        ble.s   .au_dn
        subq.w  #1,fs2_vox_timer
        bne.s   .au_dn
        move.w  #$0004,$dff096
        clr.w   $dff0c8
.au_dn: rts

        even
fs2_sfx_timer:  dc.w 0
fs2_vox_timer:  dc.w 0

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
        even
fs2_sfx_v_vic:  incbin "sfx_v_vic.pcm"
        even
fs2_sfx_v_alr:  incbin "sfx_v_alr.pcm"
"""
    with open("fs2_game/fs2_audio.i", "w") as f:
        f.write(asm)

if __name__ == "__main__":
    build_clean_audio()
