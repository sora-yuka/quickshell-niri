import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.settings.controls

Page {
    leftCards: [
        Card {
            title: "Typography"
            glyph: ""

            TextRow {
                label: "Font"
                value: Config.appearance.font
                onEdited: v => Config.appearance.font = v
            }

            TextRow {
                label: "Icon font"
                description: "A Nerd Font, used for glyphs."
                value: Config.appearance.iconFont
                onEdited: v => Config.appearance.iconFont = v
            }

            SliderRow {
                label: "Font size"
                from: 10; to: 20; stepSize: 1
                value: Config.appearance.fontSize
                format: v => v + " px"
                onMoved: v => Config.appearance.fontSize = v
            }
        },

        Card {
            title: "Profile"
            glyph: ""

            TextRow {
                label: "Avatar"
                description: "Shown on the lock screen. Defaults to ~/.face."
                placeholder: "~/.face"
                value: Config.appearance.avatar
                onEdited: v => Config.appearance.avatar = v
            }
        }
    ]

    rightCards: [
        Card {
            title: "Windows"
            glyph: ""

            SliderRow {
                label: "Launcher opacity"
                description: "Also used by clipboard and power menu."
                from: 0; to: 1; stepSize: 0.01
                value: Config.appearance.launcherOpacity
                format: v => Math.round(v * 100) + "%"
                onMoved: v => Config.appearance.launcherOpacity = v
            }

            SliderRow {
                label: "Settings opacity"
                from: 0; to: 1; stepSize: 0.01
                value: Config.appearance.settingsOpacity
                format: v => Math.round(v * 100) + "%"
                onMoved: v => Config.appearance.settingsOpacity = v
            }
        },

        Card {
            title: "Motion"
            glyph: ""

            ToggleRow {
                label: "Animations"
                checked: Config.appearance.animations
                onToggled: Config.appearance.animations = !checked
            }
        }
    ]
}
