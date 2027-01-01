import QtQuick
import QtQuick.Shapes

// Filled transport symbols: "play", "pause", "next", "previous"
Item {
    id: glyph
    property string kind: "play"
    property real size: 20
    width: size; height: size

    component Triangle: Shape {
        id: tri
        property real w
        property real h
        width: w; height: h
        anchors.verticalCenter: parent.verticalCenter
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: "white"; strokeColor: "white"; strokeWidth: 2; joinStyle: ShapePath.RoundJoin
            startX: 1; startY: 1
            PathLine { x: tri.w - 1; y: tri.h / 2 }
            PathLine { x: 1; y: tri.h - 1 }
            PathLine { x: 1; y: 1 }
        }
    }
    Row {
        visible: glyph.kind === "pause"
        anchors.centerIn: parent
        spacing: glyph.size * 0.2
        Repeater { model: 2; Rectangle { width: glyph.size * 0.27; height: glyph.size * 0.85; radius: 2; color: "white" } }
    }
    Item {
        visible: glyph.kind === "play"
        anchors.fill: parent
        Triangle { x: glyph.size * 0.14; w: glyph.size * 0.82; h: glyph.size * 0.92 }
    }
    Row {
        visible: glyph.kind === "next" || glyph.kind === "previous"
        anchors.centerIn: parent
        height: parent.height
        rotation: glyph.kind === "previous" ? 180 : 0
        Triangle { w: glyph.size * 0.58; h: glyph.size * 0.68 }
        Triangle { w: glyph.size * 0.58; h: glyph.size * 0.68 }
    }
}
