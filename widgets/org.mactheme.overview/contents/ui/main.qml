import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid

// Opens and closes KWin's own Overview, the same as Meta+W
PlasmoidItem {
    id: root
    Plasmoid.icon: "view-grid-symbolic"
    toolTipMainText: "Show All Windows"
    toolTipSubText: "Meta+W"
    P5Support.DataSource { id: shell; engine: "executable"; onNewData: source => disconnectSource(source) }

    compactRepresentation: MouseArea {
        Layout.minimumWidth: 26
        onClicked: shell.connectSource("busctl --user call org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component invokeShortcut s Overview")
        // Mission Control: windows spread out
        Item {
            anchors.centerIn: parent
            width: 19; height: 15; scale: 0.8
            component Pane: Rectangle { radius: 2; color: "transparent"; border { width: 1.3; color: "white" } }
            Pane { width: 11; height: 8 }
            Pane { x: 12.5; width: 6.5; height: 8; color: "white" }
            Pane { y: 9.5; width: 6.5; height: 5.5; color: "white" }
            Pane { x: 8; y: 9.5; width: 11; height: 5.5 }
        }
    }
    preferredRepresentation: compactRepresentation
    fullRepresentation: Item {}
}
