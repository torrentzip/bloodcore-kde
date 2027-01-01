import QtQuick
import QtQuick.Shapes

// Round meter for CPU and memory
Tile {
    id: gauge
    radius: height / 2
    property string name
    property real value: 0      // 0..1
    signal clicked()
    hovered: area.containsMouse

    component Ring: Shape {
        id: ring
        property real amount: 1
        property color tint
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ring.tint; strokeWidth: 3.5; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: gauge.width / 2; centerY: gauge.height / 2
                radiusX: gauge.width / 2 - 7; radiusY: radiusX
                startAngle: -90; sweepAngle: 360 * ring.amount
            }
        }
    }
    Ring { tint: Qt.rgba(1, 1, 1, 0.22) }
    Ring {
        tint: gauge.value > 0.85 ? "#ff453a" : root.accent
        amount: Math.max(0.01, Math.min(1, gauge.value))
        Behavior on amount { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
    }
    Column {
        anchors.centerIn: parent
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(gauge.value * 100) + "%"; font.weight: Font.DemiBold }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: gauge.name; font.pixelSize: 9; opacity: 0.75 }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: gauge.clicked() }
}
