import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid
import org.kde.plasma.private.volume as Volume
import org.kde.plasma.workspace.dbus as DBus
import org.kde.taskmanager as TaskManager

// One Discord logo in place of two tray icons: Discord's own, which turns into a green dot in a call,
// and KDE's screen-sharing dot. Both are hidden in the tray's settings.
PlasmoidItem {
    id: root
    property var info: ({ service: "", mute: false, deafen: false, unread: false, casts: [] })
    readonly property bool running: info.service !== ""
    readonly property bool streaming: info.casts.some(c => c.discord)
    readonly property bool othersSharing: info.casts.some(c => !c.discord)
    property int voices: 0
    readonly property bool inCall: voices > 0
    readonly property string script: Qt.resolvedUrl("../code/discord.py").toString().replace("file://", "")

    Plasmoid.status: running || info.casts.length ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    Plasmoid.icon: "discord"
    toolTipMainText: ""
    toolTipSubText: ""
    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: "Open Discord"; onTriggered: root.menu("Open Discord") },
        PlasmaCore.Action { text: "Mute"; checkable: true; checked: root.info.mute; visible: root.inCall; onTriggered: root.menu("Mute") },
        PlasmaCore.Action { text: "Deafen"; checkable: true; checked: root.info.deafen; visible: root.inCall; onTriggered: root.menu("Deafen") },
        PlasmaCore.Action { text: "Quit Discord"; icon.name: "application-exit"; onTriggered: root.menu("Quit Discord") }
    ]

    function run(args) { shell.connectSource("python3 -I '" + script + "' " + args) }
    function read() { run("state") }
    function menu(label) { run("menu '" + label + "'"); soon.restart() }
    function stop(service) { if (/^[:\w.-]+$/.test(service)) run("stop " + service); soon.restart() }
    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source.endsWith(" state")) try { root.info = JSON.parse(data.stdout) } catch (e) { }
        }
    }

    // Read again when a tray item comes or goes; Discord's icon changes only matter outside calls (unread badge),
    // in a call it changes every time someone speaks.
    Timer { id: soon; interval: 600; running: true; onTriggered: root.read() }
    DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: "org.kde.StatusNotifierWatcher"; path: "/StatusNotifierWatcher"; iface: "org.kde.StatusNotifierWatcher"
        function dbusStatusNotifierItemRegistered(name) { soon.restart() }
        function dbusStatusNotifierItemUnregistered(name) { soon.restart() }
    }
    Loader {
        active: root.running && !root.inCall
        sourceComponent: DBus.SignalWatcher {
            busType: DBus.BusType.Session
            service: root.info.service; path: "/StatusNotifierItem"; iface: "org.kde.StatusNotifierItem"
            function dbusNewIcon() { soon.restart() }
        }
    }
    onInCallChanged: soon.restart()

    // In a call = Discord's voice engine is playing or recording
    component Voice: QtObject {
        required property var model
        readonly property var props: model.PulseObject && model.PulseObject.client ? model.PulseObject.client.properties : ({})
        readonly property bool on: /discord/i.test(String(props["application.process.binary"] || "")) && /voiceengine/i.test(String(props["application.name"] || "") + model.PulseObject.client.name)
        onOnChanged: root.voices += on ? 1 : -1
        Component.onDestruction: if (on) root.voices -= 1
    }
    Instantiator { model: Volume.SinkInputModel { } delegate: Voice { } }
    Instantiator { model: Volume.SourceOutputModel { } delegate: Voice { } }

    // Left click: bring Discord up, or minimize it when it is already in front
    TaskManager.TasksModel { id: tasks; groupMode: TaskManager.TasksModel.GroupDisabled }
    function toggleWindow() {
        for (let i = 0; i < tasks.count; ++i) {
            const at = tasks.makeModelIndex(i)
            if (!/^discord$/i.test(String(tasks.data(at, TaskManager.AbstractTasksModel.AppId)).replace(/\.desktop$/, "")) || !tasks.data(at, TaskManager.AbstractTasksModel.IsWindow)) continue
            if (tasks.data(at, TaskManager.AbstractTasksModel.IsActive)) tasks.requestToggleMinimized(at); else tasks.requestActivate(at)
            return
        }
        menu("Open Discord")
    }

    property bool overIcon: false
    readonly property bool hovered: overIcon || overPanel.hovered
    onHoveredChanged: { if (hovered) { closing.stop(); if (!popup.visible) opening.restart() } else { opening.stop(); closing.restart() } }
    Timer { id: opening; interval: 200; onTriggered: { root.read(); popup.visible = true } }
    Timer { id: closing; interval: 450; onTriggered: popup.visible = false }
    PlasmaCore.Dialog {
        id: popup
        visualParent: root.compactRepresentationItem
        location: PlasmaCore.Types.Floating
        type: PlasmaCore.Dialog.Tooltip
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: false
        flags: Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        mainItem: Item {
            width: panel.width; height: panel.height + 6
            Panel {
                id: panel
                y: 6
                inCall: root.inCall; info: root.info; discordRunning: root.running; fontName: sf.status === FontLoader.Ready ? sf.name : Kirigami.Theme.defaultFont.family
                onStop: service => root.stop(service)
                onMenu: label => root.menu(label)
            }
            HoverHandler { id: overPanel }
        }
    }
    FontLoader { id: sf; source: Qt.resolvedUrl("../../../com.jaxparrow07.macoswidgets.weather/contents/fonts/sf_pro_display_regular.otf") }

    compactRepresentation: MouseArea {
        id: area
        Layout.minimumWidth: icons.width + 8
        hoverEnabled: true
        onContainsMouseChanged: root.overIcon = containsMouse
        onClicked: { popup.visible = false; opening.stop(); if (root.running) root.toggleWindow() }
        Row {
            id: icons
            anchors.centerIn: parent
            spacing: 8
            Item {
                visible: root.running
                width: 18; height: 18
                Image { anchors.fill: parent; source: "../images/logo.svg"; sourceSize: Qt.size(72, 72); mipmap: true }
                Rectangle {
                    readonly property bool live: root.inCall || root.streaming
                    visible: live || root.info.unread
                    x: 11.5; y: 10.5; width: 8; height: 8; radius: 4
                    color: live ? "#3ddc5b" : "#ff3b5c"
                    border { width: 1.3; color: "#0b0a0e" }
                }
            }
            Kirigami.Icon { visible: root.othersSharing; width: 18; height: 18; source: "media-record" }
        }
    }
    preferredRepresentation: compactRepresentation
    fullRepresentation: Item {}
}
