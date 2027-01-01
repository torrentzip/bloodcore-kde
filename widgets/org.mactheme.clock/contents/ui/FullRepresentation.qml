import QtQuick
import org.kde.plasma.workspace.calendar as PlasmaCalendar

Item {
    id: full
    readonly property int cellW: 34
    readonly property int cellH: 32
    readonly property int tileWidth: cellW * 7 + 24
    width: tileWidth
    height: tiles.height + 10
    signal closeRequested()

    // Which month is shown and which day is picked
    readonly property date today: new Date(root.now.getFullYear(), root.now.getMonth(), root.now.getDate(), 12)
    property int year: today.getFullYear()
    property int month: today.getMonth()
    property date selected: today
    readonly property int firstDay: Qt.locale().firstDayOfWeek % 7
    function same(a, b) { return a.getDate() === b.getDate() && a.getMonth() === b.getMonth() && a.getFullYear() === b.getFullYear() }
    function show(y, m) { const d = new Date(y, m, 1, 12); year = d.getFullYear(); month = d.getMonth(); backend.goToYearAndMonth(year, month + 1) }
    function step(n) { show(year, month + n) }
    function goToday() { selected = today; show(today.getFullYear(), today.getMonth()) }
    function pick(d) { selected = d; if (d.getMonth() !== month) show(d.getFullYear(), d.getMonth()) }
    function cellDate(i) { return new Date(year, month, 1 + i - (new Date(year, month, 1).getDay() - firstDay + 7) % 7, 12) }

    // US holidays, from KDE's own offline calendar plugin
    property int eventsVersion: 0
    PlasmaCalendar.EventPluginsManager { id: plugins; enabledPlugins: ["holidaysevents"] }
    PlasmaCalendar.Calendar {
        id: backend
        days: 7; weeks: 6
        firstDayOfWeek: Qt.locale().firstDayOfWeek
        today: full.today
        Component.onCompleted: daysModel.setPluginsManager(plugins)
    }
    Connections { target: backend.daysModel; function onAgendaUpdated() { settle.restart() } }
    Timer { id: settle; interval: 80; onTriggered: full.eventsVersion++ }
    function eventsOn(d, version) {
        const found = backend.daysModel.eventsForDate(new Date(d.getFullYear(), d.getMonth(), d.getDate())), names = []
        for (let i = 0; i < found.length; ++i) if (names.indexOf(found[i].title) < 0) names.push(found[i].title)
        return names
    }

    focus: true
    Keys.onLeftPressed: step(-1)
    Keys.onRightPressed: step(1)
    Keys.onUpPressed: step(-12)
    Keys.onDownPressed: step(12)
    Keys.onSpacePressed: goToday()
    Keys.onEscapePressed: closeRequested()

    component Round: Rectangle {
        property alias icon: glyph.source
        signal clicked()
        width: 24; height: 24; radius: 12
        color: Qt.rgba(1, 1, 1, area.pressed ? 0.28 : area.containsMouse ? 0.2 : 0.1)
        Glyph { id: glyph; anchors.centerIn: parent; size: 14 }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
    }

    Column {
        id: tiles
        spacing: 4

        Item {
            width: full.tileWidth
            height: 74 + full.cellH * 6 + 8
            WheelHandler {
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                property real turned: 0
                onWheel: e => {
                    turned += e.angleDelta.y
                    if (Math.abs(turned) >= 120) { full.step(turned > 0 ? -1 : 1); turned = 0 }
                }
            }
            Row {
                x: 20; y: 15
                spacing: 5
                Label { text: Qt.locale().standaloneMonthName(full.month); font { pixelSize: 17; weight: Font.Bold } }
                Label { text: full.year; font.pixelSize: 17; opacity: 0.6 }
            }
            Row {
                anchors { right: parent.right; rightMargin: 14 }
                y: 13
                spacing: 6
                Round { icon: "go-previous-symbolic"; onClicked: full.step(-1) }
                Round { // the dot goes back to today
                    onClicked: full.goToday()
                    Rectangle { anchors.centerIn: parent; width: 7; height: 7; radius: 3.5; color: root.accent }
                }
                Round { icon: "go-next-symbolic"; onClicked: full.step(1) }
            }
            Row {
                x: 12; y: 50
                Repeater {
                    model: 7
                    Label {
                        required property int index
                        width: full.cellW
                        horizontalAlignment: Text.AlignHCenter
                        text: Qt.locale().dayName((index + full.firstDay) % 7, Locale.ShortFormat).charAt(0)
                        font { pixelSize: 11; weight: Font.Medium }
                        opacity: 0.5
                    }
                }
            }
            Grid {
                x: 12; y: 72
                columns: 7
                Repeater {
                    model: 42
                    Item {
                        id: cell
                        required property int index
                        readonly property date day: full.cellDate(index)
                        readonly property bool inMonth: day.getMonth() === full.month
                        readonly property bool isToday: full.same(day, full.today)
                        readonly property bool isPicked: full.same(day, full.selected)
                        width: full.cellW; height: full.cellH
                        Rectangle {
                            anchors.centerIn: parent
                            width: 28; height: 28; radius: 14
                            color: cell.isToday ? root.accent : Qt.rgba(1, 1, 1, cell.isPicked ? 0.24 : hover.containsMouse ? 0.12 : 0)
                            border { width: cell.isToday && cell.isPicked ? 0 : cell.isPicked ? 1 : 0; color: Qt.rgba(1, 1, 1, 0.35) }
                        }
                        Label {
                            anchors.centerIn: parent
                            text: cell.day.getDate()
                            font { pixelSize: 13; weight: cell.isToday ? Font.Bold : Font.Medium }
                            opacity: cell.inMonth || cell.isToday ? 1 : 0.32
                        }
                        Rectangle { // a holiday
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: 25
                            width: 3.5; height: 3.5; radius: 2
                            color: cell.isToday ? "white" : root.eventColor
                            visible: cell.inMonth && full.eventsOn(cell.day, full.eventsVersion).length > 0
                        }
                        MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; onClicked: full.pick(cell.day) }
                    }
                }
            }
        }

        Rectangle { // the picked day
            x: 10
            width: full.tileWidth - 20
            radius: 14
            color: Qt.rgba(1, 1, 1, 0.08)
            border { width: 1; color: Qt.rgba(1, 1, 1, 0.08) }
            height: Math.max(62, names.height + 26)
            Column {
                id: big
                x: 14
                width: 44
                anchors.verticalCenter: parent.verticalCenter
                spacing: -3
                Label { text: Qt.formatDate(full.selected, "ddd").toUpperCase(); color: "#ff3b5c"; font { pixelSize: 11; weight: Font.Bold } }
                Label { text: full.selected.getDate(); font.pixelSize: 28 }
            }
            Rectangle {
                x: 62; width: 2.5; radius: 1.5
                height: parent.height - 28
                anchors.verticalCenter: parent.verticalCenter
                color: root.eventColor
                opacity: names.list.length ? 1 : 0.35
            }
            Column {
                id: names
                readonly property var list: full.eventsOn(full.selected, full.eventsVersion)
                x: 74
                width: parent.width - x - 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Repeater {
                    model: names.list.length ? names.list : ["No events"]
                    Label {
                        required property string modelData
                        width: names.width
                        text: modelData
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        font { pixelSize: 13; weight: Font.Medium }
                        opacity: names.list.length ? 1 : 0.55
                    }
                }
            }
        }
    }
}
