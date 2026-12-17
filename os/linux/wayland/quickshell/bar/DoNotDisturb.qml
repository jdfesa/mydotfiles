import QtQuick
import Quickshell
import org.kde.notificationmanager as NotificationManager

// Plasma's own Do Not Disturb. Click: turn it on or off.
Block {
    id: root

    // The clock also turns it off when a period set in Plasma ends.
    readonly property bool active: settings.notificationsInhibitedUntil > clock.date

    onClicked: {
        // Plasma stores "until turned off" as one year from now.
        const until = new Date();
        until.setFullYear(until.getFullYear() + 1);
        settings.notificationsInhibitedUntil = active ? undefined : until;
        settings.save();
    }

    NotificationManager.Settings {
        id: settings
    }
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Label {
        text: "\uf186"
        color: root.active ? Theme.purple : Theme.dim
        font.pixelSize: Theme.iconSize
    }
    Label {
        visible: root.active
        text: "DND"
        color: Theme.purple
        font.pixelSize: Theme.smallSize
    }
}
