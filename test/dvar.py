"""Find what points at a string value (a dvar's current value) in the game's own data."""
import sys, os, struct, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
import numpy as np
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid); want = sys.argv[1].encode()
img = []; a = 0x140000000; m = mem.MBI()
while mem.k.VirtualQueryEx(h, a, mem.ctypes.byref(m), mem.ctypes.sizeof(m)) and m.abase == 0x140000000:
    if m.state == 0x1000 and m.prot & 0xCC: img.append((m.base, m.size))
    a = m.base + m.size
at = []
for b, s in [(b, s) for b, s, p, t in mem.regions(h) if p & 4] + img:
    for o in range(0, s, 1 << 24):
        d = mem.read(h, b + o, min(1 << 24, s - o))
        for x in re.finditer(want + b"\0", d): at.append(b + o + x.start())
for x in at[:40]: print("string", hex(x), mem.read(h, x - 24, 48))
print(len(at)); hs = np.array(sorted(at), "<u8")
for b, s in img + [(b, s) for b, s, p, t in mem.regions(h) if p & 4]:
    for o in range(0, s, 1 << 24):
        d = mem.read(h, b + o, min(1 << 24, s - o)); v = np.frombuffer(d[:len(d) // 8 * 8], "<u8")
        for i in np.nonzero(np.isin(v, hs))[0]:
            p = b + o + int(i) * 8; print("pointer at", hex(p), "to", hex(int(v[i])))
            e = mem.read(h, p - 0x40, 0xA0)
            for j in range(0, 0xA0, 16): print("   ", hex(p - 0x40 + j), e[j:j + 16].hex())
