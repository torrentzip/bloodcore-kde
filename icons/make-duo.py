#!/usr/bin/env python3
"""iPhone Duo icon for BlueFerry in the top bar: open foldable, purple-black chrome, tiny app grid. Writes noir-duo-small.png."""
import os,subprocess,sys
here=os.path.dirname(os.path.abspath(__file__)); out=sys.argv[1] if len(sys.argv)>1 else here+'/noir-duo-small.png'
# the bar shows this about 27 pixels wide, so: few, big, bright shapes
apps=[['#3ddc5b','#ffffff','#2f9bff','#ff9f1a'],['#ff3b5c','#35c8ff','#ffd426','#c86bff'],['#ffffff','#ff5fa2','#34e07a','#ff453a']]
X=[14.5,29.5,54.5,69.5]; Y=[21,36.5,52]; W=12
g=''.join(f'<rect x="{x}" y="{y}" width="{W}" height="{W}" rx="3.4" fill="{c}"/><rect x="{x}" y="{y}" width="{W}" height="{W/2}" rx="3.4" fill="#fff" opacity=".22"/>' for y,r in zip(Y,apps) for x,c in zip(X,r))
svg=f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96" width="132" height="132"><defs>
<linearGradient id="chrome" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f6e6ff"/><stop offset=".16" stop-color="#a24dff"/><stop offset=".36" stop-color="#3a0f73"/><stop offset=".5" stop-color="#e3bcff"/><stop offset=".62" stop-color="#7a22e0"/><stop offset=".82" stop-color="#2a0a52"/><stop offset="1" stop-color="#d79bff"/></linearGradient>
<linearGradient id="l" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3b1580"/><stop offset="1" stop-color="#14062b"/></linearGradient>
<linearGradient id="r" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#1b0836"/><stop offset="1" stop-color="#7a1046"/></linearGradient>
<linearGradient id="h" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#000"/><stop offset=".5" stop-color="#c99bff"/><stop offset="1" stop-color="#000"/></linearGradient>
<filter id="b" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="2.4"/></filter></defs>
<g transform="translate(0 5.500)"><rect x="4" y="9" width="88" height="67" rx="15" fill="#9a3dff" opacity=".55" filter="url(#b)"/>
<rect x="3" y="8" width="90" height="69" rx="15" fill="url(#chrome)"/>
<rect x="8" y="13" width="80" height="59" rx="10.500" fill="#050208"/>
<path d="M48 14.500H18.500a9 9 0 0 0-9 9v38a9 9 0 0 0 9 9H48z" fill="url(#l)"/><path d="M48 14.500h29.500a9 9 0 0 1 9 9v38a9 9 0 0 1-9 9H48z" fill="url(#r)"/>
{g}<rect x="46.200" y="8" width="3.600" height="69" fill="url(#h)"/></g></svg>'''
subprocess.run(['rsvg-convert','-o',out],input=svg.encode(),check=True)
