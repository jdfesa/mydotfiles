import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Picks the default output and input; WirePlumber remembers the choice.
Menu {
    id: root

    readonly property var devices: Pipewire.nodes.values.filter(n => n.audio && !n.isStream)

    MenuRow {
        text: "Output"
        enabled: false
    }
    Repeater {
        model: root.devices.filter(n => n.isSink)

        MenuRow {
            required property PwNode modelData

            text: Theme.outputNames[modelData.nickname] ?? modelData.description
            checked: modelData === Pipewire.defaultAudioSink
            onClicked: Pipewire.preferredDefaultAudioSink = modelData
        }
    }
    MenuRow {
        text: "Input"
        enabled: false
    }
    Repeater {
        model: root.devices.filter(n => !n.isSink)

        MenuRow {
            required property PwNode modelData

            text: modelData.description
            checked: modelData === Pipewire.defaultAudioSource
            onClicked: Pipewire.preferredDefaultAudioSource = modelData
        }
    }
    MenuRow {
        text: "Audio settings…"
        onClicked: Quickshell.execDetached(["systemsettings", "kcm_pulseaudio"])
    }
}
