"""Find the model table: pointers to model names in the game's own data."""
import sys, os, re, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil, ctypes
pid = next(p.pid for p in psutil.process_iter(["name"]) if p.info["name"] == "iw7_ship.exe"); h = mem.open_(pid)
names = [b"cnd_laptop_001_open_on", b"container_equipment_crate_no_lid", b"computer_server_rack_01", b"equipment_computer_console_01", b"ammo_crate_01", b"electrical_console_base_02", b"cover_med_crate"]
at = {}
a = 0; m = mem.MBI()
while mem.k.VirtualQueryEx(h, a, ctypes.byref(m), ctypes.sizeof(m)) and len(at) < 60:
    if m.state == 0x1000 and m.prot & 0xFF == 4 and not m.prot & 0x100 and m.type == 0x20000 and m.size < 1 << 30:
        for o in range(0, m.size, 1 << 24):
            b = mem.read(h, m.base + o, min(1 << 24, m.size - o))
            for n in names:
                i = b.find(b"\0" + n + b"\0")
                while i >= 0: at[m.base + o + i + 1] = n; i = b.find(b"\0" + n + b"\0", i + 1)
    a = m.base + m.size
    if a >= 0x7FFFFFFF0000: break
print(len(at), flush=True)
a = 0x140000000
while a < 0x150000000 and mem.k.VirtualQueryEx(h, a, ctypes.byref(m), ctypes.sizeof(m)):
    if m.state == 0x1000 and not m.prot & 0x100:
        for o in range(0, m.size, 1 << 24):
            b = mem.read(h, m.base + o, min(1 << 24, m.size - o)); n = len(b) // 8
            for i, v in enumerate(struct.unpack("<%dQ" % n, b[:n * 8])):
                if v in at: print(hex(m.base + o + i * 8), at[v].decode())
    a = m.base + m.size
