"""Dump every LuaFile asset of the running game: compiled scripts found by header, entries found by the pointers to them."""
import sys, os, struct, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil, re
import numpy as np
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid)
out = sys.argv[1]; os.makedirs(out, exist_ok=True)
heads = []; regs = [(b, s) for b, s, p, t in mem.regions(h) if p & 0x44 and s < 1 << 33]
img = []; a = 0x140000000; m = mem.MBI()
while mem.k.VirtualQueryEx(h, a, mem.ctypes.byref(m), mem.ctypes.sizeof(m)) and m.abase == 0x140000000:
    if m.state == 0x1000 and m.prot & 0xCC: img.append((m.base, m.size))
    a = m.base + m.size
print("image", len(img), sum(s for _, s in img) >> 20, "MB")
tot = 0
for b, s in regs:
    for o in range(0, s, 1 << 24):
        d = mem.read(h, b + o, min((1 << 24) + 8, s - o)); tot += len(d)
        for m in re.finditer(rb"\x1bLua", d[:(1 << 24) + 4]): heads.append(b + o + m.start())
heads = sorted(set(heads)); print("scanned %d MB, %d headers" % (tot >> 20, len(heads)), [hex(x) for x in heads[:6]])
hs = np.array(heads, "<u8"); found = {}
for b, s in img:
    for o in range(0, s, 1 << 24):
        d = mem.read(h, b + o, min(1 << 24, s - o)); a = np.frombuffer(d[:len(d) // 8 * 8], "<u8")
        for i in np.nonzero(np.isin(a, hs))[0]: found.setdefault(int(a[i]), []).append(b + o + int(i) * 8)
print(len(found), "pointed at"); n = 0; places = []
for buf, ps in found.items():
    for p in ps:
        e = mem.read(h, p - 0x18, 0x28)
        if len(e) < 0x28: continue
        nm, ln, st = struct.unpack("<QII", e[8:24])
        s = mem.read(h, nm, 120).split(b"\0")[0] if 0x10000 < nm < 1 << 47 else b""
        if s.endswith(b".lua") and 16 < ln < 1 << 23:
            open(os.path.join(out, s.decode().replace("/", "~").replace("\\", "~")), "wb").write(mem.read(h, buf, ln)); n += 1; places.append((p - 16, s.decode(), ln, st))
places.sort(); print(n, "files"); json = __import__("json"); json.dump(places, open(os.path.join(out, "_places.json"), "w"))
d = collections.Counter(b[0] - a[0] for a, b in zip(places, places[1:])); print("strides", d.most_common(3), [hex(p[0]) for p in places[:2]], "to", hex(places[-1][0]) if places else 0)
if not n:
    print(sorted(found)[:2])
    for buf, ps in list(found.items())[:4]: print(hex(buf), [(hex(p), mem.read(h, p - 0x20, 0x40).hex()) for p in ps[:2]], mem.read(h, buf, 64).hex())
