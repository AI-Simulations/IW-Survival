"""Decompile every .gscbin in argv[1] into argv[2] with gsc-tool."""
import sys, os, subprocess, glob, shutil
src, dst = sys.argv[1], sys.argv[2]; os.makedirs(dst, exist_ok=True); tool = r"E:\ports\mw3-mod\ref\gsctool\gsc-tool.exe"
work = os.path.join(dst, "_w"); os.makedirs(work, exist_ok=True); ok = []; bad = []
for f in glob.glob(os.path.join(src, "*.gscbin")):
    n = os.path.basename(f); r = subprocess.run([tool, "-m", "decomp", "-g", "iw7", "-s", "pc", f], cwd=work, capture_output=True, text=True, errors="replace")
    (ok if r.returncode == 0 and "ERROR" not in r.stdout + r.stderr else bad).append((n, (r.stdout + r.stderr)[-160:]))
for d, _, fs in os.walk(work):
    for f in fs: shutil.move(os.path.join(d, f), os.path.join(dst, f))
shutil.rmtree(work); print(len(ok), "ok", len(bad), "bad", ok[:1], bad[:3])
