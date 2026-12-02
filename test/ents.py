"""Dump the loaded level's entity text from the game's data memory."""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid); out = sys.argv[1]
import ctypes
a = 0; m = mem.MBI(); best = None; hits = {}
while mem.k.VirtualQueryEx(h, a, ctypes.byref(m), ctypes.sizeof(m)):
    if m.state == 0x1000 and m.prot & 0xFF in (4, 0x40, 2) and not m.prot & 0x100:
        for o in range(0, m.size, 1 << 25):
            b = mem.read(h, m.base + o, min(1 << 25, m.size - o)); i = b.find(b"actor_enemy")
            while i >= 0:
                hits.setdefault((m.base + o + i) >> 22, []).append(m.base + o + i); i = b.find(b"actor_enemy", i + 1)
    a = m.base + m.size
    if a >= 0x7FFFFFFF0000: break
for key, l in sorted(hits.items()): print(hex(l[0]), len(l), mem.read(h, l[0] - 120, 300))
if hits:
    l = max(hits.values(), key=len); s = l[0]
    while True:
        b = mem.read(h, s - 4096, 4096)
        if not b or b"\0" in b: s -= len(b) - b.rfind(b"\0") - 1 if b else 0; break
        s -= 4096
    d = b""
    while b"\0" not in d and len(d) < 1 << 25: d += mem.read(h, s + len(d), 1 << 16)
    d = d.split(b"\0")[0]; open(out, "wb").write(d); print("ents", hex(s), len(d))
