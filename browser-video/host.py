#!/usr/bin/python3 -I
"""Noir PiP helper: turns the extension's messages into a D-Bus signal for the music widget. No network."""
import json, struct, sys
import dbus, dbus.lowlevel
NAME = 'org.mactheme.NoirPip'
bus = dbus.SessionBus(); bus.request_name(NAME)
def emit(d):
    m = dbus.lowlevel.SignalMessage('/Pip', NAME, 'State'); m.append(json.dumps(d), signature='s')
    bus.send_message(m); bus.flush()
r = sys.stdin.buffer
while len(n := r.read(4)) == 4:
    size = struct.unpack('=I', n)[0]
    if size > 65536: break
    s = json.loads(r.read(size)); out = {'live': bool(s.get('live'))}
    if out['live']:
        d, z = float(s['dpr']), float(s['zoom'])
        out.update({k: float(s[k]) * d for k in ('x', 'y', 'w', 'h', 'iw', 'ih')}, title=str(s['title'])[:300])  # real pixels
        # distance from the window's left edge to the page, for side panels
        if s.get('edge'): e = [float(v) for v in s['edge']]; out['left'] = (e[0] - e[1] * z) * d / z
        if '--debug' in sys.argv: print(s, out, file=sys.stderr)
    emit(out)
emit({'live': False})
