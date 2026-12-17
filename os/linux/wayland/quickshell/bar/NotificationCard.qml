import QtQuick
import QtQuick.Layouts
import org.kde.kirigami.primitives as Primitives
import org.kde.notificationmanager as NotificationManager

// One popup. Click: its main action, or hide it. The history keeps it unless it
// is closed with the cross.
Rectangle {
    id: root

    required property var model
    required property int index

    readonly property bool critical: model.urgency === NotificationManager.Notifications.CriticalUrgency
    readonly property bool running: model.type === NotificationManager.Notifications.JobType
        && model.jobState !== NotificationManager.Notifications.JobStateStopped
    // -1 asks for the default time, 0 for none.
    readonly property int timeout: {
        if (critical || running && Notifier.settings.permanentJobPopups)
            return 0;
        return running || model.timeout < 0 ? Notifier.settings.popupTimeout : model.timeout;
    }

    function hide(): void {
        // A running job stays in the history instead of ending.
        if (running)
            model.dismissed = true;
        else
            Notifier.popups.expire(row());
    }

    function row(): var {
        return Notifier.popups.index(index, 0);
    }

    implicitHeight: content.implicitHeight + 2 * Theme.margin
    color: Theme.popup
    radius: Theme.radius
    border.color: critical ? Theme.red : Theme.purple
    border.width: 1

    // The server would otherwise expire it by itself.
    Component.onCompleted: Notifier.popups.stopTimeout(row())

    Timer {
        interval: root.timeout
        running: root.timeout > 0 && !hover.hovered
        onTriggered: root.hide()
    }
    HoverHandler {
        id: hover
    }
    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (root.model.hasDefaultAction)
                Notifier.popups.invokeDefaultAction(root.row(), root.model.resident ? NotificationManager.Notifications.None : NotificationManager.Notifications.Close);
            else
                root.hide();
        }
    }

    RowLayout {
        id: content
        anchors.fill: parent
        anchors.margins: Theme.margin
        spacing: Theme.margin

        Primitives.Icon {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 32
            implicitHeight: 32
            source: root.model.image || root.model.iconName || root.model.applicationIconName || "preferences-desktop-notification"
        }
        ColumnLayout {
            spacing: Theme.gap

            RowLayout {
                Label {
                    Layout.fillWidth: true
                    text: root.model.summary || root.model.applicationName || ""
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.pixelSize: Theme.smallSize + 2
                }
                Label {
                    visible: root.model.closable && !root.running
                    text: "\uf00d"
                    color: Theme.dim

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -Theme.gap
                        onClicked: Notifier.popups.close(root.row())
                    }
                }
            }
            Label {
                Layout.fillWidth: true
                visible: text !== ""
                // The model only lets basic tags through.
                text: root.model.body || ""
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 5
                elide: Text.ElideRight
                linkColor: Theme.blue
                font.pixelSize: Theme.smallSize + 1
                font.bold: false
                onLinkActivated: link => Qt.openUrlExternally(link)
            }
            Rectangle {
                Layout.fillWidth: true
                visible: root.running
                implicitHeight: 6
                radius: 3
                color: Theme.frame

                Rectangle {
                    width: parent.width * (root.model.percentage || 0) / 100
                    height: parent.height
                    radius: parent.radius
                    color: Theme.green
                }
            }
            Flow {
                Layout.fillWidth: true
                visible: actions.count > 0 || cancel.visible
                spacing: Theme.gap

                Repeater {
                    id: actions
                    model: root.model.actionNames || []

                    MenuRow {
                        required property string modelData
                        required property int index

                        text: root.model.actionLabels[index]
                        checked: true
                        onClicked: Notifier.popups.invokeAction(root.row(), modelData, root.model.resident ? NotificationManager.Notifications.None : NotificationManager.Notifications.Close)
                    }
                }
                MenuRow {
                    id: cancel
                    visible: root.running && !!root.model.killable
                    text: "Cancel"
                    checked: true
                    onClicked: Notifier.popups.killJob(root.row())
                }
            }
        }
    }
}
