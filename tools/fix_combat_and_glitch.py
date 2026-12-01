import re

p = "fs2_game/fs2_world.i"
s = open(p).read()

# 1. Zabezpiecz rzutowanie wierzcholkow statkow przed przepelnieniem divs.w (eliminuje niebieski glitch ekranu!)
# W petli rzutowania statku zwieksz minimalne Z (rz >= 56) i przytnij wspolrzedne ekranowe do [-380..+380]
s_new, n_z = re.subn(
    r"(cmp\.w\s+#(?:16|20|24|32),d([0-7])\s*\n\s*blt\.[sw]\s+)",
    r"cmp.w   #56,d\2\n        blt.w   ",
    s
)

# Przytnij wszystkie zapisy do fs2_proj_verts (move.w d3,(a1)+ / move.w d4,(a1)+) do bezpiecznego zakresu [-360..360]
lines = s_new.splitlines()
out = list()
in_proj = False
for line in lines:
    if "fs2_proj_verts" in line and "lea" in line:
        in_proj = True
    if in_proj and re.match(r"\s*move\.w\s+d([34]),\(a1\)\+", line):
        reg = re.match(r"\s*move\.w\s+d([34]),\(a1\)\+", line).group(1)
        out.append(f"        cmp.w   #380,d{reg}")
        out.append(f"        ble.s   .clp_hi_{len(out)}")
        out.append(f"        move.w  #380,d{reg}")
        out.append(f".clp_hi_{len(out)}:")
        out.append(f"        cmp.w   #-380,d{reg}")
        out.append(f"        bge.s   .clp_lo_{len(out)}")
        out.append(f"        move.w  #-380,d{reg}")
        out.append(f".clp_lo_{len(out)}:")
        out.append(line)
        if reg == "4":
            in_proj = False
        continue
    out.append(line)
s_new = "\n".join(out) + "\n"

# 2. Napraw szybkosc pociskow i naprowadzanie rakiety (16.16 fixed-point: 1 jednostka >>14 = 16384 = $4000)
# Wektor predkosci pocisku musi miec ~45 jednostek >>14 na klatke, zeby doleciec do celu na dystansie 700 w ~15 klatek!
s_new = s_new.replace(
    "        asr.w   #2,d1\n        asr.w   #2,d4\n        asr.w   #2,d2",
    "        asr.w   #1,d1\n        asr.w   #1,d4\n        asr.w   #1,d2"
)

# Napraw naprowadzanie rakiety (OWNER == 2): kierunek znormalizowany do predkosci ~64/klatke
old_homing = """        move.l  (a2),d0
        sub.l   (a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #3,d0
        move.w  d0,12(a1)
        move.l  4(a2),d0
        sub.l   4(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #3,d0
        move.w  d0,14(a1)
        move.l  8(a2),d0
        sub.l   8(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #3,d0
        move.w  d0,16(a1)"""

new_homing = """        move.l  (a2),d0
        sub.l   (a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .mx_hi
        move.w  #96,d0
.mx_hi: cmp.w   #-96,d0
        bge.s   .mx_lo
        move.w  #-96,d0
.mx_lo: move.w  d0,12(a1)

        move.l  4(a2),d0
        sub.l   4(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .my_hi
        move.w  #96,d0
.my_hi: cmp.w   #-96,d0
        bge.s   .my_lo
        move.w  #-96,d0
.my_lo: move.w  d0,14(a1)

        move.l  8(a2),d0
        sub.l   8(a1),d0
        asr.l   #8,d0
        asr.l   #6,d0
        asr.w   #2,d0
        cmp.w   #96,d0
        ble.s   .mz_hi
        move.w  #96,d0
.mz_hi: cmp.w   #-96,d0
        bge.s   .mz_lo
        move.w  #-96,d0
.mz_lo: move.w  d0,16(a1)"""

if old_homing in s_new:
    s_new = s_new.replace(old_homing, new_homing)

# 3. Upewnij sie, ze kazdy pocisk gracza (OWNER 0 lub 2) sprawdza kolizje ze wszystkimi wrogami w promieniu 950 jednostek
s_new = s_new.replace("cmp.w   #850,d0", "cmp.w   #950,d0")
s_new = s_new.replace("cmp.w   #850,d1", "cmp.w   #950,d1")
s_new = s_new.replace("cmp.w   #850,d2", "cmp.w   #950,d2")

open(p, "w").write(s_new)
print("OK: Naprawiono klipowanie wierzcholkow (brak glitcha) oraz szybkosc/trafienia pociskow.")
