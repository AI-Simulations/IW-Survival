"""Make test/game: hard links to the installed Infinite Warfare, with own copies of everything the game
writes (config, saves, caches), so tests never touch the install."""
import os, shutil
SRC = r"E:\Call of Duty - Infinite Warfare"; DST = os.path.join(os.path.dirname(os.path.abspath(__file__)), "game")
COPY = (".ini", ".txt", ".cfg", ".dcache", ".svg", ".dat", ".iw7", ".bin")
n = 0
for d, dirs, files in os.walk(SRC):
    rel = os.path.relpath(d, SRC); out = os.path.normpath(os.path.join(DST, rel)); os.makedirs(out, exist_ok=True)
    for f in files:
        a, b = os.path.join(d, f), os.path.join(out, f)
        if os.path.exists(b): continue
        if f.lower().endswith(COPY) or rel.split(os.sep)[0].lower() in ("players2", "profile", "main"): shutil.copy2(a, b)
        else: os.link(a, b)
        n += 1
cfg = os.path.join(DST, "players2", "config_mp.cfg")
t = open(cfg, errors="surrogateescape").read().replace('"1920x1080"', '"1280x720"')
open(cfg, "w", errors="surrogateescape", newline="").write(t)
print(n, "files")
