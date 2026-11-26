import QtQuick
import qs.config

// Text whose changes roll: the old text slides up and fades out while the new
// text slides in from below. Clipped to its own height, so it looks like a slot.
Item {
    id: root

    property string text: ""
    property color color: Theme.text
    property font font
    property real maximumWidth: 100000
    property int duration: Theme.rollMs

    property bool ready: false

    implicitWidth: Math.min(front.implicitWidth, maximumWidth)
    implicitHeight: front.implicitHeight
    clip: true

    Behavior on implicitWidth { enabled: root.ready; NumberAnimation { duration: root.duration; easing.type: Easing.OutCubic } }

    Text {
        id: back
        opacity: 0
        color: root.color
        font: root.font
        elide: Text.ElideRight
        width: Math.min(implicitWidth, root.maximumWidth)
    }

    Text {
        id: front
        text: root.text
        color: root.color
        font: root.font
        elide: Text.ElideRight
        width: Math.min(implicitWidth, root.maximumWidth)
    }

    ParallelAnimation {
        id: anim
        NumberAnimation { target: front; property: "y"; from: Theme.rollOffset; to: 0; duration: root.duration; easing.type: Easing.OutCubic }
        NumberAnimation { target: front; property: "opacity"; from: 0; to: 1; duration: root.duration; easing.type: Easing.OutCubic }
        NumberAnimation { target: back; property: "y"; from: 0; to: -Theme.rollOffset; duration: root.duration; easing.type: Easing.OutCubic }
        NumberAnimation { target: back; property: "opacity"; from: 1; to: 0; duration: root.duration; easing.type: Easing.OutCubic }
    }

    onTextChanged: {
        if (!ready) return
        if (front.text === text) return
        back.text = front.text
        front.text = text
        anim.restart()
    }

    Component.onCompleted: { front.text = text; ready = true }
}
