pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// One shared niri connection for the whole shell.
Singleton {
    id: root

    // Name of the focused output
    property string focusedOutput: ""

    // Workspaces (of the focused output)
    property var workspaces: []
    property int activeIdx: -1
    property bool wsReady: false

    readonly property int wsCount: {
        let m = 2
        for (const w of workspaces) m = Math.max(m, w.idx)
        return m
    }

    // Keyboard layouts
    property var layoutNames: []
    property int layoutIdx: -1
    property bool layoutReady: false

    readonly property var layoutCodes: ({ "Russian": "RU" })

    function shortCode(n) {
        if (!n) return "--"
        const lang = n.split(" (")[0]
        if (layoutCodes[lang]) return layoutCodes[lang]
        if (lang === "English") {
            const m = n.match(/\(([A-Za-z]{2})\b/)
            return m ? m[1].toUpperCase() : "US"
        }
        return lang.substring(0, 2).toUpperCase()
    }

    readonly property string layoutFull: layoutIdx >= 0 && layoutIdx < layoutNames.length
        ? layoutNames[layoutIdx] : ""
    readonly property string layoutCode: shortCode(layoutFull)
    readonly property string layoutLanguage: layoutFull ? layoutFull.split(" (")[0] : ""

    // Emitted only on real changes, never on startup
    signal workspaceSwitched(int idx)
    signal layoutSwitched(string code)

    function focusWorkspace(idx) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace", String(idx)])
    }

    function nextLayout() {
        Quickshell.execDetached(["niri", "msg", "action", "switch-layout", "next"])
    }

    // ---- queries -----------------------------------------------------------

    Process {
        id: wsQuery
        command: ["niri", "msg", "--json", "workspaces"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const all = JSON.parse(text)
                    const focused = all.find(w => w.is_focused)
                    const output = focused ? focused.output : (all.length ? all[0].output : "")
                    const mine = all.filter(w => w.output == output)
                    const act = mine.find(w => w.is_active)
                    const idx = act ? act.idx : -1

                    const moved = root.wsReady && idx > 0 && idx !== root.activeIdx
                    root.focusedOutput = output
                    root.workspaces = mine
                    root.activeIdx = idx
                    root.wsReady = true
                    if (moved) root.workspaceSwitched(idx)
                } catch (e) {
                    console.warn("Niri: failed to parse workspaces", e)
                }
            }
        }
    }

    Process {
        id: layoutQuery
        command: ["niri", "msg", "--json", "keyboard-layouts"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(text)
                    const moved = root.layoutReady && data.current_idx !== root.layoutIdx
                    root.layoutNames = data.names
                    root.layoutIdx = data.current_idx
                    root.layoutReady = true
                    if (moved) root.layoutSwitched(root.layoutCode)
                } catch (e) {
                    console.warn("Niri: failed to parse keyboard layouts", e)
                }
            }
        }
    }

    // ---- events ------------------------------------------------------------

    Process {
        id: events
        running: true
        command: ["niri", "msg", "--json", "event-stream"]
        stdout: SplitParser {
            onRead: line => {
                if (line.indexOf("KeyboardLayout") >= 0) {
                    layoutDebounce.restart()
                } else if (line.indexOf("WindowLayoutsChanged") < 0
                        && line.indexOf("WindowFocusTimestampChanged") < 0
                        && (line.indexOf("Workspace") >= 0 || line.indexOf("Window") >= 0)) {
                    wsDebounce.restart()
                }
            }
        }
    }

    Timer { id: wsDebounce;     interval: 50; onTriggered: wsQuery.running = true }
    Timer { id: layoutDebounce; interval: 30; onTriggered: layoutQuery.running = true }

    Component.onCompleted: {
        wsQuery.running = true
        layoutQuery.running = true
    }
}
