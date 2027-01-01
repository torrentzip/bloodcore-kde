import QtQuick

// What opens when you hover the Discord logo
Rectangle {
    id: panel
    property bool inCall: false
    property bool discordRunning: true
    property var info: ({ mute: false, deafen: false, casts: [] })
    property string fontName: ""
    readonly property var mine: info.casts.filter(c => c.discord)
    readonly property var others: info.casts.filter(c => !c.discord)
    signal stop(string service)
    signal menu(string label)

    width: 196
    height: col.height + 24
    radius: 16
    color: "#f2140f1a"
    border { width: 1; color: "#40ffffff" }

    component Words: Text { color: "white"; font { family: panel.fontName; pixelSize: 13 } elide: Text.ElideRight; textFormat: Text.PlainText; renderType: Text.QtRendering }
    component Button: Rectangle {
        property string text
        property color tint: "#26ffffff"
        property bool on: false
        signal clicked()
        height: 30; radius: 10
        color: on ? "#dc143c" : tint
        Rectangle { anchors.fill: parent; radius: parent.radius; color: "white"; opacity: m.pressed ? 0.2 : m.containsMouse ? 0.1 : 0 }
        Words { anchors.centerIn: parent; text: parent.text; font.weight: Font.Medium }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
    }

    Column {
        id: col
        x: 12; y: 12; width: parent.width - 24; spacing: 8
        Column {
            visible: panel.discordRunning
            width: parent.width; spacing: 1
            Words { text: "Discord"; font { pixelSize: 14; weight: Font.Bold } }
            Row {
                spacing: 6
                Rectangle { width: 7; height: 7; radius: 3.5; anchors.verticalCenter: parent.verticalCenter; color: panel.inCall || panel.mine.length ? "#3ddc5b" : "#66ffffff" }
                Words { text: panel.mine.length ? "Streaming your screen" : panel.inCall ? "In a call" : "Not in a call"; opacity: 0.75; font.pixelSize: 12 }
            }
        }
        Repeater {
            model: panel.mine
            Button { required property var modelData; width: col.width; text: "Stop Streaming"; tint: "#dc143c"; onClicked: panel.stop(modelData.service) }
        }
        Row {
            visible: panel.inCall && panel.discordRunning
            spacing: 8
            Button { width: (col.width - 8) / 2; text: panel.info.mute ? "Muted" : "Mute"; on: panel.info.mute; onClicked: panel.menu("Mute") }
            Button { width: (col.width - 8) / 2; text: panel.info.deafen ? "Deafened" : "Deafen"; on: panel.info.deafen; onClicked: panel.menu("Deafen") }
        }
        Repeater {   // other apps sharing the screen: KDE's own dot is hidden, so they show up here
            model: panel.others
            Column {
                id: other
                required property var modelData
                width: col.width; spacing: 6
                Words { width: parent.width; text: other.modelData.text || other.modelData.title; wrapMode: Text.Wrap; font.pixelSize: 12 }
                Button { width: parent.width; text: "Stop Sharing"; tint: "#dc143c"; onClicked: panel.stop(other.modelData.service) }
            }
        }
    }
}
