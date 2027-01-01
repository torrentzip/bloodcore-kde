import QtQuick

// Capsule: the circle toggles, the text opens settings
Tile {
    id: pill
    radius: height / 2
    property string icon
    property real iconSize: 17
    property string title
    property string sub
    property bool on: false
    signal toggled()
    signal opened()
    hovered: area.containsMouse

    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: pill.opened() }
    Rectangle {
        id: circle
        width: 34; height: 34; radius: 17
        anchors { left: parent.left; leftMargin: (parent.height - height) / 2; verticalCenter: parent.verticalCenter }
        color: pill.on ? root.accent : Qt.rgba(1, 1, 1, 0.18)
        scale: circleArea.pressed ? 0.93 : 1
        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 100 } }
        Glyph { anchors.centerIn: parent; size: pill.iconSize; source: pill.icon }
        MouseArea { id: circleArea; anchors.fill: parent; onClicked: pill.toggled() }
    }
    Column {
        anchors { left: circle.right; leftMargin: 7; right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
        spacing: 0
        Label { width: parent.width; text: pill.title; font.weight: Font.DemiBold }
        Label { width: parent.width; text: pill.sub; font.pixelSize: 10; opacity: 0.75; visible: text !== "" }
    }
}
