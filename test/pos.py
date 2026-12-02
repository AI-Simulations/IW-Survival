"""Where the player's place (three floats) lies in the running game."""
import sys, os, struct
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and "iw7-survival" in (p.info["exe"] or "")); h = mem.open_(pid)
x, y, z = map(float, sys.argv[1:4]); m = mem.MBI(); a = 0
while mem.k.VirtualQueryEx(h, a, mem.ctypes.byref(m), mem.ctypes.sizeof(m)):
    if m.state == 0x1000 and m.prot in (4, 0x40) and m.size < 1 << 30:
        try: d = np.frombuffer(mem.read(h, m.base, m.size)[: m.size & ~3], "<f4")
        except Exception: d = np.zeros(4, "f4")
        with np.errstate(all="ignore"): i = np.nonzero((np.abs(d[:-2] - x) < 0.6) & (np.abs(d[1:-1] - y) < 0.6) & (np.abs(d[2:] - z) < 3))[0]
        for k in i: print(hex(m.base + int(k) * 4), d[k:k + 3])
    a = m.base + m.size
    if a >= 0x7FFFFFFF0000: break
