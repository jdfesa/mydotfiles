import org.kde.ksysguard.sensors as Sensors

// A numeric ksystemstats sensor, 0 until it has a value.
Sensors.Sensor {
    readonly property real number: value ?? 0
    updateRateLimit: 2000
}
