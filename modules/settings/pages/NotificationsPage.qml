import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.settings.controls
import qs.services

Page {
    leftCards: [
        Card {
            title: "Popups"
            glyph: ""

            ToggleRow {
                label: "Show in the bar"
                checked: Config.bar.showNotifications
                onToggled: Config.bar.showNotifications = !checked
            }

            ToggleRow {
                label: "Do not disturb"
                description: "Only critical notifications pop up."
                checked: Config.notifications.doNotDisturb
                onToggled: Config.notifications.doNotDisturb = !checked
            }

            SliderRow {
                label: "Timeout"
                description: "When the app doesn't set one."
                from: 1000; to: 15000; stepSize: 500
                value: Config.notifications.timeout
                format: v => (v / 1000).toFixed(1) + " s"
                onMoved: v => Config.notifications.timeout = v
            }
        }
    ]

    rightCards: [
        Card {
            title: "History"
            glyph: ""

            ButtonRow {
                label: Notifications.count === 1 ? "1 notification" : Notifications.count + " notifications"
                text: "Clear all"
                onClicked: Notifications.clear()
            }
        }
    ]
}
