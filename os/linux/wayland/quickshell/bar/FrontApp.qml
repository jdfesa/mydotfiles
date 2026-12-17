import QtQuick
import org.kde.kirigami.primitives as Primitives
import org.kde.taskmanager as TaskManager

// Icon of the active window, empty on the desktop. KWin only shares the window
// list with programs allowed by os/linux/kde/quickshell-bar.desktop.
Block {
    TaskManager.TasksModel {
        id: tasks
        groupMode: TaskManager.TasksModel.GroupDisabled
    }

    Item {
        implicitWidth: Theme.boxHeight
        implicitHeight: Theme.boxHeight

        Repeater {
            model: tasks

            Primitives.Icon {
                required property var model

                anchors.fill: parent
                visible: model.IsActive
                source: model.decoration
            }
        }
    }
}
