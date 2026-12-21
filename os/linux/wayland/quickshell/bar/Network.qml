import QtQuick
import Quickshell

// Ethernet, a phone over USB, the Wi-Fi signal or no connection; yellow with a "!"
// without internet.
// Click: the connection's details and the switch between Ethernet and Wi-Fi.
// Right click: network settings.
Block {
    id: root

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Quickshell.execDetached(["systemsettings", "kcm_networkmanagement"]);
        else
            Menus.toggle(menu);
    }

    NetworkMenu {
        id: menu
        anchor.item: root
    }
    Label {
        text: menu.icon
        color: menu.color
        font.pixelSize: Theme.iconSize

        // Connected without internet: a "!" beside the icon, as on phones. It hangs
        // into the gap after the block, so the bar does not shift when it shows.
        Label {
            visible: menu.device && !menu.online
            anchors.left: parent.right
            anchors.leftMargin: -1
            anchors.baseline: parent.baseline
            text: "!"
            color: parent.color
            font.pixelSize: Theme.iconSize - 3
        }
    }
}
