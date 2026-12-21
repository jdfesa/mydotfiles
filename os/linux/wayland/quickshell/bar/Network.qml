import QtQuick
import Quickshell

// Ethernet, a phone over USB, the Wi-Fi signal or no connection; yellow without internet.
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
    }
}
