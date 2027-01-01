#!/bin/sh
# Prints the updater's tray item: its D-Bus name, icon name and status text, one per line. Prints nothing if it isn't running.
for s in $(busctl --user get-property org.kde.StatusNotifierWatcher /StatusNotifierWatcher org.kde.StatusNotifierWatcher RegisteredStatusNotifierItems | grep -oE '"org\.kde\.StatusNotifierItem-[^"/]+' | tr -d '"'); do
    get() { busctl --user --timeout=2 get-property "$s" /StatusNotifierItem org.kde.StatusNotifierItem "$1" 2>/dev/null; }
    [ "$(get Id)" = 's "Cachy-Update"' ] || continue
    echo "$s"
    get IconName | sed 's/^s "//;s/"$//'
    get ToolTip | sed 's/.* "\([^"]*\)"$/\1/'
    exit
done
