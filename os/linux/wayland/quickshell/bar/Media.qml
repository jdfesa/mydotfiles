import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris

// The playing media player, or the first one. Click: play or pause.
// Right click: next track.
Block {
    id: root

    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    function time(seconds: real): string {
        const s = Math.floor(seconds);
        const hours = Math.floor(s / 3600);
        const minutes = Math.floor(s / 60) % 60;
        return (hours ? `${hours}:${String(minutes).padStart(2, "0")}` : minutes) + ":" + String(s % 60).padStart(2, "0");
    }

    visible: player !== null
    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton)
            player.togglePlaying();
        else if (player.canGoNext)
            player.next();
    }

    // Players do not announce every second of progress.
    Timer {
        interval: 1000
        repeat: true
        running: root.player?.isPlaying ?? false
        onTriggered: root.player.positionChanged()
    }

    ColumnLayout {
        spacing: 0

        RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: Theme.gap

            Label {
                Layout.maximumWidth: 220
                text: root.player?.trackArtist || root.player?.identity || ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.blue
                font.pixelSize: Theme.smallSize
            }
            Label {
                text: (root.player?.isPlaying ? "\uf04b" : "\uf04c") + (root.player && root.player.rate !== 1 ? ` ${root.player.rate}×` : "")
                font.pixelSize: Theme.smallSize
            }
        }
        RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: Theme.gap

            Label {
                Layout.maximumWidth: 220
                text: root.player?.trackTitle ?? ""
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Theme.red
                font.pixelSize: Theme.smallSize
            }
            Label {
                // Live streams report a length of thousands of years.
                readonly property bool live: !root.player?.lengthSupported || root.player.length > 86400

                text: root.time(root.player?.position ?? 0) + (live ? "" : "/" + root.time(root.player.length))
                font.pixelSize: Theme.smallSize
            }
        }
    }
}
