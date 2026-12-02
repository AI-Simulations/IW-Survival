"""Runs Survival on given arenas in the hidden test copy, one launch each, and reports whether the game answers.
usage: arena_test.py <arena>[:sv_key=NN,...] ... ; rules start from the installed game's rules.txt (or test/game's).
Takes E:\\ports\\GAME_LOCK only while no other game runs, and frees it after each arena."""
import json, os, re, subprocess, sys, time, psutil
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = os.path.join(ROOT, "test", "out"); LOCK = r"E:\ports\GAME_LOCK"
GAMES = ("dishonored", "iw3sp.exe", "iw5sp.exe", "iw7_ship.exe", "shadps4.exe", "aces.exe")
SRC = r"E:\Call of Duty - Infinite Warfare\survival\rules.txt"
def busy():
    for p in psutil.process_iter(["name", "create_time", "memory_info"]):
        n = (p.info["name"] or "").lower()
        if any(n.startswith(g) for g in GAMES) and not (n == "iw7_ship.exe" and p.info["memory_info"] and p.info["memory_info"].rss < 50e6 and time.time() - p.info["create_time"] > 300): return n
def grab(limit):
    t = time.time()
    while time.time() - t < limit:
        if not busy():
            try: os.mkdir(LOCK); open(os.path.join(LOCK, "owner"), "w").write("iw7-survival arena tests\n"); return True
            except FileExistsError: pass
        time.sleep(2)
def free(): subprocess.run(["cmd", "/c", "rmdir", "/s", "/q", LOCK], capture_output=True)
def send(lines, wait=True):
    p = os.path.join(OUT, "in.txt"); t = time.time()
    while os.path.exists(p) and time.time() - t < 20: time.sleep(0.2)
    open(p, "w").write("\n".join(lines) + "\n")
    while wait and os.path.exists(p) and time.time() - t < 40: time.sleep(0.2)
    open(os.path.join(OUT, "done.txt"), "a").close()
def frame():   # a new frame, as the newest shot*.png
    old = set(f for f in os.listdir(OUT) if f.startswith("shot")); send(["shot"]); t = time.time()
    while time.time() - t < 10:
        new = [f for f in os.listdir(OUT) if f.startswith("shot") and f.endswith(".png") and f not in old]
        if new: time.sleep(0.5); from PIL import Image; return Image.open(os.path.join(OUT, new[0])).convert("RGB")
        time.sleep(0.3)
def row(im):   # the main menu's highlighted row: 0 Campaign, 1 Survival, 2 Multiplayer, 3 Zombies, 4 Store
    for i, y in enumerate((156, 172, 189, 206, 222)):
        r, g, b = im.getpixel((150, y))
        if r > 170 and g > 140 and b < 100: return i
def started(): return any("start 2" in l for l in open(os.path.join(OUT, "mod.txt"), errors="replace"))
def survival():   # main menu: the first key only wakes it; one row down is Survival, then START in the Survival menu
    send(["key 16", "wait 1.5", "key 40 0.12", "wait 1.5", "shot", "key 13", "wait 4", "shot"])
    for _ in range(3):
        send(["key 13"]); time.sleep(6)
        if started(): return True
    return started()
def responding(pid):
    r = subprocess.run(["powershell", "-NoProfile", "-Command", "(Get-Process -Id %d -EA 0).Responding" % pid], capture_output=True, text=True).stdout.strip()
    return r
def finish(run):
    send(["quit"])
    try: run.wait(90)
    except subprocess.TimeoutExpired:   # stuck in the game's window: the game goes, run.py then cleans up
        for p in psutil.process_iter(["name", "exe"]):
            if p.info["name"] in ("iw7_ship.exe", "SteamClientLoader64.exe") and (p.info["exe"] or "").lower().startswith(ROOT.lower()): p.kill()
        run.wait(60)
def one(spec, secs):
    arena, *opts = spec.split(":"); rules = open(SRC).read()
    rules = re.sub(r"sv_arena=\d\d", "sv_arena=%02d" % int(arena), rules)
    for o in ",".join(opts).split(","):
        if o: k, v = o.split("="); rules = re.sub(k + r"=\d\d", k + "=" + v, rules)
    open(os.path.join(ROOT, "test", "game", "survival", "rules.txt"), "w").write(rules)
    plan = os.path.join(ROOT, "test", "plan_arena.json"); json.dump({"seconds": secs, "keys": [[25, 32]]}, open(plan, "w"))
    run = subprocess.Popen([sys.executable, "-u", os.path.join(ROOT, "test", "run.py"), plan], stdout=open(os.path.join(ROOT, "test", "run_out.txt"), "w"), stderr=subprocess.STDOUT)
    time.sleep(34); ok = survival(); print(spec, "survival started:", ok, flush=True)
    if not ok: finish(run); return
    t0 = time.time(); hung = None; n = 0
    while time.time() - t0 < secs - 50 and run.poll() is None:
        time.sleep(10); g = next((p for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and (p.info["exe"] or "").lower().startswith(ROOT.lower())), None)
        if not g: print("  game gone @%d" % (time.time() - t0), flush=True); break
        r = responding(g.pid); n += 1
        if n % 3 == 0 or r != "True": print("  @%d responding=%s cpu=%.0f" % (time.time() - t0, r, g.cpu_times().user), flush=True)
        if r != "True":
            hung = hung or time.time()
            if time.time() - hung > 40: print("  HUNG for 40 s", flush=True); break
        else: hung = None
        if n in (3, 9, 15, 21): send(["shot"], False)
    finish(run); print(open(os.path.join(ROOT, "test", "run_out.txt")).read()[-600:], flush=True)
    log = [l for l in open(os.path.join(OUT, "mod.txt"), errors="replace").read().splitlines() if "changed," not in l]
    print("\n".join(log[-25:]), flush=True)
    for f in os.listdir(OUT):
        if f.startswith("shot") and f.endswith(".png"): os.makedirs(os.path.join(OUT, "arenas"), exist_ok=True); os.replace(os.path.join(OUT, f), os.path.join(OUT, "arenas", "a%s_%s" % (arena, f)))
for spec in sys.argv[1:]:
    secs = int(os.environ.get("SECS", "330"))
    if not grab(3 * 3600): raise SystemExit("no lock")
    try: one(spec, secs)
    finally: free()
    time.sleep(15)
