import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.ksysguard.sensors as Sensors
import "components"

PlasmoidItem {
    id: root
    width: 416
    height: 816

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    WidgetActions { id: commonActions }
    Plasmoid.contextualActions: [commonActions.separatorTop, commonActions.glassToggle, commonActions.pasteStyle]
    preferredRepresentation: fullRepresentation

    MacOSColors {
        id: colors
        styleMode: plasmoid.configuration.styleMode
        autoStyle: plasmoid.configuration.autoStyle
        dimInactive: plasmoid.configuration.dimInactive
        appearance: plasmoid.configuration.appearance
    }

    FontLoader { id: sfRegular; source: Qt.resolvedUrl("../fonts/sf_pro_display_regular.otf") }
    FontLoader { id: sfBold; source: Qt.resolvedUrl("../fonts/sf_pro_display_bold.otf") }

    component Reading: Sensors.Sensor { updateRateLimit: 2000 }
    Reading { id: cpu; sensorId: "cpu/all/usage" }
    Reading { id: cpuTemp; sensorId: "cpu/all/averageTemperature" }
    Reading { id: gpu; sensorId: "gpu/gpu0/usage" }
    Reading { id: gpuTemp; sensorId: "gpu/gpu0/temperature" }
    Reading { id: vram; sensorId: "gpu/gpu0/usedVram" }
    Reading { id: ram; sensorId: "memory/physical/usedPercent" }
    Reading { id: ramUsed; sensorId: "memory/physical/used" }
    Reading { id: ramTotal; sensorId: "memory/physical/total" }

    function ok(s) { return s.status === Sensors.Sensor.Ready && s.value !== undefined }
    function degrees(s) { return ok(s) && s.value > 0 ? Math.round(s.value) + "°" : "" }
    function gib(s, digits) { return (s.value / 1073741824).toFixed(digits) }
    function join(a) { return a.filter(t => t !== "").join("  ·  ") }

    fullRepresentation: Item {
        id: full
        Layout.preferredWidth: full.width > 0 ? full.width : 416
        Layout.preferredHeight: full.height > 0 ? full.height : 816
        Layout.minimumWidth: 240
        Layout.minimumHeight: 440

        StyleFade { styleColors: colors; duration: plasmoid.configuration.styleFadeMs }

        LiquidGlass {
            id: glass
            anchors.fill: parent
            radius: plasmoid.configuration.cornerRadius
            roundness: plasmoid.configuration.roundnessX10 / 10
            refractThickness: plasmoid.configuration.refractThickness
            refractIOR: plasmoid.configuration.refractIORx100 / 100
            refractScale: plasmoid.configuration.refractScale
            tint: colors.glassTint
            tintAlpha: plasmoid.configuration.tintAlphaPct / 100
            chromaStrength: plasmoid.configuration.chromaStrengthPct / 100
            specStrength: plasmoid.configuration.specStrengthPct / 100
            rimDepth: plasmoid.configuration.rimDepthPct / 100
            vibrancy: plasmoid.configuration.vibrancyPct / 100
            blurRadius: plasmoid.configuration.blurRadiusPx
            blurAlgorithm: plasmoid.configuration.blurAlgorithm
            realtimeRefraction: plasmoid.configuration.realtimeRefraction
            highlightStyle: plasmoid.configuration.highlightStyle
            highlightWidth: plasmoid.configuration.highlightWidthPct / 100
            fallbackOpacity: colors.glassFallbackOpacity
            solidMode: colors.isSolid
            solidColor: colors.solidBackground
            solidColorBottom: colors.solidBackgroundBottom
        }

        // The owl stays at full strength (like the terminal apple): dimmed, the wallpaper would show through it.
        Owl {
            id: owl
            anchors.horizontalCenter: parent.horizontalCenter
            y: 14
            height: Math.min(full.height - stats.height - 66, (full.width - 8) / aspect)
            width: height * aspect
            motion: colors.showMotion
        }

        DimLayer {
            styleColors: colors
            Row { // the line under the owl, in the terminal's font and colours
                id: caption
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: stats.top
                anchors.bottomMargin: 18
                component Word: Text {
                    font { family: "MesloLGS Nerd Font"; pixelSize: Math.min(15, full.width / 27) }
                    textFormat: Text.PlainText
                }
                Word { text: "@NAME@"; color: "#ff3b5c" }
                Word { text: " - @TAGLINE@ "; color: "#b98cff" }
                Rectangle { width: 8; height: 16; color: "#ff3b5c"; anchors.verticalCenter: parent.verticalCenter }
            }
            Column {
                id: stats
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 24; rightMargin: 24; bottomMargin: 10 }
                spacing: 10
                component Line: Stat {
                    width: stats.width
                    family: sfRegular.name; familyBold: sfBold.name
                    ink: colors.foreground
                }
                Line {
                    name: "CPU"; seed: 0.3
                    ready: root.ok(cpu); value: ready ? cpu.value / 100 : 0
                    detail: root.degrees(cpuTemp)
                }
                Line {
                    name: "GPU"; seed: 1.7
                    ready: root.ok(gpu); value: ready ? gpu.value / 100 : 0
                    detail: root.join([root.degrees(gpuTemp), root.ok(vram) ? root.gib(vram, 1) + " GB" : ""])
                }
                Line {
                    name: "RAM"; seed: 2.9
                    ready: root.ok(ram); value: ready ? ram.value / 100 : 0
                    detail: root.ok(ramUsed) && root.ok(ramTotal) ? root.gib(ramUsed, 1) + " of " + root.gib(ramTotal, 0) + " GB" : ""
                }
            }
        }
    }
}
