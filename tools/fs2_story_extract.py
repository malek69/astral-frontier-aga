#!/usr/bin/env python3
import glob, os, re, shutil, struct, subprocess

VP_DIR = "/home/malek69/Games/Heroic/Freespace 2"
NUM_FRAMES = 64

PL_MAP = str.maketrans({
    "Ą": "A", "Ć": "C", "Ę": "E", "Ł": "L", "Ń": "N", "Ó": "O", "Ś": "S", "Ź": "Z", "Ż": "Z",
    "ą": "A", "ć": "C", "ę": "E", "ł": "L", "ń": "N", "ó": "O", "ś": "S", "ź": "Z", "ż": "Z",
})

def clean_line(txt, max_len=36):
    s = txt.translate(PL_MAP).upper()
    s = re.sub(r"\$[A-Z0-9_]+", " ", s)
    s = re.sub(r"[^A-Z0-9 ]+", " ", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s[:max_len]

def wrap_lines(txt, width=35, max_lines=6):
    words = clean_line(txt, 400).split()
    lines = list()
    cur = ""
    for w in words:
        if len(cur) + len(w) + (1 if cur else 0) <= width:
            cur = (cur + " " + w).strip()
        else:
            if cur:
                lines.append(cur)
            cur = w[:width]
            if len(lines) >= max_lines:
                break
    if cur and len(lines) < max_lines:
        lines.append(cur)
    while len(lines) < max_lines:
        lines.append(" ")
    return lines[:max_lines]

def read_vp_entry(vp_dir, target_lower):
    for vp in sorted(glob.glob(os.path.join(vp_dir, "*.vp"))):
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
                if name.lower() == target_lower:
                    f.seek(off)
                    return f.read(sz)
    return None

def parse_tstrings(raw_bytes):
    if not raw_bytes:
        return {}
    txt = raw_bytes.decode("cp1250", "ignore")
    mapping = {}
    for m in re.finditer(r"(\d+)\s*,\s*\"([^\"]*)\"", txt):
        mapping[int(m.group(1))] = m.group(2)
    return mapping

def resolve_xstr(block_txt, tstrings):
    m = re.search(r"XSTR\(\s*\"([^\"]*)\"\s*,\s*(-?\d+)\s*\)", block_txt, re.S)
    if m:
        en_txt, idx = m.group(1), int(m.group(2))
        return tstrings.get(idx, en_txt)
    m2 = re.search(r"\"([^\"]+)\"", block_txt)
    return m2.group(1) if m2 else block_txt

def extract_mve_video(vp_dir, out_bin_path):
    """Konwertuje fragment akcji z Intro.mve (od 38s) na 64-klatkowe plynne wideo 160x100 z ditheringiem AGA."""
    mve_candidates = glob.glob(os.path.join(vp_dir, "**", "Intro.mve"), recursive=True) + \
                     glob.glob(os.path.join(vp_dir, "**", "intro.mve"), recursive=True)
    tmp_dir = "/tmp/_fs2_mve_frames"
    shutil.rmtree(tmp_dir, ignore_errors=True)
    os.makedirs(tmp_dir, exist_ok=True)

    frames_out = bytearray()
    if mve_candidates and shutil.which("ffmpeg"):
        mve_p = next(iter(mve_candidates))
        # Uzyj ditheringu Floyd-Steinberg w ffmpeg na 160x100, startujac od 38 sekundy (bitwa w kosmosie, bez logo Interplay)
        subprocess.run(
            [
                "ffmpeg", "-loglevel", "error", "-i", mve_p, "-ss", "38",
                "-vf", "fps=8,scale=160:100:flags=lanczos",
                "-frames:v", str(NUM_FRAMES), os.path.join(tmp_dir, "f_%03d.ppm")
            ],
            check=False
        )
        ppms = sorted(glob.glob(os.path.join(tmp_dir, "f_*.ppm")))
        # Dithering Bayera 4x4 do ramp palety AGA silnika (128..159 blekity/szarosci, 160..191 czerwienie/zloto)
        bayer = (
            (0, 8, 2, 10),
            (12, 4, 14, 6),
            (3, 11, 1, 9),
            (15, 7, 13, 5),
        )
        for ppm in ppms[:NUM_FRAMES]:
            with open(ppm, "rb") as f:
                f.readline()
                dims = f.readline().strip()
                while dims.startswith(b"#"):
                    dims = f.readline().strip()
                f.readline()
                rgb = f.read(160 * 100 * 3)
                if len(rgb) == 160 * 100 * 3:
                    for y in range(100):
                        for x in range(160):
                            off = (y * 160 + x) * 3
                            r, g, b = rgb[off], rgb[off+1], rgb[off+2]
                            dith = bayer[y & 3][x & 3] - 8
                            lum = max(0, min(255, ((r * 30 + g * 59 + b * 11) // 100) + dith))
                            if lum < 22:
                                idx = 0
                            elif r > g + 38 and r > b + 38:
                                idx = 168 + min(23, lum // 11)
                            else:
                                idx = 128 + min(31, lum // 8)
                            frames_out.append(idx)

    # Fallback proceduralny (64 klatki animacji 3D gwiazd i krazownika)
    while len(frames_out) < NUM_FRAMES * 160 * 100:
        f_idx = len(frames_out) // (160 * 100)
        for y in range(100):
            for x in range(160):
                sx = (x + f_idx * 3) % 160
                if ((sx * 37 + y * 17) % 293) == 0:
                    frames_out.append(255)
                elif 44 <= y <= 56 and abs(x - (20 + f_idx * 2)) < 28:
                    frames_out.append(154 if (x + y) & 1 else 142)
                else:
                    frames_out.append(0)

    shutil.rmtree(tmp_dir, ignore_errors=True)
    with open(out_bin_path, "wb") as f:
        f.write(frames_out[:NUM_FRAMES * 160 * 100])
    print(f"STORY VIDEO OK: {out_bin_path} ({os.path.getsize(out_bin_path)//1024} KB, {NUM_FRAMES} klatek 160x100 @ 8 FPS)")

def build_story_assets(vp_dir=VP_DIR, force_fallback=False):
    tstrings = {} if force_fallback else parse_tstrings(read_vp_entry(vp_dir, "tstrings.tbl"))
    cut_raw = None if force_fallback else read_vp_entry(vp_dir, "cutscenes.tbl")
    mis_raw = None if force_fallback else (read_vp_entry(vp_dir, "sm1-01.fs2") or read_vp_entry(vp_dir, "training-1.fs2"))

    intro_txt = "TRZYDZIESCI DWA LATA MINELY OD WIELKIEJ WOJNY A NOWE POKOLENIE DOROSLO DO WALKI O PRZETRWANIE"
    if cut_raw:
        ct = cut_raw.decode("cp1250", "ignore")
        m_int = re.search(r"\$Filename:\s*intro\.mve.*?\$Description:\s*(.*?)\$end_multi_text", ct, re.S | re.I)
        if m_int:
            intro_txt = resolve_xstr(m_int.group(1), tstrings)

    cmd_txt = "DOWODZTWO GTVA SEKTOR CAPELLA WYKRYTO OBECNOSC ESKADR SHIVAN W POBLIZU KRAZOWNIKA GTC FENRIS"
    mis_txt = "TWOIM ZADANIEM JEST PRZECHWYCENIE ZWIADOWCOW SF MARA I OBRONA JEDNOSTEK SOJUSZNICZYCH"

    if mis_raw:
        mt = mis_raw.decode("cp1250", "ignore")
        m_cb = re.search(r"#Command Briefing(.*?)#", mt, re.S | re.I)
        if m_cb:
            m_tx = re.search(r"\$Text:\s*(.*?)\$end_multi_text", m_cb.group(1), re.S | re.I)
            if m_tx:
                cmd_txt = resolve_xstr(m_tx.group(1), tstrings)
        m_mb = re.search(r"#Briefing(.*?)#", mt, re.S | re.I)
        if m_mb:
            m_tx = re.search(r"\$Text:\s*(.*?)\$end_multi_text", m_mb.group(1), re.S | re.I)
            if m_tx:
                mis_txt = resolve_xstr(m_tx.group(1), tstrings)

    intro_lines = wrap_lines(intro_txt, 36, 4)
    cmd_lines = wrap_lines(cmd_txt, 36, 5)
    mis_lines = wrap_lines(mis_txt, 36, 5)


    asm = [
        "; ============================================================================",
        "; MODUL FABULARNY: INTRO WIDEO 64 KLATKI + ODPRAWA DOWODZTWA + ODPRAWA MISJI",
        "; ============================================================================",
    ]
    for idx, ln in enumerate(intro_lines):
        asm.append(f"fs2_intro_l{idx}:   dc.b \"{ln}\",0")
    for idx, ln in enumerate(cmd_lines):
        asm.append(f"fs2_cmd_l{idx}:     dc.b \"{ln}\",0")
    for idx, ln in enumerate(mis_lines):
        asm.append(f"fs2_mis_l{idx}:     dc.b \"{ln}\",0")
    asm.append("        even")
    asm.append("        section fs2_story_p,data_p")
    asm.append("        even")
    asm.append("        section code,code")

    with open("fs2_game/fs2_story_data.i", "w") as f:
        f.write("\n".join(asm) + "\n")
    print("STORY TEXTS OK: fs2_game/fs2_story_data.i")

if __name__ == "__main__":
    build_story_assets()
