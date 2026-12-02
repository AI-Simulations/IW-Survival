import sys, os, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and "iw7-survival" in (p.info["exe"] or "")); h = mem.open_(pid)
open(sys.argv[1], "wb").write(mem.read(h, 0x143c660d0, 0x400) + mem.read(h, 0x143beb760, 0x8000))
