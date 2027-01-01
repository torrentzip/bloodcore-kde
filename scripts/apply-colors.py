#!/usr/bin/env python3
"""Build crimson copies of the MacTahoe colour scheme, Kvantum theme and GTK theme, and set the three widget accents. Originals of the themes are only read.
Run again after updating a theme or the Liquid Glass widgets."""
import os,re,shutil
H=os.path.expanduser('~'); L=H+'/.local/share'; RED=(220,20,60); HEX='#dc143c'
rd=lambda p:open(p,encoding='utf-8').read()
def wr(p,s): open(p,'w',encoding='utf-8').write(s)
# colour scheme
s=rd(L+'/color-schemes/MacTahoeDark.colors')
for a,b in {'49,91,239':'220,20,60','79,127,239':'236,60,96','130,156,239':'245,160,178','128,152,239':'240,150,170','61,174,233':'255,92,124','41,128,185':'255,92,124'}.items(): s=re.sub(r'(?m)=%s$'%a,'='+b,s)
s=re.sub(r'(?m)^(ForegroundLink)=220,20,60$',r'\1=255,92,124',s); s=re.sub(r'(?m)^(ForegroundActive|ForegroundVisited)=220,20,60$',r'\1=255,92,124',s)
s=re.sub(r'(?m)^(Name(?:\[\w+\])?)=.*$',r'\1=MacTahoe Noir',s); s=re.sub(r'(?m)^ColorScheme=.*$','ColorScheme=MacTahoeNoir',s)
wr(L+'/color-schemes/MacTahoeNoir.colors',s)
# Kvantum
K=H+'/.config/Kvantum/'; os.makedirs(K+'MacTahoeNoir',exist_ok=True)
v=rd(K+'MacTahoe/MacTahoeDark.svg')
for a,b in {'#315bef':HEX,'#195edc':HEX,'#195dda':HEX,'#3776e8':HEX,'#5294e2':'#ec3c60'}.items(): v=re.sub(a,b,v,flags=re.I)
wr(K+'MacTahoeNoir/MacTahoeNoir.svg',v)
c=rd(K+'MacTahoe/MacTahoeDark.kvconfig').replace('highlight.color=#a0b4f8','highlight.color='+HEX).replace('link.color=#3484e2','link.color=#ff5c7c').replace('link.visited.color=#452886','link.visited.color=#b57bff')
wr(K+'MacTahoeNoir/MacTahoeNoir.kvconfig',c)
# GTK
T=H+'/.themes/'; shutil.rmtree(T+'MacTahoe-Noir',ignore_errors=True); shutil.copytree(T+'MacTahoe-Dark',T+'MacTahoe-Noir',symlinks=True)
for r,_,fs in os.walk(T+'MacTahoe-Noir'):
    for f in fs:
        p=f'{r}/{f}'
        if os.path.islink(p): continue
        if f=='index.theme': wr(p,rd(p).replace('MacTahoe-Dark','MacTahoe-Noir'))
        elif f.endswith(('.css','.svg')) or f=='gtkrc':
            t=rd(p); u=re.sub('#0088ff|#2e7cf7',HEX,t,flags=re.I); u=re.sub(r'rgba?\((?:0, ?136, ?255|46, ?124, ?247)\b',lambda m:m[0].split('(')[0]+'(220, 20, 60',u)
            if u!=t: wr(p,u)
# Plasma style (search fields, password box, sliders)
import gzip,json
D=L+'/plasma/desktoptheme/'; shutil.rmtree(D+'MacTahoe-Noir',ignore_errors=True); shutil.copytree(D+'MacTahoe-Dark',D+'MacTahoe-Noir',symlinks=True)
n=0
for r,_,fs in os.walk(D+'MacTahoe-Noir'):
    for f in fs:
        p=f'{r}/{f}'
        if os.path.islink(p) or not f.endswith(('.svg','.svgz')): continue
        raw=open(p,'rb').read(); z=raw[:2]==b'\x1f\x8b'; t=(gzip.decompress(raw) if z else raw).decode('utf-8')
        u=re.sub('#(?:315bef|0088ff|2e7cf7|3daee9|195edc|195dda|5294e2|3776e8|0860f2|1a73e8|547fde|3a6cd9|1e92ff|3daee6)',HEX,t,flags=re.I)
        if u!=t: n+=1; b=u.encode(); open(p,'wb').write(gzip.compress(b) if z else b)
p=D+'MacTahoe-Noir/metadata.json'; m=json.load(open(p)); m['KPlugin'].update(Id='MacTahoe-Noir',Name='MacTahoe-Noir'); json.dump(m,open(p,'w'),indent=4)
p=D+'MacTahoe-Noir/metadata.desktop'
if os.path.exists(p): wr(p,re.sub(r'(?m)^(Name|X-KDE-PluginInfo-Name)=.*$',r'\1=MacTahoe-Noir',rd(p)))
print('plasma svgs recoloured:',n)
# widgets: three touches only
W=L+'/plasma/plasmoids/com.jaxparrow07.macoswidgets.'
def sub(p,a,b):
    t=rd(p)
    if b in t: return
    assert t.count(a)==1,(p,a); wr(p,t.replace(a,b))
sub(W+'clock-square/contents/ui/main.qml','tickColor: colors.foreground','tickColor: "#b57bff"')
sub(W+'calendar/contents/ui/components/MacOSColors.qml','todayAccent: isGlass ? (glassIsLight ? accentRed : "#ffffff") : accentRed',f'todayAccent: "{HEX}"')
sub(W+'calendar/contents/ui/main.qml','punchOutText: colors.punchOutText','punchOutText: false')
sub(W+'calendar/contents/ui/main.qml','    function _pillColorFor(ev) {\n','    function _pillColorFor(ev) {\n        return "#a45cff"; // noir accent\n')
sub(L+'/plasma/plasmoids/org.mactheme.control-center/contents/ui/main.qml','color accent: "#0a84ff"',f'color accent: "{HEX}"')
print('done')
