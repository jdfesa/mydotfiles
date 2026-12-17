import QtQuick

// Popup below a block that closes by itself, in place of the ones Plasma shows
// in the middle of the screen. It waits while the pointer is over it.
Menu {
    id: root

    function show(): void {
        if (Menus.current?.visible)
            return;
        visible = true;
        if (!hover.hovered)
            timeout.restart();
    }

    grabFocus: false

    HoverHandler {
        id: hover
    }
    Timer {
        id: timeout
        interval: 2000
        running: root.visible && !hover.hovered
        onTriggered: root.visible = false
    }
}
