import re,sys,collections
t=open(sys.argv[1],errors='replace').read(); c=collections.Counter(); names=set(open(sys.argv[2]).read().split()) if len(sys.argv)>2 else None
for b in re.split(r'\n?\}',t):
    d=re.findall(r'(?m)^(\S+) "([^"]*)"',b); v=[x for _,x in d]
    if any(x in('script_model','misc_turret','script_vehicle') or x.startswith('script_model') for x in v):
        for x in v:
            if re.fullmatch(r'[a-z][a-z0-9_]{6,}',x) and x.count('_')>=2 and not x.startswith(('script_model','auto')): c[x]+=1
for n,k in c.most_common():
    if (names is None or n in names): print(k,n,end='; ')
