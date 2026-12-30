pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Packages with a pending update, from APT and Flatpak: one list for the bars of
// every screen. The Kitty window of an upgrade ends with "quickshell -c bar ipc
// call updates list", so the count follows.
Singleton {
    id: root

    // [{ name, from, to, command: [program, argument, ...] }, ...]
    property var pending: []
    property bool failed: false
    readonly property bool refreshing: refresh.running

    // Gets the new versions first. PackageKit lets the user do it without sudo.
    function look(): void {
        refresh.running = true;
    }

    function upgrade(command: var): void {
        inKitty('"$@"', command);
    }

    function upgradeAll(): void {
        const uses = program => pending.some(p => p.command.includes(program));
        inKitty([uses("apt") && "sudo apt upgrade", uses("flatpak") && "flatpak update"].filter(Boolean).join("; "), []);
    }

    // In a terminal, to see it work and answer it. Names are arguments, never code.
    function inKitty(script: string, args: var): void {
        Quickshell.execDetached(["kitty", "--hold", "sh", "-c", `${script}; quickshell -c bar ipc call updates list`, "sh", ...args]);
    }

    function parse(text: string): var {
        const packages = [];
        const installed = {};
        for (const line of text.split("\n")) {
            const apt = line.match(/^([^\/\s]+)\/\S* (\S+) .*\[upgradable from: (.+)\]$/);
            if (apt) {
                packages.push({ name: apt[1], from: apt[3], to: apt[2], command: ["sudo", "apt", "install", "--only-upgrade", apt[1]] });
                continue;
            }
            const [ref, name, version] = line.split("\t");
            // Only the updates start with their kind; they come after the installed ones.
            const id = ref.replace(/^(app|runtime)\//, "");
            if (id === ref)
                installed[ref] = version;
            else
                packages.push({ name: name || id, from: installed[id] || "?", to: version || "?", command: ["flatpak", "update", id] });
        }
        return packages;
    }

    IpcHandler {
        target: "updates"

        function list(): void {
            lookup.running = true;
        }
    }
    Process {
        id: refresh
        command: ["pkcon", "--noninteractive", "refresh", "force"]
        onExited: lookup.running = true
    }
    // Without a connection, Flatpak answers with what it last downloaded.
    Process {
        id: lookup
        command: ["sh", "-c", `
LC_ALL=C apt list --upgradable 2>/dev/null || exit
flatpak list --columns=ref,name,version
updates() { flatpak remote-ls --updates --columns=ref,name,version "$@"; }
new=$(updates 2>/dev/null) || new=$(updates --cached)
echo "$new"
`]
        stdout: StdioCollector {
            onStreamFinished: {
                // APT always writes a heading: nothing at all is an error.
                root.failed = !text;
                if (text)
                    root.pending = root.parse(text);
            }
        }
    }
    Timer {
        interval: 600000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: lookup.running = true
    }
}
