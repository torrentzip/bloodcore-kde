import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.core as PlasmaCore

// Small pop-up under the clock for messages (iPhone, Discord, websites): who it is from, never the text.
// KDE's own large pop-up is switched off for these apps (plasmanotifyrc).
Item {
    id: box
    property int seconds: 6
    property var current: null   // the notification being shown
    property int more: 0         // others that arrived while it was up
    property string who: ""
    property string icon: ""
    readonly property var apps: ["discord", "brave-browser", "firefox"]
    readonly property double startedAt: Date.now()

    function plain(s) {
        return s.replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&#x27;|&#39;|&apos;/g, "'").replace(/&amp;/g, "&")
    }
    function show(n) {
        if (NotificationManager.Server.inhibited) return   // Do Not Disturb
        const s = plain(String(n.model.summary || ""))
        more = popup.visible && current !== n ? more + 1 : 0
        current = n
        icon = !n.phone ? (n.model.applicationIconName || "notifications") : s.startsWith("\u{1f4ac}") ? "io.weirdware.BlueFerry" : "smartphone-symbolic"
        who = s.replace(/^[\u{1f300}-\u{1faff}\u2600-\u27bf]\ufe0f?\s*/u, "")
        // Other iPhone apps' notifications don't say they come from BlueFerry, so KDE's switch misses them: expire them
        // at once, which takes the large pop-up away. (Their buttons go with it.)
        if (n.phone && !String(n.model.desktopEntry)) { current = null; notes.expire(notes.index(n.index, 0)) }
        popup.visible = true
        place()
        hideTimer.restart()
    }
    // Top right corner, just below the bar
    property rect screen
    property int barHeight: 34
    function place() {
        popup.x = screen.x + screen.width - popup.width - 8
        popup.y = screen.y + barHeight + 8
    }
    // Expired, not closed: BlueFerry marks a message read on the iPhone when its notification is closed
    function hide() {
        popup.visible = false
        hideTimer.stop()
        for (let i = 0; i < seen.count; ++i) { const n = seen.objectAt(i); if (n && n.mine) notes.expire(notes.index(n.index, 0)) }
        current = null
    }
    function open() {
        const n = current
        if (n && n.model.hasDefaultAction) notes.invokeDefaultAction(notes.index(n.index, 0), NotificationManager.Notifications.Close)
        hide()
    }

    NotificationManager.Notifications {
        id: notes
        showExpired: false
        showDismissed: false
        showAddedDuringInhibition: false
        showJobs: false
        groupMode: NotificationManager.Notifications.GroupDisabled
        urgencies: NotificationManager.Notifications.LowUrgency | NotificationManager.Notifications.NormalUrgency | NotificationManager.Notifications.CriticalUrgency
    }
    Instantiator {
        id: seen
        model: notes
        delegate: QtObject {
            required property int index
            required property var model
            readonly property bool phone: model.applicationName === "BlueFerry" || String(model.desktopEntry).startsWith("io.weirdware.BlueFerry")
            readonly property bool mine: phone || box.apps.indexOf(String(model.desktopEntry)) >= 0
        }
        onObjectAdded: (i, n) => { if (n.mine && n.model.created.getTime() > box.startedAt) box.show(n) }
        onObjectRemoved: (i, n) => { if (n === box.current) { box.current = null; popup.visible = false; hideTimer.stop() } }
    }
    Timer { id: hideTimer; interval: box.seconds * 1000; running: false; onTriggered: area.containsMouse ? restart() : box.hide() }

    PlasmaCore.Dialog {
        id: popup
        location: PlasmaCore.Types.Floating
        onWidthChanged: box.place()
        type: PlasmaCore.Dialog.Notification
        backgroundHints: PlasmaCore.Dialog.NoBackground // the theme's frame is made for larger windows; its corners overlap here
        hideOnWindowDeactivate: false
        flags: Qt.WindowStaysOnTopHint | Qt.WindowDoesNotAcceptFocus
        mainItem: MouseArea {
            id: area
            width: row.width + 24; height: 34
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => mouse.button === Qt.RightButton ? box.hide() : box.open()
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: area.containsMouse ? "#f0241b2e" : "#e6140f1a"
                border { width: 1; color: "#40ffffff" }
            }
            Row {
                id: row
                anchors.verticalCenter: parent.verticalCenter
                x: 10; spacing: 7
                Kirigami.Icon { width: 20; height: 20; source: box.icon; fallback: "notifications" }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 119)
                    text: box.who + (box.more ? "  +" + box.more : "")
                    textFormat: Text.PlainText
                    font { pixelSize: 13; weight: Font.Medium }
                }
            }
        }
    }
}
