#!/usr/bin/env python3
"""Render a scene on the GPU (headless Brave, throwaway profile, local only).
   render.py out.png w=3840 h=2160 spp=256 sx=.3 ...   Extra keys: scene yaw pitch dist zoom ty sx sy exp glow"""
import sys,os,subprocess,tempfile,threading,time,shutil
from http.server import BaseHTTPRequestHandler,HTTPServer
from urllib.parse import urlparse,parse_qs,urlencode
import numpy as np
from PIL import Image
D=os.path.dirname(os.path.abspath(__file__)); out=sys.argv[1]; kv=dict(a.split('=',1) for a in sys.argv[2:])
st={}; done=threading.Event(); fail=[]
class Hd(BaseHTTPRequestHandler):
    def log_message(s,*a): pass
    def ok(s,b=b'',t='text/plain'):
        s.send_response(200); s.send_header('Content-Type',t); s.send_header('Content-Length',str(len(b))); s.end_headers(); s.wfile.write(b)
    def do_GET(s):
        n=os.path.basename(urlparse(s.path).path)
        if n=='page.html' or n.endswith('.glsl'): s.ok(open(os.path.join(D,n),'rb').read(),'text/html' if n.endswith('html') else 'text/plain')
        else: s.ok()
    def do_POST(s):
        u=urlparse(s.path); q={k:v[0] for k,v in parse_qs(u.query).items()}; b=s.rfile.read(int(s.headers.get('Content-Length') or 0))
        if u.path=='/log': print(b.decode()[:3000],flush=True)
        elif u.path=='/begin': st['a']=np.zeros((int(q['h']),int(q['w']),3),np.float32)
        elif u.path=='/tile':
            t,x,y=int(q['t']),int(q['x']),int(q['y']); a=np.frombuffer(b,np.float32).reshape(t,t,4); a=a[...,:3]/np.maximum(a[...,3:],1)
            H,W=st['a'].shape[:2]; h,w=min(t,H-y),min(t,W-x); st['a'][y:y+h,x:x+w]=a[:h,:w]
        elif u.path=='/end':
            if 'fail' in q: fail.append(1)
            done.set()
        s.ok()
srv=HTTPServer(('127.0.0.1',0),Hd); threading.Thread(target=srv.serve_forever,daemon=True).start()
prof=tempfile.mkdtemp(prefix='noir-'); t0=time.time()
p=subprocess.Popen(['brave','--headless=new','--no-first-run','--disable-background-networking','--disable-component-update','--disable-sync','--user-data-dir='+prof,
  '--enable-gpu','--ignore-gpu-blocklist','--use-angle='+kv.pop('angle','vulkan'),'--enable-features=Vulkan','--disable-gpu-watchdog',
  f'http://127.0.0.1:{srv.server_port}/page.html?'+urlencode(kv)],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
ok=done.wait(float(os.environ.get('LIMIT','560'))); p.terminate(); p.wait(); shutil.rmtree(prof,ignore_errors=True)
if not ok or fail: sys.exit('render failed or timed out')
a=np.nan_to_num(st['a'][::-1]).copy()
l=a.max(-1); n=np.stack([np.roll(l,d,(0,1)) for d in ((0,1),(0,-1),(1,0),(-1,0),(1,1),(-1,-1),(1,-1),(-1,1))]); bad=l>np.sort(n,0)[-2]*1.12+.002  # stray hot pixels
a[bad]=np.median(np.stack([np.roll(a,d,(0,1)) for d in ((0,1),(0,-1),(1,0),(-1,0))]),0)[bad]
def grade(a):
    a=a*float(kv.get('exp',1.)); H=a.shape[0]
    g=float(kv.get('glow',.05))
    if g: # lens bloom, done small and scaled up
        s=8; h,w=a.shape[0]//s,a.shape[1]//s; m=np.minimum(a[:h*s,:w*s].reshape(h,s,w,s,3).mean((1,3)),4)
        def blur(m,r):
            x=np.arange(-int(3*r)-1,int(3*r)+2); k=np.exp(-x*x/(2*r*r)); k/=k.sum()
            for ax in (0,1): m=np.apply_along_axis(lambda v:np.convolve(v,k,'full')[len(x)//2:len(x)//2+len(v)],ax,m)
            return m
        acc=blur(m,.012*h)+blur(m,.045*h)
        acc=np.stack([np.asarray(Image.fromarray(acc[...,c].astype(np.float32)).resize((a.shape[1],H),Image.BICUBIC)) for c in range(3)],-1)
        a=a+g*np.maximum(acc,0)
    a=(a*(2.51*a+.03))/(a*(2.43*a+.59)+.14)      # filmic curve
    a=np.clip(a-.0008,0,1); a=np.where(a<=.0031308,a*12.92,1.055*np.power(np.maximum(a,1e-9),1/2.4)-.055)
    rng=np.random.default_rng(1); d=(rng.random(a.shape)-rng.random(a.shape))   # dither: no banding, black stays black
    return np.clip(np.round(a*255+d*np.clip(a*255,0,1)),0,255).astype(np.uint8)
Image.fromarray(np.round(a.clip(0,1)*255).astype(np.uint8) if kv.get('mask') else grade(a)).save(out); print(out,a.shape,f'{time.time()-t0:.0f}s')
