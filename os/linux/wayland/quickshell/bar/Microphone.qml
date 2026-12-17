import QtQuick
import Quickshell.Services.Pipewire

// Input device and level over the output device.
// Click: mute the microphone. Wheel: 5% per step. Right click: device menu.
Block {
    id: root

    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool muted: source?.audio?.muted ?? true

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) {
            level.visible = false;
            Menus.toggle(menu);
        } else if (source?.audio)
            source.audio.muted = !source.audio.muted;
    }
    onWheel: wheel => scrollVolume(source, wheel)

    AudioMenu {
        id: menu
        anchor.item: root
    }

    LevelPopup {
        id: level
        anchor.item: root
        node: root.source
    }

    // PipeWire only reports volume and mute for tracked nodes.
    PwObjectTracker {
        objects: [root.source, root.sink]
    }

    Label {
        text: root.muted ? "\uf131" : "\uf130"
        color: root.muted ? Theme.red : Theme.blue
        font.pixelSize: Theme.iconSize
    }

    Column {
        Label {
            text: root.source ? `${root.source.nickname || root.source.description}-${Math.round((root.source.audio?.volume ?? 0) * 100)}` : "No input"
            color: root.muted ? Theme.red : Theme.blue
            font.pixelSize: Theme.smallSize
        }
        Label {
            text: root.sink ? Theme.outputNames[root.sink.nickname] || root.sink.nickname || root.sink.description : "No output"
            font.pixelSize: Theme.smallSize
        }
    }
}
