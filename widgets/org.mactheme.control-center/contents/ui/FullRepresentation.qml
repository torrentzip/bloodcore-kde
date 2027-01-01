import QtQuick
import QtQuick.Window
import org.kde.bluezqt as BluezQt
import org.kde.ksysguard.sensors as Sensors
import org.kde.notificationmanager as NotificationManager
import org.kde.plasma.networkmanagement as PlasmaNM
import org.kde.plasma.private.batterymonitor as Power
import org.kde.plasma.private.brightnesscontrolplugin as Brightness
import org.kde.plasma.private.volume as Audio

Item {
    id: full
    readonly property int cell: 58
    readonly property int gap: 10
    readonly property int half: cell * 2 + gap
    readonly property int inset: 10   // space to the screen edge and top bar
    width: grid.width + inset * 2
    height: grid.height + inset * 2

    // The wallpaper behind this popup, cropped and lined up with the real one,
    // for the glass to refract. (A popup can't capture other windows.)
    property alias backdrop: backdropItem
    readonly property bool backdropReady: wall.status === Image.Ready
    property point origin: Qt.point(0, 0)
    signal refreshGlass()
    onBackdropReadyChanged: refreshGlass()
    onOriginChanged: refreshGlass()
    Item {
        id: backdropItem
        readonly property int pad: 64
        x: -pad; y: -pad
        width: full.width + pad * 2; height: full.height + pad * 2
        visible: false
        clip: true
        Image {
            id: wall
            x: backdropItem.pad - full.origin.x
            y: backdropItem.pad - full.origin.y
            width: Screen.width; height: Screen.height
            sourceSize: Qt.size(Screen.width * Screen.devicePixelRatio, Screen.height * Screen.devicePixelRatio)
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            source: root.wallpaper
        }
    }

    // Network
    PlasmaNM.NetworkStatus { id: net }
    PlasmaNM.EnabledConnections { id: enabledNet }
    PlasmaNM.AvailableDevices { id: devices }
    PlasmaNM.Handler { id: netHandler }
    readonly property bool wifi: devices.wirelessDeviceAvailable && !devices.wiredDeviceAvailable
    readonly property bool online: net.connectivity === 4 || (net.connectivity === 0 && net.activeConnections !== "")

    // Bluetooth
    readonly property var bt: BluezQt.Manager
    readonly property string btText: {
        if (!bt.adapters.length) return "Unavailable"
        if (!bt.bluetoothOperational) return "Off"
        const on = bt.devices.filter(d => d.connected)
        return on.length === 1 ? on[0].name : on.length > 1 ? on.length + " Devices" : "On"
    }
    function toggleBluetooth() {
        const enable = !bt.bluetoothOperational
        bt.bluetoothBlocked = !enable
        for (let i = 0; i < bt.adapters.length; ++i) bt.adapters[i].powered = enable
    }

    // Do not disturb
    NotificationManager.Settings { id: notes }
    readonly property bool dnd: {
        const until = notes.notificationsInhibitedUntil
        return (until && !isNaN(until.getTime()) && until.getTime() > Date.now()) || notes.notificationsInhibitedByApplication
    }
    function toggleDnd() {
        if (dnd) {
            notes.notificationsInhibitedUntil = undefined
            notes.revokeApplicationInhibitions()
        } else {
            const d = new Date()
            d.setFullYear(d.getFullYear() + 1)
            notes.notificationsInhibitedUntil = d
        }
        notes.save()
    }

    // Brightness: one slider for every monitor
    Brightness.ScreenBrightnessControl { id: screens; isSilent: true }
    Instantiator {
        id: displays
        model: screens.displays
        delegate: QtObject {
            required property string displayName
            required property int brightness
            required property int maxBrightness
        }
    }
    property real pendingBrightness: -1
    Timer {
        id: applyBrightness
        interval: 60
        onTriggered: {
            for (let i = 0; i < displays.count; ++i) {
                const d = displays.objectAt(i)
                screens.setBrightness(d.displayName, Math.round(full.pendingBrightness * d.maxBrightness))
            }
        }
    }

    Power.InhibitionControl { id: power; isSilent: true }
    Sensors.Sensor { id: cpu; sensorId: "cpu/all/usage"; updateRateLimit: 2000; enabled: root.open }
    Sensors.Sensor { id: ram; sensorId: "memory/physical/usedPercent"; updateRateLimit: 2000; enabled: root.open }
    readonly property var sink: Audio.PreferredDevice.sink

    Column {
        id: grid
        x: full.inset; y: full.inset
        spacing: full.gap

        Row {
            spacing: full.gap
            Column {
                spacing: full.gap
                Pill {
                    width: full.half; height: full.cell
                    title: full.wifi ? "Wi-Fi" : "Ethernet"
                    icon: full.wifi ? "network-wireless-symbolic" : "network-wired-symbolic"
                    on: full.wifi ? enabledNet.wirelessEnabled : full.online
                    sub: full.online ? "Connected" : "Not Connected"
                    onToggled: full.wifi ? netHandler.enableWireless(!enabledNet.wirelessEnabled) : opened()
                    onOpened: root.launch("systemsettings kcm_networkmanagement")
                }
                Pill {
                    width: full.half; height: full.cell
                    title: "Bluetooth"; sub: full.btText
                    icon: "network-bluetooth-symbolic"; iconSize: 29
                    on: full.bt.bluetoothOperational
                    onToggled: full.toggleBluetooth()
                    onOpened: root.launch("systemsettings kcm_bluetooth")
                }
            }
            NowPlaying { width: full.half; height: full.half }
        }
        Row {
            spacing: full.gap
            Pill {
                width: full.half; height: full.cell
                title: "Focus"; sub: full.dnd ? "On" : "Off"
                icon: "weather-clear-night-symbolic"
                on: full.dnd
                onToggled: full.toggleDnd()
                onOpened: full.toggleDnd()
            }
            RoundButton {
                width: full.cell; height: full.cell
                icon: "redshift-status-on"; tip: "Night Shift"
                on: root.nightShift
                onClicked: root.setNightShift(!root.nightShift)
            }
            RoundButton {
                width: full.cell; height: full.cell
                icon: "caffeine-cup-full"; tip: "Keep Awake"
                on: power.isManuallyInhibited
                onClicked: power.isManuallyInhibited ? power.uninhibit() : power.inhibit("Keep Awake is on in the control center")
            }
        }
        SliderTile {
            width: full.half * 2 + full.gap; height: full.cell
            title: "Display"; iconSize: 23
            lowScale: 0.72; lowIcon: "brightness-high-symbolic"; highIcon: "brightness-high-symbolic"
            minimum: 0.05
            value: displays.count > 0 && displays.object ? displays.object.brightness / displays.object.maxBrightness : 0
            onMoved: v => { full.pendingBrightness = v; if (!applyBrightness.running) applyBrightness.start() }
        }
        SliderTile {
            width: full.half * 2 + full.gap; height: full.cell
            title: "Sound"
            lowIcon: full.sink && full.sink.muted ? "audio-volume-muted-symbolic" : "audio-volume-low-symbolic"
            highIcon: "audio-volume-high-symbolic"
            value: full.sink && !full.sink.muted ? full.sink.volume / Audio.PulseAudio.NormalVolume : 0
            onMoved: v => {
                if (!full.sink) return
                full.sink.muted = v === 0
                full.sink.volume = Math.round(v * Audio.PulseAudio.NormalVolume)
            }
            onLowClicked: if (full.sink) full.sink.muted = !full.sink.muted
        }
        Row {
            spacing: full.gap
            Gauge { width: full.cell; height: full.cell; name: "CPU"; value: (cpu.value || 0) / 100; onClicked: root.launch("plasma-systemmonitor") }
            Gauge { width: full.cell; height: full.cell; name: "RAM"; value: (ram.value || 0) / 100; onClicked: root.launch("plasma-systemmonitor") }
            RoundButton { width: full.cell; height: full.cell; icon: "camera-photo-symbolic"; tip: "Screenshot"; onClicked: root.launch("sleep 0.4; spectacle -r") }
            RoundButton { width: full.cell; height: full.cell; icon: "system-lock-screen-symbolic"; tip: "Lock Screen"; onClicked: root.launch("loginctl lock-session") }
        }
    }
}
