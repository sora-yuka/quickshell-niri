pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.config

// Power / session actions and lock state. Commands are configurable in
// Config.power; an empty lock command uses the built-in lock screen.
//   qs ipc call lock lock
Singleton {
    id: root

    readonly property var actions: [
        { id: "lock",     label: "Lock",     glyph: "" },
        { id: "suspend",  label: "Sleep",    glyph: "" },
        { id: "logout",   label: "Logout",   glyph: "" },
        { id: "reboot",   label: "Restart",  glyph: "" },
        { id: "shutdown", label: "Shutdown", glyph: "" }
    ]

    // Kept across config reloads so editing the shell never unlocks it
    readonly property bool locked: persist.locked

    function lock()   { persist.locked = true }
    // Only the lock screen calls this, after PAM succeeds
    function unlock() { persist.locked = false }

    function run(id) {
        const cmd = Config.power[id]
        if (id === "lock" && !cmd) lock()
        else if (cmd) Quickshell.execDetached(["sh", "-c", cmd])
    }

    PersistentProperties {
        id: persist
        reloadableId: "session"
        property bool locked: false
    }

    IdleMonitor {
        enabled: Config.lock.idleMinutes > 0 && !root.locked
        timeout: Config.lock.idleMinutes * 60
        onIsIdleChanged: if (isIdle) root.run("lock")
    }

    // Sleep once the lock screen has sat untouched. The monitor is created
    // when the lock engages, so the countdown starts there.
    IdleMonitor {
        enabled: Config.lock.sleepMinutes > 0 && root.locked
        timeout: Config.lock.sleepMinutes * 60
        onIsIdleChanged: if (isIdle) root.run("suspend")
    }

    IpcHandler {
        target: "lock"
        function lock(): void { root.run("lock") }
    }
}
