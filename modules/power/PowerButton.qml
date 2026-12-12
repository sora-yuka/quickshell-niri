import QtQuick
import qs.config

// Square icon button with a label underneath. `current` draws the focus ring.
Item {
    id: root

    property string label
    property string glyph
    property bool current: false
    signal hovered()
    signal clicked()

    implicitWidth: Math.max(Theme.powerButton, caption.implicitWidth)
    implicitHeight: Theme.powerButton + 8 + caption.implicitHeight

    Rectangle {
        id: button
        anchors.horizontalCenter: parent.horizontalCenter
        width: Theme.powerButton
        height: Theme.powerButton
        radius: Theme.powerRadius
        color: root.current ? Theme.highlight : Theme.surface
        border { color: root.current ? Theme.text : Theme.border; width: root.current ? 2 : 1; }
        Behavior on color { ColorAnimation { duration: Theme.fadeMs } }

        Text {
            anchors.centerIn: parent
            text: root.glyph
            color: root.current ? Theme.text : Theme.textDim
            font { family: Theme.iconFont; pixelSize: Theme.powerGlyph; }
        }
    }

    Text {
        id: caption
        anchors { top: button.bottom; topMargin: 8; horizontalCenter: parent.horizontalCenter; }
        text: root.label
        color: root.current ? Theme.text : Theme.textDim
        font { family: Theme.font; pixelSize: Theme.fontSize; weight: root.current ? 600 : 500; }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered()
        onClicked: root.clicked()
    }
}
