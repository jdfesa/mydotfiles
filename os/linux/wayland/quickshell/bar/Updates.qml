import QtQuick
import Quickshell
import Quickshell.Io

// Pending APT updates, from the lists Discover already refreshes.
// Click: open Discover.
Block {
    id: root

    property int count: 0

    onClicked: Quickshell.execDetached(["plasma-discover", "--mode", "update"])

    Process {
        id: list
        command: ["env", "LC_ALL=C", "apt", "list", "--upgradable"]
        stdout: StdioCollector {
            onStreamFinished: root.count = text.split("\n").filter(line => line.includes("[upgradable")).length
        }
    }
    Timer {
        interval: 600000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: list.running = true
    }

    Label {
        text: "\u{f03d7}"
        font.pixelSize: Theme.iconSize
    }
    Label {
        text: root.count
        color: root.count ? Theme.yellow : Theme.text
    }
}
