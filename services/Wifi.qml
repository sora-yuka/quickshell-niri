pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking

// Network state for the control center, from NetworkManager. Shows the Wi-Fi
// connection when there is a Wi-Fi card, otherwise falls back to wired.
Singleton {
    id: root

    readonly property var wifiDevice: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wiredDevice: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    readonly property var network: wifiDevice?.networks.values.find(n => n.connected) ?? null

    readonly property bool hasWifi: wifiDevice !== null
    readonly property bool enabled: hasWifi && Networking.wifiEnabled
    readonly property bool connected: network !== null
    readonly property bool wired: !connected && (wiredDevice?.connected ?? false)
    readonly property string name: network?.name ?? ""
    readonly property real strength: network?.signalStrength ?? 0   // 0..1

    readonly property string glyph: String.fromCodePoint(
          wired ? 0xf0200                       // ethernet
        : !enabled ? 0xf092d                    // wifi off
        : !connected ? 0xf092f                  // wifi outline, no signal
        : strength > 0.75 ? 0xf0928
        : strength > 0.5 ? 0xf0925
        : strength > 0.25 ? 0xf0922 : 0xf091f)

    readonly property string label: wired ? "Ethernet" : "Wi-Fi"
    readonly property string status: {
        if (wired) return "Connected"
        if (!hasWifi) return "Unavailable"
        if (!enabled) return "Off"
        return connected ? name : "Not connected"
    }

    function toggle() {
        if (hasWifi) Networking.wifiEnabled = !Networking.wifiEnabled
    }
}
