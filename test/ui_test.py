"""Hidden test of the terminal screen, the opening film, the edge and the waves: test/ui_test.py [arena]
Shots go to test/out/ui_*.png; the script's answers are in test/out/mod.txt."""
import os, re, subprocess, sys, time
arena = sys.argv[1] if len(sys.argv) > 1 else "1"
sys.argv = sys.argv[:1]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import arena_test as A
ASK = os.path.join(A.ROOT, "test", "game", "survival", "cheat.ask")
def cheat(line, wait=1.2):
    t = time.time()
    while os.path.exists(ASK) and time.time() - t < 10: time.sleep(0.1)
    open(ASK, "w").write(line); time.sleep(wait)
def shot(name):
    im = A.frame()
    if im: im.save(os.path.join(A.OUT, "ui_%s.png" % name)); print("shot", name, flush=True)
def log(): return open(os.path.join(A.OUT, "mod.txt"), errors="replace").read()
def main():
    rules = open(A.SRC).read()
    for k, v in (("arena", "%02d" % int(arena)), ("wave", "03"), ("rest", "01"), ("god", "03")): rules = re.sub("sv_" + k + r"=\d\d", "sv_%s=%s" % (k, v), rules)
    open(os.path.join(A.ROOT, "test", "game", "survival", "rules.txt"), "w").write(rules)
    for f in os.listdir(A.OUT):
        if f.startswith("ui_"): os.remove(os.path.join(A.OUT, f))
    plan = os.path.join(A.ROOT, "test", "plan_arena.json"); open(plan, "w").write('{"seconds": 420, "keys": [[25, 32]]}')
    run = subprocess.Popen([sys.executable, "-u", os.path.join(A.ROOT, "test", "run.py"), plan], stdout=open(os.path.join(A.ROOT, "test", "run_out.txt"), "w"), stderr=subprocess.STDOUT)
    try:
        time.sleep(34); print("survival started:", A.survival(), flush=True)
        t = time.time()
        while "cheat answer at" not in log() and time.time() - t < 120: time.sleep(0.25)
        print("script up after %.0fs" % (time.time() - t), flush=True)
        for n in ("film1", "film2", "film3"): time.sleep(1.5); shot(n)
        for i in range(20):
            cheat("state", 0.8)
            if "film 0" in [l for l in log().splitlines() if "cheat:" in l][-1]: break
        shot("start")
        cheat("near weapons", 2); cheat("state"); shot("terminal")
        A.send(["key 70 0.25"]); time.sleep(1.5); cheat("state"); shot("shop")
        said = [l for l in log().splitlines() if "cheat:" in l][-1]
        if "shop 1" not in said: print("no shop:", said); return
        cheat("ui at 0 200"); shot("hover")
        cheat("ui wheeldown wheeldown wheeldown wheeldown wheeldown wheeldown wheeldown wheeldown"); shot("scrolled")
        cheat("ui click at 0 120"); shot("tab2")
        A.send(["key 27"]); time.sleep(1.5); shot("esc"); cheat("state")
        cheat("near equipment", 2); A.send(["key 70 0.25"]); time.sleep(1.5); cheat("ui right right right"); shot("perks")
        A.send(["key 8"]); time.sleep(1.5); shot("back")
        for i in range(8):
            cheat("killall", 8); cheat("state"); shot("wave%d" % i)
        cheat("near support 1", 2); shot("edge0")
    finally:
        A.finish(run)
    print("\n".join(l for l in log().splitlines() if "cheat:" in l or "fault" in l or "rror" in l)[-4000:])
if __name__ == "__main__":
    if not A.grab(3 * 3600): raise SystemExit("no lock")
    try: main()
    finally: A.free()
