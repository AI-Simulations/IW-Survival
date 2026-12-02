"""Compile every gsc/*.gsc into test/game/survival/*.gscbin (asset name = file name with ~ for /)."""
import os, subprocess, glob, struct, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); tool = r"E:\ports\mw3-mod\ref\gsctool\gsc-tool.exe"
w = os.path.join(ROOT, "build", "gsc"); out = os.path.join(ROOT, "test", "game", "survival"); os.makedirs(w, exist_ok=True); os.makedirs(out, exist_ok=True)
for f in glob.glob(os.path.join(out, "*.gscbin")): os.remove(f)
bad = 0
for f in sorted(glob.glob(os.path.join(ROOT, "gsc", "*.gsc"))):
    n = os.path.basename(f)[:-4]; r = subprocess.run([tool, "-m", "comp", "-g", "iw7", "-s", "pc", f], cwd=w, capture_output=True, text=True); p = os.path.join(w, "compiled", "iw7", n + ".gscbin")
    if r.returncode or not os.path.exists(p) or "rror" in r.stdout + r.stderr: print(n, r.stdout, r.stderr); bad = 1; continue
    d = open(p, "rb").read(); i = d.index(b"\0") + 1; c, l, b = struct.unpack_from("<III", d, i)
    open(os.path.join(out, n + ".gscbin"), "wb").write(d); print(n, "stack", c, l, "code", b); os.remove(p)
sys.exit(bad)
