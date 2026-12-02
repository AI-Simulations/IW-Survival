"""Make the mod's menu files from the game's own compiled ones: a Survival row in the Campaign menu (before Credits)
and one in the main menu (below Campaign), and the menu they open, with the settings of the run (settings.py). usage: build_ui.py <dump folder> <output folder>
(--check <dump folder>: the writer gives every file back unchanged)"""
import sys, os, copy, struct
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import hks
if sys.argv[1] == "--check":
    n = bad = 0
    for x in sorted(os.listdir(sys.argv[2])):
        if not x.endswith(".lua"): continue
        d = open(os.path.join(sys.argv[2], x), "rb").read(); n += 1
        try: ok = hks.save(hks.load(os.path.join(sys.argv[2], x))[0]) == d
        except Exception as e: ok = False; print(x, e) if bad < 5 else None
        bad += not ok
    raise SystemExit("%d files, %d differ" % (n, bad))
OP = {n: i for i, n in enumerate(hks.OPS)}
abx = lambda op, a, bx: OP[op] << 25 | bx << 8 | a
abc = lambda op, a, b, c: OP[op] << 25 | b << 17 | c << 8 | a
DATA = OP["DATA"] << 25
name = lambda c: hks.OPS[c >> 25]
def find(f, op, k, after=0):
    i = next(i for i in range(after, len(f["code"])) if name(f["code"][i]) == op and f["k"][f["code"][i] >> 8 & 0x1FFFF] == k); return i
from settings import ARENAS, SETTINGS
SP, CM, MM = "ui~frontend~sp~campaignmenubuttons.lua", "ui~frontend~sp~campaignmenu.lua", "ui~frontend~mainmenubuttons.lua"
main = hks.load(os.path.join(sys.argv[1], SP))[0]; build, post, credits = main["subs"][6], main["subs"][5], main["subs"][3]
assert (len(build["code"]), len(post["code"]), len(credits["code"])) == (304, 93, 18), "another build of the file"

def move(code, was, now):   # a place in the list: _1080p * was -> _1080p * now
    n = 0
    for i, c in enumerate(code):
        if name(c) == "MUL" and c >> 8 & 0x1FF == 256 + K(was): code[i] = c & ~0x1FF00 | (256 + K(now)) << 8; n += 1
    assert n == 1, (was, n)
def swapk(f, was, now):   # another text in the place of a constant
    b = lambda t: b"\4" + struct.pack("<Q", len(t) + 1) + t.encode() + b"\0"
    i = f["k"].index('"%s"' % was); assert f["raw"].count(b(was)) == 1; f["raw"] = f["raw"].replace(b(was), b(now)); f["k"][i] = '"%s"' % now
def slots(f): f["k"] += ["nil", "nil"]; f["raw"] += b"\0\0"; return len(f["k"]) - 2   # where a global's place is remembered
def write(f, n): p = os.path.join(sys.argv[2], n); open(p, "wb").write(hks.save(f)); hks.load(p); print("written", p)

