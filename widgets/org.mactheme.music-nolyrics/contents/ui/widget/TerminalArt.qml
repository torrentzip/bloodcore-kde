import QtQuick
import QtQuick.Effects
import "../../../../../noir"

// mac-theme: the whole apple as a terminal, shown while nothing plays.
// A still picture plus real text; nothing is redrawn between keystrokes.
Item {
    id: term

    property bool active: true
    property real radius: 20
    // the picture is 1664x896 and is cropped to fit, never stretched
    readonly property real _k: Math.max(width / 1664, height / 896)

    // "$" lines are typed, the others appear at once. Keep them to 19 characters.
    readonly property var script: [
        ["$ whoami", "root of all evil"],
        ["$ echo $MOOD", "dark mode only"],
        ["$ ./bite.sh", "[##########] 100%", "core exposed"],
        ["$ git push --force", "no regrets."],
        ["$ rm -rf ./light", "much better."],
        ["$ uptime", "up all night"]
    ]
    readonly property int maxLines: 8

    property string _typing: "$ "
    property int _block: 0
    property int _line: 0
    property int _char: 0
    property bool _cursor: true

    function _html(l) {
        const t = l.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/ /g, "&nbsp;")
        return l.charAt(0) === "$" ? "<font color='#ff3c5f'>$</font><font color='#e6d2ff'>" + t.slice(1) + "</font>"
                                   : "<font color='#a678ea'>" + t + "</font>"
    }
    function _step() {
        const block = script[_block], l = block[_line]
        _cursor = true
        if (l.charAt(0) === "$" && _char < l.length) {
            _char = Math.max(3, _char + 1)
            _typing = l.slice(0, _char)
            clock.interval = _char === l.length ? 450 : 65 + Math.random() * 75
            return
        }
        done.append({ line: l })
        if (done.count > maxLines - 1) done.remove(0)
        _typing = ""; _char = 0
        if (++_line < block.length) { clock.interval = 260; return }
        _line = 0; _block = (_block + 1) % script.length
        _typing = "$ "
        clock.interval = 2600
    }

    ListModel { id: done }
    Timer { id: clock; interval: 900; repeat: true; running: term.active && term.visible && !Quiet.busy; onTriggered: term._step() }
    Timer { interval: 530; repeat: true; running: clock.running && clock.interval > 1000; onTriggered: term._cursor = !term._cursor }

    Image {
        id: picture
        anchors.fill: parent
        source: Qt.resolvedUrl("../icons/terminal-wide.png")
        fillMode: Image.PreserveAspectCrop
        smooth: true; mipmap: true
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
    }
    Item { id: mask; anchors.fill: parent; layer.enabled: true; visible: false; Rectangle { anchors.fill: parent; radius: term.radius; antialiasing: true } }

    Column {
        x: term.width / 2 + (600 - 832) * term._k
        y: term.height / 2 + (262 - 448) * term._k
        Repeater {
            model: done
            Text { required property string line; text: term._html(line); textFormat: Text.StyledText; font: prompt.font }
        }
        Row {
            Text { id: prompt; text: term._html(term._typing || " "); textFormat: Text.StyledText; font.family: "MesloLGS Nerd Font Mono"; font.pixelSize: Math.round(40 * term._k * 2) / 2 }
            Rectangle { width: Math.round(21 * term._k); height: Math.round(40 * term._k * 2) / 2; anchors.verticalCenter: parent.verticalCenter; color: "#ff3c5f"; opacity: term._cursor ? 1 : 0 }
        }
    }
}
