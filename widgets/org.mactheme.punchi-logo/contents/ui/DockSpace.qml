import QtQuick
import QtQuick.Window
import org.kde.layershell as LayerShell

// Invisible strip that keeps maximized and tiled windows above the dock. It draws nothing and ignores the mouse.
Window {
    property int space: 84
    width: 1; height: 1
    color: "transparent"
    flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
    LayerShell.Window.scope: "noir-dock-space"
    LayerShell.Window.layer: LayerShell.Window.LayerBottom
    LayerShell.Window.anchors: LayerShell.Window.AnchorBottom | LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    LayerShell.Window.exclusionZone: space
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
    visible: true
}
