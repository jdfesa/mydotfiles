import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking

// The connection in use and its details, a switch between Ethernet and Wi-Fi,
// and the Wi-Fi networks in range. Click a network to use it; one that needs a
// password asks for it in place.
Menu {
    id: root

    readonly property var devices: Networking.devices.values
    // A phone sharing its connection over USB is one more wired device, named usb0 or
    // enx… (a USB network adapter too); the built-in cable is enp…, eno… or eth….
    readonly property WiredDevice phone: devices.find(d => d.type === DeviceType.Wired && /^(usb|enx)/.test(d.name)) ?? null
    readonly property WiredDevice cable: devices.find(d => d.type === DeviceType.Wired && d !== phone) ?? null
    readonly property WifiDevice wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    // Only one is up at a time, except for a moment while switching.
    readonly property NetworkDevice device: [phone, cable, wifi].find(d => d?.connected) ?? null
    readonly property WifiNetwork network: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property bool online: Networking.connectivity === NetworkConnectivity.Full || Networking.connectivity === NetworkConnectivity.Unknown
    readonly property string icon: !device ? "\u{f0319}" : device === phone ? "\u{f011c}" : device === cable ? "\u{f0200}" : bars(network?.signalStrength ?? 0)
    readonly property color color: !device ? Theme.red : online ? Theme.text : Theme.yellow
    readonly property var networks: (wifi?.networks.values ?? []).filter(n => n.name).sort((a, b) => b.connected - a.connected || b.signalStrength - a.signalStrength).slice(0, 8)

    // nmcli's view of the device in use: addresses and, on Wi-Fi, the radio.
    property var details: ({})
    readonly property var radio: (details.WIFI ?? [""])[0].split(":")
    readonly property int frequency: parseInt(radio[0]) || 0
    readonly property var rows: !device ? [] : [
        ["Network", network?.name],
        ["Signal", network ? `${Math.round(network.signalStrength * 100)} %` : ""],
        ["Band", frequency ? `${frequency < 3000 ? "2.4" : frequency < 5925 ? "5" : "6"} GHz · channel ${radio[1]}` : ""],
        ["Security", network ? WifiSecurityType.toString(network.security) : ""],
        ["Speed", device === cable ? `${cable.linkSpeed} Mb/s` : radio[2]?.replace("Mbit/s", "Mb/s")],
        ["IPv4", details["IP4.ADDRESS"]?.join(", ")],
        ["Gateway", details["IP4.GATEWAY"]?.join(", ")],
        ["DNS", details["IP4.DNS"]?.join(", ")],
        ["IPv6", details["IP6.ADDRESS"]?.filter(a => !a.startsWith("fe80:")).join(", ")],
        ["Interface", device.name],
        ["MAC", device.address]
    ].filter(([, value]) => value)

    // One connection at a time, chosen here. Once the chosen device is up, the other
    // wired devices are disconnected and, unless it is Wi-Fi, Wi-Fi is turned off;
    // until then nothing is let go, so a wrong password or a missing cable keeps the
    // current one. `trying` is the network asked for, to report why it failed.
    property NetworkDevice keep: null
    property Network trying: null
    property WifiNetwork asking: null
    property Network failed: null
    property string reason: ""

    function bars(strength: real): string {
        return ["\u{f092f}", "\u{f091f}", "\u{f0922}", "\u{f0925}", "\u{f0928}"][Math.min(4, Math.ceil(strength * 4))];
    }

    function use(network: Network, password: string): void {
        if (!network)
            return;
        failed = null;
        trying = network;
        keep = network.device;
        if (password)
            network.connectWithPsk(password);
        else if (!network.connected)
            network.connect();
        release();
    }

    function release(): void {
        if (!keep?.connected)
            return;
        for (const d of devices)
            if (d.type === DeviceType.Wired && d.name !== keep.name && d.connected)
                d.disconnect();
        if (keep.type !== DeviceType.Wifi)
            Networking.wifiEnabled = false;
        keep = null;
    }

    function parse(text: string): var {
        const info = {};
        for (const line of text.trim().split("\n")) {
            const at = line.indexOf(":");
            const key = line.startsWith("*:") ? "WIFI" : line.slice(0, at).replace(/\[\d+\]$/, "");
            info[key] = (info[key] ?? []).concat(line.slice(at + 1));
        }
        return info;
    }

    onVisibleChanged: {
        asking = null;
        if (wifi)
            wifi.scannerEnabled = visible;
    }
    onDeviceChanged: details = {}
    // Turning USB tethering off (or unplugging the phone) with nothing else up goes back
    // to the cable; the phone's own connection is chosen below, when it comes up.
    onPhoneChanged: {
        if (!phone && cable?.hasLink && !cable.connected && !wifi?.connected)
            use(cable.network, "");
    }

    // Turning USB tethering on is the choice: once NetworkManager connects the phone,
    // the cable and Wi-Fi are let go.
    Connections {
        target: root.phone

        function onConnectedChanged(): void {
            if (root.phone.connected) {
                root.keep = root.phone;
                root.release();
            }
        }
    }
    Connections {
        target: root.keep

        function onConnectedChanged(): void {
            root.release();
        }
    }
    Connections {
        target: root.trying

        function onConnectedChanged(): void {
            if (root.trying?.connected)
                root.trying = null;
        }
        function onConnectionFailed(reason: var): void {
            root.failed = root.trying;
            root.reason = reason === ConnectionFailReason.NoSecrets || reason === ConnectionFailReason.WifiAuthTimeout ? "Wrong password?" : ConnectionFailReason.toString(reason);
            root.trying = null;
            root.keep = null;
        }
    }
    Timer {
        interval: 3000
        repeat: true
        running: root.visible && !!root.device
        triggeredOnStart: true
        onTriggered: info.running = true
    }
    Process {
        id: info
        command: ["sh", "-c", `nmcli -t -f IP4.ADDRESS,IP4.GATEWAY,IP4.DNS,IP6.ADDRESS device show "$1"
nmcli -t -f IN-USE,FREQ,CHAN,RATE device wifi list ifname "$1" --rescan no 2>/dev/null | grep '^\\*'`, "sh", root.device?.name ?? ""]
        stdout: StdioCollector {
            onStreamFinished: root.details = root.parse(text)
        }
    }

    RowLayout {
        Layout.preferredWidth: 460
        Layout.leftMargin: Theme.margin
        Layout.rightMargin: Theme.margin
        spacing: Theme.margin

        Label {
            text: root.icon
            color: root.color
            font.pixelSize: Theme.iconSize + 4
        }
        Label {
            Layout.fillWidth: true
            text: !root.device ? "Not connected" : root.device === root.phone ? "Phone (USB)" : root.device === root.cable ? "Ethernet" : root.network?.name ?? "Wi-Fi"
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.pixelSize: Theme.textSize + 2
        }
        Label {
            visible: root.device
            text: root.online ? "Connected" : Networking.connectivity === NetworkConnectivity.Portal ? "Sign-in required" : "No internet"
            color: root.online ? Theme.green : Theme.yellow
            font.pixelSize: Theme.smallSize + 1
        }
    }
    Line {
        visible: root.rows.length
    }
    Repeater {
        model: root.rows

        RowLayout {
            required property var modelData

            Layout.leftMargin: Theme.margin
            Layout.rightMargin: Theme.margin
            implicitHeight: 22

            Label {
                Layout.preferredWidth: 90
                text: modelData[0]
                color: Theme.dim
                font.pixelSize: Theme.smallSize + 1
            }
            Label {
                Layout.fillWidth: true
                Layout.maximumWidth: 340
                text: modelData[1]
                textFormat: Text.PlainText
                wrapMode: Text.WrapAnywhere
                font.pixelSize: Theme.smallSize + 1
            }
        }
    }
    Line {}
    RowLayout {
        uniformCellSizes: true
        spacing: 0

        IconButton {
            Layout.fillWidth: true
            visible: root.cable
            enabled: root.cable?.hasLink ?? false
            checked: root.device === root.cable
            icon: "\u{f0200}"
            text: root.cable?.hasLink ? "Ethernet" : "No cable"
            onClicked: root.use(root.cable.network, "")
        }
        IconButton {
            Layout.fillWidth: true
            visible: root.phone
            checked: root.device === root.phone
            icon: "\u{f011c}"
            text: "Phone (USB)"
            onClicked: root.use(root.phone.network, "")
        }
        IconButton {
            Layout.fillWidth: true
            visible: root.wifi
            checked: root.device === root.wifi
            icon: "\u{f0928}"
            text: "Wi-Fi"
            onClicked: {
                const saved = root.networks.find(n => n.known);
                if (!Networking.wifiEnabled) {
                    // NetworkManager joins a saved network by itself; the cable goes once it does.
                    root.keep = root.wifi;
                    Networking.wifiEnabled = true;
                } else if (saved) {
                    root.use(saved, "");
                }
            }
        }
    }
    Label {
        visible: root.wifi
        Layout.leftMargin: Theme.margin
        Layout.topMargin: Theme.gap
        Layout.bottomMargin: Theme.gap
        text: !Networking.wifiEnabled ? "Wi-Fi is off" : root.networks.length ? "Wi-Fi networks" : "Searching…"
        color: Theme.dim
        font.pixelSize: Theme.smallSize + 1
    }
    Repeater {
        model: Networking.wifiEnabled ? root.networks : []

        ColumnLayout {
            id: entry

            required property WifiNetwork modelData
            readonly property bool open: modelData.security === WifiSecurityType.Open || modelData.security === WifiSecurityType.Owe

            Layout.fillWidth: true
            spacing: 0

            IconButton {
                Layout.fillWidth: true
                checked: entry.modelData.connected
                icon: root.bars(entry.modelData.signalStrength)
                text: entry.modelData.name
                onClicked: {
                    if (entry.modelData.connected || entry.modelData.known || entry.open)
                        root.use(entry.modelData, "");
                    else
                        root.asking = root.asking === entry.modelData ? null : entry.modelData;
                }

                Label {
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.margin
                    anchors.verticalCenter: parent.verticalCenter
                    text: entry.modelData.stateChanging ? "Connecting…" : root.failed === entry.modelData ? root.reason : (entry.modelData.known ? "Saved  " : "") + (entry.open ? "" : "\u{f033e}")
                    color: root.failed === entry.modelData ? Theme.red : Theme.dim
                    font.pixelSize: Theme.smallSize + 1
                }
            }
            Rectangle {
                visible: root.asking === entry.modelData
                Layout.fillWidth: true
                Layout.leftMargin: Theme.margin
                Layout.rightMargin: Theme.margin
                Layout.bottomMargin: Theme.gap
                implicitHeight: Theme.boxHeight
                radius: Theme.radius - Theme.gap
                color: Theme.pill
                border.color: Theme.frame

                TextInput {
                    id: password
                    anchors.fill: parent
                    anchors.leftMargin: Theme.margin
                    anchors.rightMargin: Theme.margin
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: Theme.smallSize + 1
                    onVisibleChanged: {
                        text = "";
                        if (visible)
                            forceActiveFocus();
                    }
                    onAccepted: {
                        root.use(entry.modelData, text);
                        root.asking = null;
                    }

                    Label {
                        visible: !password.text
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Password, then Enter"
                        color: Theme.dim
                        font.pixelSize: Theme.smallSize + 1
                    }
                }
            }
        }
    }
    Line {}
    IconButton {
        Layout.fillWidth: true
        icon: "\u{f08bb}"
        text: "Network settings"
        onClicked: {
            Menus.close();
            Quickshell.execDetached(["systemsettings", "kcm_networkmanagement"]);
        }
    }
}
