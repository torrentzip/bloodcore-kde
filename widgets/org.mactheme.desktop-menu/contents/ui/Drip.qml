import QtQuick
import "../../../../noir"

// The wallpaper's blood drop falls about once a minute, and a new one forms at the bite. Drawn on top of the picture,
// behind every widget. Between falls nothing is drawn: what you see is the wallpaper's own drop.
// All positions are pixels of Noir-Flow's 3840x2160 picture.
Item {
    id: drip
    required property Item wall
    parent: wall
    anchors.fill: parent
    clip: true
    readonly property real k: Math.max(width / 3840, height / 2160)
    readonly property bool ours: width > height && wall && wall.configuration !== undefined
                                 && String(wall.configuration.Image ?? "").indexOf("Noir-Flow") >= 0
    readonly property real restX: 2830
    readonly property real restY: 1710   // tip of the drop
    property real dropX: restX
    property real dropY: restY
    property real dropScale: 1
    property real stretch: 1

    visible: fall.running
    Timer {
        interval: 60000; repeat: true
        running: drip.ours && !Quiet.busy
        onTriggered: { interval = 54000 + Math.random() * 12000; fall.restart() }
    }
    Connections { target: Quiet; function onBusyChanged() { if (Quiet.busy) fall.stop() } }

    Item {
        x: (drip.width - 3840 * drip.k) / 2; y: (drip.height - 2160 * drip.k) / 2
        width: 3840; height: 2160
        scale: drip.k; transformOrigin: Item.TopLeft
        Rectangle { x: 2745; y: 1675; width: 170; height: 190; color: "black" } // hides the picture's own drop (pure black there)
        Image {
            source: "drop.png"   // 140x160, cut from the wallpaper; its tip is at 70,20
            width: 140; height: 160
            x: drip.dropX - 70; y: drip.dropY - 20
            transform: Scale { origin.x: 70; origin.y: 20; xScale: drip.dropScale / Math.sqrt(drip.stretch); yScale: drip.dropScale * drip.stretch }
        }
        Image { source: "drip.png"; x: 2740; y: 1330; width: 150; height: 140 } // the picture's middle drip, so the new drop comes out from behind it
    }

    SequentialAnimation {
        id: fall
        onStarted: { drip.dropX = drip.restX; drip.dropY = drip.restY; drip.dropScale = 1; drip.stretch = 1 }
        ParallelAnimation { // let go and fall out of the picture
            NumberAnimation { target: drip; property: "dropY"; to: 2260; duration: 620; easing.type: Easing.InQuad }
            NumberAnimation { target: drip; property: "stretch"; to: 1.25; duration: 620; easing.type: Easing.InQuad }
        }
        PauseAnimation { duration: 900 }
        ScriptAction { script: { drip.stretch = 1; drip.dropX = 2808; drip.dropY = 1385; drip.dropScale = 0.55 } }
        ParallelAnimation { // swell at the end of the middle drip
            NumberAnimation { target: drip; property: "dropY"; to: 1428; duration: 2000; easing.type: Easing.InOutSine }
            NumberAnimation { target: drip; property: "dropScale"; to: 1; duration: 2000; easing.type: Easing.InOutSine }
        }
        ParallelAnimation { // come loose and settle where it belongs
            NumberAnimation { target: drip; property: "dropY"; to: drip.restY; duration: 950; easing.type: Easing.InOutCubic }
            NumberAnimation { target: drip; property: "dropX"; to: drip.restX; duration: 950; easing.type: Easing.InOutSine }
            SequentialAnimation {
                NumberAnimation { target: drip; property: "stretch"; to: 1.12; duration: 420; easing.type: Easing.InOutSine }
                NumberAnimation { target: drip; property: "stretch"; to: 1; duration: 530; easing.type: Easing.InOutSine }
            }
        }
    }
}
