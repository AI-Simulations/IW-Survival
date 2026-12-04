"""Hidden, muted run of Infinite Warfare from test/game. Usage: run.py <plan.json>
plan: {"args": [...], "seconds": n, "shots": [t, ...], "windows": [t, ...], "keys": [[t, vk], ...], "tool": [cmd...] started with the pid appended}."""
import re, ctypes, json, os, shutil, struct, subprocess, sys, time
from ctypes import wintypes as w
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = os.path.join(ROOT, "test", "game"); OUT = os.path.join(ROOT, "test", "out")
plan = json.load(open(sys.argv[1]))
class SI(ctypes.Structure):
    _fields_ = [("cb", w.DWORD), ("r1", w.LPWSTR), ("lpDesktop", w.LPWSTR), ("title", w.LPWSTR), ("x", w.DWORD), ("y", w.DWORD), ("xs", w.DWORD), ("ys", w.DWORD),
        ("xc", w.DWORD), ("yc", w.DWORD), ("fill", w.DWORD), ("flags", w.DWORD), ("show", w.WORD), ("r2", w.WORD), ("r3", ctypes.c_void_p), ("i", w.HANDLE), ("o", w.HANDLE), ("e", w.HANDLE)]
class PI(ctypes.Structure):
    _fields_ = [("hProcess", w.HANDLE), ("hThread", w.HANDLE), ("pid", w.DWORD), ("tid", w.DWORD)]
u = ctypes.WinDLL("user32", use_last_error=True); k = ctypes.WinDLL("kernel32", use_last_error=True); g = ctypes.WinDLL("gdi32")
u.CreateDesktopW.restype = w.HANDLE; u.CreateDesktopW.argtypes = [w.LPCWSTR, w.LPCWSTR, ctypes.c_void_p, w.DWORD, w.DWORD, ctypes.c_void_p]
u.SetThreadDesktop.argtypes = [w.HANDLE]
k.CreateProcessW.argtypes = [w.LPCWSTR, w.LPWSTR, ctypes.c_void_p, ctypes.c_void_p, w.BOOL, w.DWORD, ctypes.c_void_p, w.LPCWSTR, ctypes.POINTER(SI), ctypes.POINTER(PI)]
k.SetProcessAffinityMask.argtypes = [w.HANDLE, ctypes.c_size_t]; k.WaitForSingleObject.argtypes = [w.HANDLE, w.DWORD]; k.TerminateProcess.argtypes = [w.HANDLE, w.UINT]
k.OpenProcess.restype = w.HANDLE; k.OpenProcess.argtypes = [w.DWORD, w.BOOL, w.DWORD]
k.GetExitCodeProcess.argtypes = [w.HANDLE, ctypes.POINTER(w.DWORD)]
CB = ctypes.WINFUNCTYPE(w.BOOL, w.HWND, w.LPARAM)
u.EnumDesktopWindows.argtypes = [w.HANDLE, CB, w.LPARAM]; u.EnumChildWindows.argtypes = [w.HWND, CB, w.LPARAM]
for f in ("GetDC", "GetWindowDC"): getattr(u, f).restype = w.HDC; getattr(u, f).argtypes = [w.HWND]
for f, a, r in (("CreateCompatibleDC", [w.HDC], w.HDC), ("CreateCompatibleBitmap", [w.HDC, ctypes.c_int, ctypes.c_int], w.HBITMAP), ("SelectObject", [w.HDC, w.HANDLE], w.HANDLE), ("DeleteObject", [w.HANDLE], w.BOOL), ("DeleteDC", [w.HDC], w.BOOL),
    ("GetDIBits", [w.HDC, w.HBITMAP, w.UINT, w.UINT, ctypes.c_void_p, ctypes.c_void_p, w.UINT], ctypes.c_int)): x = getattr(g, f); x.argtypes = a; x.restype = r
u.PrintWindow.argtypes = [w.HWND, w.HDC, w.UINT]; u.ReleaseDC.argtypes = [w.HWND, w.HDC]; u.PostMessageW.argtypes = [w.HWND, w.UINT, w.WPARAM, w.LPARAM]
from pycaw.pycaw import AudioUtilities
from PIL import Image
sys.path.insert(0, os.path.join(ROOT, "test")); import waitfree
for _ in range(2400):  # another session's game goes first
    names = waitfree.busy()
    if not names: break
    time.sleep(1)
