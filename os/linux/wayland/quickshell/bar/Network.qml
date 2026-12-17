import QtQuick
import Quickshell
import Quickshell.Networking

// Click: network settings.
Block {
    id: root

    readonly property NetworkDevice device: Networking.devices.values.find(d => d.connected) ?? null

    onClicked: Quickshell.execDetached(["systemsettings", "kcm_networkmanagement"])

    Label {
        text: !root.device ? "\u{f0319}" : root.device.type === DeviceType.Wifi ? "\uf1eb" : "\u{f0200}"
        color: root.device ? Theme.text : Theme.red
        font.pixelSize: Theme.iconSize
    }
}
