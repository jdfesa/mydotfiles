import QtQuick
import QtQuick.Layouts
import Quickshell

// One line of the recent files tree. Click: show it in Dolphin. A name that does
// not fit is shown whole below the line while the pointer is on it.
MouseArea {
    id: root

    // name, path, folder, guides and, for a synced file or folder, event,
    // direction and time. full: the name before it was shortened.
    required property var modelData

    readonly property int indent: 20
    readonly property var change: !modelData.time ? null
        : modelData.event === "delete" ? { icon: "\u{f0a7a}", color: Theme.red }
        : modelData.direction === "upload" ? { icon: "\u{f005d}", color: Theme.green }
        : { icon: "\u{f0045}", color: Theme.purple }

    function when(date: var): string {
        const today = date.toDateString() === new Date().toDateString();
        return Qt.formatDateTime(date, today ? "HH:mm" : "d MMM HH:mm");
    }

    Layout.fillWidth: true
    implicitHeight: 24
    hoverEnabled: true
    z: containsMouse ? 1 : 0
    onClicked: {
        Menus.close();
        Quickshell.execDetached(change ? ["dolphin", "--select", modelData.path] : ["dolphin", modelData.path]);
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius - Theme.gap
        color: root.containsMouse ? Theme.pill : "transparent"
    }
    // "line" passes by, "branch" also leads to this row and "end" stops here.
    Repeater {
        model: root.modelData.guides

        Item {
            id: guide

            required property string modelData
            required property int index

            x: Theme.margin + index * root.indent
            height: root.height

            Rectangle {
                visible: guide.modelData
                x: Theme.gap
                width: 1
                height: guide.modelData === "end" ? root.height / 2 : root.height
                color: Theme.dim
            }
            Rectangle {
                visible: guide.modelData === "branch" || guide.modelData === "end"
                x: Theme.gap
                y: root.height / 2
                width: root.indent / 2
                height: 1
                color: Theme.dim
            }
        }
    }
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.margin + root.modelData.guides.length * root.indent
        anchors.rightMargin: Theme.margin
        spacing: Theme.gap

        Label {
            visible: root.modelData.guides.length
            text: root.modelData.folder ? "\u{f0256}" : "\u{f0224}"
            color: root.modelData.folder ? Theme.blue : Theme.text
            font.pixelSize: Theme.iconSize - 2
        }
        Label {
            id: name
            Layout.fillWidth: true
            text: root.modelData.name + (root.modelData.folder ? "/" : "")
            textFormat: Text.PlainText
            elide: Text.ElideMiddle
            color: root.modelData.folder ? Theme.blue : Theme.text
            font.pixelSize: Theme.smallSize + 1
        }
        Label {
            visible: root.change
            text: root.change?.icon ?? ""
            color: root.change?.color ?? Theme.text
            font.pixelSize: Theme.iconSize - 4
        }
        Label {
            visible: root.change
            Layout.preferredWidth: 96
            horizontalAlignment: Text.AlignRight
            text: root.change ? root.when(new Date(root.modelData.time * 1000)) : ""
            color: Theme.dim
            font.pixelSize: Theme.smallSize + 1
        }
    }
    Rectangle {
        visible: root.containsMouse && (name.truncated || (root.modelData.full ?? root.modelData.name) !== root.modelData.name)
        anchors.top: parent.bottom
        width: parent.width
        height: whole.height + 2 * Theme.gap
        radius: Theme.radius - Theme.gap
        color: Qt.alpha(Theme.popup, 1)
        border.color: Theme.frame

        Label {
            id: whole
            x: Theme.margin
            y: Theme.gap
            width: parent.width - 2 * Theme.margin
            text: root.modelData.full ?? root.modelData.name
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font.pixelSize: Theme.smallSize + 1
        }
    }
}
