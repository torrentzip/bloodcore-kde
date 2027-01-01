#!/usr/bin/env python3
"""Dark (iOS-style) app icons as a small theme, MacTahoe-noir, that inherits MacTahoe-dark. Source icons are only read."""
import os,re,shutil,sys
H=os.path.expanduser('~'); SRC=H+'/.local/share/icons/MacTahoe/apps/scalable'; OUT=sys.argv[1] if len(sys.argv)>1 else H+'/.local/share/icons/MacTahoe-noir'
TILE=re.compile(r'<(?:rect|path)\b[^>]*(?:width="56(?:\.002)?"|width="14\.817"|d="M5\.36 1\.058c-1\.53 0-2\.577\.457-3\.26 1\.2|d="M20\.26 4c-5\.782|d="M17\.001 4A12)[^>]*>',re.S)
def num(t,a,d): m=re.search(r'\b'+a+r'="([-\d.]+)"',t); return float(m.group(1)) if m else d
def stops(t,gid,cols):
    def f(m):
        it=iter(cols); last=cols[-1]
        return re.sub(r'(stop-color[=:]"?)[^";/]+',lambda s:s.group(1)+next(it,last),m.group(0))
    return re.sub(r'<(linear|radial)Gradient[^>]*\bid="'+re.escape(gid)+r'".*?</\1Gradient>',f,t,flags=re.S)
def dark(name,glyph=None,fix=None):
    t=open(f'{SRC}/{name}.svg').read(); n=0
    def f(m):
        nonlocal n; e=m.group(0)
        if 'opacity:.15' in e: return e                      # drop shadow
        if 'filter=' in e or re.search(r'url\(#[ef]\)" [^>]*opacity=',e):  # bright inner rim -> faint
            return re.sub(r'\sopacity="[^"]*"','',e).replace('<path','<path opacity=".22"',1)
        n+=1
        if n>1: return e
        e=re.sub(r'fill:url\([^)]*\);?','',e); e=re.sub(r'\sfill="[^"]*"','',e)
        return re.sub(r'^<(rect|path)',r'<\1 fill="url(#noir)"',e)
    t=TILE.sub(f,t)
    if not n: raise SystemExit('no tile found in '+name)
    t=re.sub(r'(<svg\b[^>]*>)',r'\1<linearGradient id="noir" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#343437"/><stop offset="1" stop-color="#111113"/></linearGradient>',t,count=1)
    for g,c in (glyph or {}).items(): t=stops(t,g,c)
    for a,b in fix or []:
        if not re.search(a,t): print('  pattern missing in',name,a[:40])
        t=re.sub(a,b,t)
    return t
W=r'fill="#fff"'
blue=['#0a6bff','#19d0ff']
J={ 'brave':{}, 'shotwell':{}, 'multimedia-volume-control':{}, 'btrfs-assistant':{}, 'preferences-desktop-emoticons':{}, 'menu-editor':{}, 'firefox':dict(fix=[(r'<path d="M18 4C',r'<path opacity=".10" d="M18 4C')]), 'preferences-system':{},
 'calc':dict(glyph={'d':['#38383b','#58585c']},fix=[('stroke="#2e2d2d" stroke-width=".159"','stroke="#77777c" stroke-width=".12"')]),
 'discord':dict(glyph={'b':['#5560ee','#98a0ff']}),
 'file-manager':dict(glyph={'c':['#19c8ff','#0a62ff'],'h':['#ffffff','#ffffff']},fix=[(r'<rect width="\.529"',r'<rect fill="#fff" width=".529"'),('stroke="#000"','stroke="#fff"')]),
 'heroic':dict(fix=[(W,'fill="#1cc4ff"')]), 'wine':dict(fix=[(W,'fill="#2f8bff"')]),
 'kate':dict(glyph={k:blue for k in 'bcdefg'}),
 'vim':dict(glyph={'c':['#1fc47c','#4fe08f']}),
 'text-editor':dict(fix=[(r'<path d="M4\.192',r'<path fill="#fff" d="M4.192')]),
 'accessories-screenshot':dict(glyph={'linearGradient10':['#d8d8dc','#ffffff'],'linearGradient18':['#ffffff','#ffffff']}),
 **{'qt'+k:dict(glyph={'b':['#4fc40a','#9be85a']}) for k in ('assistant','designer','linguistic','dbusviewer')},
 'mpv':{}, 'hwinfo':{}, 'hwloc':{}, 'preferences-kde-connect':{}, 'elisa':{}, 'gnome-music':{} }
# CachyOS logo -> the apple; update-tray icons -> the Arch logo from make-arch.py (white dot = updates available)
APPLE={'noir-apple-small.png':['cachyos'],
       'noir-duo-small.png':['smartphone-symbolic','phone-symbolic'],  # BlueFerry in the top bar, from make-duo.py
       'noir-arch-small.png':['cachy-update-'+c for c in ('blue','dark','light')],
       'noir-arch-small-updates.png':['cachy-update_updates-available-'+c+x for c in ('blue','dark','light') for x in ('','-cb')]}
if __name__=='__main__':
    A=OUT+'/apps/scalable'
    if os.path.isdir(OUT):
        assert os.path.basename(OUT)=='MacTahoe-noir'; shutil.rmtree(OUT)
    os.makedirs(A); alias={}
    for f in os.listdir(SRC): alias.setdefault(os.path.basename(os.path.realpath(f'{SRC}/{f}')),[]).append(f)
    for n,kw in J.items():
        try: s=dark(n,**kw)
        except (SystemExit,FileNotFoundError) as e: print('SKIP',e); continue
        open(f'{A}/{n}.svg','w').write(s)
        for a in alias.get(n+'.svg',[]):
            if a!=n+'.svg': os.symlink(n+'.svg',f'{A}/{a}')
    import base64
    # CachyOS Package Installer is the App Store in the dock: the Mac icon on a dark tile, with a fainter rim
    open(A+'/cachyos-pi.svg','w').write(dark('Appstore',fix=[(r'<g filter="url\(#p\)" opacity="\.75"','<g filter="url(#p)" opacity=".28"')]))
    for png,names in APPLE.items():
        b=base64.b64encode(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),png),'rb').read()).decode()
        for n in names: open(f'{A}/{n}.svg','w').write('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="64" height="64"><image width="64" height="64" xlink:href="data:image/png;base64,'+b+'"/></svg>')
    shutil.copy(os.path.join(os.path.dirname(os.path.abspath(__file__)),'messages.svg'),A+'/io.weirdware.BlueFerry.svg')  # iMessage-style icon for BlueFerry
    open(OUT+'/index.theme','w').write('[Icon Theme]\nName=MacTahoe-noir\nComment=Dark app icons on top of MacTahoe-dark\nInherits=MacTahoe-dark,hicolor,breeze\nDirectories=apps/scalable\n\n[apps/scalable]\nContext=Applications\nSize=64\nMinSize=8\nMaxSize=1024\nType=Scalable\n')
    print(len(os.listdir(A)),'names')
