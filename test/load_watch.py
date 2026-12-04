"""Hidden test: start one arena and watch its first minute (state every 2 s, a frame every 4 s): test/load_watch.py <arena>"""
import os, re, subprocess, sys, time
arena = sys.argv[1]
sys.argv = sys.argv[:1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ui_test as U
A = U.A
def main():
    rules = open(A.SRC).read()
    rules = re.sub(r"sv_arena=\d\d", "sv_arena=%02d" % int(arena), rules)
    open(os.path.join(A.ROOT, "test", "game", "survival", "rules.txt"), "w").write(rules)
    plan = os.path.join(A.ROOT, "test", "plan_arena.json"); open(plan, "w").write('{"seconds": 160, "keys": [[25, 32]]}')
    run = subprocess.Popen([sys.executable, "-u", os.path.join(A.ROOT, "test", "run.py"), plan], stdout=open(os.path.join(A.ROOT, "test", "run_out.txt"), "w"), stderr=subprocess.STDOUT)
    try:
        time.sleep(34); print("survival started:", A.survival(), flush=True)
        t = time.time()
        for i in range(30):
            U.cheat("state", 1)
            if i % 2 == 0: U.shot("load%02d" % i)
            print("%3.0f %s" % (time.time() - t, ([""] + [l for l in U.log().splitlines() if "cheat:" in l])[-1][-150:]), flush=True)
            if "Fatal" in open(os.path.join(A.ROOT, "test", "run_out.txt")).read(): print("FATAL"); break
    finally:
        A.finish(run)
    print(open(os.path.join(A.ROOT, "test", "run_out.txt")).read()[-800:])
if not A.grab(3 * 3600): raise SystemExit("no lock")
try: main()
finally: A.free()
