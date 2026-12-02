"""File and zone names in the stopped game's memory that the folder does not have."""
import sys, os, re, collections
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
G = r"E:\ports\iw7-survival\test\game"
have = set(n.lower() for _, _, f in os.walk(G) for n in f)
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid)
img = []; a = 0x140000000; m = mem.MBI()
while mem.k.VirtualQueryEx(h, a, mem.ctypes.byref(m), mem.ctypes.sizeof(m)) and m.abase == 0x140000000:
    if m.state == 0x1000 and m.prot & 0xCC: img.append((m.base, m.size))
    a = m.base + m.size
out = collections.defaultdict(list)
for b, s in [(b, s) for b, s, p, t in mem.regions(h) if p & 4] + img:
    for o in range(0, s, 1 << 24):
        d = mem.read(h, b + o, min(1 << 24, s - o))
        for x in re.finditer(rb"[\x20-\x7e]{0,120}\.(?:ff|pak|sabl|sabs)\0", d): out[x.group()[:-1].decode()].append(b + o + x.start())
for n, v in sorted(out.items()):
    if re.search(r"\.(ff|pak|sabl|sabs)$", n):
        if os.path.basename(n.replace("/", os.sep)).lower() not in have: print("FILE", repr(n), [hex(q) for q in v[:3]])
