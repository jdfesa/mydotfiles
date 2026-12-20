import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// Icons of background applications, without the ones that ask to be hidden.
// Click: open, or the recent files for Dropbox, whose icon has nothing to open.
// Right click: the application's own menu.
RowLayout {
    spacing: Theme.gap

    Repeater {
        model: SystemTray.items

        Block {
            id: entry

            required property SystemTrayItem modelData
            readonly property bool dropbox: modelData.id.startsWith("dropbox-client")

            visible: modelData.status !== Status.Passive
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton && dropbox)
                    Menus.toggle(recent);
                else if (mouse.button === Qt.RightButton || modelData.onlyMenu)
                    menu.open();
                else
                    modelData.activate();
            }
            onWheel: wheel => modelData.scroll(wheel.angleDelta.y, false)

            QsMenuAnchor {
                id: menu
                menu: entry.modelData.menu
                anchor.item: entry
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }
            DropboxMenu {
                id: recent
                anchor.item: entry
                item: entry.dropbox ? entry.modelData : null
            }
            IconImage {
                implicitSize: Theme.iconSize - 2
                source: entry.modelData.icon
            }
        }
    }
}
