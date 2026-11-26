import QtQuick
import qs.config
import qs.services

// Content of the center pill. Shows the clock; when the workspace or the
// keyboard layout changes it swaps to that indicator for Theme.swapHoldMs
// and then swaps back.
Item {
    id: root

    property string mode: "clock"   // "clock" | "workspaces" | "layout"

    readonly property real contentWidth: mode === "workspaces" ? wsItem.implicitWidth
                                       : mode === "layout"     ? layoutItem.implicitWidth
                                       : clockItem.implicitWidth

    implicitHeight: Theme.barHeight

    function swapTo(m) {
        mode = m
        revert.restart()
    }

    Timer {
        id: revert
        interval: Theme.swapHoldMs
        onTriggered: root.mode = "clock"
    }

    Connections {
        target: Niri
        function onWorkspaceSwitched(idx) { root.swapTo("workspaces") }
        function onLayoutSwitched(code)   { root.swapTo("layout") }
    }

    // Cross-fade wrapper: fades, scales and slides slightly
    component Swap: Item {
        id: swap
        property bool active: false

        anchors.centerIn: parent
        opacity: active ? 1 : 0
        scale: active ? 1 : 0.88
        visible: opacity > 0.01

        transform: Translate {
            y: swap.active ? 0 : 6
            Behavior on y { NumberAnimation { duration: Theme.swapMs; easing.type: Easing.OutCubic } }
        }

        Behavior on opacity { NumberAnimation { duration: Theme.swapMs; easing.type: Easing.OutCubic } }
        Behavior on scale   { NumberAnimation { duration: Theme.swapMs; easing.type: Easing.OutCubic } }
    }

    Swap {
        active: root.mode === "clock"
        width: clockItem.implicitWidth; height: clockItem.implicitHeight
        Clock { id: clockItem; anchors.centerIn: parent }
    }

    Swap {
        active: root.mode === "workspaces"
        width: wsItem.implicitWidth; height: wsItem.implicitHeight
        Workspaces { id: wsItem; anchors.centerIn: parent }
    }

    Swap {
        active: root.mode === "layout"
        width: layoutItem.implicitWidth; height: layoutItem.implicitHeight
        LayoutIndicator { id: layoutItem; anchors.centerIn: parent }
    }
}