class Fn:
    """A menu function, written out by hand: r(egisters) are numbers."""
    def __init__(s, params, regs, ups=0): s.f = dict(ups=ups, params=params, vararg=0, regs=regs, code=[], k=[], raw=b"", debug=0, subs=[]); s.at = {}
    def k(s, v): return hks.const(s.f, v)
    def op(s, *c): s.f["code"] += c
    def glob(s, a, n, *fields):
        if n not in s.at: s.at[n] = (s.k(n), slots(s.f))
        s.op(abx("GETGLOBAL_MEM", a, s.at[n][0]), DATA | s.at[n][1] << 8 | 0x14)
        for x in fields: s.get(a, a, x)
    def get(s, a, b, n): i = s.k(n); assert i < 256; s.op(abc("GETFIELD", a, b, i), DATA, DATA)
    def put(s, a, n, r): i = s.k(n); assert i < 256; s.op(abc("SETFIELD", a, i, r))
    def load(s, a, v): s.op(abc("LOADBOOL", a, int(v), 0) if isinstance(v, bool) else abx("LOADK", a, s.k(v)))
    def move(s, a, b): s.op(abc("MOVE", a, b, 0))
    def call(s, a, n, ret=0): s.op(abc("CALL_I", a, n + 1, ret + 1))
    def me(s, a, b, n): i = s.k(n); assert i < 256; s.op(abc("SELF", a, b, 256 + i))          # a, a + 1 = b.n, b
    def table(s, a, array=0, fields=0): s.op(abc("NEWTABLE", a, array, fields))
    def sub(s, a, fn, *takes): s.f["subs"].append(fn.f if isinstance(fn, Fn) else fn); s.op(abx("CLOSURE", a, len(s.f["subs"]) - 1), *[DATA | r << 8 | 1 for r in takes])
    def text(s, a, b, n, t): s.get(a, b, n); s.me(a, a, "setText"); s.load(a + 2, t); s.load(a + 3, 0); s.call(a, 3)
    def place(s, a, b, x0, y0, x1, y1):
        s.me(a, b, "SetAnchorsAndPosition")
        for i, v in enumerate((0, 1, 0, 1)): s.load(a + 2 + i, v)
        for i, v in enumerate((x0, x1, y0, y1)):
            s.glob(a + 6 + i, "_1080p"); s.load(a + 10, v); s.op(abc("MUL", a + 6 + i, a + 6 + i, a + 10))
        s.call(a, 9)
    def new(s, a, kind, ctrl): s.glob(a, "MenuBuilder", "BuildRegisteredType"); s.load(a + 1, kind); s.table(a + 2, 0, 1); s.put(a + 2, "controllerIndex", ctrl); s.call(a, 2, 1)
    def end(s, a=0, n=0): s.op(abc("RETURN", a, n + 1, 0)); return s

HIGH, STEP = 24, 26
def level_of(f, a, key):   # a = the level of the arena whose number (a text) is in key
    f.table(a, 0, 8)
    for n, (_, level) in [("", ARENAS[0])] + [(str(i + 1), x) for i, x in enumerate(ARENAS)]: f.load(a + 1, level); f.load(a + 2, n); f.op(abc("SETTABLE_S", a, a + 2, a + 1))
    f.op(abc("GETTABLE_S", a, a, key), DATA, DATA, abc("TEST", a, 0, 1), abx("JMP", 0, 65535 + 1)); f.load(a, ARENAS[0][1])
def chooser(dvar):   # function( number ), the list is its upvalue: keeps the arena and shows the picture the game has of it
    f = Fn(2, 20, 1); f.glob(2, "Engine", "Exec"); f.load(3, "set " + dvar + " "); f.move(5, 0); f.glob(4, "tostring"); f.call(4, 1, 1); f.op(abc("CONCAT", 3, 3, 4)); f.call(2, 1)
    f.move(3, 0); f.glob(2, "tostring"); f.call(2, 1, 1); f.move(9, 2); level_of(f, 10, 9)
    f.op(abc("GETUPVAL", 3, 0, 0)); f.get(3, 3, "Picture"); f.me(3, 3, "setImage")
    f.glob(5, "RegisterMaterial"); f.glob(6, "Engine", "TableLookup"); f.load(7, "sp/levels.csv"); f.load(8, 1); f.move(9, 10); f.load(10, 5); f.call(6, 4, 1); f.call(5, 1, 1); f.load(6, 0); f.call(3, 3)
    return f.end()
