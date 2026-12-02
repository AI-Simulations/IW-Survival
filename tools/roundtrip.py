import sys, os, subprocess, glob, struct, zlib
tool = r"E:\ports\mw3-mod\ref\gsctool\gsc-tool.exe"; w = r"E:\ports\iw7-survival\dump\rt"; os.makedirs(w, exist_ok=True)
def load(p):
    d = open(p, "rb").read(); i = d.index(b"\0") + 1; c, l, b = struct.unpack_from("<III", d, i); return d[:i - 1], c, l, d[i + 12:i + 12 + c], d[i + 12 + c:]
same = diff = 0
for n in sys.argv[1:]:
    r = subprocess.run([tool, "-m", "comp", "-g", "iw7", "-s", "pc", rf"E:\ports\iw7-survival\dump\europa-src\{n}.gsc"], cwd=w, capture_output=True, text=True); print(r.stdout[-200:], r.stderr[-300:])
    out = max(glob.glob(w + r"\**\*.gscbin", recursive=True), key=os.path.getmtime); a, b = load(rf"E:\ports\iw7-survival\dump\europa\{n}.gscbin"), load(out)
    print(n, out, "name", b[0], "bytecode", len(a[4]), len(b[4]), "equal" if a[4] == b[4] else next((i for i in range(min(len(a[4]), len(b[4]))) if a[4][i] != b[4][i]), "tail"), "stack equal", zlib.decompress(a[3]) == zlib.decompress(b[3]), b[1], b[2])
