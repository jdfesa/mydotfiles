import QtQuick
import Quickshell.Services.Pipewire

// Click: open or close the level slider. Double click: mute. Wheel: 5% per step.
// Right click: device menu.
Block {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property bool muted: sink?.audio?.muted ?? true

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) {
            level.visible = false;
            Menus.toggle(menu);
        } else if (level.visible) {
            level.visible = false;
        } else {
            Menus.close();
            level.show();
        }
    }
    onDoubleClicked: mouse => {
        if (mouse.button === Qt.LeftButton && sink?.audio)
            sink.audio.muted = !sink.audio.muted;
    }
    onWheel: wheel => scrollVolume(sink, wheel)

    AudioMenu {
        id: menu
        anchor.item: root
    }

    LevelPopup {
        id: level
        anchor.item: root
        node: root.sink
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
