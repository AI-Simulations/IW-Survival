"""Where the loaded scripts' bytecode lies, and the memory around it."""
import sys, os, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and "iw7-survival" in (p.info["exe"] or "")); h = mem.open_(pid)
d = mem.read(h, 0x14370ABA0, 2048 * 0x28); rows = []
for i in range(2048):
    if not 0xb40000000 < struct.unpack_from("<Q", d, i * 0x28 + 0x20)[0] < 0xb60000000: continue
    n, c, s, b, buf, bc = struct.unpack_from("<QiiixxxxQQ", d, i * 0x28)
    if buf and bc and 0 < c < 1 << 24 and n: rows.append((bc, b, i, mem.read(h, n, 80).split(b"\0")[0].decode("latin1"), c, s))
rows.sort(); print(len(rows), "scripts")
prev = None
for bc, b, i, n, c, s in rows:
    if prev is None or bc - prev > 0x1000: print("---- gap", hex(bc - prev) if prev else 0)
    if prev is None or bc - prev > 0x1000 or "-v" in sys.argv: print(hex(bc), b, i, n)
    prev = bc + b
print("end", hex(prev))
m = mem.MBI(); a = rows[0][0] & ~0xFFF
for x in (rows[0][0], prev):
    mem.k.VirtualQueryEx(h, x, mem.ctypes.byref(m), mem.ctypes.sizeof(m)); print(hex(x), "region", hex(m.base), hex(m.size), "alloc", hex(m.abase), hex(m.state), hex(m.prot), hex(m.type))
    tail = mem.read(h, x, 64); print(tail.hex())
end = (m.base + m.size); z = mem.read(h, max(prev, end - (1 << 22)), min(1 << 22, end - prev)); t = len(z) - len(z.rstrip(b"\0")); print("zero bytes at the end of the region", hex(t))
open("E:/ports/iw7-survival/dump/scripts.txt", "w").write("\n".join("%x %d %d %s %d %d" % r for r in rows))
