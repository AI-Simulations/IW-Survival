import sys, os, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and "iw7-survival" in (p.info["exe"] or "")); h = mem.open_(pid)
a = int(sys.argv[1], 16); d = mem.read(h, a, int(sys.argv[2], 16))
for i in range(0, len(d), 8):
    v = struct.unpack_from("<Q", d, i)[0]; t = b""
    if 0x10000 < v < 0x7FFFFFFF0000:
        try: t = mem.read(h, v, 48).split(b"\0")[0]
        except Exception: pass
    print(hex(a + i), "%016x" % v, t)
