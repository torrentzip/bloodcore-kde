import QtQuick
import QtQuick.Window
import "../../../../noir"

// One line: name and detail on the left, percentage on the right, a tube of blood below
Item {
    id: stat
    property string name
    property string detail
    property real value: 0          // 0..1
    property bool ready: false
    property real seed: 0
    property string family
    property string familyBold
    property color ink: "white"

    height: 64

    // Whole percents only. Real jumps flow for a moment; small changes just step, so idling costs next to nothing.
    readonly property real level: ready ? Math.round(Math.max(0, Math.min(1, value)) * 100) / 100 : 0
    property real shown: 0
    onLevelChanged: {
        flow.stop()
        if (Quiet.busy || Math.abs(level - shown) < 0.04) shown = level
        else { flow.to = level; flow.start() }
    }
    NumberAnimation { id: flow; target: stat; property: "shown"; duration: 700; easing.type: Easing.OutCubic }

    Text {
        id: title
        anchors { left: parent.left; baseline: number.baseline }
        text: stat.name
        color: stat.ink
        font { family: stat.familyBold; pixelSize: 13; weight: Font.Bold }
    }
    Text {
        anchors { left: title.right; leftMargin: 9; baseline: number.baseline; right: number.left; rightMargin: 8 }
        text: stat.detail
        color: stat.ink; opacity: 0.55
        elide: Text.ElideRight
        font { family: stat.family; pixelSize: 12 }
    }
    Text {
        id: number
        anchors { right: parent.right; top: parent.top }
        text: stat.ready ? Math.round(stat.level * 100) + "%" : "–"
        color: stat.ink
        font { family: stat.family; pixelSize: 16; features: ({ "tnum": 1 }) }
    }
    ShaderEffect {
        // the surface only ripples while the level is moving, so a steady computer draws nothing
        property real time: stat.shown * 9
        property real level: stat.shown
        property real sharp: Screen.devicePixelRatio
        property real seed: stat.seed
        property vector2d size: Qt.vector2d(width, height)
        property vector3d bar: Qt.vector3d(12 + 6.5, width - 12 - 6.5, 12)
        x: -12; y: 18
        width: stat.width + 24; height: 46
        fragmentShader: "tube.frag.qsb"
    }
}
