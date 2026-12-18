import QtQuick

// Values over time in braille dots, like btop's graphs: each character holds two
// samples and each row four dots of height, green at the base and red at the peak.
Column {
    id: root

    property real value
    // 0 scales the graph to the largest value it shows.
    property real maximum: 100
    property int columns: 30
    property int rows: 3
    // Grows down from the top, for the lower graph of a pair.
    property bool inverted: false
    property var samples: []

    function row(level: int): string {
        // Dots that fill one to four steps of a column, from the base.
        const left = inverted ? [0, 0x01, 0x03, 0x07, 0x47] : [0, 0x40, 0x44, 0x46, 0x47];
        const right = inverted ? [0, 0x08, 0x18, 0x38, 0xb8] : [0, 0x80, 0xa0, 0xb0, 0xb8];
        const top = maximum || Math.max(...samples, 1);
        const padded = Array(2 * columns - samples.length).fill(0).concat(samples);
        const steps = value => {
            // Any value above zero shows at least one dot.
            const total = value > 0 ? Math.max(1, Math.min(4 * rows, Math.round(value / top * 4 * rows))) : 0;
            return Math.max(0, Math.min(4, total - 4 * level));
        };
        let text = "";
        for (let i = 0; i < padded.length; i += 2)
            text += String.fromCharCode(0x2800 | left[steps(padded[i])] | right[steps(padded[i + 1])]);
        return text;
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: root.samples = [...root.samples, root.value].slice(-2 * root.columns)
    }
    Repeater {
        model: root.rows

        Label {
            required property int index
            // Rows counted from the base of the graph.
            readonly property int level: root.inverted ? index : root.rows - 1 - index

            height: font.pixelSize
            font.pixelSize: Theme.smallSize + 1
            font.bold: false
            color: Theme.gradient(level / Math.max(1, root.rows - 1))
            text: root.row(level)
        }
    }
}
