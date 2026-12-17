import QtQuick
import QtQuick.Layouts
import Quickshell
import org.kde.kitemmodels
import org.kde.notificationmanager as NotificationManager

// Plasma's own Do Not Disturb, with the number of unread notifications.
// Click: turn it on or off. Right click: notification history.
Block {
    id: root

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Menus.toggle(menu);
        else
            Notifier.toggleInhibited();
    }

    Menu {
        id: menu
        anchor.item: root
        // Undefined means "read until now". Not on opening: hiding the count
        // moves the block, and the menu closes with it.
        onVisibleChanged: {
            if (visible)
                entries.positionViewAtBeginning();
            else
                Notifier.history.lastRead = undefined;
        }

        MenuRow {
            text: entries.count ? "Notifications" : "No notifications"
            enabled: false
        }
        ListView {
            id: entries
            visible: count > 0
            implicitWidth: 480
            implicitHeight: Math.min(contentHeight, 360)
            clip: true
            // Newest first. The ungrouped model ignores its own sort options and
            // always leaves jobs at the end.
            model: KSortFilterProxyModel {
                id: newestFirst
                sourceModel: Notifier.history
                sortRoleName: "created"
                sortOrder: Qt.DescendingOrder
            }

            delegate: MenuRow {
                required property var model
                required property int index

                width: entries.width
                text: `${Qt.formatDateTime(model.updated || model.created, "HH:mm")}  ${model.applicationName}: ${model.summary}`
                onClicked: {
                    if (model.hasDefaultAction)
                        Notifier.history.invokeDefaultAction(newestFirst.mapToSource(newestFirst.index(index, 0)), NotificationManager.Notifications.Close);
                }
            }
        }
        MenuRow {
            visible: entries.count > 0
            text: "Clear"
            checked: true
            onClicked: Notifier.history.clear(NotificationManager.Notifications.ClearExpired)
        }
        MenuRow {
            text: "Notification settings…"
            onClicked: Quickshell.execDetached(["systemsettings", "kcm_notifications"])
        }
    }

    Label {
        text: "\uf186"
        color: Notifier.inhibited ? Theme.purple : Theme.dim
        font.pixelSize: Theme.iconSize
    }
    Label {
        visible: Notifier.inhibited
        text: "DND"
        color: Theme.purple
        font.pixelSize: Theme.smallSize
    }
    Label {
        visible: text !== "0"
        text: Notifier.history.unreadNotificationsCount
        color: Theme.yellow
    }
}
