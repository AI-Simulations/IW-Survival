"""Find script files in the running game's data memory: zlib streams, then the structures that point at them."""
import sys, os, re, zlib, struct, pickle, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, numpy as np, psutil
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid); t0 = time.time()
regs = [r for r in mem.regions(h) if r[2] & 0x04]; print(len(regs), sum(r[1] for r in regs) >> 20, "MB")
streams = {}
blobs = []
for base, size, prot, typ in regs:
    for o in range(0, size, 1 << 26):
        b = mem.read(h, base + o, min((1 << 26) + 65536, size - o)); blobs.append((base + o, min(1 << 26, size - o)))
        for m in re.finditer(rb"\x78[\x01\x5e\x9c\xda]", b):
            i = m.start()
            if i >= 1 << 26: break
            d = zlib.decompressobj()
            try: out = d.decompress(b[i:i + 64], 64)
            except zlib.error: continue
            if len(out) < 8: continue
            streams[base + o + i] = out
print("streams", len(streams), "%.0fs" % (time.time() - t0), flush=True)
keys = np.array(sorted(streams), dtype=np.uint64); found = []
for base, n in blobs:
    b = mem.read(h, base, n); a = np.frombuffer(b[:len(b) // 8 * 8], dtype=np.uint64)
    if not len(keys): break
    ix = np.searchsorted(keys, a); ix[ix == len(keys)] = 0
    for j in np.nonzero(keys[ix] == a)[0]:
        at = base + int(j) * 8; s = mem.read(h, at - 24, 40)
        if len(s) == 40:
            name, cl, ln, bl, pad, buf, bc = struct.unpack("<QIIIIQQ", s); nm = mem.read(h, name, 80).split(b"\0")[0] if 0x10000 < name < 1 << 47 else b""
            found.append((at - 24, nm, cl, ln, bl, pad, buf, bc))
print("structs", len(found), "%.0fs" % (time.time() - t0)); pickle.dump(found, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "scripts.pkl"), "wb"))
for f in found[:60]: print(hex(f[0]), f[1], f[2:6], hex(f[6]), hex(f[7]))
