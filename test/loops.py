import re, glob, os
D = r"E:\ports\iw7-survival\dump\europa-src"
for f in sorted(glob.glob(D + r"\*.gsc")):
    n = os.path.basename(f)
    if "maps~" in n: continue
    t = open(f, errors="replace").read()
    for m in re.finditer(r"^(\w+)\(([^)]*)\)\n\{\n(.*?)^\}", t, re.S | re.M):
        b = m.group(3)
        for l in re.finditer(r"^( *)(for \( ?;; ?\)|while \(.*?\))\n\1\{\n(.*?)^\1\}", b, re.S | re.M):
            w = l.group(3)
            if re.search(r"wait 0\.0?[0-9]+;|wait\( ?0\.0?|waitframe|wait level\.timestep|wait 1;", w) and re.search(r"\w::\w", w):
                far = sorted(set(re.findall(r"[\w\\]+::\w+", w)))
                print(n, m.group(1), l.group(2)[:60], far[:8])
