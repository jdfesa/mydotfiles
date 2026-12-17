pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Super+B runs "quickshell -c bar ipc call powerMode next". A single handler, so
// the mode advances once even with a bar on every screen.
Singleton {
    id: root

    signal pressed()

    IpcHandler {
        target: "powerMode"

        function next(): void {
            PowerProfiles.profile = (PowerProfiles.profile + 1) % (PowerProfiles.hasPerformanceProfile ? 3 : 2);
            root.pressed();
        }
    }
}
