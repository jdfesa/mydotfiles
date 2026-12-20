import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray

// Dropbox's state, what it synced last as a tree, and the options of the client's
// own menu. An option is recognized by its text; any other one goes under "…".
// Pausing offers the same durations as the Dropbox app on macOS and Windows.
Menu {
    id: root

    property SystemTrayItem item: null
    // [[root, [[folder, [file, ...]], ...]], ...], the latest change first.
    property var trees: []
    // The list below the buttons: "more", "pause" or a submenu of the client.
    property var shown: null
    readonly property bool paused: Dropbox.kind === "paused"
    readonly property var durations: [
        { text: "For 30 minutes", minutes: 30, enabled: true },
        { text: "For 1 hour", minutes: 60, enabled: true },
        { text: "Until tomorrow", minutes: -1, enabled: true },
        { text: "Until I resume", minutes: 0, enabled: true }
    ]

    readonly property var entries: client.children.values.filter(e => !e.isSeparator)
    readonly property var folder: find(/^Open Dropbox Folder/)
    readonly property var website: find(/^Launch Dropbox Website/)
    readonly property var email: find(/@/)
    readonly property var account: before(email)
    readonly property var usage: find(/^[\d.]+% of .* used/)
    readonly property var sync: find(/^(Pause|Resume) Syncing/)
    // The client's status line, left out: Dropbox.status is always current.
    readonly property var status: before(sync)?.enabled ? null : before(sync)
    readonly property var snooze: find(/^Snooze/)
    readonly property var preferences: find(/^Preferences/)
    // The tree replaces the client's own list, which has no times or locations.
    readonly property var recent: find(/^Recently Changed Files/)
    readonly property var rest: entries.filter(e => ![folder, website, email, account, usage, sync, status, snooze, preferences, recent].includes(e))
    readonly property var options: shown === "more" ? rest : shown === "pause" ? durations : shown ? nested.children.values.filter(e => !e.isSeparator) : []

    component Line: Rectangle {
        Layout.fillWidth: true
        Layout.margins: Theme.gap
        implicitHeight: 1
        color: Theme.frame
    }

    function find(pattern: var): var {
        return entries.find(e => pattern.test(e.text.trim())) ?? null;
    }

    function before(entry: var): var {
        return entries[entries.indexOf(entry) - 1] ?? null;
    }

    function toggle(list: var): void {
        shown = shown === list ? null : list;
    }

    function pick(entry: var): void {
        if (entry.hasChildren) {
            toggle(entry);
            return;
        }
        Menus.close();
        if (entry.minutes !== undefined)
            Dropbox.pause(entry.minutes);
        else
            entry.triggered();
    }

    // Keeps the first folder and as many of the last ones as fit.
    function shorten(path: string): string {
        const parts = path.split("/");
        let text = path;
        for (let i = 2; text.length > 60 && i < parts.length; i++)
            text = [parts[0], "…", ...parts.slice(i)].join("/");
        return text;
    }

    function rows(trees: var): var {
        const rows = [];
        const add = (files, guides) => files.forEach((file, i) => rows.push(Object.assign({
            folder: file.kind === "directory",
            guides: [...guides, i === files.length - 1 ? "end" : "branch"]
        }, file)));
        for (const [top, folders] of trees) {
            const loose = folders.find(([folder]) => !folder)?.[1] ?? [];
            const named = folders.filter(([folder]) => folder);
            rows.push({ name: top.split("/").pop(), full: top.split("/").pop(), path: top, folder: true, guides: [] });
            named.forEach(([folder, files], i) => {
                const last = i === named.length - 1 && !loose.length;
                rows.push({ name: shorten(folder), full: folder, path: `${top}/${folder}`, folder: true, guides: [last ? "end" : "branch"] });
                add(files, [last ? "" : "line"]);
            });
            add(loose, []);
        }
        return rows;
    }

    onVisibleChanged: {
        shown = null;
        list.running = visible;
    }

    // shortcut: sync_history.db is internal to Dropbox and may change in an
    // update; the tree is then empty and the client's options still work.
    Process {
        id: list
        command: ["python3", "-I", "-c", `
import json, pathlib, sqlite3
home = pathlib.Path.home()
db = home / ".dropbox/instance1/sync_history.db"
trees = {}
for path, kind, direction, event, time in sqlite3.connect(f"{db.as_uri()}?mode=ro", uri=True).execute("""
    SELECT local_path, event_type, direction, file_event_type, timestamp FROM sync_history
    WHERE event_type IN ('file', 'directory') AND local_path NOT LIKE '%/.obsidian/%'
    ORDER BY timestamp DESC LIMIT 10"""):
    folder, name = path.rsplit("/", 1)
    top = f"{home}/Dropbox"
    if not f"{folder}/".startswith(f"{top}/"):
        top = folder
    trees.setdefault(top, {}).setdefault(folder[len(top) + 1:], []).append(
        dict(path=path, name=name, kind=kind, direction=direction, event=event, time=time))
print(json.dumps([[top, list(folders.items())] for top, folders in trees.items()]))
`]
        stdout: StdioCollector {
            onStreamFinished: root.trees = text ? JSON.parse(text) : []
        }
    }
    // Opening the menu again on every visit makes the client rebuild it; until
    // then it keeps the options of the state it had when last opened.
    QsMenuOpener {
        id: client
        menu: root.visible ? root.item?.menu ?? null : null
    }
    QsMenuOpener {
        id: nested
        menu: root.shown?.hasChildren ? root.shown : null
    }

    RowLayout {
        Layout.preferredWidth: 520
        Layout.leftMargin: Theme.margin
        spacing: Theme.margin

        Label {
            text: "\u{f01e3}"
            font.pixelSize: Theme.iconSize + 4
        }
        Label {
            text: "Dropbox"
            font.pixelSize: Theme.textSize + 2
        }
        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            visible: Dropbox.icon
            text: Dropbox.icon
            color: Dropbox.color
            font.pixelSize: Theme.iconSize
        }
        Label {
            Layout.maximumWidth: 280
            visible: Dropbox.status
            text: Dropbox.status + (Dropbox.remaining ? ` · ${Dropbox.remaining} left` : "")
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: Theme.smallSize + 1
        }
        IconButton {
            visible: root.preferences
            icon: "\u{f08bb}"
            onClicked: root.pick(root.preferences)
        }
    }
    Line {}
    Label {
        Layout.leftMargin: Theme.margin
        Layout.bottomMargin: Theme.gap
        text: root.trees.length ? "Recent files" : "No recent files"
    }
    Repeater {
        model: root.rows(root.trees)

        DropboxRow {}
    }
    Line {
        visible: root.folder || root.website
    }
    RowLayout {
        uniformCellSizes: true
        spacing: 0

        IconButton {
            Layout.fillWidth: true
            visible: root.folder
            icon: "\u{f0256}"
            text: "Open folder"
            onClicked: root.pick(root.folder)
        }
        IconButton {
            Layout.fillWidth: true
            visible: root.website
            icon: "\u{f03cc}"
            text: "Open website"
            onClicked: root.pick(root.website)
        }
    }
    Line {
        visible: root.email || root.usage
    }
    RowLayout {
        Layout.leftMargin: Theme.margin
        Layout.rightMargin: Theme.margin
        visible: root.email || root.usage

        ColumnLayout {
            spacing: 2

            Label {
                text: root.account?.text.trim() ?? ""
                textFormat: Text.PlainText
            }
            Label {
                text: root.email?.text.trim() ?? ""
                textFormat: Text.PlainText
                color: Theme.dim
                font.pixelSize: Theme.smallSize + 1
            }
        }
        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignRight
            text: root.usage?.text.trim() ?? ""
            textFormat: Text.PlainText
            font.pixelSize: Theme.smallSize + 1
        }
    }
    Rectangle {
        Layout.fillWidth: true
        Layout.margins: Theme.margin
        Layout.topMargin: Theme.gap
        Layout.bottomMargin: Theme.gap
        visible: root.usage
        implicitHeight: 8
        radius: 4
        color: Theme.pill

        Rectangle {
            width: parent.width * Math.min(1, parseFloat(root.usage?.text.trim() ?? "0") / 100)
            height: parent.height
            radius: parent.radius
            color: Theme.purple
        }
    }
    Line {}
    RowLayout {
        spacing: 0

        IconButton {
            Layout.fillWidth: true
            visible: root.sync
            icon: root.paused ? "\u{f040a}" : "\u{f03e4}"
            text: root.paused ? "Resume syncing" : "Pause syncing…"
            onClicked: {
                if (root.paused) {
                    Menus.close();
                    Dropbox.resume();
                } else {
                    root.toggle("pause");
                }
            }
        }
        IconButton {
            Layout.fillWidth: true
            visible: root.snooze
            icon: "\u{f009c}"
            text: "Snooze notifications"
            onClicked: root.pick(root.snooze)
        }
        IconButton {
            visible: root.rest.length
            icon: "\u{f01d8}"
            onClicked: root.toggle("more")
        }
    }
    Repeater {
        model: root.options

        IconButton {
            required property var modelData

            Layout.fillWidth: true
            enabled: modelData.enabled
            text: modelData.text.trim()
            onClicked: root.pick(modelData)
        }
    }
}
