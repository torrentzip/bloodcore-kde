#!/usr/bin/env python3
"""Render the splash animation. frames.py OUTDIR [spp] [frame numbers...]
0..N-1 = the story at 30 fps, N..N+4 = one blink (played now and then while waiting)."""
import sys,os,subprocess
from concurrent.futures import ThreadPoolExecutor
D=os.path.dirname(os.path.abspath(__file__)); out=sys.argv[1]; spp=sys.argv[2] if len(sys.argv)>2 else '192'
N=48; BLINK=[.55,.12,0,.35,.75]
def ss(a,b,t): x=min(1,max(0,(t-a)/(b-a))); return x*x*(3-2*x)
def key(ks,t):
    if t<=ks[0][0]: return ks[0][1]
    for (a,u),(b,v) in zip(ks,ks[1:]):
        if t<=b: k=ss(a,b,t); return tuple(x+(y-x)*k for x,y in zip(u,v))
    return ks[-1][1]
#        x    y    z    yaw   pitch roll
REST=(1.70,.70,.22,-.30,.0,.0); LOOK=(1.72,.72,.24,-1.0,.05,.0); BACK=(1.84,.80,.22,-1.45,.0,.10); BITE=(1.24,.32,.88,-1.75,.0,.0)
TUG=(1.29,.36,.88,-1.70,.0,.16); END=(1.68,.71,.27,-.32,.03,.20)
POSE=[(.18,REST),(.34,LOOK),(.44,BACK),(.60,BITE),(.68,TUG),(.76,BITE),(.84,TUG),(1.18,END)]
def params(i):
    t=min(i,N-1)/30; p=dict(zip(('u_hx','u_hy','u_hz','u_yaw','u_pit','u_rol'),key(POSE,t)))
    hit=.59
    eye=key([(.0,(0,)),(.15,(1,)),(.50,(1,)),(.60,(.45,)),(.86,(.45,)),(1.05,(1,))],t)[0]
    p.update(u_eye=eye if i<N else BLINK[i-N], u_glo=ss(0,.12,t), u_lit=ss(.12,.42,t), u_bit=int(t>=hit), u_red=int(t>=hit),
      u_jaw=key([(.40,(0,)),(.54,(1,)),(.62,(.25,)),(.70,(.5,)),(.78,(.2,)),(.95,(0,))],t)[0],
      u_run=ss(.74,1.35,t), u_spl=max(0,t-hit), u_tilt=key([(.58,(0,)),(.63,(.05,)),(.72,(-.035,)),(.80,(.03,)),(1.0,(-.01,)),(1.15,(0,))],t)[0])
    return p
def go(i):
    subprocess.run([sys.executable,D+'/render.py',f'{out}/{i:02d}.png','w=1120','h=800',f'spp={spp}','bg=0','drop=0','tx=.68','ty=.18','dist=6.4','yaw=0','pitch=.06']
      +[f'{k}={v:.4f}' for k,v in params(i).items()],check=True,stdout=subprocess.DEVNULL)
if __name__=='__main__':
    os.makedirs(out,exist_ok=True); L=[int(a) for a in sys.argv[3:]] or range(N+len(BLINK))
    with ThreadPoolExecutor(3) as ex: list(ex.map(go,L))
