import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.settings.controls
import qs.services

Page {
    leftCards: [
        Card {
            title: "Applications"
            glyph: ""

            TextRow {
                label: "Terminal"
                description: "Runs \"Execute in terminal\" results."
                placeholder: "ghostty"
                value: Config.general.terminal
                onEdited: v => Config.general.terminal = v
            }

            TextRow {
                label: "Web search URL"
                description: "The query is appended to it."
                placeholder: "https://google.com/search?q="
                value: Config.general.searchUrl
                onEdited: v => Config.general.searchUrl = v
            }
        }
    ]

    rightCards: [
        Card {
            title: "Clipboard"
            glyph: ""

            ToggleRow {
                label: "Show copies in the bar"
                checked: Config.bar.showClipboard
                onToggled: Config.bar.showClipboard = !checked
            }

            ButtonRow {
                label: "History"
                description: "Stored by cliphist."
                text: "Open"
                onClicked: Panels.open("clipboard")
            }

            ButtonRow {
                id: wipe
                property bool armed: false
                label: "Clear history"
                text: armed ? "Click to confirm" : "Clear"
                onClicked: {
                    if (armed) Clipboard.wipe()
                    armed = !armed
                }
            }
        }
    ]
}
