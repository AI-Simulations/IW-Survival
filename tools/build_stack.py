"""Makes the .stack files: the game's own scripts' tables of names with one call turned to the mod's scripts.
2869.stack: gameskill's three calls of 2961::_id_9D27 go to 2613::_id_9D27 (cheats);
<level>.stack: the level's first call of utility::_id_116CB goes to 2614::_id_116CB (the wave mode's arena).
Usage: build_stack.py <dump folder> <output folder>. Layout: length, original lengths, data."""
import sys, os, struct, zlib
def make(src, name, old, new, times):
    d = open(os.path.join(sys.argv[1], src), "rb").read(); i = d.index(b"\0") + 1; c, l, b = struct.unpack_from("<III", d, i); s = zlib.decompress(d[i + 12:i + 12 + c])
    old, new = struct.pack("<II", *old), struct.pack("<II", *new); assert s.count(old) == times, (src, s.count(old))
    z = zlib.compress(s.replace(old, new), 9)
    open(os.path.join(sys.argv[2], name + ".stack"), "wb").write(struct.pack("<IIII", len(z), c, l, b) + z); print(name, "stack", len(z), "was", c, l, b)
make("europa/2869.gscbin", "2869", (2961, 0x9D27), (2613, 0x9D27), 3)
for m in ("moon_port", "phstreets", "titan", "rogue", "prisoner", "yard"): n = "scripts~sp~maps~%s~%s" % (m, m); make(m + "/" + n + ".gscbin", n, (2961, 0x116CB), (2614, 0x116CB), 1)
