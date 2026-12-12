pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// User-editable settings, persisted as JSON in the shell's state directory
// (~/.local/state/quickshell/by-shell/<id>/settings.json). Edited through the
// settings window; the file is also watched, so hand edits apply live.
// The schema and defaults live in ConfigSchema.qml.
Singleton {
    id: root

    readonly property string path: Quickshell.statePath("settings.json")

    readonly property alias general: adapter.general
    readonly property alias appearance: adapter.appearance
    readonly property alias bar: adapter.bar
    readonly property alias launcher: adapter.launcher
    readonly property alias notifications: adapter.notifications
    readonly property alias lock: adapter.lock
    readonly property alias power: adapter.power

    readonly property var sections: ["general", "appearance", "bar", "launcher", "notifications", "lock", "power"]

    function reset() {
        for (const section of sections) {
            const from = defaults[section], to = adapter[section]
            for (const key of Object.keys(from)) {
                if (key !== "objectName" && typeof from[key] !== "function")
                    to[key] = from[key]
            }
        }
    }

    ConfigSchema { id: defaults }

    FileView {
        id: file
        path: root.path
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: saveTimer.restart()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter()
        }

        ConfigSchema { id: adapter }
    }

    // Coalesce bursts of changes (e.g. dragging a slider) into one write
    Timer {
        id: saveTimer
        interval: 300
        onTriggered: file.writeAdapter()
    }
}
