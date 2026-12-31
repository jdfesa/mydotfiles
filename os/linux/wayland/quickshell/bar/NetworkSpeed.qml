import QtQuick
import org.kde.ksysguard.sensors as Sensors

// Download over upload, in bits per second. Click: the traffic panel.
Block {
    id: root

    onClicked: Menus.toggle(panel)

    NetworkSpeedPanel {
        id: panel
        anchor.item: root
    }

    function human(bits: real): string {
        const [value, unit] = panel.scaled(bits);
        // Fixed width, so the blocks next to it do not move.
        return (Math.round(value) + unit).padEnd(4);
    }

    Sensors.Sensor {
        id: download
        sensorId: "network/all/downloadBits"
        updateRateLimit: 2000
    }
    Sensors.Sensor {
        id: upload
        sensorId: "network/all/uploadBits"
        updateRateLimit: 2000
    }

    component Speed: Row {
        id: row

        property string icon
        property real bits

        spacing: Theme.gap

        Label {
            height: value.height
            verticalAlignment: Text.AlignVCenter
            text: row.icon
            color: Theme.green
            font.pixelSize: Theme.smallSize + 6
        }
        Label {
            id: value
            text: human(row.bits)
            color: Theme.green
            font.pixelSize: Theme.smallSize + 1
        }
    }

    Column {
        Speed {
            icon: "\u{f0120}"
            bits: download.value ?? 0
        }
        Speed {
            icon: "\u{f011d}"
            bits: upload.value ?? 0
        }
    }
}
