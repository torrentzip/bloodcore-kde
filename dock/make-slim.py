#!/usr/bin/env python3
"""Build org.mactheme.punchi-dock-slim from the installed Punchi Dock: same dock, rectangle 16px less tall. The original is only read.
Run again after a Punchi Dock update, then restart plasmashell."""
import json,os,shutil
P=os.path.expanduser('~/.local/share/plasma/plasmoids/'); O='org.kde.plasma.punchi-dock-remastered'; N='org.mactheme.punchi-dock-slim'; TRIM=8
f='/contents/ui/components/FlatThemeBackground.qml'; s=open(P+O+f).read()
for side in ('topMargin','bottomMargin'):
    a=f'{side}: root.shadowSize + Math'; assert s.count(a)==1, 'dock code changed, check '+f
    s=s.replace(a,f'{side}: root.shadowSize + {TRIM} + Math')
shutil.rmtree(P+N,ignore_errors=True); shutil.copytree(P+O,P+N,symlinks=True); open(P+N+f,'w').write(s)
m=json.load(open(P+N+'/metadata.json')); k=m['KPlugin']; k['Id']=N
for x in [x for x in k if x.startswith('Name')]: k[x]='Punchi Dock Slim'
json.dump(m,open(P+N+'/metadata.json','w'),indent=4,ensure_ascii=False)
for r,_,fs in os.walk(P+N+'/contents/locale'):
    for x in fs:
        if O in x: shutil.copy2(f'{r}/{x}',f'{r}/{x.replace(O,N)}')
print('built',N)
