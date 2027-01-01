#!/usr/bin/env python3
"""Talks to Discord's tray item and to KDE's screen-sharing item over D-Bus.
state            print JSON: Discord's item, mute/deafen, unread, and who is sharing the screen
menu <label>     choose an entry of Discord's tray menu
stop <service>   choose End on that screen-sharing item"""
import json, sys, time
import dbus
bus = dbus.SessionBus(); PROPS = "org.freedesktop.DBus.Properties"; ITEM = "org.kde.StatusNotifierItem"; MENU = "com.canonical.dbusmenu"

def get(name, path, prop, iface=ITEM):
    return bus.get_object(name, path, introspect=False).Get(iface, prop, dbus_interface=PROPS, timeout=2)
def items():
    for s in get("org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher", "RegisteredStatusNotifierItems", "org.kde.StatusNotifierWatcher"):
        name, _, path = str(s).partition("/")
        try: yield name, "/" + path, str(get(name, "/" + path, "Id"))
        except dbus.DBusException: pass
def is_discord(i): return i.startswith("discord_status_icon")
def is_cast(i): return i == "xdg-desktop-portal-kde"
def menu(name, path):
    o = bus.get_object(name, str(get(name, path, "Menu")), introspect=False)
    _, root = o.GetLayout(dbus.Int32(0), dbus.Int32(-1), dbus.Array([], signature="s"), dbus_interface=MENU, timeout=2)
    return o, [(int(c[0]), c[1]) for c in root[2]]
def click(o, i): o.Event(dbus.Int32(i), "clicked", dbus.String("", variant_level=1), dbus.UInt32(int(time.time()) & 0xFFFFFFFF), dbus_interface=MENU, timeout=3)
def unread(name, path):   # Discord draws a red badge on its icon
    try: pics = get(name, path, "IconPixmap")
    except dbus.DBusException: return False
    if not pics: return False
    raw = bytes(pics[0][2]); return sum(raw[i] > 128 and raw[i+1] > 170 and raw[i+2] < 110 and raw[i+3] < 110 for i in range(0, len(raw), 4)) > 4

def state():
    r = {"service": "", "mute": False, "deafen": False, "unread": False, "casts": []}
    for name, path, i in items():
        try:
            if is_discord(i):
                r["service"] = name; r["unread"] = unread(name, path)
                for _, p in menu(name, path)[1]:
                    k = str(p.get("label", "")).replace("_", "").lower()
                    if k in ("mute", "deafen"): r[k] = int(p.get("toggle-state", 0)) == 1
            elif is_cast(i):
                tip = get(name, path, "ToolTip"); r["casts"].append({"service": name, "title": str(tip[2]), "text": str(tip[3]), "discord": "discord" in str(tip[3]).lower()})
        except dbus.DBusException: pass
    print(json.dumps(r))

cmd, arg = sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else ""
if cmd == "state": state()
elif cmd == "menu":
    for name, path, i in items():
        if not is_discord(i): continue
        o, entries = menu(name, path)
        for n, p in entries:
            if str(p.get("label", "")).replace("_", "") == arg: click(o, n); break
elif cmd == "stop":
    for name, path, i in items():
        if name != arg or not is_cast(i): continue
        o, entries = menu(name, path)
        for n, p in entries:
            if str(p.get("icon-name", "")) == "process-stop": click(o, n); break
