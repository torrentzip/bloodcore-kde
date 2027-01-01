import QtQuick

// One copy of this runs per monitor. Sizes are logical pixels, so each monitor's own scale applies.
// The owl is a series of rendered pictures (source: splash/source in the bloodcore-kde repo); the blood is drawn live so it can follow the loading.
// The fade to the desktop is KWin's "login" effect, which starts when this window closes.
Rectangle {
    id: root
    color: "black"

    property int stage   // set by ksplashqml, 1 to 6; it closes at 6

    readonly property int story: 48      // frames of the story, 30 per second
    readonly property int blink: 5       // extra frames after it: one blink
    readonly property real letGo: 1.12   // seconds until the first drop leaves the apple
    readonly property real lands: letGo + 0.26

    property real time: 0
    FrameAnimation {
        running: frames.count > 0 && frames.itemAt(0)?.status === Image.Ready
        onTriggered: root.time += Math.min(frameTime, 0.1)   // a stall while logging in pauses the story instead of skipping the bite
    }

    readonly property int wanted: {
        const f = Math.floor(time * 30);
        if (f < story)
            return f;
        const b = (f - story) % 96 - 24;   // blink every 3.2 s
        return b >= 0 && b < blink ? story + b : story - 1;
    }
    property int current: 0
    onWantedChanged: if (frames.itemAt(wanted)?.status === Image.Ready) current = wanted

    // Plasma reports only a few steps, so the blood also creeps on by itself and never waits for 100%.
    readonly property real creep: 0.9 * (1 - Math.exp(-Math.max(0, time - lands) * 0.9))
    readonly property real target: time < lands ? 0 : stage >= 5 ? 1 : Math.max(creep, stage * 0.15)
    property real shown: target
    Behavior on shown { SmoothedAnimation { velocity: 0.9; duration: 600 } }

    Item {
        id: scene
        // the pictures are 1120 x 800; everything below uses that grid
        readonly property real k: Math.min(660, root.width * 0.55, root.height * 0.8) / 1120
        width: 1120 * k; height: 860 * k
        anchors.centerIn: parent
        opacity: Math.min(1, root.time / 0.2)

        Repeater {
            id: frames
            model: root.story + root.blink
            Image {
                required property int index
                width: scene.width; height: 800 * scene.k
                source: "images/" + String(index).padStart(2, "0") + ".jpg"
                asynchronous: true
                visible: index === root.current
                smooth: true
            }
        }

        ShaderEffect {
            id: blood
            property real time: root.time - root.letGo
            property real level: Math.max(0, Math.min(1, root.shown))
            property real sharp: scene.k * Screen.devicePixelRatio
            property vector2d origin: Qt.vector2d(60, 590)
            property vector2d size: Qt.vector2d(1000, 270)
            property vector2d tip: Qt.vector2d(508, 606)
            property vector3d bar: Qt.vector3d(120, 1000, 738)
            x: origin.x * scene.k; y: origin.y * scene.k
            width: size.x * scene.k; height: size.y * scene.k
            blending: true
            fragmentShader: "blood.frag.qsb"
        }
    }
}
