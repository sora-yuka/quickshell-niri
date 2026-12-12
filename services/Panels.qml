pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Which full-screen panels are open. At most one is open at a time.
//   qs ipc call launcher toggle
//   qs ipc call settings toggle
//   qs ipc call settings reset    (restore defaults)
//   qs ipc call power toggle
//   qs ipc call clipboard toggle
//   qs ipc call notifications toggle
Singleton {
    id: root

    property string current: ""   // "", "launcher", "settings", "power", "clipboard" or "notifications"

    readonly property bool launcherOpen: current === "launcher"
    readonly property bool settingsOpen: current === "settings"
    readonly property bool powerOpen: current === "power"
    readonly property bool clipboardOpen: current === "clipboard"
    readonly property bool notificationsOpen: current === "notifications"
    // Panels drawn inside the bar notch rather than as an overlay
    readonly property bool inBar: powerOpen || notificationsOpen

    function open(name)   { current = name }
    function close()      { current = "" }
    function toggle(name) { current = current === name ? "" : name }

    IpcHandler {
        target: "launcher"
        function toggle(): void { root.toggle("launcher") }
        function open(): void   { root.open("launcher") }
        function close(): void  { root.close() }
    }

    IpcHandler {
        target: "settings"
        function toggle(): void { root.toggle("settings") }
        function open(): void   { root.open("settings") }
        function close(): void  { root.close() }
        function reset(): void  { Config.reset() }
    }

    IpcHandler {
        target: "power"
        function toggle(): void { root.toggle("power") }
        function open(): void   { root.open("power") }
        function close(): void  { root.close() }
    }

    IpcHandler {
        target: "clipboard"
        function toggle(): void { root.toggle("clipboard") }
        function open(): void   { root.open("clipboard") }
        function close(): void  { root.close() }
    }
}
