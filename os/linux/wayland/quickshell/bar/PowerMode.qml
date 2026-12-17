import QtQuick
import Quickshell.Services.UPower

// Plasma's power mode. Click: choose it. Super+B, from Plasma, cycles the modes.
Block {
    id: root

    readonly property var modes: [
        { profile: PowerProfile.PowerSaver, name: "Power saver", icon: "\u{f032a}", color: Theme.green },
        { profile: PowerProfile.Balanced, name: "Balanced", icon: "\u{f05d1}", color: Theme.text },
        { profile: PowerProfile.Performance, name: "Performance", icon: "\u{f04c5}", color: Theme.yellow }
    ]
    readonly property var mode: modes.find(m => m.profile === PowerProfiles.profile)

    onClicked: Menus.toggle(menu)

    Menu {
        id: menu
        anchor.item: root

        MenuRow {
            text: "Power mode"
            enabled: false
        }
        Repeater {
            model: root.modes

            MenuRow {
                required property var modelData

                visible: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                text: `${modelData.icon}  ${modelData.name}`
                checked: modelData.profile === PowerProfiles.profile
                onClicked: PowerProfiles.profile = modelData.profile
            }
        }
    }

    Label {
        text: root.mode.icon
        color: root.mode.color
        font.pixelSize: Theme.iconSize
    }
}
