import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.clock as PlasmaClock
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    readonly property color accent: "#dc143c"
    readonly property color eventColor: "#b48cff"
    // SF Pro comes with the weather widget; falls back to the system font
    readonly property string fontName: sfRegular.status === FontLoader.Ready ? sfRegular.name : Kirigami.Theme.defaultFont.family
    readonly property string fontDir: "../../../com.jaxparrow07.macoswidgets.weather/contents/fonts/"
    FontLoader { id: sfRegular; source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_regular.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_medium.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_bold.otf") }

    PlasmaClock.Clock { id: clock }
    readonly property date now: clock.dateTime

    P5Support.DataSource { id: shell; engine: "executable"; onNewData: source => disconnectSource(source) }

    // Own window instead of the standard popup, which turns solid gray while a window is maximized.
    // This one always uses the theme's see-through background, blurred by KWin.
    property double closedAt: 0
    function toggle() {
        // Clicking the clock first closes the popup by taking its focus
        if (popup.visible || Date.now() - closedAt < 250) { popup.visible = false; return }
        content.goToday()
        popup.visible = true
        popup.requestActivate()
    }
    PlasmaCore.Dialog {
        id: popup
        visualParent: root.compactRepresentationItem
        location: PlasmaCore.Types.TopEdge
        type: PlasmaCore.Dialog.AppletPopup
        backgroundHints: PlasmaCore.Dialog.StandardBackground
        hideOnWindowDeactivate: true
        flags: Qt.WindowStaysOnTopHint
        mainItem: FullRepresentation {
            id: content
            onCloseRequested: popup.visible = false
        }
        onVisibleChanged: { if (!visible) root.closedAt = Date.now() }
    }

    MessagePopup { screen: Plasmoid.containment.screenGeometry }

    Plasmoid.icon: "preferences-system-time"
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: "Adjust Date and Time…"
            icon.name: "preferences-system-time"
            onTriggered: shell.connectSource("systemsettings kcm_clock")
        }
    ]
    Plasmoid.onActivated: root.toggle() // keyboard shortcut, if one is set
    toolTipMainText: Qt.formatDate(root.now, "dddd")
    toolTipSubText: Qt.formatDate(root.now, "MMMM d, yyyy")

    // Same look as KDE's clock: time above date
    compactRepresentation: MouseArea {
        readonly property int edge: 10 // keeps the clock off the screen edge
        Layout.minimumWidth: lines.width + 8 + edge
        onClicked: root.toggle()
        Column {
            id: lines
            anchors { centerIn: parent; horizontalCenterOffset: -parent.edge / 2 }
            spacing: -3
            component Line: Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: Kirigami.Theme.textColor
                font.family: Kirigami.Theme.defaultFont.family
            }
            Line { text: Qt.locale().toString(root.now, Qt.locale().timeFormat(Locale.ShortFormat)); font.pointSize: 9.4 }
            Line { text: Qt.locale().toString(root.now, "M/d/yy"); font.pointSize: 7.5 }
        }
    }
    preferredRepresentation: compactRepresentation
    fullRepresentation: Item {}
}
