import re,sys,collections
# near.py <ents> <radius> name...: what is around the structs with these targetnames / script_noteworthys
t=open(sys.argv[1],errors='replace').read(); R=float(sys.argv[2]); E=[]
for b in re.split(r'\n?\}',t): E.append(dict(re.findall(r'(?m)^(\S+) "([^"]*)"',b)))
keys=collections.Counter(k for e in E for k,v in e.items() if re.fullmatch(r'-?[\d.]+ -?[\d.]+ -?[\d.]+',v)); K=keys.most_common(2); print(K)
CN='157'; OR=[k for k,_ in K if any(abs(float(x))>1000 for e in E[1:400] if k in e for x in e[k].split())][0]
def o(e):
    try: return tuple(float(x) for x in e[OR].split())
    except Exception: return None
print(len(E), collections.Counter(e.get(CN) for e in E).most_common(6))
for n in sys.argv[3:]:
    for e in E:
        if n in e.values() and o(e):
            p=o(e); c=collections.Counter(); z=[]
            for x in E:
                q=o(x)
                if q and sum((a-b)**2 for a,b in zip(p,q))<R*R and x.get(CN,'').startswith(('actor','node','trigger_h','misc_turret')): c[x[CN]]+=1; z.append(q[2])
            print(n,p,e.get(CN),dict(c),'z',(min(z),max(z)) if z else '')
