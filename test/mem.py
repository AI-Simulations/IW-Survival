"""Read another process's data memory (never code): helpers."""
import ctypes, struct, sys, time
from ctypes import wintypes as w
k = ctypes.WinDLL("kernel32", use_last_error=True)
k.OpenProcess.restype = w.HANDLE; k.OpenProcess.argtypes = [w.DWORD, w.BOOL, w.DWORD]
k.ReadProcessMemory.argtypes = [w.HANDLE, ctypes.c_void_p, ctypes.c_void_p, ctypes.c_size_t, ctypes.c_void_p]
class MBI(ctypes.Structure): _fields_ = [("base", ctypes.c_ulonglong), ("abase", ctypes.c_ulonglong), ("aprot", w.DWORD), ("part", w.DWORD), ("size", ctypes.c_ulonglong), ("state", w.DWORD), ("prot", w.DWORD), ("type", w.DWORD), ("pad", w.DWORD)]
k.VirtualQueryEx.argtypes = [w.HANDLE, ctypes.c_void_p, ctypes.c_void_p, ctypes.c_size_t]; k.VirtualQueryEx.restype = ctypes.c_size_t
def open_(pid): return k.OpenProcess(0x410, False, pid)
def read(h, a, n):
    b = ctypes.create_string_buffer(n); got = ctypes.c_size_t()
    k.ReadProcessMemory(h, a, b, n, ctypes.byref(got)); return b.raw[:got.value]
def regions(h):
    a = 0; m = MBI()
    while k.VirtualQueryEx(h, a, ctypes.byref(m), ctypes.sizeof(m)):
        if m.state == 0x1000 and m.prot & 0xCC == m.prot & 0xFF and m.prot & 0x100 == 0 and m.prot & 0xF0 == 0: yield m.base, m.size, m.prot, m.type
        a = m.base + m.size
        if a >= 0x7FFFFFFF0000: break
