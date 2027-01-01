import QtQuick

// The popup: ring, last two minutes, and the details
Item {
    id: details
    width: 262
    height: all.height + 24
    signal openMonitor()
    signal closeRequested()
    focus: true
    Keys.onEscapePressed: closeRequested()

    component Card: Rectangle {
        width: all.width
        radius: 14
        color: Qt.rgba(1, 1, 1, 0.08)
        border { width: 1; color: Qt.rgba(1, 1, 1, 0.08) }
    }

    Column {
        id: all
        x: 12; y: 12
        width: parent.width - 24
        spacing: 10

        Row {
            x: 4
            spacing: 14
            Ring {
                width: 64; height: 64; thickness: 6
                value: root.usage
                Label { anchors.centerIn: parent; text: Math.round(root.usage * 100) + "%"; font { pixelSize: 16; weight: Font.Bold } }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Label { text: root.gpu ? "Graphics" : "Processor"; font { pixelSize: 17; weight: Font.Bold } }
                Label { width: all.width - 86; text: root.model; font.pixelSize: 12; opacity: 0.6 }
            }
        }

        Card {
            height: 84
            Label { x: 12; y: 8; text: "Last 2 minutes"; font { pixelSize: 11; weight: Font.Medium } opacity: 0.55 }
            Canvas {
                id: graph
                anchors { fill: parent; margins: 1; topMargin: 26; bottomMargin: 8 }
                readonly property var points: root.history
                onPointsChanged: if (root.open) requestPaint()
                onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d"), n = root.historyLength, p = points
                    c.reset()
                    c.strokeStyle = "rgba(255,255,255,0.09)"; c.lineWidth = 1
                    for (const y of [0.5, height / 2, height - 0.5]) { c.beginPath(); c.moveTo(11, y); c.lineTo(width - 11, y); c.stroke() }
                    if (p.length < 2) return
                    const X = i => 11 + (width - 22) * (n - p.length + i) / (n - 1), Y = v => 2 + (height - 4) * (1 - v)
                    const line = () => {
                        c.beginPath(); c.moveTo(X(0), Y(p[0]))
                        for (let i = 1; i < p.length; ++i) { const m = (X(i - 1) + X(i)) / 2; c.bezierCurveTo(m, Y(p[i - 1]), m, Y(p[i]), X(i), Y(p[i])) }
                    }
                    const t = root.tint, fill = c.createLinearGradient(0, 0, 0, height)
                    fill.addColorStop(0, Qt.rgba(t.r, t.g, t.b, 0.5)); fill.addColorStop(1, Qt.rgba(t.r, t.g, t.b, 0.03))
                    line(); c.lineTo(X(p.length - 1), height); c.lineTo(X(0), height); c.closePath(); c.fillStyle = fill; c.fill()
                    line(); c.strokeStyle = t; c.lineWidth = 2; c.lineJoin = "round"; c.stroke()
                }
            }
        }

        Card {
            height: rows.height + 12
            Column {
                id: rows
                x: 12; y: 6
                width: parent.width - 24
                Repeater {
                    model: root.rows
                    Item {
                        required property var modelData
                        required property int index
                        width: rows.width; height: 27
                        Rectangle { width: parent.width; height: 1; color: "white"; opacity: 0.08; visible: parent.index > 0 }
                        Label { anchors.verticalCenter: parent.verticalCenter; text: parent.modelData[0]; font.pixelSize: 13; opacity: 0.65 }
                        Label { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: parent.modelData[1]; font { pixelSize: 13; weight: Font.Medium } }
                    }
                }
            }
        }

        Card {
            height: 32
            radius: 16
            color: Qt.rgba(1, 1, 1, press.pressed ? 0.24 : press.containsMouse ? 0.17 : 0.1)
            Label { anchors.centerIn: parent; text: "Open System Monitor"; font { pixelSize: 13; weight: Font.Medium } }
            MouseArea { id: press; anchors.fill: parent; hoverEnabled: true; onClicked: details.openMonitor() }
        }
    }
}
