pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Screen brightness. Uses the first device in /sys/class/backlight (set via
// logind, so no extra permissions are needed); without one, falls back to
// DDC/CI through ddcutil for external monitors.
Singleton {
    id: root

    property string backend: ""      // "", "backlight" or "ddc"
    property string device: ""       // backlight name
    property int max: 0
    property real value: 0           // 0..1, updated optimistically on set()

    readonly property bool available: backend !== "" && max > 0

    function set(v) {
        value = Math.max(0.01, Math.min(1, v))
        writer.restart()
    }

    Process {
        running: true
        command: ["sh", "-c",
            "d=$(ls /sys/class/backlight 2>/dev/null | head -n1);"
            + " if [ -n \"$d\" ]; then echo \"backlight $d $(cat /sys/class/backlight/$d/max_brightness)\";"
            + " elif command -v ddcutil >/dev/null; then ddcutil getvcp 10 --brief 2>/dev/null | awk '{ print \"ddc\", $4, $5 }'; fi"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(/\s+/)
                if (f[0] === "backlight") {
                    root.device = f[1]
                    root.max = parseInt(f[2]) || 0
                    root.backend = "backlight"
                } else if (f[0] === "ddc") {
                    root.max = parseInt(f[2]) || 0
                    root.value = root.max > 0 ? (parseInt(f[1]) || 0) / root.max : 0
                    root.backend = "ddc"
                }
            }
        }
    }

    // sysfs doesn't notify on change, so poll (cheap: one small read)
    FileView {
        id: current
        path: root.backend === "backlight" ? "/sys/class/backlight/" + root.device + "/brightness" : ""
        onLoaded: if (!writer.running) root.value = (parseInt(text()) || 0) / Math.max(1, root.max)
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.backend === "backlight"
        onTriggered: current.reload()
    }

    // Coalesce slider drags; ddcutil is slow, so wait longer for it
    Timer {
        id: writer
        interval: root.backend === "ddc" ? 400 : 40
        onTriggered: {
            const n = Math.round(root.value * root.max)
            if (root.backend === "backlight")
                Quickshell.execDetached(["busctl", "call", "org.freedesktop.login1",
                    "/org/freedesktop/login1/session/auto", "org.freedesktop.login1.Session",
                    "SetBrightness", "ssu", "backlight", root.device, String(n)])
            else if (root.backend === "ddc")
                Quickshell.execDetached(["ddcutil", "setvcp", "10", String(n)])
        }
    }
}
