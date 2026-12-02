"""Count pages by protection and look for ScriptFile-like structs: name ptr, clen < len, buffer ptr, bytecode ptr, whatever the data looks like."""
import sys, os, struct, time, pickle
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, numpy as np, psutil, ctypes
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid); t0 = time.time()
tot = {}; a = 0; m = mem.MBI(); regs = []
while mem.k.VirtualQueryEx(h, a, ctypes.byref(m), ctypes.sizeof(m)):
    if m.state == 0x1000:
        key = (hex(m.prot), hex(m.type)); tot[key] = tot.get(key, 0) + m.size
        if not m.prot & 0x101 and m.prot in (2, 4, 8, 0x40): regs.append((m.base, m.size, m.prot))
    a = m.base + m.size
    if a >= 0x7FFFFFFF0000: break
print({k: v >> 20 for k, v in tot.items()}, len(regs), flush=True)
found = []
for base, size, prot in regs:
    for o in range(0, size, 1 << 26):
        b = mem.read(h, base + o, min(1 << 26, size - o)); q = np.frombuffer(b[:len(b) // 8 * 8], dtype="<u8")
        if len(q) < 8: continue
        d = q.view("<u4").reshape(-1, 2); n = len(q) - 4
        name, buf, bc = q[:n], q[3:n + 3], q[4:n + 4]; cl, ln, bl, pad = d[1:n + 1, 0], d[1:n + 1, 1], d[2:n + 2, 0], d[2:n + 2, 1]
        ok = (pad == 0) & (cl > 16) & (ln > 16) & (cl < 1 << 21) & (ln < 1 << 22) & (cl <= ln + 64) & (bl > 4) & (bl < 1 << 21) & (name > 0x10000) & (name < 1 << 47) & (buf > 0x10000) & (buf < 1 << 47) & (bc > 0x10000) & (bc < 1 << 47) & (buf != name)
        for j in np.nonzero(ok)[0]:
            s = mem.read(h, int(name[j]), 80).split(b"\0")[0]
            if not s or not all(32 <= c < 127 for c in s): continue
            found.append((base + o + int(j) * 8, s, int(cl[j]), int(ln[j]), int(bl[j]), int(buf[j]), int(bc[j])))
print("structs", len(found), "%.0fs" % (time.time() - t0)); pickle.dump(found, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "scripts.pkl"), "wb"))
named = [f for f in found if f[1] and all(32 <= c < 127 for c in f[1])]
print("named", len(named))
for f in named[:60]: print(hex(f[0]), f[1], f[2:5], hex(f[5]), hex(f[6]), mem.read(h, f[5], 8).hex())
