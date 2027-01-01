import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.plasmoid

// The bell, with a small list in the calendar's style. It shows who and which app, never the message text (the user streams).
// KDE's own bell stays loaded but hidden in the tray: it is what runs the notification service and the pop-ups.
PlasmoidItem {
    id: root
    readonly property string fontName: sf.status === FontLoader.Ready ? sf.name : Kirigami.Theme.defaultFont.family
    readonly property string fontDir: "../../../com.jaxparrow07.macoswidgets.weather/contents/fonts/"
    FontLoader { id: sf; source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_regular.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_medium.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_bold.otf") }

    NotificationManager.Settings { id: settings }
    property date now: new Date()
    Timer { interval: 20000; repeat: true; running: popup.visible; triggeredOnStart: true; onTriggered: root.now = new Date() }
    readonly property bool quiet: {   // same rule as the control center's Focus button
        const until = settings.notificationsInhibitedUntil
        return (until && !isNaN(until.getTime()) && until.getTime() > now.getTime()) || settings.notificationsInhibitedByApplication
    }
    function toggleQuiet() {
        if (quiet) {
            settings.notificationsInhibitedUntil = undefined
            settings.revokeApplicationInhibitions()
        } else {
            const d = new Date(); d.setFullYear(d.getFullYear() + 1)
            settings.notificationsInhibitedUntil = d
        }
        settings.save()
    }

    NotificationManager.Notifications {
        id: notes
        showExpired: true
        showDismissed: true
        showAddedDuringInhibition: true
        showJobs: true
        sortMode: NotificationManager.Notifications.SortByDate
        groupMode: NotificationManager.Notifications.GroupDisabled
        urgencies: NotificationManager.Notifications.NormalUrgency | NotificationManager.Notifications.CriticalUrgency | (settings.lowPriorityHistory ? NotificationManager.Notifications.LowUrgency : 0)
    }
    // Unread = arrived since the list was last open (KDE's own count misses apps whose pop-up is off)
    property int fresh: 0
    readonly property double startedAt: Date.now()
    readonly property bool unread: fresh > 0 && notes.count > 0
    Instantiator {
        model: notes
        delegate: QtObject { required property var model }
        onObjectAdded: (i, n) => { if (!popup.visible && n.model.type !== 2 && n.model.created.getTime() > root.startedAt) root.fresh++ }
    }

    P5Support.DataSource { id: shell; engine: "executable"; onNewData: source => disconnectSource(source) }
    function open(row) {
        const at = notes.index(row, 0), R = NotificationManager.Notifications
        const desktop = String(notes.data(at, R.DesktopEntryRole) || "")
        if (notes.data(at, R.HasDefaultActionRole) && !notes.data(at, R.ExpiredRole)) notes.invokeDefaultAction(at, R.Close)
        else if (/^[\w.-]+$/.test(desktop)) shell.connectSource("kstart --application " + desktop)
        else return
        popup.visible = false
    }

    property double closedAt: 0
    function toggle() {
        if (popup.visible || Date.now() - closedAt < 250) { popup.visible = false; return }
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
        mainItem: List {
            model: notes
            count: notes.count
            quiet: root.quiet
            now: root.now
            onRemove: row => notes.close(notes.index(row, 0))
            onOpen: row => root.open(row)
            onClearAll: notes.clear(NotificationManager.Notifications.ClearExpired)
            onToggleQuiet: root.toggleQuiet()
            onCloseRequested: popup.visible = false
        }
        onVisibleChanged: { root.fresh = 0; notes.lastRead = new Date(); if (!visible) root.closedAt = Date.now() }
    }

    Plasmoid.icon: "notifications"
    Plasmoid.status: PlasmaCore.Types.ActiveStatus
    Plasmoid.onActivated: root.toggle()
    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: "Do Not Disturb"; checkable: true; checked: root.quiet; onTriggered: root.toggleQuiet() },
        PlasmaCore.Action { text: "Notification Settings…"; icon.name: "configure"; onTriggered: shell.connectSource("systemsettings kcm_notifications") }
    ]
    toolTipMainText: "Notifications"
    toolTipSubText: root.quiet ? "Do Not Disturb is on" : notes.count ? "" : "All quiet"

    compactRepresentation: MouseArea {
        Layout.minimumWidth: 26
        onClicked: root.toggle()
        Glyph {
            anchors.centerIn: parent
            size: 16
            source: root.quiet ? "notifications-disabled-symbolic" : "notifications-symbolic"
            Rectangle {
                visible: root.unread && !root.quiet
                x: 10; y: -1; width: 7; height: 7; radius: 3.5
                color: "#ff3b5c"; border { width: 1; color: "#0b0a0e" }
            }
        }
    }
    preferredRepresentation: compactRepresentation
    fullRepresentation: Item {}
}
