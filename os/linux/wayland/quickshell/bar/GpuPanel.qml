import QtQuick
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors

// The graphics card in btop style: usage over time, video memory, temperature,
// power, clocks and fan.
BtopPopup {
    id: root

    // Sensor path of the card, such as gpu/gpu1.
    required property string device

    component Cell: Label {
        font.pixelSize: Theme.smallSize + 1
        font.bold: false
    }

    title: "gpu"

    Sensors.Sensor {
        id: name
        sensorId: `${root.device}/name`
    }
    Sensor {
        id: usage
        sensorId: `${root.device}/usage`
    }
    Sensor {
        id: usedVram
        sensorId: `${root.device}/usedVram`
    }
    Sensor {
        id: totalVram
        sensorId: `${root.device}/totalVram`
    }
    Sensor {
        id: temperature
        sensorId: `${root.device}/temperature`
    }
    Sensor {
        id: power
        sensorId: `${root.device}/power`
    }
    Sensor {
        id: coreFrequency
        sensorId: `${root.device}/coreFrequency`
    }
    Sensor {
        id: memoryFrequency
        sensorId: `${root.device}/memoryFrequency`
    }
    Sensor {
        id: fan
        sensorId: `${root.device}/fan1`
    }

    Cell {
        Layout.maximumWidth: graph.implicitWidth
        // The card's own model, in parentheses after the chip name, when there is one.
        text: (name.value ?? "").replace(/^.*\((.+)\)$/, "$1")
        elide: Text.ElideRight
        font.bold: true
    }
    BrailleGraph {
        id: graph
        value: usage.number
        rows: 4
    }
    GridLayout {
        Layout.topMargin: Theme.gap
        columns: 4
        columnSpacing: Theme.gap
        rowSpacing: 2

        Cell {
            text: "GPU"
        }
        Cell {
            text: `${Math.round(usage.number)}%`.padStart(4)
        }
        UsageBar {
            value: usage.number
        }
        Item {}
        Cell {
            text: "VRAM"
        }
        Cell {
            text: `${Math.round(usedVram.number / Math.max(1, totalVram.number) * 100)}%`.padStart(4)
        }
        UsageBar {
            value: usedVram.number / Math.max(1, totalVram.number) * 100
        }
        Cell {
            text: `${usedVram.formattedValue} / ${totalVram.formattedValue}`
            color: Theme.dim
        }
    }
    GridLayout {
        columns: 4
        columnSpacing: Theme.margin
        rowSpacing: 2

        Cell {
            text: "Temp"
        }
        Cell {
            text: temperature.formattedValue
            color: Theme.level(temperature.number, 70, 85)
        }
        Cell {
            text: "Power"
        }
        Cell {
            text: power.formattedValue
        }
        Cell {
            text: "Core"
        }
        Cell {
            text: coreFrequency.formattedValue
        }
        Cell {
            text: "Memory"
        }
        Cell {
            text: memoryFrequency.formattedValue
        }
        Cell {
            text: "Fan"
        }
        Cell {
            text: fan.formattedValue
        }
    }
}
