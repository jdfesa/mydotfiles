import QtQuick
import QtQuick.Layouts
import Quickshell.Io

// Disk used, GPU, RAM with swap, and CPU with its system share. Click on any of
// them: its btop style panel.
RowLayout {
    id: root

    // Sensor paths; the disk is found at startup.
    property string disk
    readonly property string gpu: "gpu/gpu1"

    spacing: Theme.gap

    // Only the system disk: disk/all adds every volume ksystemstats has seen and keeps
    // the used space of one that was unmounted, so it can go far above 100.
    Process {
        running: true
        command: ["findmnt", "-no", "UUID", "/"]
        stdout: StdioCollector {
            onStreamFinished: root.disk = `disk/${text.trim()}`
        }
    }
    Sensor {
        id: diskUsage
        sensorId: `${root.disk}/usedPercent`
    }
    Sensor {
        id: gpuUsage
        sensorId: `${root.gpu}/usage`
    }
    Sensor {
        id: gpuTemperature
        sensorId: `${root.gpu}/temperature`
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
        id: diskMeter
        title: "D"
        value: diskUsage.number
        onClicked: Menus.toggle(diskPanel)
    }
    Meter {
        id: gpuMeter
        title: `G ${Math.round(gpuTemperature.number)}°`
        titleColor: Theme.level(gpuTemperature.number, 70, 85)
        value: gpuUsage.number
        onClicked: Menus.toggle(gpuPanel)
    }
    Meter {
        id: memoryMeter
        title: `R ${Math.round(swap.number / 2 ** 30)}G`
        value: ram.number
        secondary: swapPercent.number
        onClicked: Menus.toggle(memoryPanel)
    }
    Meter {
        id: cpuMeter
        title: `C ${Math.round(cpuTemperature.number)}°`
        titleColor: Theme.level(cpuTemperature.number, 70, 85)
        value: cpu.number
        secondary: cpuSystem.number
        onClicked: Menus.toggle(cpuPanel)
    }

    DiskPanel {
        id: diskPanel
        anchor.item: diskMeter
        device: root.disk
    }
    GpuPanel {
        id: gpuPanel
        anchor.item: gpuMeter
        device: root.gpu
    }
    MemoryPanel {
        id: memoryPanel
        anchor.item: memoryMeter
    }
    CpuPanel {
        id: cpuPanel
        anchor.item: cpuMeter
    }
}
