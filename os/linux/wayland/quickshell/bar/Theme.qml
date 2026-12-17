pragma Singleton

import QtQuick
import Quickshell

// Colors follow the active Kitty theme, sizes follow linkarzu's SketchyBar.
Singleton {
    readonly property color bar: "#cc0a0a0a"
    readonly property color popup: "#f20a0a0a"
    readonly property color pill: "#26ffffff"
    readonly property color frame: "#5a5a5a"
    readonly property color text: "#ffffff"
    readonly property color dim: "#8a8a8a"
    readonly property color red: "#f16c75"
    readonly property color yellow: "#f1fc79"
    readonly property color green: "#37f499"
    readonly property color blue: "#04d1f9"
    readonly property color purple: "#987afb"

    readonly property string font: "MesloLGM Nerd Font Mono"
    readonly property int smallSize: 11
    readonly property int textSize: 14
    readonly property int iconSize: 22

    readonly property int barHeight: 34
    readonly property int boxHeight: 28
    readonly property int radius: 9
    readonly property int margin: 12
    readonly property int blockGap: 14
    readonly property int gap: 5

    // Names for outputs whose hardware name says little: this USB adapter
    // drives a pair of speakers.
    readonly property var outputNames: ({ "Redragon Gaming Headset": "Speakers" })

    function level(value: real, warning: real, critical: real): color {
        return value >= critical ? red : value >= warning ? yellow : text;
    }
}
