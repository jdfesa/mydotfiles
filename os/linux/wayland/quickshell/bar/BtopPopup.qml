import QtQuick
import QtQuick.Layouts
import Quickshell

// Popup below a meter drawn like a btop box: a thin frame with the title set into
// its top line. Set anchor.item and open it with Menus.toggle().
PopupWindow {
    id: root

    property string title
    default property alias content: column.data

    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.margins.bottom: -Theme.gap
    grabFocus: true
    color: "transparent"
    implicitWidth: column.implicitWidth + 2 * Theme.margin
    implicitHeight: heading.height + column.implicitHeight + Theme.margin

    Rectangle {
        anchors.fill: parent
        color: Theme.popup
        radius: Theme.radius
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: Theme.gap
        anchors.topMargin: heading.height / 2
        color: "transparent"
        radius: Theme.gap
        border.color: Theme.purple
        border.width: 1
    }
    Rectangle {
        x: 2 * Theme.margin
        width: heading.implicitWidth
        height: heading.height
        color: Theme.popup

        Label {
            id: heading
            textFormat: Text.StyledText
            text: `<font color="${Theme.purple}">┐</font>${root.title}<font color="${Theme.purple}">┌</font>`
            font.pixelSize: Theme.smallSize + 1
        }
    }
    ColumnLayout {
        id: column
        x: Theme.margin
        y: heading.height
        spacing: 2
    }
}