else: raise SystemExit("%s is running: one game at a time" % names)
os.makedirs(OUT, exist_ok=True)
for f in os.listdir(OUT):
    if f.endswith((".png", ".txt", ".raw", ".ask")): os.remove(os.path.join(OUT, f))
os.environ["IW7_TEST_DIR"] = OUT
shutil.copy2(os.path.join(ROOT, "build", *([] if plan.get("release") else ["test"]), "d3d11.dll"), os.path.join(GAME, "d3d11.dll"))
os.environ["__COMPAT_LAYER"] = "RunAsInvoker"
marker = os.path.join(GAME, "__iw7_ship")   # left by a run that did not end well: the game then asks for safe mode
if os.path.exists(marker): os.remove(marker)
system_sounds = []   # the safe-mode and other message boxes play Windows sounds: the System Sounds session is muted meanwhile
try:
    for s in AudioUtilities.GetAllSessions():
        if s.ProcessId == 0: v = s.SimpleAudioVolume; system_sounds.append((v, v.GetMute())); v.SetMute(1, None)
except Exception as e: print("system sounds not muted:", e, flush=True)
desk = u.CreateDesktopW("Iw7Tests", None, None, 0, 0x10000000, None)
if not desk: raise SystemExit("no desktop: %d" % ctypes.get_last_error())
u.SetThreadDesktop(desk)
import winreg
def reg():
    out = {}
    for key in (r"Software\Valve\Steam", r"Software\Valve\Steam\ActiveProcess"):
        try:
            with winreg.OpenKey(winreg.HKEY_CURRENT_USER, key) as h: out[key] = {n: (v, t) for n, v, t in (winreg.EnumValue(h, i) for i in range(winreg.QueryInfoKey(h)[1]))}
        except OSError: pass
    return out
before = reg()
pi = PI(); muted = False; tool = None
def press(h, vk, hold=0.05):
    lp = 1 | u.MapVirtualKeyW(vk, 0) << 16 | (1 << 24 if 33 <= vk <= 46 else 0)
    u.PostMessageW(h, 0x100, vk, lp); time.sleep(hold); u.PostMessageW(h, 0x101, vk, lp | 3 << 30)
def wins():
    out = []
    def top(h, _):
        p = w.DWORD(); u.GetWindowThreadProcessId(h, ctypes.byref(p))
        if p.value == pi.pid:
            c = ctypes.create_unicode_buffer(200); t = ctypes.create_unicode_buffer(500); r = w.RECT()
            u.GetClassNameW(h, c, 200); u.GetWindowTextW(h, t, 500); u.GetWindowRect(h, ctypes.byref(r)); out.append((h, bool(u.IsWindowVisible(h)), c.value, t.value, (r.left, r.top, r.right, r.bottom)))
        return True
    u.EnumDesktopWindows(desk, CB(top), 0); return out
def shot(n):
    raw = os.path.join(OUT, "frame.raw")
    if os.path.exists(raw): os.remove(raw)
    open(os.path.join(OUT, "shot.ask"), "w").close(); t = time.time()
    while not os.path.exists(raw) and time.time() - t < 4: time.sleep(0.05)
    if os.path.exists(raw):
        time.sleep(0.1); d = open(raw, "rb").read(); W, H, F, _ = struct.unpack_from("<4I", d)
        if F == 24:
            import numpy as np
            v = np.frombuffer(d, "<u4", W * H, 16).reshape(H, W); im = Image.fromarray(np.stack([(v >> s & 1023) >> 2 for s in (0, 10, 20)], 2).astype("uint8"))
        else: im = Image.frombytes("RGB", (W, H), d[16:], "raw", "BGRX" if F in (87, 91) else "RGBX", 0, 1)
        im.resize((800, 450)).save(os.path.join(OUT, "shot%d.png" % n)); print("shot", n, W, H, "format", F, im.convert("L").getextrema(), flush=True); return
    best = max([x for x in wins() if x[1]], key=lambda x: (x[4][2] - x[4][0]) * (x[4][3] - x[4][1]), default=None)
    if not best: print("no window for shot", n, flush=True); return
    h, (l, t, r, b) = best[0], best[4]; W, H = r - l, b - t
    dc = u.GetWindowDC(h); m = g.CreateCompatibleDC(dc); bm = g.CreateCompatibleBitmap(dc, W, H); old = g.SelectObject(m, bm)
    ok = u.PrintWindow(h, m, 2); hdr = (ctypes.c_uint32 * 10)(40, W, (-H) & 0xffffffff, 1 | 32 << 16, 0, 0, 0, 0, 0, 0); buf = ctypes.create_string_buffer(W * H * 4)
    g.SelectObject(m, old); g.GetDIBits(dc, bm, 0, H, buf, hdr, 0); g.DeleteObject(bm); g.DeleteDC(m); u.ReleaseDC(h, dc)
    im = Image.frombuffer("RGB", (W, H), buf, "raw", "BGRX", 0, 1); im.save(os.path.join(OUT, "shot%d.png" % n)); print("shot", n, ok, best[2:], im.convert("L").getextrema(), flush=True)