def row(dvar, title, words, choices, first, y):   # function( list, controller )
    f = Fn(2, 40); f.new(2, "GenericArrowButton", 1); f.load(3, dvar); f.put(2, "id", 3); f.load(3, words); f.put(2, "buttonDescription", 3)
    f.text(3, 2, "Title", title); f.text(3, 2, "Text", ""); f.place(3, 2, 0, y, 700, y + HIGH); f.me(3, 0, "addElement"); f.move(5, 2); f.call(3, 2); f.put(0, dvar, 2)
    f.glob(3, "Engine", "GetDvarString"); f.load(4, dvar); f.call(3, 1, 1); f.move(6, 3); f.glob(5, "tonumber"); f.call(5, 1, 1); f.move(3, 5)
    # the plugin writes what was chosen last into this text before the game reads the file
    was = Fn(0, 6); was.glob(1, "string", "sub"); was.load(2, "%s=%02d" % (dvar, first)); was.load(3, -2); was.call(1, 2, 1); was.move(5, 1); was.glob(4, "tonumber"); was.call(4, 1, 1); was.end(4, 1)
    f.op(abc("TEST", 3, 0, 1), abx("JMP", 0, 65535 + 2)); f.sub(3, was); f.call(3, 0, 1)
    act = Fn(2, 6); act.glob(2, "Engine", "Exec"); act.load(3, "set " + dvar + " "); act.move(5, 0); act.glob(4, "tostring"); act.call(4, 1, 1); act.op(abc("CONCAT", 3, 3, 4)); act.call(2, 1); act.end()
    if dvar == "sv_arena": act = chooser(dvar)
    takes = [0] if dvar == "sv_arena" else []
    f.sub(4, act, *takes); f.move(5, 3); f.call(4, 1)
    f.table(4, len(choices)); [f.load(5 + i, t) for i, t in enumerate(choices)]; f.op(abc("SETLIST", 4, len(choices), 1))
    f.glob(6, "LUI", "AddUIArrowTextButtonLogic"); f.move(7, 2); f.move(8, 1); f.table(9, 0, 4); f.put(9, "labels", 4); f.sub(10, act, *takes); f.put(9, "action", 10); f.put(9, "defaultValue", 3); f.load(10, True); f.put(9, "wrapAround", 10); f.call(6, 3)
    return f.end()
def button(f, a, idn, title, words, y):
    f.new(a, "MenuButton", 1); f.load(a + 1, idn); f.put(a, "id", a + 1); f.load(a + 1, words); f.put(a, "buttonDescription", a + 1); f.text(a + 1, a, "Text", title)
    f.place(a + 1, a, 0, y, 652, y + HIGH); f.me(a + 1, 2, "addElement"); f.move(a + 3, a); f.call(a + 1, 2); f.put(2, idn, a)
def handler(f, a, fn, *takes): f.me(a + 1, a, "addEventHandler"); f.load(a + 3, "button_action"); f.sub(a + 4, fn, *takes); f.call(a + 1, 3)
def starter():   # function( button, event ): the mission of the arena, behind the game's own loading picture
    go = Fn(0, 12); go.glob(1, "Engine", "SetDvarString"); go.load(2, "start"); go.load(3, "survival"); go.call(1, 2)
    go.glob(1, "Engine", "GetDvarString"); go.load(2, "sv_arena"); go.call(1, 1, 1); go.op(abc("TEST", 1, 0, 1), abx("JMP", 0, 65535 + 1)); go.load(1, "")
    level_of(go, 4, 1); go.load(3, "set start survival; set g_specialistMode 0; set g_yoloMode 0; map "); go.op(abc("CONCAT", 3, 3, 4)); go.move(5, 3); go.glob(4, "Engine", "Exec"); go.call(4, 1); go.end()
    f = Fn(2, 12); f.sub(2, go); f.glob(3, "LUI", "FlowManager", "RequestPopupMenu"); f.op(abc("LOADNIL", 4, 4, 0)); f.load(5, "FakeLoadingScreenOverlay"); f.load(6, True); f.load(7, 0); f.load(8, False)
    f.table(9, 0, 1); f.put(9, "onLoadCompleteFunc", 2); f.call(3, 6); return f.end()
