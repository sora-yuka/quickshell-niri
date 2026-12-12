import QtQuick
import QtQuick.Effects
import Quickshell
import qs.config
import qs.services

// Glowing dots. The active one is a bright disc with a soft halo that slides
// (and stretches) to the next workspace.
Item {
    id: root

    implicitWidth: Niri.wsCount * Theme.wsSlotWidth
    implicitHeight: Theme.wsDotSize

    // Idle dots
    Repeater {
        model: Niri.wsCount

        Item {
            id: slot
            required property int index
            readonly property int wsIdx: index + 1
            readonly property var ws: Niri.workspaces.find(w => w.idx === wsIdx)
            readonly property bool active: wsIdx === Niri.activeIdx
            readonly property bool occupied: ws !== undefined
                && ws.active_window_id !== null && ws.active_window_id !== undefined

            x: index * Theme.wsSlotWidth
            width: Theme.wsSlotWidth
            height: Theme.wsDotSize

            Rectangle {
                anchors.centerIn: parent
                width: Theme.wsDotIdle
                height: Theme.wsDotIdle
                radius: width / 2
                color: slot.occupied ? Theme.wsOccupied : Theme.wsEmpty
                opacity: slot.active ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
                Behavior on color   { ColorAnimation  { duration: Theme.fadeMs } }
            }

            MouseArea {
                anchors { fill: parent; topMargin: -10; bottomMargin: -10; }
                cursorShape: Qt.PointingHandCursor
                onClicked: Niri.focusWorkspace(slot.wsIdx)
            }
        }
    }

    // Moving dot. Left and right edges animate separately: the leading edge
    // goes first, the trailing edge follows, so it stretches while travelling.
    Item {
        id: thumb

        property real l: 0
        property real r: 0
        property int lDur: Theme.wsTrailMs
        property int rDur: Theme.wsTrailMs
        property bool animate: false

        x: l
        width: Math.max(r - l, Theme.wsDotSize)
        height: Theme.wsDotSize
        opacity: Niri.activeIdx > 0 ? 1 : 0

        Behavior on l { enabled: thumb.animate; NumberAnimation { duration: thumb.lDur; easing.type: Easing.OutCubic } }
        Behavior on r { enabled: thumb.animate; NumberAnimation { duration: thumb.rDur; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }

        function sync() {
            if (Niri.activeIdx < 1) return
            const nl = (Niri.activeIdx - 1) * Theme.wsSlotWidth
                + (Theme.wsSlotWidth - Theme.wsDotSize) / 2
            const nr = nl + Theme.wsDotSize

            if (nl > l) { rDur = Theme.wsLeadMs; lDur = Theme.wsTrailMs }   // moving right
            else        { lDur = Theme.wsLeadMs; rDur = Theme.wsTrailMs }   // moving left

            l = nl
            r = nr
        }

        Connections {
            target: Niri
            function onActiveIdxChanged() { thumb.sync() }
            function onWsCountChanged() { thumb.sync() }
        }

        Component.onCompleted: { sync(); animate = true }

        // Hidden, slightly bigger copy that feeds the glow
        Rectangle {
            id: glowSrc
            anchors.centerIn: parent
            width: parent.width + 4
            height: Theme.wsDotSize + 4
            radius: height / 2
            color: Theme.wsGlow
            visible: false
        }

        // Wide soft halo
        MultiEffect {
            anchors.fill: glowSrc
            source: glowSrc
            z: -2
            blurEnabled: true
            blurMax: Theme.wsGlowBlur
            blur: 1.0
            opacity: Theme.wsGlowStrength
        }

        // Tight halo
        MultiEffect {
            anchors.fill: glowSrc
            source: glowSrc
            z: -1
            blurEnabled: true
            blurMax: Math.round(Theme.wsGlowBlur / 2)
            blur: 1.0
            opacity: Theme.wsGlowStrength
        }

        // Bright core
        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.wsActive
        }
    }
}
