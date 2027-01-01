import QtQuick
import QtQuick.Effects
import org.kde.plasma.private.mpris as Mpris

Tile {
    id: tile
    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer
    readonly property bool playing: player !== null && player.playbackStatus === Mpris.PlaybackStatus.Playing

    Item {
        id: art
        x: 12; y: 12; width: 38; height: 38
        Rectangle { id: shape; anchors.fill: parent; radius: 9; color: Qt.rgba(1, 1, 1, 0.16); layer.enabled: true }
        Glyph { anchors.centerIn: parent; size: 19; source: "folder-music-symbolic"; opacity: 0.6; visible: cover.status !== Image.Ready }
        Image {
            id: cover
            anchors.fill: parent
            source: tile.player ? tile.player.artUrl : ""
            fillMode: Image.PreserveAspectCrop
            sourceSize: Qt.size(192, 192)
            asynchronous: true
            visible: status === Image.Ready
            layer.enabled: true
            layer.effect: MultiEffect { maskEnabled: true; maskSource: shape; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
        }
    }
    Column {
        anchors { left: parent.left; right: parent.right; leftMargin: 12; rightMargin: 10; top: art.bottom; topMargin: 5 }
        Label { width: parent.width; text: tile.player && tile.player.track ? tile.player.track : "Not Playing"; font.weight: Font.DemiBold }
        Label { width: parent.width; text: tile.player ? tile.player.artist : ""; font.pixelSize: 10; opacity: 0.75 }
    }
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 9 }
        spacing: 17
        opacity: tile.player ? 1 : 0.4
        layer.enabled: !tile.player
        component Control: MediaGlyph {
            signal clicked()
            anchors.verticalCenter: parent.verticalCenter
            MouseArea { anchors.fill: parent; anchors.margins: -7; enabled: tile.player !== null; onClicked: parent.clicked() }
        }
        Control { size: 18; kind: "previous"; onClicked: tile.player.Previous() }
        Control { size: 18; kind: tile.playing ? "pause" : "play"; onClicked: tile.player.PlayPause() }
        Control { size: 18; kind: "next"; onClicked: tile.player.Next() }
    }
}
