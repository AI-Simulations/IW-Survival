"""Hidden test: a player put inside a terminal is pushed out of it; one put past the arena's edge comes back."""
import os, sys, time
sys.argv = sys.argv[:1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ui_test as U
A = U.A
def said(): return ([""] + [l for l in U.log().splitlines() if "cheat:" in l])[-1]
def main():
    import re, subprocess
    rules = open(A.SRC).read()
    for k, v in (("arena", "01"), ("wave", "01"), ("rest", "06"), ("god", "03")): rules = re.sub("sv_" + k + r"=\d\d", "sv_%s=%s" % (k, v), rules)
    open(os.path.join(A.ROOT, "test", "game", "survival", "rules.txt"), "w").write(rules)
    plan = os.path.join(A.ROOT, "test", "plan_arena.json"); open(plan, "w").write('{"seconds": 300, "keys": [[25, 32]]}')
    run = subprocess.Popen([sys.executable, "-u", os.path.join(A.ROOT, "test", "run.py"), plan], stdout=open(os.path.join(A.ROOT, "test", "run_out.txt"), "w"), stderr=subprocess.STDOUT)
    try:
        time.sleep(34); print("survival started:", A.survival(), flush=True)
        t = time.time()
        while "cheat answer at" not in U.log() and time.time() - t < 120: time.sleep(0.25)
        for i in range(40):
            U.cheat("state", 0.8)
            if "film 0" in said(): break
        for name in ("weapons", "equipment", "support"):
            U.cheat("into " + name, 0.6); U.cheat("state", 0.6); print(name, said()[-120:], flush=True)
        U.shot("into")
        for yaw, more in ((0, 30), (90, 120), (200, 400)):
            U.cheat("out %d %d" % (yaw, more), 1.5); print(said()[-80:]); U.cheat("state", 0.4); print("after", said()[-110:], flush=True)
        U.shot("edge")
    finally:
        A.finish(run)
if not A.grab(3 * 3600): raise SystemExit("no lock")
try: main()
finally: A.free()
