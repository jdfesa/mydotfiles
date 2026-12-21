import QtQuick
import Quickshell

// Sit/stand cycles and one-shot timers. Click: menu.
Block {
    id: root

    readonly property var phases: JSON.parse(state.phases)
    property int remaining: 0

    function start(phases: var, index: int): void {
        state.phases = JSON.stringify(phases);
        state.index = index;
        state.endsAt = Date.now() + phases[index].minutes * 60000;
    }

    function finish(): void {
        const next = (state.index + 1) % phases.length;
        const cycle = phases.length > 1;
        const message = cycle ? `Time to ${phases[next].label.toLowerCase()}` : "Time is up";
        Quickshell.execDetached(["busctl", "--user", "call", "org.freedesktop.Notifications", "/org/freedesktop/Notifications", "org.freedesktop.Notifications", "Notify", "susssasa{sv}i", "Timer", "0", "chronometer", message, "", "0", "0", "10000"]);
        Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/complete.oga"]);
        if (cycle)
            start(phases, next);
        else
            state.endsAt = 0;
    }

    onClicked: Menus.toggle(menu)

    // Keeps the timer running when the configuration reloads.
    PersistentProperties {
        id: state
        reloadableId: "countdown"

        // JSON, because a reload uses another QML engine and drops a list.
        property string phases: "[]"
        property int index: 0
        property double endsAt: 0
    }

    Timer {
        interval: 1000
        repeat: true
        running: state.endsAt > 0
        triggeredOnStart: true
        onTriggered: {
            root.remaining = Math.ceil((state.endsAt - Date.now()) / 1000);
            if (root.remaining <= 0)
                root.finish();
        }
    }

    Menu {
        id: menu
        anchor.item: root

        Repeater {
            model: [
                [{ label: "Sit", minutes: 30 }, { label: "Stand", minutes: 10 }],
                [{ label: "Stand", minutes: 10 }, { label: "Sit", minutes: 30 }],
                [{ label: "Timer", minutes: 5 }],
                [{ label: "Timer", minutes: 10 }],
                [{ label: "Timer", minutes: 20 }],
                [{ label: "Timer", minutes: 30 }],
                [{ label: "Timer", minutes: 60 }]
            ]

            MenuRow {
                required property var modelData

                text: modelData.map(p => `${p.label} ${p.minutes} min`).join(" / ")
                onClicked: root.start(modelData, 0)
            }
        }
        MenuRow {
            text: "Stop"
            visible: state.endsAt > 0
            onClicked: state.endsAt = 0
        }
    }

    Label {
        text: "\u{f051b}"
        font.pixelSize: Theme.iconSize
    }
    Label {
        visible: state.endsAt > 0
        text: visible ? `${root.phases[state.index].label}: ${String(Math.floor(root.remaining / 60)).padStart(2, "0")}:${String(root.remaining % 60).padStart(2, "0")}` : ""
    }
}
