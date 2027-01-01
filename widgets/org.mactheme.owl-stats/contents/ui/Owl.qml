import QtQuick
import "../../../../noir"

// The owl: 22 cut-out pictures (rendered by splash/source/widget-frames.py).
// It stands still, so it costs nothing, and now and then blinks, looks aside or tilts its head.
Item {
    id: owl
    property bool motion: true
    property int current: 0
    readonly property real aspect: 760 / 880

    readonly property var blink: [1, 2, 3, 3, 4, 5, 0]
    readonly property var turn: [6, 7, 8, 9, 10, 11, 12, 13]
    readonly property var tilt: [14, 15, 16, 17, 18, 19, 20, 21]
    property var queue: []

    function there(a, hold) { return a.concat(Array(hold).fill(a[a.length - 1])).concat(a.slice().reverse()).concat([0]) }
    function act(kind) {
        if (queue.length || Quiet.busy) return
        queue = kind === "tilt" ? there(tilt, 45) : kind === "turn" ? there(turn, 40) : blink.slice()
        player.start()
    }
    Timer {
        id: player
        interval: 33; repeat: true
        onTriggered: {
            if (Quiet.busy) { owl.queue = []; owl.current = 0 }
            const q = owl.queue
            if (!q.length) { stop(); return }
            owl.current = q.shift(); owl.queue = q
        }
    }
    Timer {
        interval: 5000; repeat: true
        running: owl.motion && owl.visible && !Quiet.busy
        onTriggered: {
            interval = 3500 + Math.random() * 5000
            const r = Math.random()
            owl.act(r < 0.72 ? "blink" : r < 0.87 ? "turn" : "tilt")
        }
    }

    Repeater {
        model: 22
        Image {
            required property int index
            anchors.fill: parent
            source: "owl/" + String(index).padStart(2, "0") + ".png"
            asynchronous: true
            mipmap: true
            visible: index === owl.current
        }
    }
    Loader { // sits on the chest, in the pictures' own pixel grid
        id: chestCode
        x: owl.width * 210 / 760; y: owl.height * 420 / 880
        width: owl.width * 300 / 760; height: owl.height * 380 / 880
        source: "Code.qml"
    }
    // Sleep wipes the code's drawn text from the graphics card, leaving only falling drops. So after waking, drop
    // the code on the first drawn frame and build it again on the next. (Redrawing the old one doesn't work.)
    property bool resumePending: false
    Loader { id: resumeWatcher; source: "components/ResumeWatcher.qml" }
    Connections {
        target: resumeWatcher.item
        function onResumed() { owl.resumePending = true }
    }
    Connections {
        target: owl.resumePending ? owl.Window.window : null
        function onFrameSwapped() {
            if (chestCode.active) chestCode.active = false
            else { chestCode.active = true; owl.resumePending = false }
        }
    }
    TapHandler { onTapped: owl.act("tilt") }
}