try:
    si = SI(); si.cb = ctypes.sizeof(si); si.lpDesktop = "Iw7Tests"
    args = [os.path.join(GAME, "SteamClientLoader64.exe")] + plan.get("args", [])
    if not k.CreateProcessW(None, ctypes.create_unicode_buffer(subprocess.list2cmdline(args)), None, None, False, 0x4000, None, GAME, ctypes.byref(si), ctypes.byref(pi)):
        raise SystemExit("start error %d" % ctypes.get_last_error())
    k.SetProcessAffinityMask(pi.hProcess, 0x7FF)
    print("loader", pi.pid, flush=True)
    loader = pi.hProcess; import psutil; game = None; t0 = time.time()
    while not game and time.time() - t0 < 40:
        time.sleep(0.2)
        game = next((p for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"), None)
    if not game: print("the game did not start; loader alive:", k.WaitForSingleObject(loader, 0) != 0); raise SystemExit(1)
    pi.pid = game.pid; pi.hProcess = k.OpenProcess(0x1F0FFF, False, game.pid)
    print("pid", pi.pid, "handle", bool(pi.hProcess), "after %.1fs" % (time.time() - t0), flush=True)
    k.SetProcessAffinityMask(pi.hProcess, 0x7FF)
    print("cmdline", game.cmdline(), flush=True)
    if plan.get("tool"): tool = subprocess.Popen(plan["tool"] + [str(pi.pid)], stdout=open(os.path.join(OUT, "tool.txt"), "w"), stderr=subprocess.STDOUT)
    shots = list(plan.get("shots", [])); wt = list(plan.get("windows", [])); keys = list(plan.get("keys", [])); ns = 0; answered = set(); code = w.DWORD(); t0 = time.time()
    def memdump(h, needles):   # the game's console text around a fatal error, read while its dialog is open
        class MBI(ctypes.Structure): _fields_ = [("base", ctypes.c_uint64), ("abase", ctypes.c_uint64), ("aprot", w.DWORD), ("pad", w.DWORD), ("size", ctypes.c_uint64), ("state", w.DWORD), ("prot", w.DWORD), ("type", w.DWORD), ("pad2", w.DWORD)]
        m = MBI(); a = 0; got = []; rd = ctypes.c_size_t(); t = time.time()
        while a < 0x7FFFFFFFFFFF and k.VirtualQueryEx(h, ctypes.c_uint64(a), ctypes.byref(m), ctypes.sizeof(m)) and time.time() - t < 60:
            if m.state == 0x1000 and m.prot in (0x02, 0x04, 0x20, 0x40) and m.size < 512 << 20:
                b = ctypes.create_string_buffer(m.size)
                if k.ReadProcessMemory(h, ctypes.c_uint64(m.base), b, m.size, ctypes.byref(rd)):
                    d = b.raw[:rd.value]; i = d.find(needles[0])
                    while i >= 0 and len(got) < 6: got.append(d[max(0, i - 6000):i + 400]); i = d.find(needles[0], i + 1)
            a = m.base + m.size
        with open(os.path.join(OUT, "fatal_mem.txt"), "w", errors="replace") as f:
            for g in got: f.write(re.sub(rb"[^\x09\x0a\x20-\x7e]+", b"\n", g).decode() + "\n=====\n")
        print("memdump", len(got), "hits in %.0fs" % (time.time() - t), flush=True)
    while time.time() - t0 < plan["seconds"]:
        if not muted or int(time.time() * 4) % 8 == 0:
            try:
                for s in AudioUtilities.GetAllSessions():
                    if s.ProcessId == pi.pid: s.SimpleAudioVolume.SetMute(1, None); muted = True
            except Exception: pass
        if k.WaitForSingleObject(pi.hProcess, 50) == 0: break
        now = time.time() - t0
        for x in wins():
            if x[2] == "#32770" and x[1] and x[0] not in answered:
                answered.add(x[0]); texts = []
                def child(h, _):
                    t = ctypes.create_unicode_buffer(600); u.GetWindowTextW(h, t, 600); texts.append((u.GetDlgCtrlID(h), t.value)); return True
                u.EnumChildWindows(x[0], CB(child), 0); print("dialog @%d" % now, x[3], texts, flush=True)
                if any("transients" in t for _, t in texts): memdump(pi.hProcess, (b"first frame after a map_restart", b"busy", b"transient"))
                u.PostMessageW(x[0], 0x111, (6 if plan.get("safe") else 7) if any(i == 7 for i, _ in texts) else 1, 0)
        if wt and now >= wt[0]:
            print("windows @%d" % wt.pop(0), flush=True)
            for x in wins(): print("  ", x[1:], flush=True)
        if shots and now >= shots[0]: shots.pop(0); ns += 1; shot(ns)
        inp = os.path.join(OUT, "in.txt")
        if os.path.exists(inp):
            try: os.replace(inp, inp + ".now"); lines = open(inp + ".now").read().split("\n")
            except OSError: lines = []
            for line in lines:
                a = line.split()
                if not a: continue
                if a[0] == "wait": time.sleep(float(a[1]))
                elif a[0] == "shot": ns += 1; shot(ns)
                elif a[0] == "quit": plan["seconds"] = 0
                elif a[0] in ("hold", "let"):
                    for x in wins():
                        if x[1]: vk = int(a[1]); u.PostMessageW(x[0], 0x100 if a[0] == "hold" else 0x101, vk, 1 | u.MapVirtualKeyW(vk, 0) << 16 | (0 if a[0] == "hold" else 3 << 30))
                elif a[0] == "close":
                    for x in wins():
                        if x[1]: u.PostMessageW(x[0], 0x10, 0, 0)
                elif a[0] in ("down", "up"):
                    for x in wins():
                        if x[1]: u.PostMessageW(x[0], 0x201 if a[0] == "down" else 0x202, int(a[0] == "down"), 200 | 200 << 16)
                elif a[0] == "click":   # client pixels: the pointer moves there first, then clicks
                    lp = int(a[1]) | int(a[2]) << 16
                    for x in wins():
                        if x[1]: u.PostMessageW(x[0], 0x200, 0, lp); time.sleep(0.3); u.PostMessageW(x[0], 0x201, 1, lp); time.sleep(0.08); u.PostMessageW(x[0], 0x202, 0, lp)
                elif a[0] == "key":
                    vk = int(a[1]); hold = float(a[2]) if len(a) > 2 else 0.05
                    for x in wins():
                        if x[1]: press(x[0], vk, hold)
            print("did", lines, flush=True); open(os.path.join(OUT, "done.txt"), "a").write("x")
        if keys and now >= keys[0][0]:
            vk = keys.pop(0)[1]
            for x in wins():
                if x[1]: press(x[0], vk)
    k.GetExitCodeProcess(pi.hProcess, ctypes.byref(code))
    print("ran %.0fs exit 0x%x muted %s" % (time.time() - t0, code.value, muted), flush=True)
finally:
    for v, was in system_sounds:
        try: v.SetMute(was, None)
        except Exception: pass
    if muted:
        try:
            for s in AudioUtilities.GetAllSessions():
                if s.ProcessId == pi.pid: k.TerminateProcess(pi.hProcess, 1); s.SimpleAudioVolume.SetMute(0, None)
        except Exception: pass
    import psutil
    for p in psutil.process_iter(["name", "exe"]):
        if p.info["name"] in ("iw7_ship.exe", "SteamClientLoader64.exe") and (p.info["exe"] or "").lower().startswith(GAME.lower()): p.kill()
    if tool: tool.terminate()
    after = reg()
    print("steam registry", "unchanged" if after == before else "CHANGED", flush=True)
    if after != before:
        for key, vals in before.items():
            with winreg.CreateKeyEx(winreg.HKEY_CURRENT_USER, key, 0, winreg.KEY_SET_VALUE) as h:
                for n, (v, t) in vals.items(): winreg.SetValueEx(h, n, 0, t, v)
        print("steam registry restored", reg() == before, flush=True)
