import re,sys
d=open(sys.argv[1],encoding='latin1').read(); x,y=float(sys.argv[2]),float(sys.argv[3]); o=[]
for b in re.findall(r'\{[^{}]*\}',d):
    m=re.search(r'^\s*"?543"?\s+"([^"]+)"',b,re.M)
    if not m: continue
    v=list(map(float,m.group(1).split()[:3])); n=' '.join(re.findall(r'"([a-zA-Z_0-9]*(?:start|street|canyon|encounter|beacon|apc|building|steps)[a-zA-Z_0-9]*)"',b))
    if n: o.append((((v[0]-x)**2+(v[1]-y)**2)**.5,v,n[:100]))
o.sort()
for a in o[:40]: print(int(a[0]),a[1],a[2])
