import QtQuick
import QtQuick.Layouts

// Icon, text or both, highlighted under the pointer.
MouseArea {
    id: root

    property alias icon: icon.text
    property alias text: label.text

    implicitWidth: row.implicitWidth + 2 * Theme.margin
    implicitHeight: Theme.boxHeight
    hoverEnabled: true

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius - Theme.gap
        color: root.enabled && root.containsMouse ? Theme.pill : "transparent"
    }
    RowLayout {
        id: row
        x: Theme.margin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.margin

        Label {
            id: icon
            visible: text
            font.pixelSize: Theme.iconSize
        }
        Label {
            id: label
            visible: text
            textFormat: Text.PlainText
            color: root.enabled ? Theme.text : Theme.dim
            font.pixelSize: Theme.smallSize + 1
        }
    }
}
