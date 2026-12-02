import QtQuick
import qs.config
import qs.modules.bar.clock
import qs.modules.bar.corner
import qs.modules.bar.layout
import qs.modules.bar.media
import qs.modules.bar.osd
import qs.modules.bar.workspace
import qs.services

Item {
    id: root

    // What the notch currently shows: "clock" (default), "osd", "workspace" or "layout".
    // Everything except the clock is transient and falls back after hideTimer.
    property string view: "clock"
    readonly property bool osdActive: view === "osd"
    readonly property bool idle: view === "clock"
    property alias notch: notch

    property bool hovered: false
    readonly property bool cardOpen: hovered && idle && Media.available

    implicitWidth: Math.max(Theme.osdWidth, Theme.mediaNotchWidth) + Theme.barRadius * 2
    implicitHeight: Theme.mediaNotchHeight

    Connections {
        target: Audio
        function onChanged() {
            root.view = "osd"
            hideTimer.restart()
        }
    }

    Connections {
        target: Niri
        function onWorkspaceSwitched(idx) {
            root.view = "workspace"
            hideTimer.restart()
        }
        function onLayoutSwitched(code) {
            root.view = "layout"
            hideTimer.restart()
        }
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.view = "clock"
    }

    Timer {
        id: closeTimer
        interval: Theme.mediaCloseMs
        onTriggered: root.hovered = false
    }

    Notch {
        anchors.right: notch.left
        anchors.top: parent.top
    }

    Rectangle {
        id: notch
        clip: true
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        height: root.cardOpen ? Theme.mediaNotchHeight : Theme.barHeight
        Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        HoverHandler {
            onHoveredChanged: {
                if (hovered) {
                    closeTimer.stop();
                    root.hovered = true;
                } else {
                    closeTimer.restart();
                }
            }
        }

        width: {
            if (root.cardOpen) return Theme.mediaNotchWidth;
            switch (root.view) {
            case "osd":       return Theme.osdWidth
            case "workspace": return workspace.implicitWidth + Theme.barPadding * 2
            case "layout":    return layout.implicitWidth + Theme.barPadding * 2
            default:          return clock.implicitWidth + Theme.barPadding * 2 + (Media.shown ? Theme.mediaExtra : 0)
            }
        }
        Behavior on width { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

        color: Theme.background
        bottomLeftRadius: Theme.barRadius
        bottomRightRadius: Theme.barRadius

        Item {
            id: barContent
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: Theme.barHeight

            Clock {
                id: clock
                anchors.centerIn: parent
                opacity: root.idle ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }

            Workspace {
                id: workspace
                anchors.centerIn: parent
                enabled: root.view === "workspace"
                opacity: enabled ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }

            LayoutIndicator {
                id: layout
                anchors.centerIn: parent
                enabled: root.view === "layout"
                opacity: enabled ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }

            MediaPill {
                id: pill
                anchors {
                    left: parent.left
                    leftMargin: Theme.barPadding / 2
                    verticalCenter: parent.verticalCenter
                }
                opacity: Media.shown && root.idle ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }

            MediaWave {
                anchors {
                    right: parent.right
                    rightMargin: Theme.barPadding / 2
                    verticalCenter: parent.verticalCenter
                }
                color: pill.dominant
                opacity: Media.shown && root.idle ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 200 } }
            }

            Osd {
                anchors.fill: parent
                anchors.leftMargin: Theme.barPadding
                anchors.rightMargin: Theme.barPadding
                opacity: root.osdActive ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 150 } }
            }
        }

        MediaCard {
            anchors {
                top: parent.top
                topMargin: Theme.barHeight
                horizontalCenter: parent.horizontalCenter
            }
            width: Theme.mediaCardWidth
            height: Theme.mediaCardHeight
            active: root.cardOpen
            accent: pill.dominant
            opacity: root.cardOpen ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }
    }

    Notch {
        anchors.left: notch.right
        anchors.top: parent.top
        mirrored: true
    }
}
