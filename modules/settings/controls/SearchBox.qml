import QtQuick
import qs.config

// Sidebar search input; Esc clears it, a second Esc closes the window.
Rectangle {
    id: box

    property alias text: input.text
    signal cancelled()

    function focusInput() { input.forceActiveFocus() }

    implicitHeight: Theme.controlHeight
    radius: Theme.controlRadius
    color: Theme.surface
    border { color: input.activeFocus ? Theme.accent : Theme.border; width: 1; }

    Text {
        id: glass
        anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter; }
        text: ""
        color: Theme.textFaint
        font { family: Theme.iconFont; pixelSize: Theme.smallFontSize; }
    }

    TextInput {
        id: input
        anchors { left: glass.right; leftMargin: 8; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter; }
        clip: true
        color: Theme.text
        selectionColor: Theme.highlight
        selectByMouse: true
        font { family: Theme.font; pixelSize: Theme.smallFontSize + 1; }

        Keys.onEscapePressed: box.cancelled()
        Keys.onTabPressed: event => event.accepted = false
    }

    Text {
        anchors.fill: input
        verticalAlignment: Text.AlignVCenter
        visible: input.text === ""
        text: "/ to search"
        color: Theme.textFaint
        font: input.font
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.IBeamCursor
        onClicked: input.forceActiveFocus()
    }
}
