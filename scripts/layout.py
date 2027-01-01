#!/usr/bin/env python3
"""Writes the top bar, dock and desktop widgets for this computer. plasmashell must be stopped. Called by install.sh.
BLOODCORE_ACTIVITY, BLOODCORE_DESKTOP and BLOODCORE_SCREEN (like 2560x1440) override what is detected."""
import json,os,re,subprocess,sys
H=os.path.expanduser('~'); C=H+'/.config/'
def run(*a):
    try: return subprocess.run(a,capture_output=True,text=True,timeout=10).stdout.strip()
    except (OSError,subprocess.TimeoutExpired): return ''
act=os.environ.get('BLOODCORE_ACTIVITY') or run('qdbus6','org.kde.ActivityManager','/ActivityManager/Activities','CurrentActivity')
desk=os.environ.get('BLOODCORE_DESKTOP') or run('qdbus6','org.kde.KWin','/VirtualDesktopManager','org.kde.KWin.VirtualDesktopManager.current')
if not act or not desk: sys.exit("Couldn't read this session's desktop IDs. Run the installer inside a Plasma session.")
size=os.environ.get('BLOODCORE_SCREEN')
if not size:
    try:
        o=[x for x in json.loads(run('kscreen-doctor','-j'))['outputs'] if x.get('enabled')]
        m=min(o,key=lambda x:x.get('priority') or 99); s=m['size']; k=m.get('scale') or 1; size=f"{round(s['width']/k)}x{round(s['height']/k)}"
    except (ValueError,KeyError): size='2560x1440'
w,h=map(int,size.split('x')); g=lambda v:max(0,v//16*16)
# left column, 16px gaps; widgets that don't fit on a small screen are left out
col=[(191,16,16,176,176),(192,208,16,176,176),(193,16,208,368,176),(194,16,400,368,224),(196,16,640,368,528)]
fit=[c for c in col if c[2]+c[4]<=h-34]; gone=[c[0] for c in col if c not in fit]
pos=fit+[(156,g((w-816)//2),g(h-128),816,80),(204,w-112,h-112,96,96)]
geo=''.join('Applet-%d:%d,%d,%d,%d,0;'%p for p in pos)
t=open(sys.argv[1],encoding='utf-8').read()
for a,b in (('@GEOMETRY@',f'ItemGeometries-{w}x{h}={geo}\nItemGeometriesHorizontal={geo}'),('@ACTIVITY@',act),('@VDESK@',desk),('@HOME@',H)): t=t.replace(a,b)
t='\n'.join(p for p in re.split(r'\n(?=\[)',t) if not any(f'[Applets][{i}]' in p.split('\n')[0] for i in gone))
# only pin apps that are installed
dirs=[H+'/.local/share/applications','/usr/local/share/applications','/usr/share/applications','/var/lib/flatpak/exports/share/applications']
there=lambda s:any(os.path.exists(f'{d}/{s}') for d in dirs)
unesc=lambda s:re.sub(r"\\(.)",lambda m:{"n":"\n","t":"\t","s":" "}.get(m[1],m[1]),s); esc=lambda s:s.replace("\\","\\\\").replace("\n","\\n").replace("\t","\\t")
def pins(m): return 'dockItemsJson='+esc(json.dumps([i for i in json.loads(unesc(m[1])) if not i.get('storageId') or there(i['storageId'])],ensure_ascii=False,separators=(',',':')))
t=re.sub(r'(?m)^dockItemsJson=(.*)$',pins,t)
open(C+'plasma-org.kde.plasma.desktop-appletsrc','w',encoding='utf-8').write(t.rstrip('\n')+'\n')
# the Meta key opens the dock's menu instead of the standard launcher
p=C+'kglobalshortcutsrc'
if os.path.exists(p):
    s=open(p,encoding='utf-8').read(); open(p,'w',encoding='utf-8').write(re.sub(r'(?m)^(activate application launcher=)Meta(?:\\t|\t)Alt\+F1,',r'\1Alt+F1,',s))
if gone: print('Screen too small for widgets',gone,'- left out')
print(f'Layout written for a {w}x{h} desktop')
