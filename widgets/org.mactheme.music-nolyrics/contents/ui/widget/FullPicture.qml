import QtQuick
import "../components"

// mac-theme: drawn over the normal player at any widget size. Terminal while nothing is loaded,
// live video while the browser plays one, invisible otherwise.
Item {
    id: layout

    property string track: ""
    property bool isPlaying: false
    property bool canGoPrevious: false
    property bool canGoNext: false
    property string fontFamily: ""
    property var video: null      // where the browser's playing video is, or null
    property rect screen
    property real cornerRadius: 26

    signal togglePlaying()
    signal nextTrack()
    signal previousTrack()

    readonly property bool idle: track === "" && !isPlaying
    readonly property bool live: video !== null && pipLoader.item !== null && pipLoader.item.showing
    readonly property bool active: idle || live
    property var _lastVideo: null // kept while the picture fades out
    onVideoChanged: if (video !== null) _lastVideo = video

    readonly property real _s: Math.min(height, width * 0.54)
    readonly property real _m: Math.round(_s * 0.08)
    readonly property real _bezel: Math.round(_s * 0.03)
    MacOSType { id: type; family: layout.fontFamily; base: Math.max(9, Math.round(layout._s * 0.059)) }

    TerminalArt {
        anchors.fill: parent
        anchors.margins: layout._bezel
        radius: Math.max(4, layout.cornerRadius - layout._bezel)
        active: layout.idle && !layout.live
        opacity: active ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.InOutQuad } }
    }

    Loader {
        id: pipLoader
        anchors.fill: parent
        anchors.margins: layout._bezel
        active: layout.video !== null || opacity > 0
        source: "PipView.qml"
        Binding { target: pipLoader.item; property: "video"; value: layout._lastVideo; when: pipLoader.item !== null && layout._lastVideo !== null }
        Binding { target: pipLoader.item; property: "screen"; value: layout.screen; when: pipLoader.item !== null }
        Binding { target: pipLoader.item; property: "radius"; value: Math.max(4, layout.cornerRadius - layout._bezel); when: pipLoader.item !== null }
        opacity: layout.live ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 450; easing.type: Easing.InOutQuad } }
    }

    // title and buttons over the video, only while the mouse is on it
    HoverHandler { id: hover; enabled: layout.live }
    Item {
        anchors.fill: pipLoader
        opacity: layout.live && hover.hovered ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: parent.height * 0.55
            bottomLeftRadius: Math.max(4, layout.cornerRadius - layout._bezel)
            bottomRightRadius: bottomLeftRadius
            gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: "#d9000000" } }
        }
        Text {
            anchors { left: parent.left; right: pipButtons.left; bottom: parent.bottom; margins: layout._m }
            text: layout.track || (layout._lastVideo ? layout._lastVideo.title : "")
            font: type.mediaArtist
            color: "white"
            elide: Text.ElideRight
        }
        Row {
            id: pipButtons
            anchors { right: parent.right; bottom: parent.bottom; rightMargin: layout._m; bottomMargin: Math.round(layout._m * 0.5) }
            spacing: Math.round(layout._s * 0.04)
            readonly property real _i: Math.max(16, Math.round(layout._s * 0.09))
            ControlButton { iconSource: Qt.resolvedUrl("../icons/previous.svg"); iconColor: "white"; iconSize: pipButtons._i; height: iconSize * 1.6; visible: layout.canGoPrevious; onClicked: layout.previousTrack() }
            ControlButton { iconSource: layout.isPlaying ? Qt.resolvedUrl("../icons/pause.svg") : Qt.resolvedUrl("../icons/play.svg"); iconColor: "white"; iconSize: pipButtons._i; height: iconSize * 1.6; onClicked: layout.togglePlaying() }
            ControlButton { iconSource: Qt.resolvedUrl("../icons/next.svg"); iconColor: "white"; iconSize: pipButtons._i; height: iconSize * 1.6; visible: layout.canGoNext; onClicked: layout.nextTrack() }
        }
    }
}
