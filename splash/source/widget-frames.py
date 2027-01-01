#!/usr/bin/env python3
"""Render the owl for the desktop widget, cut out. widget-frames.py OUTDIR [spp]
00 rest, 01-05 blink, 06-13 turn to the left, 14-21 tilt (both are played forwards, held, then backwards)"""
import sys,os,subprocess
from concurrent.futures import ThreadPoolExecutor
import numpy as np
from PIL import Image
D=os.path.dirname(os.path.abspath(__file__)); out=sys.argv[1]; spp=sys.argv[2] if len(sys.argv)>2 else '256'; os.makedirs(out,exist_ok=True)
ss=lambda x:x*x*(3-2*x)
REST=dict(u_hx=1.70,u_hy=.71,u_hz=.24,u_yaw=-.10,u_pit=.0,u_rol=.05,u_eye=1)
TURN=dict(REST,u_hx=1.66,u_yaw=-1.0,u_rol=0); TILT=dict(REST,u_hx=1.66,u_hy=.69,u_yaw=.06,u_rol=.42)
mix=lambda a,b,k:{n:a[n]+(b[n]-a[n])*k for n in a}
F=[REST]+[dict(REST,u_eye=e) for e in(.55,.12,0,.3,.72)]+[mix(REST,TURN,ss((i+1)/8)) for i in range(8)]+[mix(REST,TILT,ss((i+1)/8)) for i in range(8)]
def go(i):
    p=[f'{k}={v:.4f}' for k,v in F[i].items()]+['u_glo=1','u_lit=1','u_red=1','u_solo=1','w=760','h=880','bg=0','drop=0','tx=1.68','ty=.32','dist=6.2','yaw=0','pitch=.06','zoom=2.35']
    for n,x in(('c',[f'spp={spp}']),('m',['spp=32','mask=1'])):
        subprocess.run([sys.executable,D+'/render.py',f'{out}/{n}{i:02d}.png']+p+x,check=True,stdout=subprocess.DEVNULL)
    c=np.asarray(Image.open(f'{out}/c{i:02d}.png').convert('RGB')).astype(float); m=np.asarray(Image.open(f'{out}/m{i:02d}.png').convert('L')).astype(float)/255
    a=np.maximum(m,c.max(-1)/255*(m<1))       # the lens glow round the owl stays, as light
    rgb=np.where(a[...,None]>0,c/np.maximum(a[...,None],1/255),0).clip(0,255)
    Image.fromarray(np.dstack([rgb,a*255]).round().astype(np.uint8),'RGBA').save(f'{out}/{i:02d}.png')
    os.remove(f'{out}/c{i:02d}.png'); os.remove(f'{out}/m{i:02d}.png')
if __name__=='__main__':
    with ThreadPoolExecutor(3) as ex: list(ex.map(go,[int(a) for a in sys.argv[3:]] or range(len(F))))
