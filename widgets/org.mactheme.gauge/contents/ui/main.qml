import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root
    readonly property bool gpu: Plasmoid.configuration.kind === "gpu"
    readonly property color tint: gpu ? "#b48cff" : "#dc143c"
    // SF Pro comes with the weather widget; falls back to the system font
    readonly property string fontName: sfRegular.status === FontLoader.Ready ? sfRegular.name : Kirigami.Theme.defaultFont.family
    readonly property string fontDir: "../../../com.jaxparrow07.macoswidgets.weather/contents/fonts/"
    FontLoader { id: sfRegular; source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_regular.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_medium.otf") }
    FontLoader { source: Qt.resolvedUrl(root.fontDir + "sf_pro_display_bold.otf") }

    readonly property real usage: (use.value || 0) / 100
    readonly property int historyLength: 60 // one point every 2 seconds
    property var history: []
    Sensors.Sensor { id: use; sensorId: root.gpu ? "gpu/gpu0/usage" : "cpu/all/usage"; updateRateLimit: 2000 }
    Timer { interval: 2000; running: true; repeat: true; onTriggered: root.history = root.history.concat([root.usage]).slice(-root.historyLength) }

    // Details are only read while the popup is open
    readonly property alias open: popup.visible
    component Detail: Sensors.Sensor { updateRateLimit: 2000; enabled: root.open }
    Detail { id: heat; sensorId: root.gpu ? "gpu/gpu0/temperature" : "cpu/all/averageTemperature" }
    Detail { id: speed; sensorId: root.gpu ? "gpu/gpu0/coreFrequency" : "cpu/all/averageFrequency" }
    Detail { id: third; sensorId: root.gpu ? "gpu/gpu0/power" : "cpu/loadaverages/loadaverage1" }
    Detail { id: vram; sensorId: root.gpu ? "gpu/gpu0/usedVram" : "" }
    Detail { id: vramAll; sensorId: root.gpu ? "gpu/gpu0/totalVram" : "" }
    Detail { id: cores; sensorId: root.gpu ? "" : "cpu/all/coreCount" }
    Detail { id: threads; sensorId: root.gpu ? "" : "cpu/all/cpuCount" }
    Detail { id: gpuName; sensorId: root.gpu ? "gpu/gpu0/name" : "" }
    function known(s) { return s.value !== undefined && s.value !== null && s.value !== "" }
    function text(s) { return known(s) ? s.formattedValue : "–" }
    function gb(s) { return (s.value / 1073741824).toFixed(1) }
    readonly property var rows: gpu ? [
        ["Temperature", known(heat) ? Math.round(heat.value) + " °C" : "–"],
        ["Memory", known(vram) && known(vramAll) ? gb(vram) + " of " + gb(vramAll) + " GB" : "–"],
        ["Power", known(third) ? Math.round(third.value) + " W" : "–"],
        ["Speed", text(speed)]
    ] : [
        ["Temperature", known(heat) ? Math.round(heat.value) + " °C" : "–"],
        ["Speed", text(speed)],
        ["Cores", known(cores) && known(threads) ? cores.value + " cores, " + threads.value + " threads" : "–"],
        ["Load, 1 minute", known(third) ? Number(third.value).toFixed(2) : "–"]
    ]

    property string cpuName: ""
    readonly property string model: {
        if (!gpu) return cpuName
        const n = String(gpuName.value || ""), inner = n.match(/\[(.+)\]/)
        return inner ? inner[1] : n
    }
    readonly property string readCpu: "grep -m1 'model name' /proc/cpuinfo"
    P5Support.DataSource {
        id: shell
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source)
            if (source === root.readCpu) root.cpuName = data["stdout"].replace(/^.*?:\s*/, "").replace(/\s+\d+-Core Processor|\((R|TM)\)/g, "").trim()
        }
    }
    Component.onCompleted: if (!gpu) shell.connectSource(readCpu)

    // Own window, always see-through and blurred (KDE's standard popup turns solid gray while a window is maximized)
    property double closedAt: 0
    function toggle() {
        // Clicking the ring first closes the popup by taking its focus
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
        mainItem: Details {
            onCloseRequested: popup.visible = false
            onOpenMonitor: { popup.visible = false; shell.connectSource("plasma-systemmonitor") }
        }
        onVisibleChanged: if (!visible) root.closedAt = Date.now()
    }

    Plasmoid.icon: "utilities-system-monitor"
    toolTipMainText: (gpu ? "GPU " : "CPU ") + Math.round(usage * 100) + "%"
    toolTipSubText: ""
    compactRepresentation: MouseArea {
        Layout.minimumWidth: 26
        onClicked: root.toggle()
        Ring {
            anchors.centerIn: parent
            width: 19; height: 19; thickness: 2.2
            value: root.usage
            Label { anchors.centerIn: parent; text: Math.round(root.usage * 100); font { pixelSize: text.length > 2 ? 8 : 9; weight: Font.Bold } }
        }
    }
    preferredRepresentation: compactRepresentation
    fullRepresentation: Item {}
}
