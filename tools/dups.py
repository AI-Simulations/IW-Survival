"""Names in gsc-tool's IW7 tables that stand for two engine calls: a script that uses one may get the wrong (missing) call."""
import re, sys
u = set(re.findall(r"\b([a-z_0-9]+)\s*\(", open(sys.argv[1]).read()))
for k in ("meth", "func"):
    d = {}
    for i, n in re.findall(r"\{ (0x[0-9A-F]+), \"([^\"]+)\" \}", open(r"E:/ports/mw3-mod/ref/gsc-tool/src/gsc/engine/iw7_%s.cpp" % k).read()): d.setdefault(n, []).append(i)
    print(k, {n: v for n, v in d.items() if len(v) > 1 and n in u}, "| all:", [n for n, v in d.items() if len(v) > 1][:40])
