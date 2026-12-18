import QtQuick

// A percentage as a row of squares colored green to red, the rest dimmed, like
// btop's meters.
Label {
    id: root

    property real value
    property int cells: 16

    textFormat: Text.StyledText
    font.pixelSize: Theme.smallSize + 1
    font.bold: false
    text: {
        const filled = Math.round(value / 100 * cells);
        let squares = "";
        for (let i = 0; i < cells; i++)
            squares += `<font color="${i < filled ? Theme.gradient(i / (cells - 1)) : Theme.frame}">■</font>`;
        return squares;
    }
}
