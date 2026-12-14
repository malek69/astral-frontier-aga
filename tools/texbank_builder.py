import os

def build_texbank_128(out_path):
    tb = bytearray(65536)
    for y in range(128):
        for x in range(128):
            lx, ly = x & 15, y & 15

            # Bank 0: Solaris (x<64,y<64: plyty; x>=64,y<64: pasy TF-55 + kratki; y>=64: iluminatory okretow)
            c0 = 152 if ((x // 16 + y // 16) & 1) else 140
            if lx == 0 or ly == 0: c0 = 128
            elif lx == 1 or ly == 1: c0 = 155
            elif lx in (3, 13) and ly in (3, 13): c0 = 130
            if x >= 64 and y < 64:
                if 20 <= y <= 26 or 38 <= y <= 41: c0 = 155       # bialo-srebrne pasy taktyczne TF-55
                elif 46 <= y <= 56 and (x & 3) == 0: c0 = 224     # kratki chlodnic na skrzydlach
            if y >= 64 and ly in (6, 7, 8) and lx in (4, 5, 10, 11):
                c0 = 155                                          # okna iluminatorow okretow liniowych
            tb[0 * 16384 + y * 128 + x] = c0

            # Bank 1: Qahtadnan (x<64,y<64: karmazyn; x>=64,y<64: pasy bojowe; y>=64: ogniste iluminatory)
            c1 = 176 if ((x // 16 + y // 16) & 1) else 163
            if lx == 0 or ly == 0: c1 = 160
            elif lx == 1 or ly == 1: c1 = 182
            if x >= 64 and y < 64:
                if 20 <= y <= 27: c1 = 188                        # pomaranczowo-zloty pas bojowy
                elif 44 <= y <= 56 and (x & 3) == 0: c1 = 224     # grafitowe kratki pancerza
            if y >= 64 and ly in (6, 7, 8) and lx in (4, 5, 10, 11):
                c1 = 188                                          # ogniste iluminatory burtowe
            tb[1 * 16384 + y * 128 + x] = c1

            # Bank 2: Ciemne szklo owiewki kabiny z podwojnym ukosnym blaskiem
            c2 = 224
            diag = (x - y) & 63
            if 10 <= diag <= 14: c2 = 152
            elif 18 <= diag <= 19: c2 = 144
            tb[2 * 16384 + y * 128 + x] = c2

            # Bank 3: Ogniste stozki silnikow
            tb[3 * 16384 + y * 128 + x] = 190 if ((x + y) & 1) else 188

    with open(out_path, "wb") as f:
        f.write(tb)
    print(f"[OK] Zaktualizowano fs2_texbank.bin z oznaczeniami TF-55 i pasami bojowymi ({len(tb)} B)")

if __name__ == "__main__":
    build_texbank_128(os.path.expanduser("~/freespace2-thea1200/fs2_game/fs2_texbank.bin"))
