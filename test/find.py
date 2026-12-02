"""Where the test game's writable memory has a text. usage: find.py <text>"""
import sys, re, ctypes as c, subprocess
pid = int(re.search(r"iw7_ship.exe\s+(\d+)", subprocess.run(["tasklist"], capture_output=True, text=True).stdout).group(1))
k = c.WinDLL("kernel32"); k.OpenProcess.restype = c.c_void_p; h = c.c_void_p(k.OpenProcess(0x410, 0, pid))
class M(c.Structure): _fields_ = [("b", c.c_void_p), ("a", c.c_void_p), ("p", c.c_uint), ("x", c.c_uint), ("s", c.c_size_t), ("st", c.c_uint), ("pr", c.c_uint), ("t", c.c_uint), ("y", c.c_uint)]
m = M(); a = 0; key = sys.argv[1].encode(); hits = set()
while k.VirtualQueryEx(h, c.c_void_p(a), c.byref(m), c.sizeof(m)):
    b = m.b or 0
    if m.st == 0x1000 and m.pr & 4 and not m.pr & 0x100 and m.t == 0x20000 and m.s < 1 << 30:
        o = 0
        while o < m.s:
            n = min(1 << 24, m.s - o); buf = c.create_string_buffer(n); g = c.c_size_t()
            if k.ReadProcessMemory(h, c.c_void_p(b + o), buf, n, c.byref(g)):
                p = -1; raw = buf.raw[:g.value]
                while (p := raw.find(key, p + 1)) >= 0: hits.add(re.sub(rb"[^\x20-\x7e\n]+", b"|", raw[max(0, p - 200):p + 260]).decode())
            o += n
    a = b + m.s
    if a > 0x7FFFFFFFFFFF: break
for x in list(hits)[:30]: print("----", x)
