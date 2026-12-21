import QtQuick
import Quickshell

// Temperature and the rain expected in the next two hours, from Open-Meteo.
// Click: the forecast by hour and by day. Right click: weather.com.
Block {
    id: root

    // Same place as the macOS bar, rounded to the city.
    readonly property string latitude: "-23.13"
    readonly property string longitude: "-64.32"

    property var forecast: null
    readonly property var current: forecast?.current ?? null
    property real rain: 0
    property bool failed: false

    function sky(code: int, day: bool): var {
        if (code === 0)
            return { name: "Clear", icon: day ? "\uf185" : "\ue32b" };
        if (code <= 2)
            return { name: "Partly cloudy", icon: day ? "\ue30c" : "\ue37e" };
        if (code === 3)
            return { name: "Cloudy", icon: "\uf0c2" };
        if (code <= 48)
            return { name: "Fog", icon: "\ue313" };
        if (code <= 57)
            return { name: "Drizzle", icon: "\ue308" };
        if (code <= 67)
            return { name: "Rain", icon: "\ue318" };
        if (code <= 77 || code === 85 || code === 86)
            return { name: "Snow", icon: "\u{f0598}" };
        if (code <= 82)
            return { name: "Showers", icon: "\ue316" };
        return { name: "Thunderstorm", icon: "\u{f0593}" };
    }

    function update(): void {
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE)
                return;
            failed = request.status !== 200;
            if (failed)
                return;
            forecast = JSON.parse(request.responseText);
            // The hours start at midnight.
            const hour = Number(current.time.slice(11, 13));
            rain = forecast.hourly.precipitation.slice(hour, hour + 2).reduce((sum, mm) => sum + mm, 0);
        };
        request.open("GET", `https://api.open-meteo.com/v1/forecast?latitude=${latitude}&longitude=${longitude}&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day&hourly=temperature_2m,precipitation_probability,precipitation&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=auto`);
        request.send();
    }

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton || !forecast)
            Quickshell.execDetached(["xdg-open", `https://weather.com/weather/today/l/${latitude},${longitude}`]);
        else
            Menus.toggle(panel);
    }

    WeatherPanel {
        id: panel
        anchor.item: root
        weather: root
    }

    // Retries every minute until the network is up, then every 20 minutes.
    Timer {
        interval: root.failed ? 60000 : 1200000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: root.update()
    }

    Label {
        text: root.current ? root.sky(root.current.weather_code, root.current.is_day === 1).icon : "\ue370"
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
