import QtQuick
import Quickshell

Block {
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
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
