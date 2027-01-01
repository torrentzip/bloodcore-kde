import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid

// Nothing to see: this only adds an entry to the right-click menu of the desktop it sits on (one per monitor)
PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item { Layout.minimumWidth: 1; Layout.minimumHeight: 1; Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
    readonly property string script: Qt.resolvedUrl("../code/terminal-here.sh").toString().replace("file://", "")

    P5Support.DataSource { id: shell; engine: "executable"; onNewData: source => disconnectSource(source) }
    Loader { id: drip }
    PlasmaCore.Action {
        id: terminal
        text: "Open in Terminal Here"
        icon.name: "utilities-terminal-symbolic"
        onTriggered: shell.connectSource("bash '" + root.script + "'")
    }
    Timer {   // after the desktop has set up its own entries
        interval: 1500; running: true
        onTriggered: {
            const desktop = Plasmoid.containment
            if (desktop && desktop.wallpaperGraphicsObject) drip.setSource("Drip.qml", { wall: desktop.wallpaperGraphicsObject }) // the falling blood drop
            if (desktop) desktop.contextualActions.push(terminal)
            // no clickable spot on the desktop: hide the widget's own frame
            for (let p = root.parent, i = 0; p && i < 6; p = p.parent, ++i)
                if (p.hasOwnProperty("applet") && p.hasOwnProperty("editMode")) { p.visible = false; break }
        }
    }
}
