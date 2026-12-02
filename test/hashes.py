import re,subprocess,glob,sys
cfg=dict((int(a)&0xffffffff,b) for a,b in re.findall(r'setcl (-?\d+) "([^"]*)"',open(r'E:/Call of Duty - Infinite Warfare/players2/config_mp.cfg',errors='replace').read()))
names=set()
for f in glob.glob(r'E:/ports/mw3-mod/ref/iw7-mod/src/**/*.?pp',recursive=True):
    names|=set(re.findall(r'"([a-zA-Z]+_[a-zA-Z0-9_]+)"',open(f,errors='replace').read()))
names|=set('r_fullscreen r_mode r_displayMode r_fullscreenWindow r_windowed com_maxfps snd_volume r_monitor r_vsync r_picmip r_aspectRatio r_refreshRate r_resolution sensitivity r_gamma r_fullscreenMode r_ssaa vid_xpos vid_ypos r_windowX r_window_width fs_homepath r_preloadShaders cl_mouseAccel m_pitch'.split())
def h31(s,seed=0,m=31):
    v=seed
    for c in s.lower().encode(): v=(v*m+c)&0xffffffff
    return v
def h31i(s,seed=0):
    v=seed
    for i,c in enumerate(s.lower().encode()): v=(v+c*(i+119))&0xffffffff
    return v
def fnv(s,seed=0x811c9dc5,p=0x1000193):
    v=seed
    for c in s.lower().encode(): v=((v^c)*p)&0xffffffff
    return v
def xx(s,seed=0xB3CB2E29,p=0x319712C3):
    v=seed
    for c in s.lower().encode(): v=((v^c)*p)&0xffffffff
    return v
def crc(s):
    import zlib; return zlib.crc32(s.lower().encode())
def oaat(s):
    v=0
    for c in s.lower().encode(): v=(v+c)&0xffffffff; v=(v+(v<<10))&0xffffffff; v^=v>>6
    v=(v+(v<<3))&0xffffffff; v^=v>>11; return (v+(v<<15))&0xffffffff
def r5(s):
    v=0x1505
    for c in s.lower().encode(): v=(v*33+c)&0xffffffff
    return v
for n,f in dict(h31=h31,h31i=h31i,fnv=fnv,xx=xx,crc=crc,oaat=oaat,djb=r5,h33=lambda s:h31(s,0,33),h65599=lambda s:h31(s,0,65599)).items():
    hit=[(k,cfg[f(k)]) for k in sorted(names) if f(k) in cfg]
    print(n,len(hit),hit[:30])
print(len(names),len(cfg))
