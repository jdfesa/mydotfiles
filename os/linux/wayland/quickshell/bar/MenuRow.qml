import QtQuick
import QtQuick.Layouts

// Clickable menu entry; disabled entries act as section titles.
MouseArea {
    id: root

    property alias text: label.text
    property bool checked: false

    Layout.fillWidth: true
    implicitWidth: label.implicitWidth + 2 * Theme.margin
    implicitHeight: Theme.boxHeight
    hoverEnabled: true
    onClicked: Menus.close()

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius - Theme.gap
        color: root.enabled && root.containsMouse ? Theme.pill : "transparent"
    }
    Label {
        id: label
        x: Theme.margin
        width: parent.width - 2 * Theme.margin
        elide: Text.ElideRight
        textFormat: Text.PlainText
        anchors.verticalCenter: parent.verticalCenter
        color: !root.enabled ? Theme.dim : root.checked ? Theme.green : Theme.text
        font.pixelSize: Theme.smallSize + 1
    }
}
