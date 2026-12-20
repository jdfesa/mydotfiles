import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

// Clickable menu entry, with an optional icon from the icon theme and a detail at
// its right end; disabled entries act as section titles.
MouseArea {
    id: root

    property alias text: label.text
    property alias elide: label.elide
    property alias detail: detail.text
    property string icon
    readonly property real iconWidth: icon ? Theme.iconSize : 0
    readonly property real detailWidth: detail.text ? detail.implicitWidth + Theme.margin : 0
    property bool checked: false

    Layout.fillWidth: true
    implicitWidth: iconWidth + label.implicitWidth + detailWidth + 2 * Theme.margin
    implicitHeight: Theme.boxHeight
    hoverEnabled: true
    onClicked: Menus.close()

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius - Theme.gap
        color: root.enabled && root.containsMouse ? Theme.pill : "transparent"
    }
    IconImage {
        x: Theme.margin
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: Theme.textSize + 2
        source: root.icon ? Quickshell.iconPath(root.icon) : ""
    }
    Label {
        id: label
        x: Theme.margin + root.iconWidth
        width: parent.width - root.iconWidth - root.detailWidth - 2 * Theme.margin
        elide: Text.ElideRight
        textFormat: Text.PlainText
        anchors.verticalCenter: parent.verticalCenter
        color: !root.enabled ? Theme.dim : root.checked ? Theme.green : Theme.text
        font.pixelSize: Theme.smallSize + 1
    }
    Label {
        id: detail
        anchors.right: parent.right
        anchors.rightMargin: Theme.margin
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.dim
        font.pixelSize: Theme.smallSize + 1
    }
}
