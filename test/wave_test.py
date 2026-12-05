"""Hidden test: a jump to wave 4 (a themed wave) and its banner; adapted from view_test. Was: per arena, looks outward from just inside the edge in four directions (does the mission's world reach the edge?).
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
        U.cheat("wave 4", 1.0)
        for k in range(4):
            time.sleep(2.5); U.shot("w%d" % k); f = os.path.join(A.OUT, "ui_w%d.png" % k)
            if os.path.exists(f): shutil.copy(f, os.path.join(A.OUT, "views", "w%s_%d.png" % (arena, k)))
        for k in range(6):
            time.sleep(10); U.cheat("state", 0.6); print(said()[-260:], flush=True)
    finally:
        A.finish(run)
for a in args:
    if not A.grab(3 * 3600): raise SystemExit("no lock")
    try: one(a)
    finally: A.free()
    time.sleep(10)
