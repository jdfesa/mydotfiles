import QtQuick
import QtQuick.Layouts

// Memory in btop style: use over time, cache, available memory and swap.
BtopPopup {
    id: root

    component Cell: Label {
        font.pixelSize: Theme.smallSize + 1
        font.bold: false
    }

    title: "mem"

    Sensor {
        id: total
        sensorId: "memory/physical/total"
    }
    Sensor {
        id: used
        sensorId: "memory/physical/used"
    }
    Sensor {
        id: usedPercent
        sensorId: "memory/physical/usedPercent"
    }
    Sensor {
        id: cache
        sensorId: "memory/physical/cache"
    }
    Sensor {
        id: cachePercent
        sensorId: "memory/physical/cachePercent"
    }
    Sensor {
        id: free
        sensorId: "memory/physical/free"
    }
    Sensor {
        id: freePercent
        sensorId: "memory/physical/freePercent"
    }
    Sensor {
        id: swapUsed
        sensorId: "memory/swap/used"
    }
    Sensor {
        id: swapTotal
        sensorId: "memory/swap/total"
    }
    Sensor {
        id: swapPercent
        sensorId: "memory/swap/usedPercent"
    }

    RowLayout {
        Cell {
            text: "RAM"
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
    BrailleGraph {
        value: usedPercent.number
        rows: 3
    }
    GridLayout {
        Layout.topMargin: Theme.gap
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
            text: "Cache"
        }
        Cell {
            text: `${Math.round(cachePercent.number)}%`.padStart(4)
        }
        Item {}
        Cell {
            text: cache.formattedValue
            color: Theme.dim
        }
        // Plasma's free memory includes the cache, so it is what btop calls available.
        Cell {
            text: "Available"
        }
        Cell {
            text: `${Math.round(freePercent.number)}%`.padStart(4)
        }
        Item {}
        Cell {
            text: free.formattedValue
            color: Theme.dim
        }
        Cell {
            text: "Swap"
        }
        Cell {
            text: `${Math.round(swapPercent.number)}%`.padStart(4)
        }
        UsageBar {
            value: swapPercent.number
        }
        Cell {
            text: `${swapUsed.formattedValue} / ${swapTotal.formattedValue}`
            color: Theme.dim
        }
    }
}
