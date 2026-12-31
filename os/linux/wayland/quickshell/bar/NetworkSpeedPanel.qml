import QtQuick
import QtQuick.Layouts

// Network traffic in btop style: the current rate, the peak shown in the graph and
// the total since startup, with both rates over time, download up and upload down.
BtopPopup {
    id: root

    // Bits per second in decimal units, as connections are sold. Sensor.formattedValue
    // divides by 1024 and would not match the bar.
    function scaled(bits: real): var {
        return bits >= 1e9 ? [bits / 1e9, "G"] : bits >= 1e6 ? [bits / 1e6, "M"] : [bits / 1e3, "k"];
    }
    function rate(bits: real): string {
        const [value, unit] = scaled(bits);
        return `${value.toFixed(1)} ${unit}b/s`;
    }

    component Cell: Label {
        font.pixelSize: Theme.smallSize + 1
        font.bold: false
    }
    component Value: Cell {
        // Fixed width, so the panel does not resize as the numbers change.
        Layout.preferredWidth: 80
        horizontalAlignment: Text.AlignRight
    }

    title: "net"

    Sensor {
        id: download
        sensorId: "network/all/downloadBits"
    }
    Sensor {
        id: upload
        sensorId: "network/all/uploadBits"
    }
    Sensor {
        id: totalDownload
        sensorId: "network/all/totalDownload"
    }
    Sensor {
        id: totalUpload
        sensorId: "network/all/totalUpload"
    }

    GridLayout {
        columns: 4
        columnSpacing: Theme.gap
        rowSpacing: 2

        Item {}
        Value {
            text: "Now"
            color: Theme.dim
        }
        Value {
            text: "Peak"
            color: Theme.dim
        }
        Value {
            text: "Total"
            color: Theme.dim
        }
        Cell {
            text: "▼ Download"
        }
        Value {
            text: root.rate(download.number)
        }
        Value {
            text: root.rate(Math.max(0, ...downloadGraph.samples))
        }
        Value {
            text: totalDownload.formattedValue
        }
        Cell {
            text: "▲ Upload"
        }
        Value {
            text: root.rate(upload.number)
        }
        Value {
            text: root.rate(Math.max(0, ...uploadGraph.samples))
        }
        Value {
            text: totalUpload.formattedValue
        }
    }
    BrailleGraph {
        id: downloadGraph
        Layout.topMargin: Theme.gap
        value: download.number
        maximum: 0
        columns: 45
    }
    BrailleGraph {
        id: uploadGraph
        value: upload.number
        maximum: 0
        columns: 45
        inverted: true
    }
}
