import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.config
import qs.services

// What a lock surface shows: blurred desktop, clock, avatar and password field.
Item {
    id: root

    property ShellScreen screen
    // The owning Lock; provides submit(), message, busy and failed()
    property var lock

    Connections {
        target: root.lock
        function onFailed() {
            input.text = ""
            shake.restart()
        }
    }

    // ---- background -----------------------------------------------------
    ScreencopyView {
        id: shot
        anchors.fill: parent
        visible: false
        captureSource: Config.lock.blur ? root.screen : null
    }

    MultiEffect {
        anchors.fill: parent
        source: shot
        visible: Config.lock.blur && shot.hasContent
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1.0
        blurMax: Theme.lockBlur
        saturation: 0.2
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.scrim
    }

    SystemClock { id: clock; precision: SystemClock.Seconds }

    // ---- content --------------------------------------------------------
    ColumnLayout {
        anchors.centerIn: parent
        spacing: 0

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, Config.bar.timeFormat)
            color: Theme.text
            font { family: Theme.font; pixelSize: Theme.lockClockSize; weight: 700; }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
            color: Theme.textDim
            font { family: Theme.font; pixelSize: Theme.titleFontSize + 2; weight: 500; }
        }

        Avatar {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 48
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 12
            text: SystemInfo.user
            color: Theme.text
            font { family: Theme.font; pixelSize: Theme.titleFontSize; weight: 600; }
        }

        // ---- password ---------------------------------------------------
        Rectangle {
            id: field
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 20
            implicitWidth: Theme.lockFieldWidth
            implicitHeight: Theme.controlHeight + 10
            radius: height / 2
            color: Theme.surface
            border { color: input.activeFocus ? Theme.accent : Theme.border; width: 1; }

            transform: Translate { id: offset }
            SequentialAnimation {
                id: shake
                loops: 2
                NumberAnimation { target: offset; property: "x"; to: -8; duration: 40 }
                NumberAnimation { target: offset; property: "x"; to: 8; duration: 80 }
                NumberAnimation { target: offset; property: "x"; to: 0; duration: 40 }
            }

            TextInput {
                id: input
                anchors { fill: parent; leftMargin: 20; rightMargin: 44; }
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                clip: true
                focus: true
                enabled: !root.lock.busy
                echoMode: TextInput.Password
                passwordCharacter: "•"
                color: Theme.text
                font { family: Theme.font; pixelSize: Theme.titleFontSize; letterSpacing: 2; }

                Component.onCompleted: forceActiveFocus()
                onAccepted: root.lock.submit(text)
                Keys.onEscapePressed: text = ""
            }

            Text {
                anchors.centerIn: parent
                visible: input.text === ""
                text: root.lock.busy ? "Checking..." : "Password"
                color: Theme.textFaint
                font { family: Theme.font; pixelSize: Theme.fontSize; }
            }

            Text {
                anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter; }
                text: ""
                color: input.text !== "" ? Theme.text : Theme.textFaint
                font { family: Theme.iconFont; pixelSize: Theme.fontSize; }

                MouseArea {
                    anchors { fill: parent; margins: -8; }
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.lock.submit(input.text)
                }
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 12
            Layout.preferredHeight: implicitHeight
            text: root.lock.message || " "
            color: Theme.textDim
            font { family: Theme.font; pixelSize: Theme.fontSize; }
        }
    }
}
