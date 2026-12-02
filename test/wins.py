"""Windows (with their texts) and busy threads of the running game."""
import psutil, ctypes, time, ctypes.wintypes as w
u = ctypes.windll.user32; P = ctypes.WINFUNCTYPE(w.BOOL, w.HWND, w.LPARAM)
p = next(p for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe")
def show(h, l):
    t = ctypes.create_unicode_buffer(400); c = ctypes.create_unicode_buffer(80); u.InternalGetWindowText(h, t, 400); u.GetClassNameW(h, c, 80)
    if c.value in ('IME', 'MSCTFIME UI'): return True
    print(hex(h), c.value, repr(t.value), "visible", u.IsWindowVisible(h), "hung", u.IsHungAppWindow(h))
    if not l: u.EnumChildWindows(h, cb1, 1)
    return True
cb = P(lambda h, l: show(h, 0)); cb1 = P(lambda h, l: show(h, 1))
u.OpenDesktopW.restype = w.HANDLE; desk = u.OpenDesktopW("Iw7Tests", 0, False, 0x1FF); u.EnumDesktopWindows.argtypes = [w.HANDLE, P, w.LPARAM]; u.SetThreadDesktop.argtypes = [w.HANDLE]; u.SetThreadDesktop(desk)
u.EnumDesktopWindows(desk, cb, 0)
a = {t.id: t.user_time + t.system_time for t in p.threads()}; time.sleep(2)
for t in p.threads():
    d = t.user_time + t.system_time - a.get(t.id, 0)
    if d > 0.05: print("thread", t.id, "cpu", round(d, 2))
print("cpu", p.cpu_percent(1), "handles", [f.path for f in p.open_files()][:60])
