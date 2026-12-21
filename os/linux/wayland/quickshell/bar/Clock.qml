import QtQuick
import Quickshell

// Date and time. Click: the calendar.
Block {
    id: root

    onClicked: Menus.toggle(panel)

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    CalendarPanel {
        id: panel
        anchor.item: root
        today: clock.date
    }

    Column {
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "ddd dd-MM-yy")
            font.pixelSize: Theme.smallSize
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.pixelSize: Theme.smallSize
        }
    }
}
