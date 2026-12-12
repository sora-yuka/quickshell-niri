import QtQuick
import qs.config

// Text that rolls upwards when its value changes: the old string slides out
// the top while the new one slides in from below.
Item {
    id: root

    property string text: ""
    property color color: Theme.text
    property alias font: ref.font
    property int duration: Theme.rollMs

    property bool _ready: false

    implicitWidth: ref.implicitWidth
    implicitHeight: ref.implicitHeight
    clip: true

    // Invisible, only used for sizing and as the font source
    Text { id: ref; text: root.text; visible: false }

    Text {
        id: front
        font: ref.font
        color: root.color
    }

    Text {
        id: back
        font: ref.font
        color: root.color
        opacity: 0
    }

    onTextChanged: {
        if (!_ready) { front.text = text; return }
        anim.stop()
        front.text = back.text.length && back.opacity > 0 ? back.text : front.text
        back.text = text
        anim.start()
    }

    Component.onCompleted: { front.text = text; _ready = true }

    ParallelAnimation {
        id: anim
        onFinished: {
            front.text = back.text
            front.y = 0; front.opacity = 1
            back.opacity = 0
        }

        NumberAnimation { target: front; property: "y"; from: 0; to: -root.height; duration: root.duration; easing.type: Easing.OutCubic }
        NumberAnimation { target: front; property: "opacity"; from: 1; to: 0; duration: root.duration }
        NumberAnimation { target: back;  property: "y"; from: root.height; to: 0; duration: root.duration; easing.type: Easing.OutCubic }
        NumberAnimation { target: back;  property: "opacity"; from: 0; to: 1; duration: root.duration }
    }
}
