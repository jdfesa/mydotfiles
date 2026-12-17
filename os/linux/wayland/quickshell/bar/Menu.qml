import QtQuick
import QtQuick.Layouts
import Quickshell

// Popup below a block. Set anchor.item and open it with Menus.toggle().
PopupWindow {
    default property alias content: column.data

    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -Theme.gap
    grabFocus: true
    color: "transparent"
    implicitWidth: column.implicitWidth + 2 * Theme.gap
    implicitHeight: column.implicitHeight + 2 * Theme.gap

    Rectangle {
        anchors.fill: parent
        color: Theme.popup
        radius: Theme.radius
        border.color: Theme.purple
        border.width: 1

        ColumnLayout {
            id: column
            anchors.fill: parent
            anchors.margins: Theme.gap
            spacing: 0
        }
    }
}
