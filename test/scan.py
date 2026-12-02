"""Strings in the test game's memory that match. usage: scan.py <regex> [limit]"""
import sys, re, ctypes as c, subprocess
pid = int(re.search(r"iw7_ship.exe\s+(\d+)", subprocess.run(["tasklist"], capture_output=True, text=True).stdout).group(1))
k = c.WinDLL("kernel32"); k.OpenProcess.restype = c.c_void_p; h = c.c_void_p(k.OpenProcess(0x410, 0, pid))
class M(c.Structure): _fields_ = [("b", c.c_void_p), ("a", c.c_void_p), ("p", c.c_uint), ("x", c.c_uint), ("s", c.c_size_t), ("st", c.c_uint), ("pr", c.c_uint), ("t", c.c_uint), ("y", c.c_uint)]
m = M(); a = 0; out = {}; rx = re.compile(rb"(?<![\x21-\x7e])(" + sys.argv[1].encode() + rb")\0")
while k.VirtualQueryEx(h, c.c_void_p(a), c.byref(m), c.sizeof(m)):
    b = m.b or 0
    if m.st == 0x1000 and not m.pr & 0x101 and m.s < 1 << 31:
        o = 0
        while o < m.s:
            n = min(1 << 24, m.s - o); buf = c.create_string_buffer(n); g = c.c_size_t()
            if k.ReadProcessMemory(h, c.c_void_p(b + o), buf, n, c.byref(g)):
                for x in rx.finditer(buf.raw[:g.value]): out.setdefault(x.group(1).decode("latin1"), b + o + x.start())
            o += n
    a = b + m.s
    if a > 0x7FFFFFFFFFFF: break
l = sorted(out); print(len(l)); print(" ".join(l[:int(sys.argv[2]) if len(sys.argv) > 2 else 2000]))
