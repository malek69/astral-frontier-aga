#!/usr/bin/env python3
"""
Importer oryginalnych misji Solaris v3.0.2 (11.fs2 .. 28.fs2) oraz dialogow VN
(m11_vn.txt .. m28_vn.txt) do data/m10.pak .. data/m27.pak (1024 B kazdy).
Zachowuje polskie odprawy w m00.pak .. m09.pak.
"""
import os
import re

MIS_DIR = "packs/slrs-core/data/missions"
FIC_DIR = "packs/slrs-core/data/fiction"
DATA_DIR = "data"


def clean_ascii(s: str, limit: int = 62) -> bytes:
    s = s.upper()
    s = re.sub(r"[^A-Z0-9 .,:!?'-]+", " ", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s[:limit].encode("ascii")


def extract_vn_lines(m_num: int, max_lines: int = 10) -> list[str]:
    p = os.path.join(FIC_DIR, f"m{m_num}_vn.txt")
    if not os.path.exists(p):
        return []
    out = []
    for raw in open(p, encoding="utf-8", errors="ignore"):
        line = raw.strip()
        if not line.startswith('"'):
            continue
        parts = re.findall(r'"([^"]*)"', line)
        if len(parts) >= 2 and parts[0].upper() not in ("MESSAGE INBOX",):
            speaker = parts[0].strip().upper()
            text = parts[1].strip().upper()
            if text:
                full = f"{speaker}: {text}"
                while full and len(out) < max_lines:
                    chunk = full[:60]
                    if len(full) > 60:
                        sp = chunk.rfind(" ")
                        if sp > 20:
                            chunk = chunk[:sp]
                    out.append(chunk.strip())
                    full = full[len(chunk):].strip()
        if len(out) >= max_lines:
            break
    return out[:max_lines]


def extract_mission_goals(m_num: int) -> tuple[str, str, str]:
    p = os.path.join(MIS_DIR, f"{m_num}.fs2")
    if not os.path.exists(p):
        return (f"MISJA {m_num}", "CEL 1  WYELIMINOWAC SILY WROGA", "CEL 2  PRZETRWANIE ESKADRY")
    text = open(p, encoding="utf-8", errors="ignore").read()
    mt = re.search(r'\$Name:\s*XSTR\("([^"]+)"', text)
    title = f"{m_num}. {mt.group(1).upper()}" if mt else f"{m_num}. SOLARIS"
    i0 = text.find("#Goals")
    i1 = text.find("#Waypoints", i0 if i0 >= 0 else 0)
    gblk = text[i0:i1] if (i0 >= 0 and i1 > i0) else ""
    gtexts = re.findall(r'\$Message:\s*XSTR\("([^"]+)"', gblk)
    g1 = f"CEL 1  {gtexts[0].upper()}" if len(gtexts) >= 1 else "CEL 1  WYKONAC ZADANIE BOJOWE"
    g2 = f"CEL 2  {gtexts[1].upper()}" if len(gtexts) >= 2 else "CEL 2  OCHRONA FLOTY SOLARIS"
    return (title, g1, g2)


def main():
    updated = 0
    for m_num in range(11, 29):
        pak_idx = m_num - 1  # m11 -> m10.pak .. m28 -> m27.pak
        pak_path = os.path.join(DATA_DIR, f"m{pak_idx:02d}.pak")
        buf = bytearray(1024)
        title, g1, g2 = extract_mission_goals(m_num)
        act = "AKT II SOLARIS" if m_num <= 20 else "AKT III SOLARIS"

        buf[0:4] = b"SLRM"
        tb = clean_ascii(title, 31)
        buf[4:4+len(tb)] = tb
        ab = clean_ascii(act, 27)
        buf[36:36+len(ab)] = ab
        g1b = clean_ascii(g1, 62)
        buf[64:64+len(g1b)] = g1b
        g2b = clean_ascii(g2, 62)
        buf[128:128+len(g2b)] = g2b

        lines = extract_vn_lines(m_num, 10)
        if not lines:
            lines = [f"DOWODZTWO: {title}", g1, g2]
        for r, ln in enumerate(lines[:10]):
            lb = clean_ascii(ln, 62)
            buf[324+r*64:324+r*64+len(lb)] = lb

        open(pak_path, "wb").write(buf)
        updated += 1
        print(f"OK {pak_path}: {title} | {len(lines)} linii VN | cele: {bool(g1)}")
    print(f"Zaktualizowano {updated} plikow m10.pak..m27.pak z oryginalnego Solaris v3.0.2!")


if __name__ == "__main__":
    main()
