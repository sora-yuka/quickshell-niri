pragma Singleton
import QtQuick
import Quickshell
import qs.config

// Launcher search: fuzzy-matches desktop entries and adds web / terminal /
// shell actions. Each result is { kind, label, icon, entry? }.
Singleton {
    id: root

    // Built-in shell actions, matched like apps
    readonly property var actions: [
        { kind: "panel", panel: "settings", label: "Shell Settings", icon: "preferences-system", keywords: "settings config preferences" },
        { kind: "panel", panel: "power", label: "Power Menu", icon: "system-shutdown", keywords: "power shutdown reboot restart logout sleep suspend" },
        { kind: "panel", panel: "clipboard", label: "Clipboard History", icon: "edit-paste", keywords: "clipboard paste copy history" },
        { kind: "lock", label: "Lock Screen", icon: "system-lock-screen", keywords: "lock" }
    ]

    function fuzzy(q, s) {
        s = s.toLowerCase()
        let qi = 0, score = 0, last = -1
        for (let i = 0; i < s.length && qi < q.length; i++) {
            if (s[i] == q[qi]) {
                score += (last === i - 1) ? 5 : 1
                if (i === 0) score += 5
                last = i
                qi++
            }
        }
        return qi === q.length ? score : -1
    }

    function query(text) {
        const q = text.toLowerCase().trim()
        if (q === "") return []

        const apps = DesktopEntries.applications.values
            .filter(e => !e.noDisplay)
            .map(e => ({ score: fuzzy(q, e.name), item: { kind: "app", label: e.name, icon: e.icon, entry: e } }))

        const actions = root.actions
            .map(a => ({ score: Math.max(fuzzy(q, a.label), ...a.keywords.split(" ").map(k => fuzzy(q, k))), item: a }))

        const results = apps.concat(actions)
            .filter(x => x.score >= 0)
            .sort((a, b) => b.score - a.score)
            .slice(0, Config.launcher.maxApps)
            .map(x => x.item)

        if (Config.launcher.webSearch)
            results.push({ kind: "web", label: "Search web for: " + text.trim(), icon: "" })
        if (Config.launcher.terminalCommand)
            results.push({ kind: "terminal", label: "Execute in terminal: " + text.trim(), icon: "" })
        return results
    }

    function run(item, text) {
        if (!item) return
        const t = text.trim()
        switch (item.kind) {
        case "app":
            item.entry.execute()
            break
        case "web":
            Quickshell.execDetached(["xdg-open", Config.general.searchUrl + encodeURIComponent(t)])
            break
        case "terminal":
            Quickshell.execDetached([Config.general.terminal, "-e", "sh", "-c", t])
            break
        case "lock":
            Session.run("lock")
            break
        case "panel":
            Panels.open(item.panel)
            break
        }
    }
}
