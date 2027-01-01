import QtQuick
import "../../../../noir"

// Pretend hacking on the owl's chest. Only text: nothing here runs, and 203.0.113.66 is an address reserved for examples.
Item {
    id: code
    property bool running: !Quiet.busy
    // $ = command, + = good news, ! = alarm, anything else = output. 24 characters fit across.
    readonly property var script: [
        "$ whoami", "root", "$ ifconfig wlan0 up", "$ airmon-ng start wlan0", "+ monitor mode on",
        "$ nmap -sS -p- -T4 .66", "22/tcp   open  ssh", "80/tcp   open  http", "443/tcp  open  https", "3306/tcp open  mysql", "",
        "$ gobuster dir -u .66", "/admin    [301]", "/backup   [200]", "$ sqlmap --batch --dump", "+ 48,113 rows dumped", "",
        "$ hydra -l root -P rock", "+ ssh  root:hunter2", "$ msfconsole -q", "msf6 > use multi/handler", "msf6 > exploit -j", "+ session 1 opened", "",
        "$ john hashes.txt", "+ 212 cracked", "$ ./swarm.sh --wake all", "+ 4,096 owls online", "$ ./swarm.sh --target .66", "",
        "flood > 203.0.113.66:443", "pkts      1,840,277", "pkts     96,402,771", "pkts  2,118,903,554", "rate       84.6 gbps", "[##########......]  62%", "[################] 100%",
        "! 203.0.113.66 timeout", "! 203.0.113.66 timeout", "! host down", "+ hoot.", ""
    ]
    // Text moves down, so what comes next enters at the top: put the blocks in reverse, each block still reads normally
    readonly property var lines: script.join("\n").split("\n\n").reverse().map(b => b.replace(/\n$/, "") + "\n").join("\n").split("\n")
    property real shift: 0

    // 20 small steps a second: smooth at this speed, and far cheaper than every frame
    Timer { interval: 50; repeat: true; running: code.running && code.visible; onTriggered: code.shift = (code.shift + 1.7) % (page.height * 520) }

    Item {
        id: page
        width: 24.5 * 11.44; height: code.lines.length * 25
        visible: false
        Repeater {
            model: code.lines
            Text {
                required property string modelData
                required property int index
                readonly property string kind: modelData.charAt(0)
                y: index * 25; height: 25
                text: modelData
                textFormat: Text.PlainText
                color: kind === "$" || modelData.startsWith("msf6") ? "#ff4d74" : kind === "!" ? "#ff2340" : kind === "+" ? "#ffb45c" : "#b48cff"
                font { family: "MesloLGS Nerd Font"; pixelSize: 19; weight: Font.DemiBold }
            }
        }
    }
    ShaderEffectSource {
        id: pageTexture
        sourceItem: page; visible: false; live: false; mipmap: true; smooth: true
        textureSize: Qt.size(page.width * 2, page.height * 2)
    }
    Image { id: chestMap; source: "owl/chest.png"; visible: false }
    ShaderEffect {
        anchors.fill: parent
        property var text: pageTexture
        property var chest: chestMap
        property real shift: code.shift
        property vector2d page: Qt.vector2d(page_.w, page_.h)
        property real cell: 11.44
        fragmentShader: "code.frag.qsb"
    }
    QtObject { id: page_; readonly property real w: page.width; readonly property real h: page.height }
}
