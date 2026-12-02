import re, sys, collections
t = open(sys.argv[1], encoding="latin1").read(); ents = [dict(re.findall(r'(\w+) "([^"]*)"', b)) for b in re.findall(r"\{([^}]*)\}", t)]
print(len(ents), collections.Counter(e.get("157") for e in ents).most_common(60))
for e in ents:
    c = e.get("157", "")
    if c.startswith("actor_"): print(c, e.get("543"), "ang", e.get("65"), "tn", e.get("822"), "tgt", e.get("820"), {k: v for k, v in e.items() if k not in ("157", "543", "65", "822", "820", "497") and not k.startswith("60") and not k.startswith("66")})
