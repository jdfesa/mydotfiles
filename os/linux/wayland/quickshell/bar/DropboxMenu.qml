import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// Files and folders Dropbox synced last, grouped by location, and the client's
// own menu below them.
// Click a file: show it in its folder.
Menu {
    id: root

    property SystemTrayItem item: null
    // [[location, [file, ...]], ...], the location with the latest change first.
    property var folders: []
    readonly property int wide: 520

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
home = pathlib.Path.home()
db = home / ".dropbox/instance1/sync_history.db"
folders = {}
for path, kind, direction, event, time in sqlite3.connect(f"{db.as_uri()}?mode=ro", uri=True).execute("""
    SELECT local_path, event_type, direction, file_event_type, timestamp FROM sync_history
    WHERE event_type IN ('file', 'directory') AND local_path NOT LIKE '%/.obsidian/%'
    ORDER BY timestamp DESC LIMIT 10"""):
    folder, name = path.rsplit("/", 1)
    folder = (folder + "/").removeprefix(f"{home}/Dropbox/").rstrip("/") or "Dropbox"
    folders.setdefault(folder, []).append(dict(path=path, name=name, kind=kind, direction=direction, event=event, time=time))
print(json.dumps(list(folders.items())))
`]
        stdout: StdioCollector {
            onStreamFinished: root.folders = text ? JSON.parse(text) : []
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
        text: root.folders.length ? "Recent files" : "No recent files"
        enabled: false
    }
    Repeater {
        model: root.folders

        ColumnLayout {
            id: folder

            required property var modelData

            spacing: 0

            Label {
                Layout.preferredWidth: root.wide - 2 * Theme.margin
                Layout.leftMargin: Theme.margin
                Layout.topMargin: Theme.gap
                text: folder.modelData[0]
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                color: Theme.blue
                font.pixelSize: Theme.smallSize + 1
            }
            Repeater {
                model: folder.modelData[1]

                MenuRow {
                    required property var modelData

                    readonly property string change: modelData.event === "delete" ? "\u{f01b4}" : modelData.direction === "upload" ? "\u{f005d}" : "\u{f0045}"

                    Layout.maximumWidth: root.wide
                    icon: modelData.kind === "directory" ? "folder" : "text-x-generic"
                    text: modelData.name
                    elide: Text.ElideMiddle
                    detail: `${change}  ${root.when(new Date(modelData.time * 1000))}`
                    onClicked: Quickshell.execDetached(["dolphin", "--select", modelData.path])
                }
            }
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

            // The list above replaces this submenu, which has no times or locations.
            visible: modelData.text.trim() !== "Recently Changed Files"
            Layout.maximumWidth: root.wide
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
