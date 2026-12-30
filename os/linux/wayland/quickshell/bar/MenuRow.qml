import QtQuick
import QtQuick.Layouts

// Clickable menu entry; disabled entries act as section titles.
MouseArea {
    id: root

    property alias text: label.text
    // Shown on the right, such as a version.
    property alias value: value.text
    property bool checked: false

    Layout.fillWidth: true
    implicitWidth: label.implicitWidth + value.space + 2 * Theme.margin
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
        width: parent.width - value.space - 2 * Theme.margin
        elide: Text.ElideRight
        anchors.verticalCenter: parent.verticalCenter
        color: !root.enabled ? Theme.dim : root.checked ? Theme.green : Theme.text
        font.pixelSize: Theme.smallSize + 1
    }
    Label {
        id: value

        readonly property real space: text ? implicitWidth + Theme.margin : 0

        anchors.right: parent.right
        anchors.rightMargin: Theme.margin
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.dim
        font.pixelSize: Theme.smallSize + 1
    }
}