def resetter():  # function( button, event ), the list is its upvalue
    f = Fn(2, 8, 1)
    for dvar, _, _, _, first in SETTINGS: f.op(abc("GETUPVAL", 2, 0, 0)); f.load(3, dvar); f.op(abc("GETTABLE_S", 2, 2, 3), DATA, DATA); f.me(3, 2, "SetCurrentValue"); f.load(5, first); f.call(3, 2)
    return f.end()
def rows():      # function( menu, params )
    f = Fn(2, 30); f.glob(2, "LUI", "UIVerticalList", "new"); f.call(2, 0, 1)
    f.get(1, 1, "controllerIndex"); f.place(3, 2, 0, 0, 700, 1000); f.load(3, "SurvivalButtons"); f.put(2, "id", 3)
    f.me(3, 2, "SetSpacing"); f.glob(5, "_1080p"); f.load(6, STEP - HIGH); f.op(abc("MUL", 5, 5, 6)); f.call(3, 2)
    f.glob(3, "LUI", "UIElement", "new"); f.call(3, 0, 1); f.put(2, "ResumeButton", 3)          # the menu around it asks for one
    f.glob(3, "LUI", "UIImage", "new"); f.call(3, 0, 1); f.load(4, "Picture"); f.put(3, "id", 4); f.place(4, 3, 760, 0, 1660, 506); f.put(2, "Picture", 3)
    f.glob(4, "LUI", "UIElement", "new"); f.call(4, 0, 1); f.load(5, "PictureHolder"); f.put(4, "id", 5); f.place(5, 4, 0, 0, 10, 0); f.me(5, 4, "addElement"); f.move(7, 3); f.call(5, 2); f.me(5, 2, "addElement"); f.move(7, 4); f.call(5, 2)
    button(f, 3, "StartButton", "START", "Begin the run.", 0); handler(f, 3, starter())
    for i, s in enumerate(SETTINGS): f.sub(3, row(*s, STEP * (i + 1))); f.move(4, 2); f.move(5, 1); f.call(3, 2)
    y = STEP * (len(SETTINGS) + 1); button(f, 3, "ResetButton", "BACK TO DEFAULTS", "Every setting as it was at first.", y); handler(f, 3, resetter(), 2)
    f.new(3, "ButtonDescriptionText", 1); f.load(4, "ButtonDescription"); f.put(3, "id", 4); f.place(4, 3, 4, y + 34, 704, y + 60); f.me(4, 2, "addElement"); f.move(6, 3); f.call(4, 2); f.put(2, "ButtonDescription", 3)
    return f.end(2, 1)

# a row in the Campaign menu: the Credits row's block once more, before it
block = build["code"][209:265]; at = lambda i: i - 209
K = lambda v: hks.const(build, v)
new = list(block)
for i in (220, 264):   # the id, and the field of the list
    c = block[at(i)]; new[at(i)] = (c & ~0x1FF00 | (256 + K("SurvivalButton")) << 8) if i == 220 else (c & ~(0xFF << 17) | K("SurvivalButton") << 17)
new.insert(at(243), abx("LOADK", 11, K("SURVIVAL")))
new.insert(at(228), abx("LOADK", 9, K("Hold out against endless waves, by your own rules.")))
assert name(block[at(220)]) == "SETFIELD_R1" and name(block[at(227)]) == "CALL_I" and name(block[at(242)]) == "CALL_I" and name(block[at(264)]) == "SETFIELD"
old = list(block); move(old, 150, 190); move(old, 120, 160)
rest = build["code"][265:]; move(rest, 260, 300); move(rest, 160, 200)
build["code"] = build["code"][:209] + new + old + rest
# what it does: the Mission Select row's handler with another menu
p = post["code"]; block = p[48:55]; assert name(block[0]) == "GETFIELD" and name(block[5]) == "GETUPVAL" and name(block[6]) == "CALL_I"
run = copy.deepcopy(post["subs"][2]); swapk(run, "LevelSelectMenu", "SurvivalMenu"); post["subs"].append(run)
add = list(block); add[0] = block[0] & ~0x1FF00 | hks.const(post, "SurvivalButton") << 8; add[5] = abx("CLOSURE", 6, len(post["subs"]) - 1); post["code"] = p[:48] + add + p[48:]
write(main, SP)

