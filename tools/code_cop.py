#!/usr/bin/env python3
import re, pathlib, subprocess, tempfile, os, struct

def run_audit():
    root = pathlib.Path(__file__).resolve().parent.parent
    slv = "".join(x.read_text() for x in [root/"engine/whdload_slave.s"] + sorted((root/"engine").glob("whd_*.i")) if x.exists())
    errs = []
    mapped = set(int(x) for x in re.findall(r"move\.w\s+#(-\d+),d0", slv))
    for p in sorted(root.rglob("*")):
        if p.suffix not in (".s", ".i") or any(x in p.parts for x in ("releases", "build")): continue
        for i, l in enumerate(p.read_text(errors="ignore").splitlines(), 1):
            m = re.search(r"jsr\s+(-\d+)\(a6\)", l)
            if m and int(m.group(1)) not in mapped:
                errs.append(f"[LVO] {p.relative_to(root)}:{i} niezmapowane jsr {m.group(1)}(a6)")
    b = re.split(r"move\.w\s+#\$00e0", slv.split("build_aga_copper:")[1])[0] if "build_aga_copper:" in slv else ""
    exp_off = len(re.findall(r"move\.l\s+#\$", b)) * 4
    m_cop = re.search(r"COP_B\+(\d+)", slv)
    if m_cop and int(m_cop.group(1)) != exp_off:
        errs.append(f"[COP] COP_B+{m_cop.group(1)} != oczekiwane COP_B+{exp_off}")
    if "resload_Relocate" in slv and "lea     _rtags(pc),a1" not in slv:
        errs.append("[SLAVE] resload_Relocate bez lea _rtags(pc),a1 (brak WHDLTAG_CHIPPTR)")
    if "jsr     32(a3)" in slv:
        errs.append("[SLAVE] Bledny offset skoku jsr 32(a3) po resload_Relocate (powinno byc jsr (a3))")
    for lang_s in ("PL", "EN"):
        lha = root / f"releases/AstralFrontier_Solaris_AGA_{lang_s}.lha"
        if lha.exists():
            d = tempfile.mkdtemp()
            subprocess.run(["lha", f"xw={d}", str(lha)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            for r, _, fs in os.walk(d):
                for f in fs:
                    data = open(os.path.join(r, f), "rb").read()
                    if f.endswith(".slave") and (b"\x00\x00\x03\xec" in data[32 + struct.unpack(">I", data[28:32])[0]*4:]):
                        errs.append(f"[HUNK:{lang_s}] .slave zawiera HUNK_RELOC32!")
                    elif f == "AstralFrontier":
                        nh = struct.unpack(">I", data[8:12])[0]
                        szs = struct.unpack(f">{nh}I", data[20:20+nh*4])
                        tot_b = sum((w & 0x3FFFFFFF) * 4 for w in szs)
                        has_chip = any(w & 0x40000000 for w in szs)
                        if has_chip and "WHDLTAG_CHIPPTR" not in slv:
                            errs.append(f"[HUNK:{lang_s}] EXE ma HUNKF_CHIP, brak WHDLTAG_CHIPPTR!")
                        pos_h = 20 + nh * 4
                        for idx_h in range(nh):
                            th = struct.unpack(">I", data[pos_h:pos_h+4])[0] & 0x3FFFFFFF; pos_h += 4
                            bh = struct.unpack(">I", data[pos_h:pos_h+4])[0]; pos_h += 4 + bh*4
                            if th in (0x3E9, 0x3EA) and bh != (szs[idx_h] & 0x3FFFFFFF):
                                errs.append(f"[HUNK:{lang_s}] Skrocony hunk {idx_h}: hdr={szs[idx_h]&0x3FFFFFFF} != body={bh}")
                            while struct.unpack(">I", data[pos_h:pos_h+4])[0] != 0x3F2:
                                rt_h = struct.unpack(">I", data[pos_h:pos_h+4])[0]; pos_h += 4
                                if rt_h == 0x3EC:
                                    while True:
                                        c_h = struct.unpack(">I", data[pos_h:pos_h+4])[0]; pos_h += 4
                                        if c_h == 0: break
                                        pos_h += (c_h + 1) * 4
                            pos_h += 4
                        if tot_b > 0x600000:
                            errs.append(f"[RAM:{lang_s}] Suma hunkow {tot_b} B > ws_ExpMem!")
    print("CODE_COP:", "OK (0 bledow)" if not errs else "\n".join(errs))

if __name__ == "__main__":
    run_audit()
