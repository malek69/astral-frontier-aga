import math

def build_subobject(kind="turret", radius=140, height=38, tex_bank=2):
    verts, tris = [], []
    if kind == "radar":
        ro, ri = int(radius), int(radius * 0.6)
        for i in range(8):
            a = (2.0 * math.pi * i) / 8.0
            verts += [[round(ro*math.cos(a)), 12, round(ro*math.sin(a))], [round(ri*math.cos(a)), -12, round(ri*math.sin(a))]]
        for i in range(8):
            n = (i + 1) % 8
            tris += [[i*2, n*2, n*2+1, 1,1, 62,1, 62,62, int(tex_bank), 13], [i*2, n*2+1, i*2+1, 1,1, 62,62, 1,62, int(tex_bank), 11]]
    else:
        w, h, bl = int(radius * 0.3), int(height), int(radius * 0.7)
        verts = [[-w,0,-w],[w,0,-w],[w,0,w],[-w,0,w],[-int(w*.6),h,-int(w*.6)],[int(w*.6),h,-int(w*.6)],[int(w*.6),h,int(w*.6)],[-int(w*.6),h,int(w*.6)],[-10,int(h*.7),bl],[10,int(h*.7),bl]]
        for i0, i1, i2, sh in [(0,1,5,14),(0,5,4,14),(1,2,6,12),(1,6,5,12),(2,3,7,10),(2,7,6,10),(3,0,4,12),(3,4,7,12),(4,5,6,15),(6,7,9,15)]:
            tris.append([i0, i1, i2, 1,1, 62,1, 62,62, int(tex_bank), sh])
    return {"verts": verts, "tris": tris}
