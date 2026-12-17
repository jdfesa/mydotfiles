pragma Singleton

import QtQuick
import Quickshell
import org.kde.notificationmanager as NotificationManager

// Plasma's notification model, with the settings of its notification page.
// Plasma keeps the service while one of its panels shows notifications; the bar
// takes over when none does.
Singleton {
    id: root

    // The clock also ends Do Not Disturb when a period set in Plasma is over.
    readonly property bool inhibited: settings.notificationsInhibitedUntil > clock.date
    readonly property alias settings: settings
    readonly property alias popups: popups
    readonly property alias history: history

    function toggleInhibited(): void {
        // Plasma stores "until turned off" as one year from now.
        const until = new Date();
        until.setFullYear(until.getFullYear() + 1);
        settings.notificationsInhibitedUntil = inhibited ? undefined : until;
        settings.save();
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    NotificationManager.Settings {
        id: settings
    }
    NotificationManager.Notifications {
        id: popups
        // Oldest first: ungrouped, the model keeps the order of arrival.
        limit: 6
        showExpired: false
        showDismissed: false
        showAddedDuringInhibition: false
        showJobs: settings.jobsInNotifications
        blacklistedDesktopEntries: settings.popupBlacklistedApplications
        blacklistedNotifyRcNames: settings.popupBlacklistedServices
        whitelistedDesktopEntries: root.inhibited ? settings.doNotDisturbPopupWhitelistedApplications : []
        whitelistedNotifyRcNames: root.inhibited ? settings.doNotDisturbPopupWhitelistedServices : []
        groupMode: NotificationManager.Notifications.GroupDisabled
        urgencies: (!root.inhibited || settings.criticalPopupsInDoNotDisturbMode ? NotificationManager.Notifications.CriticalUrgency : 0)
            | (!root.inhibited ? NotificationManager.Notifications.NormalUrgency : 0)
            | (!root.inhibited && settings.lowPriorityPopups ? NotificationManager.Notifications.LowUrgency : 0)
    }
    NotificationManager.Notifications {
        id: history
        showExpired: true
        showDismissed: true
        showJobs: settings.jobsInNotifications
        blacklistedDesktopEntries: settings.historyBlacklistedApplications
        blacklistedNotifyRcNames: settings.historyBlacklistedServices
        groupMode: NotificationManager.Notifications.GroupDisabled
        urgencies: NotificationManager.Notifications.CriticalUrgency | NotificationManager.Notifications.NormalUrgency
            | (settings.lowPriorityHistory ? NotificationManager.Notifications.LowUrgency : 0)
    }
}
