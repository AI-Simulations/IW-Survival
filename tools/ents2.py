import re, collections
t = open(r"E:/ports/iw7-survival/dump/europa.ents", encoding="latin1").read()
E = [dict(re.findall(r'(\w+) "([^"]*)"', b)) for b in re.findall(r"\{([^}]*)\}", t)]
def o(e): return tuple(float(x) for x in e.get("543", "0 0 0").split())
room = lambda p: 33000 < p[0] < 34080 and -12450 < p[1] < -11050
print("models", collections.Counter(e.get("497") for e in E if e.get("157") == "script_model"))
for e in E:
    c = e.get("157", ""); p = o(e)
    if room(p) and c not in ("light_spot", "light_omni", "script_brushmodel"): print(c, [round(x) for x in p], e.get("65"), {k: v for k, v in e.items() if k in ("822", "820", "638", "497", "72", "77720", "60826")})
for e in E:
    if e.get("157", "").startswith(("weapon_", "info_player")): print(e)
