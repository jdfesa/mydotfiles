import QtQuick
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors

// The system disk in btop style: space used and free, and its read and write
// rates over time, reads up and writes down.
BtopPopup {
    id: root

    // Sensor path of the disk, such as disk/<filesystem UUID>.
    required property string device

    component Cell: Label {
        font.pixelSize: Theme.smallSize + 1
        font.bold: false
    }

    title: "disk"

    Sensors.Sensor {
        id: name
        sensorId: `${root.device}/name`
    }
    Sensor {
        id: total
        sensorId: `${root.device}/total`
    }
    Sensor {
        id: used
        sensorId: `${root.device}/used`
    }
    Sensor {
        id: usedPercent
        sensorId: `${root.device}/usedPercent`
    }
    Sensor {
        id: free
        sensorId: `${root.device}/free`
    }
    Sensor {
        id: freePercent
        sensorId: `${root.device}/freePercent`
    }
    Sensor {
        id: read
        sensorId: `${root.device}/read`
    }
    Sensor {
        id: write
        sensorId: `${root.device}/write`
    }

    RowLayout {
        Cell {
            text: `${name.value ?? ""} /`
            font.bold: true
        }
        Item {
            Layout.fillWidth: true
        }
        Cell {
            text: total.formattedValue
            color: Theme.dim
        }
    }
    GridLayout {
        columns: 4
        columnSpacing: Theme.gap
        rowSpacing: 2

        Cell {
            text: "Used"
        }
        Cell {
            text: `${Math.round(usedPercent.number)}%`.padStart(4)
        }
        UsageBar {
            value: usedPercent.number
        }
        Cell {
            text: used.formattedValue
            color: Theme.dim
        }
        Cell {
            text: "Free"
        }
        Cell {
            text: `${Math.round(freePercent.number)}%`.padStart(4)
        }
        Item {}
        Cell {
            text: free.formattedValue
            color: Theme.dim
        }
    }
    RowLayout {
        Layout.topMargin: Theme.gap
        spacing: Theme.margin

        Cell {
            text: "IO"
        }
        Cell {
            text: `▲ ${read.formattedValue}`
        }
        Cell {
            text: `▼ ${write.formattedValue}`
        }
    }
    BrailleGraph {
        value: read.number
        maximum: 0
        rows: 2
    }
    BrailleGraph {
        value: write.number
        maximum: 0
        rows: 2
        inverted: true
    }
}
