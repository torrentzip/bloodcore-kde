#!/bin/bash
# Opens Konsole in the Desktop folder (or the folder given) with its corner at the mouse pointer, kept on that screen.
dir=${1:-$(xdg-user-dir DESKTOP)}; [ -d "$dir" ] || dir=$HOME
name=noir-terminal-here-$$; js=$(mktemp "${XDG_RUNTIME_DIR:-/tmp}/$name.XXXX.js")
cat > "$js" <<'JS'
const at = { x: workspace.cursorPos.x, y: workspace.cursorPos.y }
function place(w) {
    if (!w.normalWindow || String(w.resourceClass).indexOf("konsole") < 0) return
    workspace.windowAdded.disconnect(place)
    const a = workspace.clientArea(KWin.PlacementArea, workspace.screenAt(at), workspace.currentDesktop), g = w.frameGeometry
    w.frameGeometry = { x: Math.max(a.x, Math.min(at.x, a.x + a.width - g.width)), y: Math.max(a.y, Math.min(at.y, a.y + a.height - g.height)), width: g.width, height: g.height }
}
workspace.windowAdded.connect(place)
JS
call() { gdbus call --session -d org.kde.KWin -o "$1" -m "org.kde.kwin.$2" "${@:3}" 2>/dev/null; }
id=$(call /Scripting Scripting.loadScript "$js" "$name" | tr -dc '0-9-')
[ -n "$id" ] && call "/Scripting/Script$id" Script.run >/dev/null
# its own unit, so restarting the desktop never closes the terminal
systemd-run --user --quiet --collect --slice=app.slice -- konsole --workdir "$dir"
sleep 6; call /Scripting Scripting.unloadScript "$name" >/dev/null; rm -f "$js"
