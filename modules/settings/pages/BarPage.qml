import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.settings.controls

Page {
    leftCards: [
        Card {
            title: "Shape"
            glyph: ""

            ChoiceRow {
                label: "Style"
                description: "Notch hangs from the edge; pill floats."
                options: [{ value: "notch", label: "Notch" }, { value: "pill", label: "Pill" }]
                value: Config.bar.style
                onSelected: v => Config.bar.style = v
            }

            SliderRow {
                label: "Width"
                description: "Minimum width of the compact bar."
                from: 0; to: 1200; stepSize: 10
                value: Config.bar.width
                format: v => v === 0 ? "Auto" : v + " px"
                onMoved: v => Config.bar.width = v
            }

            SliderRow {
                label: "Expanded width"
                description: "Control center and notifications."
                from: 420; to: 900; stepSize: 10
                value: Config.bar.panelWidth
                format: v => v + " px"
                onMoved: v => Config.bar.panelWidth = v
            }
        },

        Card {
            title: "Control center"
            glyph: ""

            ToggleRow {
                label: "Open on hover"
                description: "Wi-Fi, Bluetooth, battery, volume and brightness. Off shows only the media card."
                checked: Config.bar.controlCenter
                onToggled: Config.bar.controlCenter = !checked
            }
        },

        Card {
            title: "Background"
            glyph: ""

            ChoiceRow {
                label: "Surface"
                options: [
                    { value: "solid", label: "Solid" },
                    { value: "glass", label: "Glass" },
                    { value: "blur",  label: "Blur" }
                ]
                value: Config.bar.surface
                onSelected: v => Config.bar.surface = v
            }

            SliderRow {
                label: "Opacity"
                description: "For glass and blur."
                enabled: Config.bar.surface !== "solid"
                opacity: enabled ? 1 : 0.4
                from: 0; to: 1; stepSize: 0.01
                value: Config.bar.surfaceOpacity
                format: v => Math.round(v * 100) + "%"
                onMoved: v => Config.bar.surfaceOpacity = v
            }

            ColorRow {
                label: "Color"
                value: Config.bar.color
                presets: ["#121212", "#000000", "#1e1e2e", "#2e3440", "#1f2a24", "#2b2130", "#3a2a1f", "#404040"]
                onPicked: v => Config.bar.color = v
            }
        },

        Card {
            title: "Clock"
            glyph: ""

            TextRow {
                label: "Time format"
                description: "e.g. hh:mm or h:mm AP"
                value: Config.bar.timeFormat
                onEdited: v => Config.bar.timeFormat = v
            }

            TextRow {
                label: "Date format"
                description: "e.g. ddd d or dd MMM"
                value: Config.bar.dateFormat
                onEdited: v => Config.bar.dateFormat = v
            }
        }
    ]

    rightCards: [
        Card {
            title: "Indicators"
            glyph: ""

            ToggleRow {
                label: "Volume"
                checked: Config.bar.showOsd
                onToggled: Config.bar.showOsd = !checked
            }

            ToggleRow {
                label: "Workspaces"
                checked: Config.bar.showWorkspaces
                onToggled: Config.bar.showWorkspaces = !checked
            }

            ToggleRow {
                label: "Keyboard layout"
                checked: Config.bar.showLayout
                onToggled: Config.bar.showLayout = !checked
            }

            ToggleRow {
                label: "Clipboard"
                checked: Config.bar.showClipboard
                onToggled: Config.bar.showClipboard = !checked
            }

            ToggleRow {
                label: "Notifications"
                checked: Config.bar.showNotifications
                onToggled: Config.bar.showNotifications = !checked
            }

            SliderRow {
                label: "Duration"
                from: 500; to: 5000; stepSize: 100
                value: Config.bar.holdMs
                format: v => (v / 1000).toFixed(1) + " s"
                onMoved: v => Config.bar.holdMs = v
            }

            SliderRow {
                label: "Workspace glow"
                from: 0; to: 1; stepSize: 0.05
                value: Config.bar.glowStrength
                format: v => Math.round(v * 100) + "%"
                onMoved: v => Config.bar.glowStrength = v
            }
        },

        Card {
            title: "Media"
            glyph: ""

            ToggleRow {
                label: "Media player"
                description: "Art and visualizer; hover for the player."
                checked: Config.bar.showMedia
                onToggled: Config.bar.showMedia = !checked
            }

            SliderRow {
                label: "Hide after pause"
                from: 0; to: 10000; stepSize: 500
                value: Config.bar.mediaTimeout
                format: v => (v / 1000).toFixed(1) + " s"
                onMoved: v => Config.bar.mediaTimeout = v
            }

            SliderRow {
                label: "Seek step"
                from: 1; to: 30; stepSize: 1
                value: Config.bar.seekStep
                format: v => v + " s"
                onMoved: v => Config.bar.seekStep = v
            }
        }
    ]
}
