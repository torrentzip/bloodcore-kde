import QtQuick
import org.kde.plasma.core as PlasmaCore

Tile {
    id: button
    radius: height / 2
    property string icon
    property string tip
    property bool on: false
    signal clicked()
    hovered: area.containsMouse
    scale: area.pressed ? 0.94 : 1
    Behavior on scale { NumberAnimation { duration: 100 } }
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "white"
        opacity: button.on ? 0.92 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    Glyph { anchors.centerIn: parent; size: 21; source: button.icon; color: button.on ? "#1c1c1e" : "white" }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: button.clicked() }
    PlasmaCore.ToolTipArea { anchors.fill: parent; mainText: button.tip }
}
