import QtQuick
import Quickshell.Services.Pipewire

// Click: mute the output. Wheel: 5% per step. Right click: device menu.
Block {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? true

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Menus.toggle(menu);
        else if (sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }
    onWheel: wheel => scrollVolume(sink, wheel)

    AudioMenu {
        id: menu
        anchor.item: root
    }

    PwObjectTracker {
        objects: [root.sink]
    }

    Label {
        text: root.muted ? "\u{f075f}" : "\uf028"
        color: root.muted ? Theme.red : Theme.text
        font.pixelSize: Theme.iconSize
    }
    Label {
        text: Math.round((root.sink?.audio?.volume ?? 0) * 100)
        color: root.muted ? Theme.red : Theme.text
    }
}
