import QtQuick
import QtQuick.Layouts
import Quickshell.Io

// The processor in btop style: total use over time, every core with its use and
// temperature, and the load averages.
BtopPopup {
    id: root

    // ksystemstats only names the cores, so the model comes from the kernel.
    property string model

    component Cell: Label {
        font.pixelSize: Theme.smallSize + 1
        font.bold: false
    }

    title: "cpu"

    Process {
        running: true
        command: ["sh", "-c", "grep -m1 '^model name' /proc/cpuinfo | cut -d: -f2"]
        stdout: StdioCollector {
            onStreamFinished: root.model = text.replace(/\((R|TM)\)/g, "").trim()
        }
    }
    Sensor {
        id: usage
        sensorId: "cpu/all/usage"
    }
    Sensor {
        id: frequency
        sensorId: "cpu/all/averageFrequency"
    }
    Sensor {
        id: temperature
        sensorId: "cpu/all/averageTemperature"
    }
    // Logical cores: threads, as btop counts them.
    Sensor {
        id: cores
        sensorId: "cpu/all/coreCount"
    }
    Sensor {
        id: load1
        sensorId: "cpu/loadaverages/loadaverage1"
    }
    Sensor {
        id: load5
        sensorId: "cpu/loadaverages/loadaverage5"
    }
    Sensor {
        id: load15
        sensorId: "cpu/loadaverages/loadaverage15"
    }

    RowLayout {
        Cell {
            text: root.model
            font.bold: true
        }
        Item {
            Layout.fillWidth: true
        }
        Cell {
            text: frequency.formattedValue
            color: Theme.dim
        }
    }
    BrailleGraph {
        value: usage.number
        columns: 44
        rows: 4
    }
    RowLayout {
        Layout.topMargin: Theme.gap
        spacing: Theme.gap

        Cell {
            text: "Total"
        }
        Cell {
            text: `${Math.round(usage.number)}%`.padStart(4)
        }
        UsageBar {
            value: usage.number
            cells: 24
        }
        Cell {
            text: `${Math.round(temperature.number)}°`
            color: Theme.level(temperature.number, 70, 85)
        }
    }
    GridLayout {
        Layout.topMargin: Theme.gap
        // Numbered down each column, as btop lists them.
        flow: GridLayout.TopToBottom
        rows: Math.ceil(cores.number / 2)
        columnSpacing: 2 * Theme.margin
        rowSpacing: 0

        Repeater {
            model: cores.number

            RowLayout {
                id: core

                required property int index

                spacing: Theme.gap

                // Read only while the panel is open: two sensors for each core.
                Sensor {
                    id: coreUsage
                    sensorId: `cpu/cpu${core.index}/usage`
                    enabled: root.visible
                }
                Sensor {
                    id: coreTemperature
                    sensorId: `cpu/cpu${core.index}/temperature`
                    enabled: root.visible
                }
                Cell {
                    text: `C${core.index}`.padEnd(3)
                }
                UsageBar {
                    value: coreUsage.number
                    cells: 10
                }
                Cell {
                    text: `${Math.round(coreUsage.number)}%`.padStart(4)
                }
                Cell {
                    text: `${Math.round(coreTemperature.number)}°`
                    color: Theme.level(coreTemperature.number, 70, 85)
                }
            }
        }
    }
    Cell {
        Layout.topMargin: Theme.gap
        text: `Load avg  ${load1.number.toFixed(2)}  ${load5.number.toFixed(2)}  ${load15.number.toFixed(2)}`
        color: Theme.dim
    }
}
