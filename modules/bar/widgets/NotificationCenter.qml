import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services

// Notification history, shown inside the bar's notch: header with count,
// do-not-disturb and clear-all, then every tracked notification. Esc closes.
FocusScope {
    id: root

    readonly property int headerHeight: 32
    // Tallest the whole panel grows; the list scrolls past that
    property int maxHeight: Theme.notifCenterHeight
    property int emptyHeight: 80
    readonly property int maxListHeight: maxHeight - headerHeight - col.spacing

    implicitWidth: Theme.notifWidth
    implicitHeight: col.implicitHeight

    Keys.onEscapePressed: Panels.close()

    ColumnLayout {
        id: col
        anchors { top: parent.top; left: parent.left; right: parent.right; }
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: root.headerHeight
            spacing: 14

            Text {
                Layout.fillWidth: true
                text: Notifications.count > 0 ? "Notifications  " + Notifications.count : "Notifications"
                color: Theme.text
                font { family: Theme.font; pixelSize: Theme.titleFontSize; weight: 700; }
            }

            Text {
                text: Config.notifications.doNotDisturb ? "\uf1f6" : "\uf0f3"   // bell-slash / bell
                color: dndMouse.containsMouse || Config.notifications.doNotDisturb ? Theme.text : Theme.textFaint
                font { family: Theme.iconFont; pixelSize: Theme.fontSize + 2; }

                MouseArea {
                    id: dndMouse
                    anchors { fill: parent; margins: -8; }
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Config.notifications.doNotDisturb = !Config.notifications.doNotDisturb
                }
            }

            Text {
                visible: Notifications.count > 0
                text: "Clear all"
                color: clearMouse.containsMouse ? Theme.text : Theme.textDim
                font { family: Theme.font; pixelSize: Theme.fontSize; weight: 600; }

                MouseArea {
                    id: clearMouse
                    anchors { fill: parent; margins: -8; }
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifications.clear()
                }
            }
        }

        Text {
            Layout.fillWidth: true
            Layout.preferredHeight: root.emptyHeight
            visible: Notifications.count === 0
            text: "No notifications"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: Theme.textFaint
            font { family: Theme.font; pixelSize: Theme.fontSize; }
        }

        ListView {
            id: list
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(contentHeight, root.maxListHeight)
            visible: Notifications.count > 0
            clip: true
            spacing: 8
            boundsBehavior: Flickable.StopAtBounds
            // Newest first
            model: Notifications.all.slice().reverse()

            delegate: NotificationCard {
                required property var modelData
                width: ListView.view.width
                notification: modelData
            }
        }
    }
}
