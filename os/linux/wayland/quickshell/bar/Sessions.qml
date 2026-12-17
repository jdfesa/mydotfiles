import QtQuick
import Quickshell.Io

// Claude Code, Codex and OpenCode sessions open in a terminal.
Block {
    id: root

    property int count: 0

    visible: count > 0

    Process {
        id: list
        command: ["ps", "-C", "claude,codex,opencode", "-o", "tty="]
        stdout: StdioCollector {
            // Background processes have no terminal and print "?".
            onStreamFinished: root.count = text.split("\n").filter(tty => tty.trim() && tty.trim() !== "?").length
        }
    }
    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: list.running = true
    }

    Column {
        spacing: -8

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "\u{f06a9}"
            color: Theme.blue
            font.pixelSize: Theme.iconSize
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.count
            font.pixelSize: Theme.smallSize
        }
    }
}
