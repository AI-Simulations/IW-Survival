"""Which word of the player's client data makes the player fly: each zero word is set for a moment and put back."""
import sys, os, struct, time, ctypes
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import mem, psutil
pid = next(p.pid for p in psutil.process_iter(["name", "exe"]) if p.info["name"] == "iw7_ship.exe" and "iw7-survival" in (p.info["exe"] or ""))
k = ctypes.WinDLL("kernel32"); k.OpenProcess.restype = ctypes.c_void_p; h = k.OpenProcess(0x38, False, pid)
k.WriteProcessMemory.argtypes = [ctypes.c_void_p, ctypes.c_void_p, ctypes.c_void_p, ctypes.c_size_t, ctypes.c_void_p]; k.ReadProcessMemory.argtypes = k.WriteProcessMemory.argtypes
def rd(a, n): b = ctypes.create_string_buffer(n); k.ReadProcessMemory(h, a, b, n, None); return b.raw
def wr(a, b): k.WriteProcessMemory(h, a, b, len(b), None)
PS = 0x143beb760; a0, a1, val = int(sys.argv[1], 16), int(sys.argv[2], 16), int(sys.argv[3])
base = struct.unpack("<I", rd(PS + 0x14, 4))[0]; print("pm", hex(base))
d = rd(PS + a0, a1 - a0)
for o in range(a0, a1, 4):
    v = struct.unpack_from("<I", d, o - a0)[0]
    if v > 0xFF and v & 0xFFFF0000 == 0 or v: continue
    wr(PS + o, struct.pack("<I", val)); time.sleep(0.07); n = struct.unpack("<I", rd(PS + 0x14, 4))[0]; wr(PS + o, struct.pack("<I", v))
    if n != base: print(hex(o), hex(n)); sys.stdout.flush(); time.sleep(0.2); base = struct.unpack("<I", rd(PS + 0x14, 4))[0]; print(" back to", hex(base))
