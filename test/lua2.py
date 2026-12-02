import sys, os, struct, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
import numpy as np
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid)
for a in (0x94d7346e0, 0x94d734820, 0x94d748570, 0x94d76de10):
    d = mem.read(h, a - 0x40, 0x100); print(hex(a))
    for i in range(0, 0x100, 32): print("  ", d[i:i+32].hex(), "".join(chr(c) if 32 <= c < 127 else "." for c in d[i:i+32]))
# which regions hold any pointer near 0x94d734820
t = 0x94d734820
for b, s, p, ty in mem.regions(h):
    for o in range(0, s, 1 << 24):
        d = mem.read(h, b + o, min(1 << 24, s - o)); a = np.frombuffer(d[:len(d) // 8 * 8], "<u8")
        for i in np.nonzero((a >= t - 64) & (a <= t + 16))[0][:5]: print("ptr", hex(b + o + int(i) * 8), hex(int(a[i])), hex(p), hex(ty), mem.read(h, b + o + int(i) * 8 - 24, 48).hex())
