import QtQuick
import Quickshell

// How many packages have an update pending, from APT and Flatpak.
// Click: the list, where a click on a package upgrades it. Right click: look for
// updates now.
Block {
    id: root

    readonly property int count: Packages.pending.length

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) {
            Menus.close();
            Packages.look();
        } else {
            Menus.toggle(menu);
        }
    }

    Menu {
        id: menu
        anchor.item: root

        MenuRow {
            enabled: false
            text: Packages.failed ? "apt list failed" : root.count ? `${root.count} ${root.count === 1 ? "update" : "updates"}` : "Everything is up to date"
            value: root.count ? "installed → new" : ""
        }
        ListView {
            id: packages
            visible: count > 0
            implicitWidth: 560
            // Half a row more, to show that the list goes on.
            implicitHeight: Math.min(contentHeight, 15.5 * Theme.boxHeight)
            clip: true
            model: Packages.pending

            delegate: MenuRow {
                required property var modelData

                width: packages.width
                text: modelData.name
                // The same version again is a rebuild, common in Flatpak runtimes.
                value: modelData.from === modelData.to ? "new build" : `${modelData.from} → ${modelData.to}`
                onClicked: Packages.upgrade(modelData.command)
            }
        }
        Line {}
        MenuRow {
            visible: root.count > 0
            text: "Upgrade all"
            checked: true
            onClicked: Packages.upgradeAll()
        }
        MenuRow {
            text: "Open Discover"
            onClicked: Quickshell.execDetached(["plasma-discover", "--mode", "update"])
        }
    }

    Label {
        text: "\u{f03d7}"
        font.pixelSize: Theme.iconSize
    }
    Label {
        text: Packages.refreshing ? "…" : Packages.failed ? "!" : root.count
        color: Packages.failed ? Theme.red : root.count ? Theme.yellow : Theme.text
    }
}
