import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: full
    readonly property int tileWidth: 262   // same as the calendar
    readonly property int rowH: 46
    property var model
    property int count: 0
    property bool quiet: false
    property date now: new Date()
    signal remove(int row)
    signal open(int row)
    signal clearAll()
    signal toggleQuiet()
    signal closeRequested()
    width: tileWidth
    height: 48 + (count ? Math.min(list.contentHeight, rowH * 6.5) : 84) + 10

    focus: true
    Keys.onEscapePressed: closeRequested()

    function plain(s) {
        return String(s || "").replace(/<[^>]*>/g, "").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&#x27;|&#39;|&apos;/g, "'").replace(/&amp;/g, "&").replace(/\s+/g, " ").trim()
    }
    function ago(d) {
        const m = Math.floor((now.getTime() - d.getTime()) / 60000)
        return m < 1 ? "now" : m < 60 ? m + "m" : m < 1440 ? Math.floor(m / 60) + "h" : Math.floor(m / 1440) + "d"
    }

    component Round: Rectangle {
        property alias icon: glyph.source
        property bool on: false
        signal clicked()
        width: 24; height: 24; radius: 12
        color: on ? "#dc143c" : Qt.rgba(1, 1, 1, area.pressed ? 0.28 : area.containsMouse ? 0.2 : 0.1)
        Glyph { id: glyph; anchors.centerIn: parent; size: 14 }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
    }

    Label { x: 20; y: 14; text: "Notifications"; font { pixelSize: 17; weight: Font.Bold } }
    Row {
        anchors { right: parent.right; rightMargin: 14 }
        y: 12; spacing: 6
        Round { icon: "notifications-disabled-symbolic"; on: full.quiet; onClicked: full.toggleQuiet() }   // Do Not Disturb
        Round { icon: "edit-clear-all-symbolic"; visible: full.count > 0; onClicked: full.clearAll() }
    }

    Column {
        visible: full.count === 0
        anchors.horizontalCenter: parent.horizontalCenter
        y: 62; spacing: 7
        Glyph { anchors.horizontalCenter: parent.horizontalCenter; source: "notifications-symbolic"; size: 22; opacity: 0.35 }
        Label { text: full.quiet ? "Do Not Disturb is on" : "All quiet"; opacity: 0.5 }
    }

    ListView {
        id: list
        x: 10; y: 48
        width: full.tileWidth - 20
        height: Math.min(contentHeight, full.rowH * 6.5)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: full.model
        delegate: Item {
            id: row
            required property int index
            required property var model
            readonly property string desktop: String(model.desktopEntry || "")
            readonly property string app: String(model.applicationName || "")
            readonly property bool phone: app === "BlueFerry" || desktop.startsWith("io.weirdware.BlueFerry")
            readonly property string title: full.plain(model.summary)
            readonly property bool text: title.startsWith("\u{1f4ac}")
            readonly property bool job: model.type === 2
            width: list.width; height: full.rowH
            HoverHandler { id: over }
            TapHandler { onTapped: full.open(row.index) }
            Rectangle {
                width: parent.width; height: parent.height - 4; radius: 12
                color: Qt.rgba(1, 1, 1, over.hovered ? 0.13 : 0.07)
                border { width: 1; color: Qt.rgba(1, 1, 1, 0.08) }
                Kirigami.Icon {
                    x: 10; anchors.verticalCenter: parent.verticalCenter
                    width: 24; height: 24
                    source: row.phone ? "smartphone-symbolic" : row.model.applicationIconName || row.model.iconName || "notifications"
                    fallback: "notifications"
                }
                Column {
                    x: 43; anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - x - 40
                    spacing: 0
                    Label { // who it is from
                        width: parent.width
                        text: row.title.replace(/^[\u{1f300}-\u{1faff}\u2600-\u27bf]\ufe0f?\s*/u, "") || row.app
                        textFormat: Text.PlainText
                        font { pixelSize: 13; weight: Font.Medium }
                    }
                    Label { // where it is from; the message itself is never shown
                        width: parent.width
                        text: row.job ? (row.model.percentage || 0) + "%" : row.phone ? (row.text ? "Messages" : "iPhone") : row.app
                        textFormat: Text.PlainText
                        font.pixelSize: 11; opacity: 0.55
                    }
                }
                Label {
                    anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                    visible: !over.hovered
                    text: full.ago(row.model.updated && !isNaN(row.model.updated.getTime()) ? row.model.updated : row.model.created)
                    font.pixelSize: 11; opacity: 0.5
                }
                Round {
                    anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter }
                    width: 20; height: 20
                    visible: over.hovered && row.model.closable
                    icon: "window-close-symbolic"
                    onClicked: full.remove(row.index)
                }
            }
        }
    }
}
