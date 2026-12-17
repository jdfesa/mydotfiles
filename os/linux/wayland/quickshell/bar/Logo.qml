import Quickshell

// Click: application launcher.
Block {
    onClicked: Quickshell.execDetached(["fuzzel"])

    Label {
        text: "\uf306"
        color: Theme.green
        font.pixelSize: Theme.iconSize
    }
}
