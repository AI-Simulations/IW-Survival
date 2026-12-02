import re,sys
# dense.py <ents> [radius]: the places with most cover around, a cover point each
t=open(sys.argv[1],errors='replace').read(); R=float(sys.argv[2]) if len(sys.argv)>2 else 1200; N=[]
for b in re.split(r'\n?\}',t):
    d=dict(re.findall(r'(?m)^(\S+) "([^"]*)"',b)); c=d.get('157','')
    if c.startswith('node_') and 'negot' not in c:
        o=d.get('543')
        if o: N.append((tuple(float(x) for x in o.split()),c))
S=[]
for p,c in N: S.append((sum(1 for q,_ in N if (p[0]-q[0])**2+(p[1]-q[1])**2<R*R and abs(p[2]-q[2])<400),p,c))
S.sort(reverse=True); out=[]
for s in S:
    if s[2] in('node_exposed','node_pathnode','node_cover_crouch') and all((s[1][0]-o[1][0])**2+(s[1][1]-o[1][1])**2>1500**2 or abs(s[1][2]-o[1][2])>500 for o in out): out.append(s)
    if len(out)>9: break
print(len(N)); [print(s) for s in out]
