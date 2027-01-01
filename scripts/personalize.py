#!/usr/bin/env python3
"""Fills in your name for the owl and the terminal, and makes the small edits to the original weather and clock widgets. Called by install.sh."""
import json,os,sys
H=os.path.expanduser('~'); here=sys.argv[1]; P=H+'/.local/share/plasma/plasmoids/'
name,tag=os.environ['NAME'],os.environ['TAGLINE']
rd=lambda p:open(p,encoding='utf-8').read()
def wr(p,s): open(p,'w',encoding='utf-8').write(s)
q=lambda s:json.dumps(s,ensure_ascii=False)[1:-1]
p=P+'org.mactheme.owl-stats/contents/ui/main.qml'; wr(p,rd(p).replace('@NAME@',q(name)).replace('@TAGLINE@',q(tag)))
os.makedirs(H+'/.config/fastfetch',exist_ok=True); c=lambda s:q(s).replace('{','{{')
wr(H+'/.config/fastfetch/noir.jsonc',rd(here+'/terminal/noir.jsonc').replace('@NAME@',c(name)).replace('@TAGLINE@',c(tag)))
wr(H+'/.config/fastfetch/owl.kitty',rd(here+'/terminal/owl.kitty'))
def ed(f,*subs):
    s=rd(P+f)
    for a,b,n in subs:
        assert s.count(a)==n,(f,a,s.count(a)); s=s.replace(a,b)
    wr(P+f,s)
W='com.jaxparrow07.macoswidgets.'
ed(W+'weather/contents/ui/components/WeatherData.qml',('"km/h"','"mph"',1),('wind_speed_unit=kmh','wind_speed_unit=mph',1))
ed(W+'clock-square/contents/ui/main.qml',('import "components"\n','import "components"\nimport "../../../../noir"\n',1),('full.visible && colors.showMotion','full.visible && colors.showMotion && !Quiet.busy',2))
