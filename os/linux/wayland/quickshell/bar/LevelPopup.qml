import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Layouts
import Quickshell.Services.Pipewire

// Level slider below a block. Any change of level or mute opens it, also from
// the keyboard.
TimedPopup {
    id: root

    required property PwNode node
    readonly property string level: node?.ready && node.audio ? `${Math.round(node.audio.volume * 100)} ${node.audio.muted}` : ""
    property string previous: ""

    onLevelChanged: {
        // The first value of a device is not a change.
        if (previous && level)
            show();
        previous = level;
    }

    RowLayout {
        Layout.margins: Theme.gap
        spacing: Theme.margin

        Controls.Slider {
            id: slider

            readonly property color fill: root.node?.audio?.muted ? Theme.red : Theme.blue

            implicitWidth: 200
            stepSize: 0.05
            wheelEnabled: true
            value: root.node?.audio?.volume ?? 0
            onMoved: root.node.audio.volume = value

            background: Rectangle {
                x: slider.leftPadding
                y: (slider.height - height) / 2
                width: slider.availableWidth
                height: 6
                radius: 3
                color: Theme.frame

                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: parent.radius
                    color: slider.fill
                }
            }
            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: (slider.height - height) / 2
                implicitWidth: 16
                implicitHeight: 16
                radius: 8
                color: Theme.text
            }
        }
        Label {
            // As wide as "100%", so the popup keeps its size.
            text: `${Math.round(slider.value * 100)}%`.padStart(4)
            color: slider.fill
        }
    }
}
