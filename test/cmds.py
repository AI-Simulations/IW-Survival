"""Console commands registered in the running game: walks the linked list {next, name, ...}."""
import sys, os, re, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and "iw7-survival" in (p.info["exe"] or "")); h = mem.open_(pid)
img = b""; a = 0x140000000; m = mem.MBI(); segs = []
while mem.k.VirtualQueryEx(h, a, mem.ctypes.byref(m), mem.ctypes.sizeof(m)) and m.abase == 0x140000000:
    if m.state == 0x1000: segs.append((m.base, mem.read(h, m.base, m.size)))
    a = m.base + m.size
print([(hex(b), hex(len(d))) for b, d in segs])
pickle = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "dump", "image.bin")
with open(pickle, "wb") as f:
    for b, d in segs: f.seek(b - 0x140000000); f.write(d)
def find(s):
    return [b + x.start() for b, d in segs for x in re.finditer(re.escape(s), d)]
for w in (b"noclip", b"notarget", b"god", b"ufo", b"give", b"demigod", b"setviewpos", b"updatesavegameavailable", b"profile_difficultyLoad", b"loadgame_continue_missionfailed", b"disconnect", b"map", b"sv_cheats", b"timescale", b"cg_fov", b"kill", b"exec", b"bind", b"set", b"seta", b"fast_restart", b"script_restart", b"cheat"):
    print(w, [hex(x) for x in find(b"\0" + w + b"\0")][:6])
