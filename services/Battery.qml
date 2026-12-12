pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

// Laptop battery from UPower. `available` is false on desktops.
Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool available: device?.isLaptopBattery ?? false
    readonly property real level: device?.percentage ?? 0   // 0..1
    readonly property bool charging: device?.state === UPowerDeviceState.Charging
    readonly property bool full: device?.state === UPowerDeviceState.FullyCharged

    readonly property string percent: Math.round(level * 100) + "%"

    // "2h 14m left", "40m to full", "Charging", "Full"
    readonly property string status: {
        if (full) return "Full"
        const secs = charging ? (device?.timeToFull ?? 0) : (device?.timeToEmpty ?? 0)
        if (secs <= 0) return charging ? "Charging" : "On battery"
        const h = Math.floor(secs / 3600), m = Math.round((secs % 3600) / 60)
        const t = h > 0 ? h + "h " + m + "m" : m + "m"
        return charging ? t + " to full" : t + " left"
    }

    readonly property string glyph: {
        if (charging || full) return String.fromCodePoint(0xf0084)          // battery charging
        const steps = [0xf008e, 0xf007a, 0xf007b, 0xf007c, 0xf007d, 0xf007e,
                       0xf007f, 0xf0080, 0xf0081, 0xf0082, 0xf0079]        // outline, 10% .. 100%
        return String.fromCodePoint(steps[Math.min(10, Math.round(level * 10))])
    }
}
