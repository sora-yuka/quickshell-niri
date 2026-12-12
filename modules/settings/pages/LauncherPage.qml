import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.settings.controls

Page {
    leftCards: [
        Card {
            title: "Results"
            glyph: ""

            SliderRow {
                label: "App results"
                from: 1; to: 10; stepSize: 1
                value: Config.launcher.maxApps
                onMoved: v => Config.launcher.maxApps = v
            }

            ToggleRow {
                label: "Web search"
                checked: Config.launcher.webSearch
                onToggled: Config.launcher.webSearch = !checked
            }

            ToggleRow {
                label: "Terminal command"
                checked: Config.launcher.terminalCommand
                onToggled: Config.launcher.terminalCommand = !checked
            }
        }
    ]

    rightCards: [
        Card {
            title: "Size and position"
            glyph: ""

            SliderRow {
                label: "Width"
                description: "Also used by the clipboard history."
                from: 400; to: 1200; stepSize: 10
                value: Config.launcher.width
                format: v => v + " px"
                onMoved: v => Config.launcher.width = v
            }

            SliderRow {
                label: "Distance from top"
                from: 0; to: 600; stepSize: 10
                value: Config.launcher.topMargin
                format: v => v + " px"
                onMoved: v => Config.launcher.topMargin = v
            }
        }
    ]
}
