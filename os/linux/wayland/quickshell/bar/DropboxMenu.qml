import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// Files Dropbox synced last. Click one: show it in its folder.
Menu {
    id: root

    property var files: []

    function when(date: var): string {
        const today = date.toDateString() === new Date().toDateString();
        return Qt.formatDateTime(date, today ? "HH:mm" : "d MMM HH:mm");
    }

    onVisibleChanged: if (visible) list.running = true

    // shortcut: sync_history.db is internal to Dropbox and may change in an
    // update; the list is then empty and the right click menu still works.
    Process {
        id: list
        command: ["python3", "-I", "-c", `
import json, pathlib, sqlite3
db = pathlib.Path.home() / ".dropbox/instance1/sync_history.db"
rows = sqlite3.connect(f"{db.as_uri()}?mode=ro", uri=True).execute("""
    SELECT local_path, direction, file_event_type, timestamp FROM sync_history
    WHERE event_type = 'file' AND local_path NOT LIKE '%/.obsidian/%'
    ORDER BY timestamp DESC LIMIT 10""")
print(json.dumps([dict(zip(("path", "direction", "event", "time"), row)) for row in rows]))
`]
        stdout: StdioCollector {
            onStreamFinished: root.files = text ? JSON.parse(text) : []
        }
    }

    MenuRow {
        text: root.files.length ? "Recent files" : "No recent files"
        enabled: false
    }
    Repeater {
        model: root.files

        MenuRow {
            required property var modelData

            readonly property string icon: modelData.event === "delete" ? "\u{f01b4}" : modelData.direction === "upload" ? "\u{f005d}" : "\u{f0045}"

            Layout.maximumWidth: 420
            text: `${icon}  ${root.when(new Date(modelData.time * 1000))}  ${modelData.path.split("/").pop()}`
            onClicked: Quickshell.execDetached(["dolphin", "--select", modelData.path])
        }
    }
}
