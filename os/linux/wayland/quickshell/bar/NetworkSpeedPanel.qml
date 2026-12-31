import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import org.kde.ksysguard.process as KSysGuard

// Network traffic in btop style: the current rate, the peak shown in the graph and
// the total since startup, with both rates over time, download up and upload down.
// Below, the programs that use the connection.
BtopPopup {
    id: root

    // Programs with traffic since the panel opened, the one that moved most first, so
    // the order stays still while the rates change.
    property var programs: []

    // Takes the connections from ss. A process that only talks to this computer, such as
    // a local server, does not use the network, but the helper counts it too.
    function readPrograms(connections: string): void {
        const inside = new Set();
        const outside = new Set();
        for (const line of connections.split("\n")) {
            const owners = /\s(127\.|\[::1\]|\[::ffff:127\.)\S+\s+users:/.test(line) ? inside : outside;
            for (const pid of line.match(/pid=\d+/g) ?? [])
                owners.add(Number(pid.slice(4)));
        }
        const found = new Map(programs.map(p => [p.name, { name: p.name, moved: p.moved, down: 0, up: 0 }]));
        for (let row = 0; row < processes.rowCount(); row++) {
            const [name, pid, down, up] = [0, 1, 2, 3].map(column => processes.data(processes.index(row, column), KSysGuard.ProcessDataModel.Value));
            // A process that just started has no name yet.
            if (!name || !(down || up) || inside.has(pid) && !outside.has(pid))
                continue;
            const program = found.get(name) ?? { name, moved: 0, down: 0, up: 0 };
            program.moved += down + up;
            program.down += down;
            program.up += up;
            found.set(name, program);
        }
        programs = [...found.values()].sort((a, b) => b.moved - a.moved);
    }

    onVisibleChanged: programs = []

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

    KSysGuard.ProcessDataModel {
        id: processes
        // Without the attributes, Plasma stops the helper that captures the traffic;
        // disabling the model alone leaves it running.
        enabled: root.visible
        enabledAttributes: root.visible ? ["name", "pid", "netInbound", "netOutbound"] : []
    }
    Timer {
        interval: 1000
        running: root.visible
        repeat: true
        onTriggered: connections.running = true
    }
    Process {
        id: connections
        command: ["ss", "-Htunp"]
        stdout: StdioCollector {
            onStreamFinished: root.readPrograms(text)
        }
    }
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
    RowLayout {
        Layout.topMargin: Theme.gap
        spacing: Theme.gap

        Cell {
            Layout.fillWidth: true
            text: "Program"
            color: Theme.dim
        }
        Value {
            text: "▼"
            color: Theme.dim
        }
        Value {
            text: "▲"
            color: Theme.dim
        }
    }
    Repeater {
        // Always five rows, so the panel does not resize.
        model: 5

        RowLayout {
            id: row

            required property int index
            readonly property var program: root.programs[index]

            spacing: Theme.gap

            Cell {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: row.program?.name ?? (row.index ? "" : "No traffic yet")
            }
            // The helper reports bytes per second.
            Value {
                text: row.program ? root.rate(8 * row.program.down) : ""
            }
            Value {
                text: row.program ? root.rate(8 * row.program.up) : ""
            }
        }
    }
}
