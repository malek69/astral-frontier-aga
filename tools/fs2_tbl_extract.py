import re, struct

VP_PATH = "/home/malek69/Games/Heroic/Freespace 2/Root_fs2.vp"

def read_vp_text(vp_path, target_name):
    with open(vp_path, "rb") as f:
        _, _, diroff, num = struct.unpack("<4sIII", f.read(16))
        f.seek(diroff)
        for _ in range(num):
            off, sz, nb, _ = struct.unpack("<II32sI", f.read(44))
            name = next(iter(nb.split(b"\x00"))).decode("ascii", "ignore")
            if name.lower() == target_name.lower():
                f.seek(off)
                return f.read(sz).decode("latin-1", "ignore")
    raise FileNotFoundError(target_name)

def extract_block(tbl_text, ship_name):
    m = re.search(rf"\$Name:\s*(?:XSTR\(\s*\")?{re.escape(ship_name)}.*?(?=\n\$Name:|\Z)", tbl_text, re.S | re.I)
    if not m:
        return {}
    blk = m.group(0)
    res = {}
    for line in blk.splitlines():
        clean = next(iter(line.partition(";"))).strip()
        if clean.startswith("$") and ":" in clean:
            k, v = clean.split(":", 1)
            res[k.strip()] = v.strip()
    return res

def num_first(val, default=0.0):
    m = re.search(r"[-+]?\d*\.?\d+", str(val))
    return float(m.group(0)) if m else default

def main():
    ships_txt = read_vp_text(VP_PATH, "ships.tbl")
    weps_txt = read_vp_text(VP_PATH, "weapons.tbl")

    herc = extract_block(ships_txt, "GTF Hercules")
    mara = extract_block(ships_txt, "SF Mara")
    fenris = extract_block(ships_txt, "GTC Fenris")
    subach = extract_block(weps_txt, "Subach HL-7")

    print("GTF Hercules -> Vel:", herc.get("$Max Velocity"), "Shields:", herc.get("$Shields"), "Hull:", herc.get("$Hitpoints"))
    print("SF Mara      -> Vel:", mara.get("$Max Velocity"), "Shields:", mara.get("$Shields"), "Hull:", mara.get("$Hitpoints"))
    print("GTC Fenris   -> Vel:", fenris.get("$Max Velocity"), "Hull:", fenris.get("$Hitpoints"))
    print("Subach HL-7  -> Vel:", subach.get("$Velocity"), "Wait:", subach.get("$Fire Wait"), "Dmg:", subach.get("$Damage"))

    mara_vel = max(14, int(round(num_first(mara.get("$Max Velocity", "75"), 75.0) * 0.45)))
    mara_hp = max(80, int(round(num_first(mara.get("$Hitpoints", "250"), 250.0) * 0.45)))
    herc_vel = max(14, int(round(num_first(herc.get("$Max Velocity", "65"), 65.0) * 0.45)))
    herc_hp = max(100, int(round(num_first(herc.get("$Hitpoints", "300"), 300.0) * 0.45)))
    fenris_hp = max(500, int(round(num_first(fenris.get("$Hitpoints", "10000"), 10000.0) * 0.1)))

    subach_wait = max(5, int(round(num_first(subach.get("$Fire Wait", "0.25"), 0.25) * 50.0)))
    subach_dmg = max(8, int(round(num_first(subach.get("$Damage", "15"), 15.0))))

    out = [
        "; ORYGINALNE STALE Z ships.tbl I weapons.tbl (Root_fs2.vp)",
        f"TBL_HERC_MAX_VEL    equ {herc_vel}",
        f"TBL_HERC_HULL       equ {herc_hp}",
        f"TBL_MARA_MAX_VEL    equ {mara_vel}",
        f"TBL_MARA_HULL       equ {mara_hp}",
        f"TBL_FENRIS_HULL     equ {fenris_hp}",
        f"TBL_SUBACH_WAIT     equ {subach_wait}",
        f"TBL_SUBACH_DMG      equ {subach_dmg}",
    ]
    with open("fs2_game/fs2_tables.i", "w") as f:
        f.write("\n".join(out) + "\n")

if __name__ == "__main__":
    main()
