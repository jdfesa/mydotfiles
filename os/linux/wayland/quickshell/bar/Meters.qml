import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import org.kde.ksysguard.sensors as Sensors

// Disk used, GPU, RAM with swap, and CPU with its system share.
RowLayout {
    spacing: Theme.gap

    component Sensor: Sensors.Sensor {
        readonly property real number: value ?? 0
        updateRateLimit: 2000
    }

    // Only the system disk: disk/all adds every volume ksystemstats has seen and keeps
    // the used space of one that was unmounted, so it can go far above 100.
    Process {
        running: true
        command: ["findmnt", "-no", "UUID", "/"]
        stdout: StdioCollector {
            onStreamFinished: disk.sensorId = `disk/${text.trim()}/usedPercent`
        }
    }
    Sensor {
        id: disk
    }
    Sensor {
        id: gpu
        sensorId: "gpu/gpu1/usage"
    }
    Sensor {
        id: gpuTemperature
        sensorId: "gpu/gpu1/temperature"
    }
    Sensor {
        id: ram
        sensorId: "memory/physical/usedPercent"
    }
    Sensor {
        id: swap
        sensorId: "memory/swap/used"
    }
    Sensor {
        id: swapPercent
        sensorId: "memory/swap/usedPercent"
    }
    Sensor {
        id: cpu
        sensorId: "cpu/all/usage"
    }
    Sensor {
        id: cpuSystem
        sensorId: "cpu/all/system"
    }
    Sensor {
        id: cpuTemperature
        sensorId: "cpu/all/averageTemperature"
    }

    Meter {
        title: "D"
        unit: ""
        value: disk.number
    }
    Meter {
        title: `G ${Math.round(gpuTemperature.number)}°`
        titleColor: Theme.level(gpuTemperature.number, 70, 85)
        value: gpu.number
    }
    Meter {
        title: `R ${Math.round(swap.number / 2 ** 30)}G`
        value: ram.number
        secondary: swapPercent.number
    }
    Meter {
        title: `C ${Math.round(cpuTemperature.number)}°`
        titleColor: Theme.level(cpuTemperature.number, 70, 85)
        value: cpu.number
        secondary: cpuSystem.number
    }
}
