"""Disassemble the game's compiled menu scripts (HavokScript 5.1). usage: hks.py file.lua [...]"""
import sys, struct
OPS = """GETFIELD TEST CALL_I CALL_C EQ EQ_BK GETGLOBAL MOVE SELF RETURN GETTABLE_S GETTABLE_N GETTABLE LOADBOOL TFORLOOP SETFIELD SETTABLE_S SETTABLE_S_BK SETTABLE_N SETTABLE_N_BK SETTABLE SETTABLE_BK TAILCALL_I TAILCALL_C TAILCALL_M LOADK LOADNIL SETGLOBAL JMP CALL_M CALL INTRINSIC_INDEX INTRINSIC_NEWINDEX INTRINSIC_SELF INTRINSIC_INDEX_LITERAL INTRINSIC_NEWINDEX_LITERAL INTRINSIC_SELF_LITERAL TAILCALL GETUPVAL SETUPVAL ADD ADD_BK SUB SUB_BK MUL MUL_BK DIV DIV_BK MOD MOD_BK POW POW_BK NEWTABLE UNM NOT LEN LT LT_BK LE LE_BK CONCAT TESTSET FORPREP FORLOOP SETLIST CLOSE CLOSURE VARARG TAILCALL_I_R1 CALL_I_R1 SETUPVAL_R1 TEST_R1 NOT_R1 GETFIELD_R1 SETFIELD_R1 NEWSTRUCT DATA SETSLOTN SETSLOTI SETSLOT SETSLOTS SETSLOTMT CHECKTYPE CHECKTYPES GETSLOT GETSLOTMT SELFSLOT SELFSLOTMT GETFIELD_MM CHECKTYPE_D GETSLOT_D GETGLOBAL_MEM""".split()
class R:
    def __init__(s, d): s.d, s.o = d, 0
    def u(s, f): v = struct.unpack_from("<" + f, s.d, s.o)[0]; s.o += struct.calcsize("<" + f); return v
def func(r):
    f = dict(ups=r.u("I"), params=r.u("I"), vararg=r.u("B"), regs=r.u("I")); n = r.u("Q")
    r.o += -r.o % 4; f["code"] = [r.u("I") for _ in range(n)]; ks = []
    nk = r.u("I"); kstart = r.o
    for _ in range(nk):
        t = r.u("B")
        if t == 0: ks.append("nil")
        elif t == 1: ks.append(str(bool(r.u("B"))))
        elif t == 3: ks.append(repr(round(r.u("f"), 5)))
        elif t == 4: l = r.u("Q"); ks.append('"' + r.d[r.o:r.o + l - 1].decode("latin1") + '"'); r.o += l
        elif t in (2, 11, 12): ks.append("#%x" % r.u("Q"))
        else: raise Exception("const %d at %x" % (t, r.o))
    f["k"] = ks; f["raw"] = r.d[kstart:r.o]; f["debug"] = r.u("I")
    if f["debug"] == 1: raise Exception("debug info at %x" % r.o)
    f["subs"] = [func(r) for _ in range(r.u("I"))]; return f
def load(p):
    r = R(open(p, "rb").read()); r.o = 14
    for _ in range(r.u("I")): r.u("I"); l = r.u("I"); r.o += l
    head = r.o; f = func(r); f["head"] = r.d[:head]; f["tail"] = r.d[r.o:]; return f, len(r.d) - r.o
def save(f):
    o = bytearray(f["head"])
    def w(f):
        o.extend(struct.pack("<IIBIQ", f["ups"], f["params"], f["vararg"], f["regs"], len(f["code"]))); o.extend(b"\x5f" * (-len(o) % 4))
        o.extend(struct.pack("<%dI" % len(f["code"]), *f["code"])); o.extend(struct.pack("<I", len(f["k"])) + f["raw"] + struct.pack("<II", f["debug"], len(f["subs"])))
        for s in f["subs"]: w(s)
    w(f); return bytes(o + f["tail"])
def const(f, v):
    """The index of a string or number constant, added if the function has none."""
    t = '"' + v + '"' if isinstance(v, str) else repr(float(v))
    if t not in f["k"]: f["k"].append(t); f["raw"] += b"\4" + struct.pack("<Q", len(v) + 1) + v.encode() + b"\0" if isinstance(v, str) else b"\3" + struct.pack("<f", v)
    return f["k"].index(t)
def show(f, name="main", ind=""):
    print(ind + "function %s params %d ups %d regs %d vararg %d" % (name, f["params"], f["ups"], f["regs"], f["vararg"])); ks = f["k"]
    K = lambda i: ks[i] if i < len(ks) else "K%d?" % i
    RK = lambda c: K(c & 255) if c & 256 else "r%d" % c
    for i, c in enumerate(f["code"]):
        op = OPS[c >> 25] if c >> 25 < len(OPS) else "op%d" % (c >> 25); a, cc, b, bx = c & 255, c >> 8 & 0x1FF, c >> 17 & 255, c >> 8 & 0x1FFFF
        if op in ("GETFIELD", "GETFIELD_R1"): t = "r%d = r%d.%s" % (a, b, K(cc))
        elif op in ("SETFIELD", "SETFIELD_R1"): t = "r%d.%s = %s" % (a, K(b), RK(cc))
        elif op in ("GETGLOBAL", "GETGLOBAL_MEM"): t = "r%d = _G.%s" % (a, K(bx))
        elif op == "SETGLOBAL": t = "_G.%s = r%d" % (K(bx), a)
        elif op == "LOADK": t = "r%d = %s" % (a, K(bx))
        elif op == "SELF": t = "r%d = r%d:%s" % (a, b, RK(cc))
        elif op == "MOVE": t = "r%d = r%d" % (a, b)
        elif op.startswith(("CALL", "TAILCALL")): t = "r%d( %s ) ret %s" % (a, "..." if b == 0 else b - 1, "..." if cc == 0 else cc - 1)
        elif op == "JMP": t = "-> %d" % (i + 1 + bx - 65535)
        elif op.startswith(("EQ", "LT", "LE")): t = "if (%s ? %s) ~= %d" % (K(b) if op.endswith("BK") else "r%d" % b, RK(cc), a)
        elif op == "CLOSURE": t = "r%d = sub%d" % (a, bx)
        elif op in ("FORPREP", "FORLOOP"): t = "r%d -> %d" % (a, i + 1 + bx - 65535)
        elif op == "GETTABLE_S": t = "r%d = r%d[%s]" % (a, b, RK(cc))
        elif op.startswith("SETTABLE"): t = "r%d[%s] = %s" % (a, K(b) if op.endswith("BK") else "r%d" % b, RK(cc))
        else: t = "a%d b%d c%d" % (a, b, cc)
        if op == "DATA": continue
        print(ind + "%4d %-14s %s" % (i, op, t))
    for i, s in enumerate(f["subs"]): show(s, "%s.sub%d" % (name, i), ind + "    ")
if __name__ == "__main__":
    for p in sys.argv[1:]: f, rest = load(p); print("==", p, "rest", rest); show(f)
