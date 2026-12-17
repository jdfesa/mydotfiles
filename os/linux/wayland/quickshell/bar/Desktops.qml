import QtQuick
import Quickshell
import org.kde.taskmanager as TaskManager

// Virtual desktops with windows, and the current one. Click: go there.
Block {
    id: root

    // A window kept on all desktops has an empty list.
    readonly property var occupied: {
        const ids = [];
        for (let i = 0; i < windows.count; i++)
            ids.push(...windows.objectAt(i)?.model.VirtualDesktops ?? []);
        return ids;
    }

    TaskManager.VirtualDesktopInfo {
        id: desktops
    }
    Instantiator {
        id: windows
        model: TaskManager.TasksModel {
            groupMode: TaskManager.TasksModel.GroupDisabled
        }

        QtObject {
            required property var model
        }
    }

    Repeater {
        model: desktops.desktopIds

        MouseArea {
            id: desktop

            required property string modelData
            required property int index
            readonly property bool current: modelData === desktops.currentDesktop

            visible: current || root.occupied.includes(modelData)
            implicitWidth: Theme.iconSize
            implicitHeight: Theme.boxHeight
            onClicked: Quickshell.execDetached(["busctl", "--user", "set-property", "org.kde.KWin", "/VirtualDesktopManager", "org.kde.KWin.VirtualDesktopManager", "current", "s", modelData])

            Rectangle {
                anchors.fill: parent
                radius: Theme.radius - Theme.gap
                color: desktop.current ? Theme.purple : Theme.pill
            }
            Label {
                anchors.centerIn: parent
                text: desktop.index + 1
                color: desktop.current ? Theme.bar : Theme.text
            }
        }
    }
}
