"""Every model the running game has loaded, from its model table (launch build). usage: models.py <out>"""
import sys, os, re, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid); AT, STEP = 0x14222ab18, 0x50; out = set()
for way in (1, -1):
    a, bad = AT, 0
    while bad < 200:
        p, = struct.unpack("<Q", mem.read(h, a, 8) or b"\0" * 8); s = mem.read(h, p, 80).split(b"\0")[0] if p > 0x10000 else b""
        if re.fullmatch(rb"[a-z0-9_@:*#-]{3,78}", s): out.add(s.decode()); bad = 0
        else: bad += 1
        a += STEP * way
open(sys.argv[1], "w").write("\n".join(sorted(out))); print(len(out))
