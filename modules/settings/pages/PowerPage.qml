import QtQuick
import QtQuick.Layouts
import qs.config
import qs.modules.settings.controls
import qs.services

Page {
    leftCards: [
        Card {
            title: "Lock screen"
            glyph: ""

            SliderRow {
                label: "Lock when idle"
                from: 0; to: 60; stepSize: 1
                value: Config.lock.idleMinutes
                format: v => v === 0 ? "Off" : v + " min"
                onMoved: v => Config.lock.idleMinutes = v
            }

            SliderRow {
                label: "Sleep when locked"
                description: "Suspend after the lock screen sits idle this long."
                from: 0; to: 30; stepSize: 1
                value: Config.lock.sleepMinutes
                format: v => v === 0 ? "Off" : v + " min"
                onMoved: v => Config.lock.sleepMinutes = v
            }

            ToggleRow {
                label: "Blur desktop"
                description: "Show a blurred screenshot behind it."
                checked: Config.lock.blur
                onToggled: Config.lock.blur = !checked
            }

            TextRow {
                label: "PAM service"
                description: "File in /etc/pam.d used to check the password."
                value: Config.lock.pamService
                onEdited: v => Config.lock.pamService = v
            }

            ButtonRow {
                label: "Try it"
                text: "Lock now"
                onClicked: { Panels.close(); Session.run("lock") }
            }
        }
    ]

    rightCards: [
        Card {
            title: "Commands"
            glyph: ""

            TextRow {
                label: "Lock"
                description: "Empty uses the built-in lock screen."
                placeholder: "built-in"
                value: Config.power.lock
                onEdited: v => Config.power.lock = v
            }

            TextRow {
                label: "Sleep"
                value: Config.power.suspend
                onEdited: v => Config.power.suspend = v
            }

            TextRow {
                label: "Logout"
                value: Config.power.logout
                onEdited: v => Config.power.logout = v
            }

            TextRow {
                label: "Restart"
                value: Config.power.reboot
                onEdited: v => Config.power.reboot = v
            }

            TextRow {
                label: "Shutdown"
                value: Config.power.shutdown
                onEdited: v => Config.power.shutdown = v
            }
        }
    ]
}
