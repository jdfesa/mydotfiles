import QtQuick
import Quickshell

// Temperature and the rain expected in the next two hours, from Open-Meteo.
// Click: full forecast.
Block {
    id: root

    // Same place as the macOS bar, rounded to the city.
    readonly property string latitude: "-23.13"
    readonly property string longitude: "-64.32"

    property var current: null
    property real rain: 0
    property bool failed: false

    function icon(code: int, day: bool): string {
        if (code === 0)
            return day ? "\uf185" : "\ue32b";
        if (code <= 2)
            return day ? "\ue30c" : "\ue37e";
        if (code === 3)
            return "\uf0c2";
        if (code <= 48)
            return "\ue313";
        if (code <= 57)
            return "\ue308";
        if (code <= 67)
            return "\ue318";
        if (code <= 77 || code === 85 || code === 86)
            return "\u{f0598}";
        if (code <= 82)
            return "\ue316";
        return "\u{f0593}";
    }

    function update(): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE)
                return;
            failed = request.status !== 200;
            if (failed)
                return;
            const data = JSON.parse(request.responseText);
            current = data.current;
            rain = data.hourly.precipitation.reduce((sum, mm) => sum + mm, 0);
        };
        request.open("GET", `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&current=temperature_2m,weather_code,is_day&hourly=precipitation&forecast_hours=2&timezone=auto`);
        request.send();
    }

    onClicked: Quickshell.execDetached(["xdg-open", `https://weather.com/weather/today/l/${latitude},${longitude}`])

    // Retries every minute until the network is up, then every 20 minutes.
    Timer {
        interval: root.failed ? 60000 : 1200000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.update()
    }

    Label {
        text: root.current ? root.icon(root.current.weather_code, root.current.is_day === 1) : "\ue370"
        color: Theme.yellow
        // Weather glyphs are drawn smaller than the rest.
        font.pixelSize: Theme.iconSize + 6
    }
    Label {
        text: root.current ? `${Math.round(root.current.temperature_2m)}°C` : "--°C"
    }
    Label {
        visible: root.rain > 0.05
        text: `${root.rain.toFixed(1)}mm`
        color: Theme.blue
        font.pixelSize: Theme.smallSize
    }
}
