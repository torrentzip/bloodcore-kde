import QtQuick

Tile {
    id: tile
    property string title
    property string lowIcon
    property string highIcon
    property real value: 0      // live value, 0..1
    property real minimum: 0
    property real iconSize: 15
    property real lowScale: 1
    property real dragValue: 0
    readonly property bool busy: drag.pressed || settle.running
    readonly property real shown: Math.max(0, Math.min(1, busy ? dragValue : value))
    signal moved(real value)
    signal lowClicked()

    function change(v) {
        dragValue = Math.max(minimum, Math.min(1, v))
        settle.restart()
        moved(dragValue)
    }
    // Keeps the knob still until the hardware reports the new value
    Timer { id: settle; interval: 900 }

    Label { x: 14; y: 8; text: tile.title; font.weight: Font.DemiBold }
    Glyph {
        id: low
        size: tile.iconSize; scale: tile.lowScale; source: tile.lowIcon; opacity: 0.85
        anchors { left: parent.left; leftMargin: 12; bottom: parent.bottom; bottomMargin: 9 }
        MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: tile.lowClicked() }
    }
    Glyph {
        id: high
        size: tile.iconSize + 1; source: tile.highIcon; opacity: 0.85
        anchors { right: parent.right; rightMargin: 12; verticalCenter: low.verticalCenter }
    }
    Item {
        id: track
        height: 24
        anchors { left: low.right; leftMargin: 8; right: high.left; rightMargin: 8; verticalCenter: low.verticalCenter }
        readonly property real travel: width - knob.width

        Rectangle { width: parent.width; height: 5; radius: 2.5; anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.28) }
        Rectangle { width: knob.x + knob.width / 2; height: 5; radius: 2.5; anchors.verticalCenter: parent.verticalCenter; color: "white" }
        Rectangle {
            id: knob
            width: 22; height: 15; radius: 7.5
            x: track.travel * tile.shown
            anchors.verticalCenter: parent.verticalCenter
            color: "white"
            scale: drag.pressed ? 1.12 : 1
            Behavior on scale { NumberAnimation { duration: 100 } }
        }
        MouseArea {
            id: drag
            anchors.fill: parent
            preventStealing: true
            onPressed: mouse => tile.change((mouse.x - knob.width / 2) / track.travel)
            onPositionChanged: mouse => tile.change((mouse.x - knob.width / 2) / track.travel)
            onWheel: wheel => tile.change(tile.shown + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))
        }
    }
}
