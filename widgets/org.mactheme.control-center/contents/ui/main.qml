import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    readonly property color accent: "#dc143c"
    // SF Pro comes with the weather widget; falls back to the system font
    readonly property string fontName: sfRegular.status === FontLoader.Ready ? sfRegular.name : Kirigami.Theme.defaultFont.family
    readonly property string fontDir: "../../../com.jaxparrow07.macoswidgets.weather/contents/fonts/"
    FontLoader { id: sfRegular; source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_regular.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_medium.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_bold.otf") }

    property bool nightShift: false
    readonly property string readNight: "kreadconfig6 --file kwinrc --group NightColor --key Active --default false"

    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === root.readWallpaper) {
                const found = data["stdout"].match(/^Image: (.+)$/m)
                if (!found) return
                const path = decodeURIComponent(found[1].replace(/^file:\/\//, ""))
                if (path.endsWith("/")) { root.wallpaperFolder = path; shell.connectSource(root.listPictures) }
                else root.wallpaper = "file://" + path
            }
            if (source === root.listPictures) { // a wallpaper folder: one picture per screen size
                const r = Plasmoid.containment.screenGeometry, pictures = data["stdout"].trim().split("\n")
                const size = f => (f.match(/(\d+)x(\d+)\.\w+$/) || [0, 1, 1]).slice(1).map(Number)
                const off = f => Math.abs(size(f)[0] / size(f)[1] - r.width / r.height)
                pictures.sort((a, b) => off(a) - off(b) || size(b)[0] - size(a)[0])
                if (pictures[0]) root.wallpaper = "file://" + pictures[0]
            }
            if (source === root.readNight) root.nightShift = data["stdout"].trim() === "true"
        }
    }
    function launch(command) {
        popup.visible = false
        shell.connectSource(command)
    }
    // Warm colours right away, no location lookup or schedule
    function setNightShift(on) {
        root.nightShift = on
        const write = "kwriteconfig6 --notify --file kwinrc --group NightColor --key "
        shell.connectSource(write + "Mode Constant && " + write + "Active --type bool " + on)
    }
    property string wallpaper: ""
    property string wallpaperFolder: ""
    readonly property string listPictures: "ls -d '" + wallpaperFolder.replace(/'/g, "'\\''") + "'contents/images/*"
    readonly property string readWallpaper: "qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.wallpaper " + Math.max(0, Plasmoid.containment.screen)
    function refresh() {
        shell.connectSource(readNight)
        shell.connectSource(readWallpaper)
    }
    Component.onCompleted: startup.start()
    Timer { id: startup; interval: 3000; onTriggered: root.refresh() }

    // Own window instead of the standard popup, which always draws a dark panel
    readonly property alias open: popup.visible
    property double closedAt: 0
    function toggle() {
        // Clicking the icon first closes the popup by taking its focus
        if (popup.visible || Date.now() - closedAt < 250) { popup.visible = false; return }
        refresh()
        popup.visible = true
        popup.requestActivate()
    }
    PlasmaCore.Dialog {
        id: popup
        visualParent: root.compactRepresentationItem
        location: PlasmaCore.Types.TopEdge
        type: PlasmaCore.Dialog.AppletPopup
        backgroundHints: PlasmaCore.Dialog.NoBackground
        hideOnWindowDeactivate: true
        flags: Qt.WindowStaysOnTopHint
        mainItem: FullRepresentation { id: content; origin: Qt.point(popup.x - Screen.virtualX, popup.y - Screen.virtualY) }
        onVisibleChanged: { if (visible) content.refreshGlass(); else root.closedAt = Date.now() }
    }

    Plasmoid.icon: "configure"
    Plasmoid.onActivated: root.toggle() // keyboard shortcut, if one is set
    toolTipMainText: "Control Center"
    toolTipSubText: ""

    compactRepresentation: MouseArea {
        Layout.minimumWidth: 26
        onClicked: root.toggle()
        // The two switches from the macOS menu bar
        Column {
            anchors.centerIn: parent
            spacing: 2; scale: 0.8
            Repeater {
                model: 2
                Rectangle {
                    required property int index
                    width: 17; height: 8; radius: 4
                    color: index === 0 ? "transparent" : "white"
                    border { width: 1.3; color: "white" }
                    Rectangle {
                        width: 4; height: 4; radius: 2
                        anchors.verticalCenter: parent.verticalCenter
                        x: parent.index === 0 ? 2 : parent.width - width - 2
                        color: parent.index === 0 ? "white" : "#1c1c1e"
                    }
                }
            }
        }
    }
    preferredRepresentation: compactRepresentation
    fullRepresentation: Item {}
}
