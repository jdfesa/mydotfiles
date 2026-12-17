import QtQuick
import QtQuick.Layouts

// One clickable section of the bar; its children are laid out in a row.
MouseArea {
    default property alias content: row.data

    implicitWidth: row.implicitWidth
    implicitHeight: Theme.barHeight
    acceptedButtons: Qt.LeftButton | Qt.RightButton

    function scrollVolume(node: var, wheel: var): void {
        // 120 units are one wheel step; high resolution mice send fractions.
        if (node?.audio)
            node.audio.volume = Math.max(0, Math.min(1, node.audio.volume + wheel.angleDelta.y / 120 * 0.05));
    }

    RowLayout {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.gap
    }
}
