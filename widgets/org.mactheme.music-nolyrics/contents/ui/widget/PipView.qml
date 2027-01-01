pragma ComponentBehavior: Bound
import QtQuick
import QtQml
import QtQuick.Effects
import org.kde.taskmanager as TaskManager
import org.kde.pipewire as PipeWire

// mac-theme: live picture of the video playing in the browser, cropped out of its window.
// The browser decodes it only once; KWin hands over the finished picture.
// Loaded only while a video plays. It lets go of the picture while any app is fullscreen
// or a maximized window covers this screen.
Item {
    id: pip

    property var video: ({})      // from the Noir PiP extension, in real pixels
    property rect screen
    property real radius: 20

    property string _uuid: ""
    property bool _blocked: false
    readonly property bool showing: _uuid !== "" && stream.ready && stream.streamSize.width > 0

    function _scan() {
        let id = "", blocked = false
        for (let i = 0; i < windows.count; i++) {
            const w = windows.objectAt(i)
            if (!w || w.minimized) continue
            if (w.fullscreen || (w.maximized && w.here && w.geo.x === pip.screen.x && w.geo.y === pip.screen.y)) blocked = true
            if (id === "" && w.here && pip.video.title && w.title.startsWith(pip.video.title) && /brave|chrom|vivaldi|edge/i.test(w.app)) id = w.uuid
        }
        _blocked = blocked
        _uuid = blocked ? "" : id
    }
    onVideoChanged: _scan()
    onScreenChanged: _scan()

    TaskManager.VirtualDesktopInfo { id: desktops }
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled; sortMode: TaskManager.TasksModel.SortDisabled }
    Instantiator {
        id: windows
        model: tasks
        delegate: QtObject {
            required property var model
            readonly property string title: model.display ?? ""
            readonly property string app: model.AppId ?? ""
            readonly property string uuid: String((model.WinIdList ?? [])[0] ?? "")
            readonly property bool minimized: model.IsMinimized === true
            readonly property bool fullscreen: model.IsFullScreen === true
            readonly property bool maximized: model.IsMaximized === true
            readonly property rect geo: model.ScreenGeometry ?? Qt.rect(-1, -1, 0, 0)
            readonly property bool here: model.IsOnAllVirtualDesktops === true || (model.VirtualDesktops ?? []).indexOf(desktops.currentDesktop) >= 0
            onTitleChanged: later.restart()
            onMinimizedChanged: later.restart()
            onFullscreenChanged: pip._scan()
            onMaximizedChanged: later.restart()
            onGeoChanged: later.restart()
            onHereChanged: later.restart()
        }
        onObjectAdded: later.restart()
        onObjectRemoved: later.restart()
    }
    Timer { id: later; interval: 60; onTriggered: pip._scan() }

    TaskManager.ScreencastingRequest { id: request; uuid: pip._uuid }

    Item {
        id: view
        anchors.fill: parent
        clip: true
        opacity: pip.showing ? 1 : 0
        layer.enabled: pip.showing
        layer.effect: MultiEffect { maskEnabled: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        Rectangle { anchors.fill: parent; color: "black" }

        PipeWire.PipeWireSourceItem {
            id: stream
            readonly property var v: pip.video
            readonly property real sw: streamSize.width
            readonly property real sh: streamSize.height
            // the page is centred in the window's thin border and touches its bottom
            readonly property real spare: Math.max(0, sw - (v.iw ?? 0))
            readonly property real edge: spare < 30 ? spare / 2 : 0
            readonly property real pageX: spare < 30 ? spare / 2 : Math.max(0, Math.min(spare, v.left ?? 0))
            readonly property real pageY: Math.max(0, sh - (v.ih ?? 0) - edge)
            // fill the view; a video of another shape gets black bars instead of losing its edges
            readonly property real _fill: Math.max(pip.width / (v.w || 1), pip.height / (v.h || 1))
            readonly property real _fit: Math.min(pip.width / (v.w || 1), pip.height / (v.h || 1))
            readonly property real k: _fill / _fit < 1.1 ? _fill : _fit

            nodeId: request.nodeId
            visible: nodeId > 0
            width: sw * k
            height: sh * k
            x: pip.width / 2 - (pageX + (v.x ?? 0) + (v.w ?? 0) / 2) * k
            y: pip.height / 2 - (pageY + (v.y ?? 0) + (v.h ?? 0) / 2) * k
        }
        // hide the rest of the page beside a video of another shape
        Rectangle { color: "black"; width: Math.max(0, (parent.width - (pip.video.w ?? 0) * stream.k) / 2); height: parent.height }
        Rectangle { color: "black"; width: Math.max(0, (parent.width - (pip.video.w ?? 0) * stream.k) / 2); height: parent.height; anchors.right: parent.right }
        Rectangle { color: "black"; height: Math.max(0, (parent.height - (pip.video.h ?? 0) * stream.k) / 2); width: parent.width }
        Rectangle { color: "black"; height: Math.max(0, (parent.height - (pip.video.h ?? 0) * stream.k) / 2); width: parent.width; anchors.bottom: parent.bottom }
    }
    Item { id: mask; anchors.fill: parent; layer.enabled: true; visible: false; Rectangle { anchors.fill: parent; radius: pip.radius; antialiasing: true } }
}
