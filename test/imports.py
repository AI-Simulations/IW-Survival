import struct,sys
d=open(sys.argv[1],'rb').read(); pe=struct.unpack_from('<I',d,0x3c)[0]; n=struct.unpack_from('<H',d,pe+6)[0]; opt=pe+24; s=opt+struct.unpack_from('<H',d,pe+20)[0]
secs=[struct.unpack_from('<IIII',d,s+40*i+8) for i in range(n)]
def off(r):
    for vs,va,rs,ro in secs:
        if va<=r<va+max(vs,rs): return r-va+ro
o=off(struct.unpack_from('<I',d,opt+112+8)[0])
tl=struct.unpack_from('<II',d,opt+112+9*8); print('tls',tl)
while True:
    a=struct.unpack_from('<5I',d,o)
    if not a[3]: break
    nm=d[off(a[3]):].split(b'\0',1)[0].decode(); f=off(a[0] or a[4]); l=[]
    while struct.unpack_from('<Q',d,f)[0]:
        v=struct.unpack_from('<Q',d,f)[0]; l.append('#%d'%(v&0xffff) if v>>63 else d[off(v)+2:].split(b'\0',1)[0].decode()); f+=8
    print(nm,len(l),' '.join(l)[:300]); o+=20
