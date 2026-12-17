import QtQuick
import org.kde.ksysguard.sensors as Sensors

// Download over upload, in bits per second.
Block {
    function human(bits: real): string {
        const [unit, size] = bits >= 1e9 ? ["G", 1e9] : bits >= 1e6 ? ["M", 1e6] : ["k", 1e3];
        // Fixed width, so the blocks next to it do not move.
        return (Math.round(bits / size) + unit).padEnd(4);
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

    Column {
        Label {
            text: "\u{f0120} " + human(download.value ?? 0)
            color: Theme.green
            font.pixelSize: Theme.smallSize
        }
        Label {
            text: "\u{f011d} " + human(upload.value ?? 0)
            color: Theme.green
            font.pixelSize: Theme.smallSize
        }
    }
}
