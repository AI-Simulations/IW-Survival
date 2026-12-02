"""Waits until no other game holds the GPU. A game process without a window and without GPU memory (left over from an
exit that hung) does not count, unless it is younger than a minute and may still be starting."""
import subprocess, time, sys, psutil
NAMES = ("iw3sp.exe", "iw5sp.exe", "iw7_ship.exe", "shadps4.exe", "aces.exe")
def busy():
    out = []
    for p in psutil.process_iter(["name", "create_time"]):
        if (p.info["name"] or "").lower() not in NAMES: continue
        if time.time() - p.info["create_time"] > 60:
            r = subprocess.run(["powershell", "-NoProfile", "-Command", r"$c = (Get-Counter '\GPU Process Memory(pid_%d*)\Dedicated Usage' -ErrorAction SilentlyContinue).CounterSamples; 'n ' + @($c | ?{$_}).Count" % p.pid], capture_output=True, text=True).stdout.split()
            if r == ["n", "0"]: continue
        out.append(p.info["name"])
    return out
if __name__ == "__main__":
    for _ in range(int(sys.argv[1])):
        if not busy(): print("free"); break
        time.sleep(1)
