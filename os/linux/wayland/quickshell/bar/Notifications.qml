import QtQuick
import QtQuick.Layouts
import Quickshell

// Notification popups, below the right end of the bar.
PanelWindow {
    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.gap
        right: Theme.margin
    }
    // Keeps clear of the bar without reserving space for itself.
    exclusiveZone: 0
    visible: cards.count > 0
    color: "transparent"
    implicitWidth: 400
    implicitHeight: Math.max(1, column.implicitHeight)

    ColumnLayout {
        id: column
        width: parent.width
        spacing: Theme.gap

        Repeater {
            id: cards
            model: Notifier.popups

            NotificationCard {
                Layout.fillWidth: true
            }
        }
    }
}
