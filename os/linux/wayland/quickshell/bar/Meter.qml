import QtQuick
import Quickshell
import org.kde.quickcharts as Charts

// Framed usage history with its values drawn on top. Click: system monitor.
Block {
    id: root

    property string title
    property color titleColor: Theme.text
    property string unit: "%"
    property real value: 0
    property real secondary: 0

    onClicked: Quickshell.execDetached(["plasma-systemmonitor"])

    component History: Charts.HistoryProxySource {
        interval: 2000
        maximumHistory: 30
        fillMode: Charts.HistoryProxySource.FillFromEnd
    }

    Rectangle {
        implicitWidth: Math.max(title.implicitWidth, usage.implicitWidth) + 2 * Theme.gap
        implicitHeight: Theme.boxHeight
        color: "transparent"
        border.color: Theme.frame
        border.width: 1

        Charts.LineChart {
            anchors.fill: parent
            anchors.margins: 1
            direction: Charts.XYChart.ZeroAtEnd
            fillOpacity: 0.3
            lineWidth: 1
            yRange {
                from: 0
                to: 100
                automatic: false
            }
            colorSource: Charts.ArraySource {
                array: [Theme.purple, Theme.blue]
            }
            valueSources: [
                History {
                    source: Charts.SingleValueSource {
                        value: root.value
                    }
                },
                History {
                    source: Charts.SingleValueSource {
                        value: root.secondary
                    }
                }
            ]
        }
        Column {
            anchors.right: parent.right
            anchors.rightMargin: 3
            anchors.verticalCenter: parent.verticalCenter

            Label {
                id: title
                anchors.right: parent.right
                text: root.title
                color: root.titleColor
                font.pixelSize: Theme.smallSize
            }
            Label {
                id: usage
                anchors.right: parent.right
                text: Math.round(root.value) + root.unit
                color: Theme.level(root.value, 50, 85)
                font.pixelSize: Theme.smallSize
            }
        }
    }
}
