import zlib,struct,sys
d=open(sys.argv[1],'rb').read(); i=d.index(b'\0')+1; c,l,b=struct.unpack_from('<III',d,i); s=zlib.decompress(d[i+12:i+12+c]); print(c,l,b,len(s)); print(s[:700])