# the Survival menu: the Campaign menu once more, with another list and title
main = hks.load(os.path.join(sys.argv[1], CM))[0]; code = main["code"]; menu = copy.deepcopy(main["subs"][4]); k = lambda v: hks.const(main, v)
assert len(code) == 74 and len(menu["code"]) == 419 and name(menu["code"][296]) == "LOADK" and name(menu["code"][227]) == "CALL_I", "another build of the file"
menu["code"][296] = abx("LOADK", 12, hks.const(menu, "SurvivalButtons"))
menu["code"].insert(228, abx("LOADK", 12, hks.const(menu, "SURVIVAL")))
main["subs"].append(menu); main["subs"].append(rows().f); first = len(main["subs"]) - 2; CAMP, SURV, LIST = k("CampaignMenu"), k("SurvivalMenu"), k("SurvivalButtons")
other = lambda part, to: [c & ~(0x1FFFF << 8) | to << 8 if name(c) == "LOADK" and c >> 8 & 0x1FFFF == CAMP else c for c in part]
def named(to, closure, *takes):   # a global function, and the type of that name
    s = slots(main); reg = [c for c in other(code[48:57], to)]; reg[6] = reg[6] & ~(0x1FFFF << 8) | to << 8; reg[7] = DATA | s << 8 | 0x14
    return [abx("CLOSURE", 3, closure), *[DATA | r << 8 | 1 for r in takes], abx("SETGLOBAL", 3, to)] + reg
main["code"] = code[:39] + other(code[9:39], SURV) + code[39:57] + named(SURV, first, 2) + named(LIST, first + 1) + code[57:68] + other(code[57:68], SURV) + code[68:]
write(main, CM)

# the main menu's row: the Multiplayer row's block once more, before it
main = hks.load(os.path.join(sys.argv[1], MM))[0]; build, post = main["subs"][3], main["subs"][2]; assert (len(build["code"]), len(post["code"])) == (418, 173), "another build of the file"
block = build["code"][103:156]; at = lambda i: i - 103; K = lambda v: hks.const(build, v); new = list(block)
assert name(block[at(114)]) == "SETFIELD_R1" and name(block[at(121)]) == "CALL_I" and name(block[at(133)]) == "CALL_I" and name(block[at(155)]) == "SETFIELD"
new[at(114)] = block[at(114)] & ~0x1FF00 | (256 + K("SurvivalButton")) << 8
new[at(155)] = block[at(155)] & ~(0xFF << 17) | K("SurvivalButton") << 17
new.insert(at(134), abx("LOADK", 9, K("SURVIVAL")))
new.insert(at(122), abx("LOADK", 7, K("Hold out against endless waves, by your own rules.")))
old = build["code"][103:]
for was in (190, 160, 150, 120, 110, 80, 70, 40): move(old, was, was + 40)
build["code"] = build["code"][:103] + new + old

# what it does: the Campaign row's handler with another menu
block = post["code"][24:40]; run = copy.deepcopy(post["subs"][0]); swapk(run, "CampaignMenu", "SurvivalMenu")
post["subs"].append(run); add = list(block)
for i in (0, 8): assert name(block[i]) == "GETFIELD"; add[i] = block[i] & ~0x1FF00 | hks.const(post, "SurvivalButton") << 8
assert name(block[13]) == "CLOSURE"; add[13] = block[13] & ~0x1FFFF00 | (len(post["subs"]) - 1) << 8
post["code"] = post["code"][:40] + add + post["code"][40:]
write(main, MM)
