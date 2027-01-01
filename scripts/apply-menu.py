#!/usr/bin/env python3
"""Right-click menus in the terminal's colours (Konsole profile Noir): black-violet glass, violet text and hairlines, crimson highlight.
Run after apply-glass.py. Safe to run again. Apps, plasmashell included, pick it up when restarted."""
import os,re
p=os.environ.get('NOIR_CONFIG',os.path.expanduser('~/.config'))+'/Kvantum/MacTahoeNoir/MacTahoeNoir'
BG,TEXT,LINE='#0a0514','#c9a7ff','#c9a7ff'
s=open(p+'.svg',encoding='utf-8').read()
def span(i):
    m=re.search(r'<(\w+)\b[^<>]*\bid="%s"[^<>]*>'%re.escape(i),s)
    if not m: return None
    if m[0].endswith('/>'): return m.start(),m.end()
    n,e=1,m.end()
    for t in re.finditer(r'<%s\b[^<>]*?(/?)>|</%s>'%(m[1],m[1]),s[e:]):
        n+=-1 if t[0].startswith('</') else (0 if t[1] else 1)
        if n==0: return m.start(),e+t.end()
parts=('','-top','-left','-right','-bottom','-topleft','-topright','-bottomleft','-bottomright'); hits=0
for i in ['menu-normal'+x for x in parts]+['menu-shadow'+x for x in parts]+['menuitem-separator']:
    r=span(i)
    if not r: continue
    b=s[r[0]:r[1]]
    def el(m):
        t=m[0]
        if re.search(r'#ffffff|%s'%LINE,t):   # hairlines
            t=t.replace('#ffffff',LINE); t=re.sub(r'(?<![-\w])opacity:0\.(?:1|06)(?=[;"])','opacity:0.24',t)
        return re.sub(r'#333333',BG,t)
    n=re.sub(r'<(?:path|rect)\b[^<>]*>',el,b); hits+=n!=b; s=s[:r[0]]+n+s[r[1]:]
open(p+'.svg','w',encoding='utf-8').write(s)
c=open(p+'.kvconfig',encoding='utf-8').read()
c=re.sub(r'(?m)^reduce_menu_opacity=.*$','reduce_menu_opacity=32',c)
for sec in ('Menu','MenuItem'): c=re.sub(r'(?ms)(^\[%s\]\n.*?^text\.normal\.color=)\S+'%sec,r'\g<1>'+TEXT,c,count=1)
open(p+'.kvconfig','w',encoding='utf-8').write(c); print('menu parts recoloured:',hits)
