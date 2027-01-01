import QtQuick
import "glass" as Glass

// Liquid-glass module: the same shader as the desktop widgets
Item {
    id: tile
    property bool hovered: false
    property real radius: Math.min(22, height / 2)

    Glass.LiquidGlass {
        id: glass
        anchors.fill: parent
        backdropSource: full.backdropReady ? full.backdrop : null
        radius: tile.radius
        roundness: tile.radius >= tile.height / 2 ? 2 : 3
        refractThickness: 15
        refractIOR: 2.05
        refractScale: 130
        tint: "#000000"
        tintAlpha: 0.14
        chromaStrength: 0.55
        specStrength: 0.75
        rimDepth: 0.5
        vibrancy: 0.35
        blurRadius: 6
        Connections {
            target: full
            function onRefreshGlass() { glass.updateGeometry(); glass.refreshWallpaperCapture() }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: tile.radius
        color: "white"
        opacity: tile.hovered ? 0.08 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }
}
