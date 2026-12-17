pragma Singleton

import Quickshell

// Only one menu can hold the popup grab, so opening one closes the previous.
Singleton {
    property var current: null

    function close(): void {
        if (current)
            current.visible = false;
        current = null;
    }

    function toggle(menu: var): void {
        const open = !menu.visible;
        close();
        menu.visible = open;
        current = open ? menu : null;
    }
}
