import QtQuick
import qs.config

// Single-line input. `value` is the stored setting; edited() fires when the
// user commits (Enter or focus loss) a different value.
Rectangle {
    id: root

    property string value: ""
    property string placeholder: ""
    signal edited(string value)

    // Commit the current text without waiting for Enter or focus loss
    function commit() {
        if (input.text !== value) edited(input.text)
    }

    implicitWidth: 200
    implicitHeight: Theme.controlHeight
    radius: Theme.controlRadius
    color: Theme.surface
    border { color: input.activeFocus ? Theme.accent : Theme.border; width: 1; }

    onValueChanged: input.text = value
    Component.onCompleted: input.text = value

    TextInput {
        id: input
        anchors { fill: parent; leftMargin: 10; rightMargin: 10; }
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        color: Theme.text
        selectionColor: Theme.highlight
        selectByMouse: true
        font { family: Theme.font; pixelSize: Theme.fontSize; }

        onEditingFinished: root.commit()
        // Discard the uncommitted edit; the key then propagates and closes the window
        Keys.onEscapePressed: event => {
            text = root.value
            event.accepted = false
        }
    }

    Text {
        anchors.fill: input
        verticalAlignment: Text.AlignVCenter
        visible: input.text === ""
        text: root.placeholder
        color: Theme.textFaint
        font: input.font
    }
}
