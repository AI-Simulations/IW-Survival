"""Give decompiled scripts their token names: 2606.gsc -> scripts~sp~utility.gsc."""
import re, os, sys
t = dict(re.findall(r'\{\s*0x([0-9A-Fa-f]+),\s*"((?:scripts|maps|codescripts|common_scripts|character|aitype|xmodelalias|animscripts|soundscripts|vehicle_scripts|mptype)[\\/][^"]*)"', open(r"E:\ports\mw3-mod\ref\gsc-tool\src\gsc\engine\iw7_token.cpp", errors="replace").read()))
m = {int(k, 16): v.replace("\\", "/").replace("//", "/") for k, v in t.items()}; print(len(m)); d = sys.argv[1]; n = 0; left = []
for f in os.listdir(d):
    b = f[:-4]
    if b.isdigit():
        if int(b) in m: os.replace(os.path.join(d, f), os.path.join(d, m[int(b)].replace("/", "~") + ".gsc")); n += 1; open(os.path.join(os.path.dirname(d), "names.txt"), "a").write(b + " " + m[int(b)] + "\n")
        else: left.append(b)
print(n, "renamed", len(left), "left", left[:20])
