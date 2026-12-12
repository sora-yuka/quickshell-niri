import QtQuick
import qs.config

// Horizontal slider. Emits moved() continuously while dragging so changes
// preview live; the shown value follows the pointer, not the bound value.
Item {
    id: root

    property real from: 0
    property real to: 1
    property real stepSize: 0
    property real value: 0
    signal moved(real value)

    readonly property real shownValue: mouse.pressed ? dragValue : value
    readonly property real fraction: to > from ? Math.max(0, Math.min(1, (shownValue - from) / (to - from))) : 0
    property real dragValue: 0

    implicitWidth: 140
    implicitHeight: 20

    function valueAt(x) {
        const f = Math.max(0, Math.min(1, x / width))
        let v = from + f * (to - from)
        if (stepSize > 0) v = from + Math.round((v - from) / stepSize) * stepSize
        return Math.min(to, v)
    }

    function drag(x) {
        const v = valueAt(x)
        if (v === dragValue && mouse.pressed) return
        dragValue = v
        moved(v)
    }

    Rectangle {
        id: track
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
        height: 4
        radius: height / 2
        color: Theme.osdBackground

        Rectangle {
            height: parent.height
            radius: parent.radius
            width: parent.width * root.fraction
            color: Theme.accent
        }
    }

    Rectangle {
        width: 14
        height: 14
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.fraction * (root.width - width)
        color: Theme.text
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: m => root.drag(m.x)
        onPositionChanged: m => { if (pressed) root.drag(m.x) }
    }
}
