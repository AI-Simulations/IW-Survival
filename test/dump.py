"""Dump every ScriptFile of the running game's asset pool (launch build) as gscbin."""
import sys, os, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid)
out = sys.argv[1]; os.makedirs(out, exist_ok=True); POOL = 0x14370aba0; at = POOL; n = bad = 0
# walk back to the pool's start, then forward
while True:
    s = mem.read(h, at - 0x28, 0x28); nm, cl, ln, bl, pad, buf, bc = struct.unpack("<QIIIIQQ", s)
    if pad or not (buf and bc and 0 < cl < 1 << 22 and 0 < bl < 1 << 22) : break
    at -= 0x28
print("pool from", hex(at), "head", mem.read(h, at - 0x28, 0x28).hex())
idx = 0; empty = 0
while idx < 4096:
    s = mem.read(h, at + idx * 0x28, 0x28); nm, cl, ln, bl, pad, buf, bc = struct.unpack("<QIIIIQQ", s); idx += 1
    if not (buf > 0x10000 and bc > 0x10000 and 0 < cl < 1 << 22 and 0 < bl < 1 << 22): empty += 1; continue
    empty = 0; name = mem.read(h, nm, 100).split(b"\0")[0].decode("latin1"); b = mem.read(h, buf, cl); c = mem.read(h, bc, bl)
    if len(b) != cl or len(c) != bl or b[0] != 0x78: bad += 1; continue
    p = os.path.join(out, name.replace("/", "~") + ".gscbin"); open(p, "wb").write(name.encode() + b"\0" + struct.pack("<III", cl, ln, bl) + b + c); n += 1
print(n, "scripts,", bad, "bad, last index", idx - empty)
