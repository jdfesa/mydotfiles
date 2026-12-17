import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

// Plasma's power mode. Click: choose it. Super+B: next one, with its name below.
Block {
    id: root

    readonly property var modes: [
        { profile: PowerProfile.PowerSaver, name: "Power saver", icon: "\u{f032a}", color: Theme.green },
        { profile: PowerProfile.Balanced, name: "Balanced", icon: "\u{f05d1}", color: Theme.text },
        { profile: PowerProfile.Performance, name: "Performance", icon: "\u{f04c5}", color: Theme.yellow }
    ]
    readonly property var mode: modes.find(m => m.profile === PowerProfiles.profile)

    onClicked: {
        name.visible = false;
        Menus.toggle(menu);
    }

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

    TimedPopup {
        id: name
        anchor.item: root

        RowLayout {
            Layout.margins: Theme.gap
            spacing: Theme.margin

            Label {
                text: root.mode.icon
                color: root.mode.color
                font.pixelSize: Theme.iconSize
            }
            Label {
                text: root.mode.name
                color: root.mode.color
            }
        }
    }
    Connections {
        target: PowerKey

        function onPressed(): void {
            name.show();
        }
    }

    Label {
        text: root.mode.icon
        color: root.mode.color
        font.pixelSize: Theme.iconSize
    }
}
