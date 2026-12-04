"""Writes every OutputDebugString line of the machine to test/dbwin.txt while it runs (no hooks: the DBWIN buffer)."""
import ctypes, ctypes.wintypes as w, os, struct, sys, time
k = ctypes.windll.kernel32
k.CreateEventW.restype = w.HANDLE; k.CreateFileMappingW.restype = w.HANDLE; k.MapViewOfFile.restype = ctypes.c_void_p
k.MapViewOfFile.argtypes = [w.HANDLE, w.DWORD, w.DWORD, w.DWORD, ctypes.c_size_t]
k.CreateFileMappingW.argtypes = [w.HANDLE, ctypes.c_void_p, w.DWORD, w.DWORD, w.DWORD, w.LPCWSTR]
ready = k.CreateEventW(None, False, False, "DBWIN_BUFFER_READY"); data = k.CreateEventW(None, False, False, "DBWIN_DATA_READY")
m = k.CreateFileMappingW(w.HANDLE(-1), None, 4, 0, 4096, "DBWIN_BUFFER"); v = k.MapViewOfFile(m, 4, 0, 0, 4096)
out = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "dbwin.txt"), "w", errors="replace"); end = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 600)
print("listening", bool(ready and data and m and v), flush=True)
while time.time() < end:
    k.SetEvent(ready)
    if k.WaitForSingleObject(data, 500) != 0: continue
    raw = ctypes.string_at(v + 4, 4092).split(b"\0", 1)[0]; pid = struct.unpack("<I", ctypes.string_at(v, 4))[0]
    out.write("%d %s\n" % (pid, raw.decode("latin-1").rstrip())); out.flush()
