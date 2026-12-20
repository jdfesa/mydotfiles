import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// Files Dropbox synced last, and the client's own menu below them.
// Click a file: show it in its folder.
Menu {
    id: root

    property SystemTrayItem item: null
    property var files: []

    component Line: Rectangle {
        Layout.fillWidth: true
        Layout.margins: Theme.gap
        implicitHeight: 1
        color: Theme.frame
    }

    function when(date: var): string {
        const today = date.toDateString() === new Date().toDateString();
        return Qt.formatDateTime(date, today ? "HH:mm" : "d MMM HH:mm");
    }

    onVisibleChanged: if (visible) list.running = true

    // shortcut: sync_history.db is internal to Dropbox and may change in an
    // update; the list is then empty and the client's menu still works.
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

    RowLayout {
        Layout.margins: Theme.gap
        Layout.leftMargin: Theme.margin
        spacing: Theme.margin

        IconImage {
            implicitSize: Theme.iconSize - 2
            source: root.item?.icon ?? ""
        }
        Label {
            text: "Dropbox"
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

    QsMenuOpener {
        id: client
        menu: root.item?.menu ?? null
    }
    Line {}
    Repeater {
        model: client.children

        ColumnLayout {
            id: option

            required property QsMenuEntry modelData

            Layout.maximumWidth: 420
            spacing: 0

            Line {
                visible: option.modelData.isSeparator
            }
            MenuRow {
                visible: !option.modelData.isSeparator
                enabled: option.modelData.enabled
                text: option.modelData.text + (option.modelData.hasChildren ? "  \u{f0142}" : "")
                onClicked: {
                    if (!option.modelData.hasChildren)
                        return option.modelData.triggered();
                    // This menu is closed by now, so the submenu hangs from the icon.
                    const icon = root.anchor.item;
                    const at = icon.mapToItem(null, 0, icon.height);
                    option.modelData.display(icon.QsWindow.window, at.x, at.y);
                }
            }
        }
    }
}
