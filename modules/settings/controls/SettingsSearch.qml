pragma Singleton
import QtQuick
import Quickshell

// Text typed into the settings sidebar search. Rows hide themselves when
// they don't match, sections hide when none of their rows do.
Singleton {
    property string query: ""

    function matches(...texts) {
        const q = query.trim().toLowerCase()
        return q === "" || texts.some(t => (t ?? "").toLowerCase().includes(q))
    }
}
