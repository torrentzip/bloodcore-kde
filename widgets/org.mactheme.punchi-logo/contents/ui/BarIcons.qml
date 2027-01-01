import QtQuick

// Smaller top bar icons, like macOS. KDE's tray has no size setting, so this resizes its icons from outside.
// Click areas keep their full size. If a Plasma update renames things, the icons simply go back to KDE's size.
Item {
    id: bar
    property real iconScale: 0.82  // tray icons; KDE's own size is 22px
    property int cellSize: 26      // room per tray icon; KDE's is 30
    property Item grid: null
    property var watched: []

    function find(item, test, found) {
        for (let i = 0; i < item.children.length; ++i) {
            const c = item.children[i]
            if (test(c)) found.push(c); else find(c, test, found)
        }
        return found
    }
    function apply() {
        const top = bar.Window.window ? bar.Window.window.contentItem : null
        if (!top) return
        if (!grid) grid = find(top, c => c.smallIconSize !== undefined && c.rowsOrColumns !== undefined, [])[0] || null
        if (grid) {
            grid.cellWidth = cellSize
            const cells = grid.contentItem.children
            for (let i = 0; i < cells.length; ++i) {
                if (cells[i].itemChanged && watched.indexOf(cells[i]) < 0) { // some icons load late
                    cells[i].itemChanged.connect(soon.restart)
                    watched.push(cells[i])
                }
                const holder = cells[i].item ? cells[i].item.iconContainer : null
                if (!holder) continue
                // Scaled, not resized: at other sizes the icon theme has different artwork
                for (let k = 0; k < holder.children.length; ++k) holder.children[k].scale = iconScale
            }
            const near = grid.parent.children
            for (let i = 0; i < near.length; ++i) if (near[i] !== grid && near[i].iconSize !== undefined) near[i].scale = iconScale // the arrow
        }
    }
    Timer { id: soon; interval: 60; onTriggered: bar.apply() }
    // While everything is still loading
    Timer { interval: 1000; repeat: true; triggeredOnStart: true; running: true; property int tries: 0; onTriggered: { bar.apply(); if (++tries > 20) stop() } }
    Connections { target: bar.grid ? bar.grid.contentItem : null; function onChildrenChanged() { soon.restart() } }
    Connections { target: bar.grid; function onCountChanged() { bar.watched = bar.watched.filter(c => c); soon.restart() } }
}
