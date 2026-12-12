pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.config

// The shell's notification daemon. Incoming notifications are queued as
// popups, which the bar shows one at a time.
//   qs ipc call notifications toggle   (history in the bar)
//   qs ipc call notifications clear
//   qs ipc call notifications toggleDnd
Singleton {
    id: root

    readonly property var all: server.trackedNotifications.values
    readonly property int count: all.length

    property var popups: []
    readonly property Notification current: popups[0] ?? null

    // Arrival time per notification id, for "Just now" / "5 min ago"
    property var arrived: ({})

    function next() {
        popups = popups.slice(1)
    }

    function forget(n) {
        popups = popups.filter(p => p !== n)
    }

    function dismiss(n) {
        forget(n)
        n.dismiss()
    }

    // Runs an action (default: the "default" one, else the first). Invoking
    // closes the notification unless it's resident.
    function activate(n, action) {
        action = action ?? n.actions.find(a => a.identifier === "default") ?? n.actions[0]
        if (!action) return dismiss(n)
        forget(n)
        action.invoke()
    }

    function clear() {
        popups = []
        for (const n of all.slice()) n.dismiss()
    }

    function age(n, now) {
        const t = arrived[n.id]
        if (!t) return "Just now"
        const min = Math.floor((now - t) / 60000)
        if (min < 1) return "Just now"
        if (min < 60) return min + " min ago"
        return Math.floor(min / 60) + " h ago"
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true
            root.arrived[n.id] = Date.now()
            n.closed.connect(() => root.forget(n))
            const urgent = n.urgency === NotificationUrgency.Critical
            if (!Config.notifications.doNotDisturb || urgent)
                root.popups = root.popups.concat([n])
        }
    }

    IpcHandler {
        target: "notifications"
        function toggle(): void { Panels.toggle("notifications") }
        function open(): void { Panels.open("notifications") }
        function close(): void { Panels.close() }
        function clear(): void { root.clear() }
        function toggleDnd(): void { Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb }
    }
}
