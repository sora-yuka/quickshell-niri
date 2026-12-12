pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Clipboard history backed by cliphist (which must already be storing entries,
// e.g. `wl-paste --watch cliphist store`). Watches the clipboard so the bar can
// show what was copied.
Singleton {
    id: root

    // Latest copy, for the bar indicator
    property string preview: ""
    property bool isImage: false
    signal copied()

    // History: [{ id, text, image }], newest first. Call refresh() to load.
    property var entries: []

    function parse(line) {
        const tab = line.indexOf("\t")
        if (tab < 0) return null
        const text = line.slice(tab + 1)
        const bin = text.match(/^\[\[ binary data (.+?) \]\]$/)
        return {
            id: line.slice(0, tab),
            line: line,
            text: bin ? "Image · " + bin[1] : text,
            image: bin !== null
        }
    }

    function refresh() {
        listProc.running = true
    }

    function copy(entry) {
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist decode | wl-copy', "sh", entry.line])
    }

    function remove(entry) {
        Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" | cliphist delete', "sh", entry.line])
        entries = entries.filter(e => e.id !== entry.id)
    }

    function wipe() {
        Quickshell.execDetached(["cliphist", "wipe"])
        entries = []
    }

    // Emits a line every time the selection changes. Events right after
    // startup describe the existing clipboard, not a new copy, so skip them.
    property bool ready: false
    Timer { running: true; interval: 1000; onTriggered: root.ready = true }

    Process {
        running: true
        command: ["wl-paste", "--watch", "echo", "changed"]
        stdout: SplitParser {
            onRead: if (root.ready) latest.restart()
        }
    }

    // Give cliphist a moment to store the entry, then read it back
    Timer {
        id: latest
        interval: 150
        onTriggered: latestProc.running = true
    }

    Process {
        id: latestProc
        command: ["sh", "-c", "cliphist list | head -n 1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const e = root.parse(text.replace(/\n$/, ""))
                if (!e) return
                root.preview = e.image ? e.text : e.text.replace(/\s+/g, " ").trim()
                root.isImage = e.image
                root.copied()
            }
        }
    }

    Process {
        id: listProc
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").map(root.parse).filter(e => e !== null)
        }
    }
}
