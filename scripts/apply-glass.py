#!/usr/bin/env python3
"""Glass window frames and toolbars for the Noir look. Run after noir-accents/apply-colors.py (that script rebuilds the copies this one edits).
Builds the window frame theme MacTahoe-Noir and edits our Noir copies of the Kvantum and GTK themes. The MacTahoe originals are only read."""
import os,re,shutil,json,sys
H=os.path.expanduser('~'); C=os.environ.get('NOIR_CONFIG',H+'/.config'); D=os.environ.get('NOIR_DATA',H+'/.local/share')
TINT='#140f1a'; A='0.62'   # one tint and strength everywhere, so frame, toolbar and window look like one pane
rd=lambda p:open(p,encoding='utf-8').read()
def wr(p,s): open(p,'w',encoding='utf-8').write(s)
def mask(s):
    """Plasma only blurs behind a frame that has 'mask-*' shapes: the frame's outline without its shadow."""
    for i in ('topleft','top','topright','left','center','right','bottomleft','bottom','bottomright'):
        m=re.search(r'<(g|path|rect|use)\b[^<>]*\bid="decoration-%s"[^<>]*>'%i,s)
        e=m.end()
        if m[1]=='g':
            n=1
            for t in re.finditer(r'<g\b[^<>]*?(/?)>|</g>',s[e:]):
                n+= -1 if t[0]=='</g>' else (0 if t[1] else 1)
                if n==0: e+=t.end(); break
        elif not m[0].endswith('/>'): e=s.index('</'+m[1]+'>',e)+len(m[1])+3
        c=s[m.start():e]
        def shape(t):
            t=t[0]; hide='url(#' in t
            t=re.sub(r'\sstyle="[^"]*"','',t); t=re.sub(r'\sid="(?!decoration-)[^"]*"','',t)
            return re.sub(r'(/?>)$',(' style="fill:#000000;fill-opacity:%d"'%(0 if hide else 1))+r'\1',t)
        c=re.sub(r'<(?:path|rect)\b[^<>]*>',shape,c).replace('decoration-','mask-')
        s=s[:e]+c+s[e:]
    return s
# window frames (all three sizes)
T=D+'/aurorae/themes/'
for v in ('','-1.25x','-1.5x'):
    src,dst='MacTahoe-Dark'+v,'MacTahoe-Noir'+v
    shutil.rmtree(T+dst,ignore_errors=True); shutil.copytree(T+src,T+dst,symlinks=True)
    s=rd(T+dst+'/decoration.svg')
    s=re.sub(r'(?i)fill:#(?:333333|363636|242424);fill-opacity:1',f'fill:{TINT};fill-opacity:{A}',s); s=re.sub(r'(?i)fill:#(?:333333|363636|242424)(?=[;"])',f'fill:{TINT};fill-opacity:{A}',s)
    wr(T+dst+'/decoration.svg',mask(s))
    r=T+dst+f'/{src}rc'; t=re.sub(r'(?m)^Blur=.*$','Blur=true',rd(r)); t=re.sub(r'(?m)^InactiveTextColor=.*$','InactiveTextColor=165,160,172',t); os.remove(r); wr(T+dst+f'/{dst}rc',t)
    for f in ('metadata.json','metadata.desktop'):
        p=T+dst+'/'+f
        if os.path.exists(p): wr(p,rd(p).replace(src,dst))
# KDE apps
p=C+'/Kvantum/MacTahoeNoir/MacTahoeNoir.svg'; s=rd(p)
def el(m):
    t,i=m.group(0),re.search(r'\bid="([^"]*)"',m.group(0))
    if not i: return t
    i=i.group(1)
    if re.match(r'(toolbar|menubar|titlebar)-(normal|focused)',i) and re.search('#(333333|242424)',t): return re.sub(r'fill:#(?:333333|242424)(;fill-opacity:[\d.]+)?','fill:#000000;fill-opacity:0',t)
    if re.match(r'(window|dialog)-normal(-inactive)?$',i): return re.sub(r'opacity:[\d.]+;fill:#\w{6}',f'opacity:0.72;fill:{TINT}',t,count=1)
    return t
s=re.sub(r'<(?:path|rect)\b[^<>]*>',el,s); wr(p,s)
p=p[:-3]+'kvconfig'; s=rd(p); s=re.sub(r'(?m)^(opaque=.*),konsole\b',r'\1',s); s=re.sub(r'(?m)^((?:inactive\.)?window\.color)=.*$',rf'\1={TINT}',s); wr(p,s)
# GTK apps, and the frame colour Brave takes from the GTK theme
G=os.environ.get('NOIR_THEMES',H+'/.themes')+'/MacTahoe-Noir/'
for r,_,fs in os.walk(G):
    if not re.search(r'gtk-[34]',r): continue
    for f in fs:
        q=f'{r}/{f}'
        if f.endswith('.css') and not os.path.islink(q):
            t=rd(q); u=re.sub('#333333\\b','#1b1522',t); u=re.sub('#242424\\b',TINT,u); u=u.replace('rgba(51, 51, 51,','rgba(27, 21, 34,').replace('rgba(36, 36, 36,','rgba(20, 15, 26,')
            if u!=t: wr(q,u)
# colour scheme: apps that paint their own bars (System Monitor, System Settings)
p=D+'/color-schemes/MacTahoeNoir.colors'; s=rd(p)
for a,b in {'51,51,51':'27,21,34','36,36,36':'20,15,26','54,54,54':'27,21,34','46,46,46':'30,24,38','66,66,66':'38,31,47'}.items(): s=re.sub(rf'(?m)^((?:Background\w+|activeBackground|inactiveBackground)=){a}$',rf'\g<1>{b}',s)
wr(p,s); print('glass themes built')
