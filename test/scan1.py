import sys, time, re, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem
pid = int(sys.argv[-1]); times = [float(x) for x in sys.argv[1].split(",")]; t0 = time.time()
h = mem.open_(pid); import psutil; p = psutil.Process(pid)
for t in times:
    time.sleep(max(0, t - (time.time() - t0)))
    print("t", t, "cpu", p.cpu_times().user, "rss %.2f GB" % (p.memory_info().rss / 2**30), "threads", p.num_threads(), "reads", p.io_counters().read_bytes >> 20, "MB", flush=True)
    files = sorted({f.path.split("\\")[-1] for f in p.open_files()}); print(len(files), "open", files[:40], flush=True)
tot = 0; hits = {}; t1 = time.time()
for base, size, prot, typ in mem.regions(h):
    if not prot & 0x04: continue
    tot += size
    for o in range(0, size, 1 << 24):
        b = mem.read(h, base + o, min(1 << 24, size - o))
        for lit in (b"scripts/", b"maps/", b"ERROR", b"Error", b"aitype/", b"levels/", b".gsc", b"devmap", b"titan"):
            i = b.find(lit)
            while i >= 0:
                s = b[i:i + 70].split(b"\0")[0]
                if all(32 <= c < 127 for c in s): hits.setdefault(s.decode(), []).append(base + o + i)
                i = b.find(lit, i + 1)
                if len(hits) > 60000: break
print("scanned %d MB in %.0fs" % (tot >> 20, time.time() - t1), len(hits), "strings")
for s, l in sorted(hits.items())[:1500]: print(s, len(l), hex(l[0]))
