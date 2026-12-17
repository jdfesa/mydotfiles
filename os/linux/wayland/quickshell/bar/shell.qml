import QtQuick
import QtQuick.Layouts
import Quickshell

Scope {
    // One bar per screen, created again when a monitor reconnects.
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property ShellScreen modelData

            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: Theme.barHeight
            color: Theme.bar

            RowLayout {
                anchors.left: parent.left
                anchors.leftMargin: Theme.margin
                spacing: Theme.blockGap

                Logo {}
                FrontApp {}
                Microphone {}
                NetworkSpeed {}
                Countdown {}
            }

            RowLayout {
                anchors.right: parent.right
                anchors.rightMargin: Theme.margin
                spacing: Theme.blockGap

                Media {}
                Sessions {}
                Meters {}
                Rectangle {
                    implicitWidth: status.implicitWidth + 2 * Theme.margin
                    implicitHeight: Theme.boxHeight
                    radius: Theme.radius
                    color: Theme.pill

                    RowLayout {
                        id: status
                        anchors.centerIn: parent
                        spacing: Theme.margin

                        Volume {}
                        Network {}
                        DoNotDisturb {}
                        Updates {}
                    }
                }
                Weather {}
                Clock {}
            }
        }
    }
}
