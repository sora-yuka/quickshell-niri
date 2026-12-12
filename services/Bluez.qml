pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

// Bluetooth adapter state for the control center, from BlueZ.
Singleton {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: adapter !== null
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property var connectedDevices: (adapter?.devices.values ?? []).filter(d => d.connected)

    readonly property string glyph: String.fromCodePoint(
          !enabled ? 0xf00b2                          // bluetooth off
        : connectedDevices.length > 0 ? 0xf00b1      // bluetooth connect
        : 0xf00af)

    readonly property string status: {
        if (!available) return "Unavailable"
        if (!enabled) return "Off"
        const n = connectedDevices.length
        if (n === 0) return "On"
        const first = connectedDevices[0]
        const name = first.name || first.deviceName
        return n === 1 ? name : name + " +" + (n - 1)
    }

    function toggle() {
        if (adapter) adapter.enabled = !adapter.enabled
    }
}
