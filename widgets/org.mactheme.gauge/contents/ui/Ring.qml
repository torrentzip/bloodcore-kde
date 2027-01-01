import QtQuick
import QtQuick.Shapes

Item {
    id: ring
    property real value: 0 // 0..1
    property real thickness: 2.4
    property color tint: root.tint
    component Arc: Shape {
        id: arc
        property real amount: 1
        property color ink
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: arc.ink; strokeWidth: ring.thickness; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: ring.width / 2; centerY: ring.height / 2
                radiusX: (ring.width - ring.thickness) / 2; radiusY: radiusX
                startAngle: -90; sweepAngle: 360 * arc.amount
            }
        }
    }
    Arc { ink: Qt.rgba(1, 1, 1, 0.18) }
    Arc {
        ink: ring.tint
        amount: Math.max(0.01, Math.min(1, ring.value))
        Behavior on amount { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
    }
}
