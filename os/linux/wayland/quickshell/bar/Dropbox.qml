pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Dropbox's sync state, read from the client's command socket, and a pause that
// resumes by itself, as the Dropbox app offers on macOS and Windows.
Singleton {
    id: root

    // The client's own words: "Up to date", "Syncing paused", "Syncing 3 files…".
    property string status: ""
    readonly property string kind: !status ? ""
        : status.startsWith("Up to date") ? "synced"
        : /paused/i.test(status) ? "paused"
        : /isn't running|can't|error/i.test(status) ? "error"
        : "syncing"
    readonly property string icon: ({ synced: "\u{f05e0}", syncing: "\u{f04e6}", paused: "\u{f03e5}", error: "\u{f0028}" })[kind] ?? ""
    readonly property color color: ({ synced: Theme.green, syncing: Theme.blue, paused: Theme.yellow, error: Theme.red })[kind] ?? Theme.text
    // Minutes until a timed pause ends.
    property int left: 0
    readonly property string remaining: kind !== "paused" || !saved.resumeAt ? ""
        : left < 60 ? `${left}m` : `${Math.floor(left / 60)}h ${left % 60}m`
    property bool wasPaused: false

    // minutes: 0 until resumed, -1 until midnight.
    function pause(minutes: int): void {
        click("Pause Syncing");
        saved.resumeAt = minutes > 0 ? Date.now() + minutes * 60000 : minutes < 0 ? new Date().setHours(24, 0, 0, 0) : 0;
    }

    function resume(): void {
        click("Resume Syncing");
        saved.resumeAt = 0;
    }

    // The client rebuilds its tray menu, with new ids, only when asked to show
    // it, so the option is looked up again right before clicking it.
    function click(option: string): void {
        Quickshell.execDetached(["python3", "-I", "-c", `
import json, subprocess, sys, time
def bus(*args):
    out = subprocess.run(["busctl", "--user", "--json=short", "--", *args], capture_output=True, text=True, check=True).stdout
    return json.loads(out)["data"] if out.strip() else None
watcher = ("org.kde.StatusNotifierWatcher", "/StatusNotifierWatcher", "org.kde.StatusNotifierWatcher")
item = next(i for i in bus("get-property", *watcher, "RegisteredStatusNotifierItems") if "/dropbox_client_" in i)
service, path = item.split("/", 1)
menu = (service, bus("get-property", service, f"/{path}", "org.kde.StatusNotifierItem", "Menu"), "com.canonical.dbusmenu")
for _ in range(10):
    bus("call", *menu, "AboutToShow", "i", "0")
    for child in bus("call", *menu, "GetLayout", "iias", "0", "1", "1", "label")[1][2]:
        id, props, _ = child["data"]
        if props.get("label", {}).get("data") == sys.argv[1]:
            bus("call", *menu, "Event", "isvu", str(id), "clicked", "i", "0", "0")
            sys.exit()
    time.sleep(0.2)
sys.exit(f"Dropbox offers no {sys.argv[1]!r}")
`, option]);
    }

    // Resumed some other way, such as the client's own menu: drop the timer.
    onKindChanged: {
        if (wasPaused && kind !== "paused")
            saved.resumeAt = 0;
        wasPaused = kind === "paused";
    }

    // shortcut: the timer survives a reload, not a restart of the bar; Dropbox
    // then stays paused until resumed by hand. Keep it in a file if that happens.
    PersistentProperties {
        id: saved
        reloadableId: "dropbox"

        property double resumeAt: 0
    }

    Timer {
        interval: 1000
        repeat: true
        running: saved.resumeAt > 0
        triggeredOnStart: true
        onTriggered: {
            root.left = Math.ceil((saved.resumeAt - Date.now()) / 60000);
            if (root.left <= 0)
                root.resume();
        }
    }

    // The same request as dropbox.py's "status", once a second.
    Process {
        running: true
        command: ["python3", "-I", "-c", `
import os, socket, time
path = os.path.expanduser("~/.dropbox/command_socket")
last = None
while True:
    try:
        with socket.socket(socket.AF_UNIX) as s:
            s.settimeout(5)
            s.connect(path)
            s.sendall(b"get_dropbox_status\\ndone\\n")
            reply = b""
            while not reply.endswith(b"done\\n"):
                chunk = s.recv(4096)
                if not chunk:
                    break
                reply += chunk
        line = next((l for l in reply.decode(errors="replace").split("\\n") if l.startswith("status\\t")), "")
        status = " · ".join(line.split("\\t")[1:])
    except OSError:
        status = "Dropbox isn't running"
    if status != last:
        print(status, flush=True)
        last = status
    time.sleep(1)
`]
        stdout: SplitParser {
            onRead: line => root.status = line
        }
    }
}
