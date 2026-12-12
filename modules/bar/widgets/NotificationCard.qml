import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.config
import qs.services

// One notification, laid out wide and short: app icon on the left; app name,
// age and close button on the first line, then the summary, body and actions
// beside it. Click runs the default action.
Rectangle {
    id: root

    property Notification notification: null
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical

    // Keep showing the last notification while the card fades out
    property Notification shown: null
    onNotificationChanged: if (notification) shown = notification

    readonly property string iconSource: {
        const n = shown
        if (!n) return ""
        if (n.image) return n.image
        if (n.appIcon) return n.appIcon.startsWith("/") || n.appIcon.includes("://")
            ? n.appIcon : Quickshell.iconPath(n.appIcon, true)
        return ""
    }

    implicitHeight: Math.min(row.implicitHeight + Theme.notifPadding * 2, Theme.notifMaxHeight)
    height: implicitHeight
    radius: Theme.mediaCardRadius
    color: Theme.surface
    clip: true

    Behavior on height { NumberAnimation { duration: Theme.resizeMs; easing.type: Easing.OutCubic } }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: if (root.notification) Notifications.activate(root.notification)
    }

    // Critical notifications get an accent strip down the left edge
    Rectangle {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; }
        width: 3
        visible: root.critical
        color: "#ff6b6b"
    }

    RowLayout {
        id: row
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: Theme.notifPadding; }
        spacing: 12

        ClippingRectangle {
            Layout.alignment: Qt.AlignTop
            implicitWidth: Theme.notifIcon
            implicitHeight: Theme.notifIcon
            radius: width / 2
            color: Theme.highlight

            Text {
                anchors.centerIn: parent
                visible: icon.status !== Image.Ready
                text: ""
                color: Theme.text
                font { family: Theme.iconFont; pixelSize: Theme.fontSize; }
            }

            Image {
                id: icon
                anchors.fill: parent
                source: root.iconSource
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(Theme.notifIcon * 2, Theme.notifIcon * 2)
                asynchronous: true
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            // ---- app name, age, close ----------------------------------------
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    Layout.maximumWidth: implicitWidth
                    Layout.fillWidth: true
                    text: root.shown?.appName || "Notification"
                    elide: Text.ElideRight
                    color: Theme.textDim
                    font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 600; }
                }

                Text {
                    text: root.shown ? "·  " + Notifications.age(root.shown, clock.date.getTime()) : ""
                    color: Theme.textFaint
                    font { family: Theme.font; pixelSize: Theme.smallFontSize; }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: ""
                    color: closeMouse.containsMouse ? Theme.text : Theme.textFaint
                    font { family: Theme.iconFont; pixelSize: Theme.smallFontSize; }

                    MouseArea {
                        id: closeMouse
                        anchors { fill: parent; margins: -8; }
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: if (root.notification) Notifications.dismiss(root.notification)
                    }
                }
            }

            // ---- summary and body ------------------------------------------
            Text {
                Layout.fillWidth: true
                text: root.shown?.summary ?? ""
                elide: Text.ElideRight
                textFormat: Text.PlainText
                color: Theme.text
                font { family: Theme.font; pixelSize: Theme.fontSize; weight: 700; }
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.shown?.body ?? ""
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                textFormat: Text.StyledText
                color: Theme.textDim
                font { family: Theme.font; pixelSize: Theme.smallFontSize + 1; }
            }

            // ---- actions ----------------------------------------------------
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 6
                visible: actionRepeater.count > 0
                spacing: 6

                Repeater {
                    id: actionRepeater
                    model: (root.shown?.actions ?? []).filter(a => a.identifier !== "default")

                    Rectangle {
                        required property var modelData
                        width: label.implicitWidth + 20
                        height: 24
                        radius: height / 2
                        color: actionMouse.containsMouse ? Theme.highlight : Theme.surface

                        Text {
                            id: label
                            anchors.centerIn: parent
                            text: parent.modelData.text
                            color: Theme.text
                            font { family: Theme.font; pixelSize: Theme.smallFontSize; weight: 600; }
                        }

                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (root.notification) Notifications.activate(root.notification, parent.modelData)
                        }
                    }
                }
            }
        }
    }
}
