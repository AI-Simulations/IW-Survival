import sys, os, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and "iw7-survival" in (p.info["exe"] or "")); h = mem.open_(pid)
a = int(sys.argv[1], 16); d = mem.read(h, a, int(sys.argv[2], 16))
for i in range(0, len(d), 16):
    w = struct.unpack_from("<4I", d, i); f = struct.unpack_from("<4f", d, i)
    if any(w): print("%x +%03x" % (a + i, i), " ".join("%08x" % x for x in w), " ".join("%.4g" % x if 1e-4 < abs(x) < 1e6 else "." for x in f))
