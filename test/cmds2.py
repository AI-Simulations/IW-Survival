import re, struct
import numpy as np
d = open(r"E:\ports\iw7-survival\dump\image.bin", "rb").read(); B = 0x140000000
def ctx(a, n=200): print(hex(a), d[a - B - n:a - B + n])
for a in (0x1414a2cc0, 0x1414a1280, 0x141438754, 0x141501580): ctx(a, 160)
v = np.frombuffer(d[:len(d) // 8 * 8], "<u8")
def ptrs(s): 
    r = []
    for x in re.finditer(rb"\0" + re.escape(s) + rb"\0", d):
        r += [(hex(B + x.start() + 1), hex(B + int(i) * 8)) for i in np.nonzero(v == B + x.start() + 1)[0]]
    return r
for s in (b"noclip", b"notarget", b"god", b"fast_restart", b"exec", b"map", b"disconnect", b"sv_cheats", b"loadgame_continue_missionfailed", b"profile_difficultyLoad", b"set", b"timescale", b"cg_fov"): print(s, ptrs(s)[:6])
