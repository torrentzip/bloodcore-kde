import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid
import org.kde.plasma.workspace.dbus as DBus

// Stands in for Cachy-Update's own tray icon (hidden in the tray's settings), whose name and place can't be changed.
// That program still does the checking; this shows what it reports.
PlasmoidItem {
    id: root
    property string service: ""
    property string iconName: "cachy-update-blue"
    property string status: ""
    readonly property string script: Qt.resolvedUrl("../code/state.sh").toString().replace("file://", "")

    Plasmoid.icon: iconName
    toolTipMainText: "Arch Update"
    toolTipSubText: status
    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: "Run Arch Update"; icon.name: "system-software-update"; onTriggered: root.update() },
        PlasmaCore.Action { text: "Check for Updates"; icon.name: "view-refresh"; onTriggered: shell.connectSource("systemctl --user start arch-update.service") }
    ]

    function update() { shell.connectSource("kstart --application arch-update") }
    function read() { shell.connectSource("sh '" + script + "'") }

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source.indexOf(root.script) < 0) return
            const l = (data.stdout || "").split("\n")
            root.service = l[0] || ""
            root.iconName = l[1] || "cachy-update-blue"
            root.status = root.service ? (l[2] || "").replace(/Cachy-Update/g, "Arch Update") : "The update checker isn't running"
        }
    }

    // Read again whenever the updater starts, stops or changes its icon or text
    Timer { id: soon; interval: 400; running: true; onTriggered: root.read() }
    DBus.SignalWatcher {
        busType: DBus.BusType.Session
        service: "org.kde.StatusNotifierWatcher"
        path: "/StatusNotifierWatcher"
        iface: "org.kde.StatusNotifierWatcher"
        function dbusStatusNotifierItemRegistered(name) { soon.restart() }
        function dbusStatusNotifierItemUnregistered(name) { soon.restart() }
    }
    Loader {
        active: root.service !== ""
        sourceComponent: DBus.SignalWatcher {
            busType: DBus.BusType.Session
            service: root.service
            path: "/StatusNotifierItem"
            iface: "org.kde.StatusNotifierItem"
            function dbusNewIcon() { soon.restart() }
            function dbusNewToolTip() { soon.restart() }
        }
    }

    compactRepresentation: MouseArea {
        Layout.minimumWidth: 26
        onClicked: root.update()
        // Same size as the tray icons: KDE's 22px at BarIcons' scale
        Kirigami.Icon { anchors.centerIn: parent; width: 22; height: 22; scale: 0.82; source: root.iconName }
    }
    preferredRepresentation: compactRepresentation
    fullRepresentation: Item {}
}
