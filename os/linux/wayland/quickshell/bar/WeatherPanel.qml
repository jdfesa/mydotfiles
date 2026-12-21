import QtQuick
import QtQuick.Layouts
import org.kde.quickcharts as Charts

// The weather now, the temperature and chance of rain through a day, and the week.
// Click on a day: its hours.
BtopPopup {
    id: root

    // The Weather block, which holds the forecast.
    required property var weather
    // Day in the chart, counted from today.
    property int day: 0

    readonly property var current: weather.current ?? ({})
    readonly property var daily: weather.forecast?.daily ?? ({ time: [] })
    readonly property var temperatures: hours("temperature_2m")
    readonly property var rain: hours("precipitation_probability")

    component Cell: Label {
        font.pixelSize: Theme.smallSize + 1
        font.bold: false
    }

    function hours(name: string): var {
        return weather.forecast?.hourly[name].slice(24 * day, 24 * (day + 1)) ?? [];
    }

    function degrees(value: real): string {
        return `${Math.round(value)}°`;
    }

    function date(index: int, format: string): string {
        // Noon, because a date alone is read as UTC and can fall on the day before.
        return Qt.formatDate(new Date(`${daily.time[index]}T12:00`), format);
    }

    title: "weather"
    onVisibleChanged: day = 0

    RowLayout {
        spacing: Theme.margin

        Label {
            text: root.weather.sky(root.current.weather_code, root.current.is_day === 1).icon
            color: Theme.yellow
            font.pixelSize: 2 * Theme.iconSize
        }
        Label {
            text: `${Math.round(root.current.temperature_2m)}°C`
            font.pixelSize: Theme.iconSize + 6
        }
        Column {
            Label {
                text: root.weather.sky(root.current.weather_code, true).name
            }
            Cell {
                text: `Feels like ${root.degrees(root.current.apparent_temperature)}`
                color: Theme.dim
            }
        }
        Item {
            Layout.fillWidth: true
        }
        Column {
            Cell {
                text: `Humidity ${root.current.relative_humidity_2m}%`
            }
            Cell {
                text: `Wind ${Math.round(root.current.wind_speed_10m)} km/h`
            }
        }
    }
    Line {}
    RowLayout {
        spacing: Theme.margin

        Label {
            text: root.date(root.day, "dddd d")
        }
        Item {
            Layout.fillWidth: true
        }
        Cell {
            text: `Max ${root.degrees(root.daily.temperature_2m_max?.[root.day])}`
        }
        Cell {
            text: `Min ${root.degrees(root.daily.temperature_2m_min?.[root.day])}`
        }
        Cell {
            text: `Rain ${root.daily.precipitation_probability_max?.[root.day]}%`
        }
    }
    Item {
        id: plot

        // Room for the labels of the first and last hours, and above the curve.
        readonly property int side: 20
        readonly property int headroom: 22
        readonly property real low: Math.min(...root.temperatures) - 2
        // One degree more, or the peak loses half of its line.
        readonly property real high: Math.max(...root.temperatures) + 1

        function xAt(hour: real): real {
            return side + chart.width * hour / 23;
        }

        implicitWidth: 480
        implicitHeight: 150

        Charts.LineChart {
            id: chart
            anchors.fill: parent
            anchors.leftMargin: plot.side
            anchors.rightMargin: plot.side
            anchors.topMargin: plot.headroom
            interpolate: true
            fillOpacity: 0.3
            lineWidth: 2
            yRange {
                from: plot.low
                to: plot.high
                automatic: false
            }
            colorSource: Charts.SingleValueSource {
                value: Theme.yellow
            }
            valueSources: Charts.ArraySource {
                array: root.temperatures
            }
        }
        // Now.
        Rectangle {
            readonly property var time: (root.current.time ?? "T0:0").split("T")[1].split(":").map(Number)

            visible: root.day === 0
            x: plot.xAt(Math.min(23, time[0] + time[1] / 60))
            y: plot.headroom
            width: 1
            height: chart.height
            color: Theme.text
        }
        Repeater {
            model: 8

            Cell {
                required property int index
                readonly property real value: root.temperatures[3 * index] ?? 0
                // The curve half an hour away, where the label ends, can be higher.
                readonly property real peak: Math.max(value, ...[-1, 1].map(step => (value + (root.temperatures[3 * index + step] ?? value)) / 2))

                x: plot.xAt(3 * index) - width / 2
                y: plot.headroom + chart.height * (plot.high - peak) / (plot.high - plot.low) - height - 3
                text: root.degrees(value)
                font.bold: true
            }
        }
    }
    Item {
        implicitWidth: plot.implicitWidth
        implicitHeight: 34

        Repeater {
            model: 8

            Column {
                required property int index

                x: plot.xAt(3 * index) - width / 2

                Cell {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: `${String(3 * index).padStart(2, "0")}:00`
                    color: Theme.dim
                }
                Cell {
                    anchors.horizontalCenter: parent.horizontalCenter
                    // The highest chance until the next label.
                    text: `\u{f058c}${Math.max(...root.rain.slice(3 * index, 3 * index + 3))}%`
                    color: Theme.blue
                }
            }
        }
    }
    Line {}
    RowLayout {
        spacing: 0

        Repeater {
            model: root.daily.time

            MouseArea {
                id: entry

                required property int index

                Layout.fillWidth: true
                implicitHeight: week.implicitHeight + 2 * Theme.gap
                onClicked: root.day = index

                Rectangle {
                    anchors.fill: parent
                    visible: entry.index === root.day
                    color: Theme.pill
                    radius: Theme.gap
                    border.color: Theme.purple
                }
                Column {
                    id: week
                    anchors.centerIn: parent

                    Cell {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.date(entry.index, "ddd")
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.weather.sky(root.daily.weather_code[entry.index], true).icon
                        color: Theme.yellow
                        font.pixelSize: Theme.iconSize + 6
                    }
                    Cell {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.degrees(root.daily.temperature_2m_max[entry.index])
                        font.bold: true
                    }
                    Cell {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.degrees(root.daily.temperature_2m_min[entry.index])
                        color: Theme.dim
                    }
                }
            }
        }
    }
}
