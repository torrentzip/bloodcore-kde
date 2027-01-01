#!/usr/bin/env python3
"""Arch logo in the Noir apple's style, for the update icon in the tray. Writes noir-arch-small.png and noir-arch-small-updates.png."""
import os,subprocess
here=os.path.dirname(os.path.abspath(__file__))
# Official outline (archlinux-logo.svg) without its two small notches, which blur into mush at 21px
P=('m127.98 12.07c-10.316 25.309-16.543 41.855-28.031 66.41L96.59 85.54c-14.703 30.68-37.742 74.391-84.492 158.39 36.746-21.219 65.23-34.293 91.773-39.289'
   '-1.1406-4.8945-1.7852-10.195-1.7422-15.734l0.042969-1.1719c0.58203-23.551 12.828-41.645 27.336-40.418 14.508 1.2266 25.781 21.316 25.199 44.867'
   '-0.10938 4.4219-0.60938 8.6914-1.4805 12.641 26.258 5.1328 54.438 18.18 90.684 39.105L224.29 207.6 216.18 192.57c-61.941-115.32-66.957-130.66-88.199-180.5z')
def svg(dot):
    cut='<mask id="k"><rect width="256" height="256" fill="#fff"/><circle cx="206" cy="206" r="53" fill="#000"/></mask>' if dot else ''
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="4 4 248 248" width="96" height="96"><defs>{cut}
<linearGradient id="rim" gradientUnits="userSpaceOnUse" x1="30" y1="60" x2="225" y2="170"><stop offset="0" stop-color="#9a5cff"/><stop offset=".5" stop-color="#d45cf0"/><stop offset="1" stop-color="#ff2f62"/></linearGradient>
<linearGradient id="body" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4a2a78"/><stop offset=".55" stop-color="#1f1038"/><stop offset="1" stop-color="#0d0618"/></linearGradient>
<linearGradient id="blood" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff2a55"/><stop offset="1" stop-color="#c40028"/></linearGradient>
<clipPath id="c"><path d="{P}"/></clipPath><filter id="b" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="5"/></filter></defs>
<g {'mask="url(#k)"' if dot else ''}><g clip-path="url(#c)"><path d="{P}" fill="url(#body)"/>
<path d="M150 50 C140 92 150 112 146 134 C158 142 168 158 171 178 C173 192 184 190 185 204 C186 214 195 214 196 204 C197 194 206 200 208 214 L262 262 L256 60 Z" fill="url(#blood)"/>
<path d="{P}" fill="none" stroke="url(#rim)" stroke-width="26" filter="url(#b)" opacity=".7"/>
<path d="{P}" fill="none" stroke="url(#rim)" stroke-width="15"/>
<path d="M118 66 C108 92 96 118 82 146" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" opacity=".55"/></g></g>
{'<circle cx="206" cy="206" r="40" fill="#fff"/>' if dot else ''}</svg>'''
for dot,n in ((0,'noir-arch-small.png'),(1,'noir-arch-small-updates.png')):
    subprocess.run(['rsvg-convert','-o',f'{here}/{n}'],input=svg(dot).encode(),check=True)
