"""Hidden test: per arena, looks outward from just inside the edge in four directions (does the mission's world reach the edge?).
usage: view_test.py <arena> ...; shots: test/out/views/a<N>_<yaw>.png"""
import os, re, shutil, subprocess, sys, time
args = sys.argv[1:]; sys.argv = sys.argv[:1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ui_test as U
A = U.A
def said(): return ([""] + [l for l in U.log().splitlines() if "cheat:" in l])[-1]
def one(arena):
    rules = open(A.SRC).read()
    for k, v in (("arena", "%02d" % int(arena)), ("wave", "01"), ("rest", "06"), ("god", "03")): rules = re.sub("sv_" + k + r"=\d\d", "sv_%s=%s" % (k, v), rules)
    open(os.path.join(A.ROOT, "test", "game", "survival", "rules.txt"), "w").write(rules)
    plan = os.path.join(A.ROOT, "test", "plan_arena.json"); open(plan, "w").write('{"seconds": 240, "keys": [[25, 32]]}')
    run = subprocess.Popen([sys.executable, "-u", os.path.join(A.ROOT, "test", "run.py"), plan], stdout=open(os.path.join(A.ROOT, "test", "run_out.txt"), "w"), stderr=subprocess.STDOUT)
    try:
        time.sleep(34); print(arena, "survival started:", A.survival(), flush=True)
        t = time.time()
        while "cheat answer at" not in U.log() and time.time() - t < 120: time.sleep(0.25)
        for i in range(60):
            U.cheat("state", 0.8)
            if "film 0" in said(): break
        time.sleep(4); U.cheat("state", 0.5); print(said()[-160:], flush=True)
        os.makedirs(os.path.join(A.OUT, "views"), exist_ok=True)
        tag = os.environ.get("TAG", "a")
        U.shot("c"); f = os.path.join(A.OUT, "ui_c.png")
        if os.path.exists(f): shutil.copy(f, os.path.join(A.OUT, "views", "%s%s_c.png" % (tag, arena)))
        # DISTS: how far in from the edge to stand (default 250); YAWS: directions
        for n, c in enumerate([c for c in os.environ.get("CMDS", "").split(";") if c]):
            U.cheat(c, 1.5); time.sleep(1.5); U.shot("k%d" % n); print(said()[-120:], flush=True); f = os.path.join(A.OUT, "ui_k%d.png" % n)
            if os.path.exists(f): shutil.copy(f, os.path.join(A.OUT, "views", "%s%s_k%d.png" % (tag, arena, n)))
        for yaw in [int(y) for y in os.environ.get("YAWS", "0 90 180 270").split()]:
            for back in [int(d) for d in os.environ.get("DISTS", "250").split()]:
                U.cheat("out %d -%d" % (yaw, back), 1.5); time.sleep(1.5); U.shot("v%d" % yaw); f = os.path.join(A.OUT, "ui_v%d.png" % yaw)
                if os.path.exists(f): shutil.copy(f, os.path.join(A.OUT, "views", "%s%s_%d_%d.png" % (tag, arena, yaw, back)))
    finally:
        A.finish(run)
for a in args:
    if not A.grab(3 * 3600): raise SystemExit("no lock")
    try: one(a)
    finally: A.free()
    time.sleep(10)
