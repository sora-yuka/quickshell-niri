import QtQuick
import qs.config

Rectangle {
    id: root

    property string text
    signal clicked()

    implicitWidth: label.implicitWidth + 28
    implicitHeight: Theme.controlHeight
    radius: Theme.controlRadius
    color: mouse.pressed ? Theme.highlight : mouse.containsMouse ? Theme.surface : "transparent"
    border { color: Theme.border; width: 1; }
    Behavior on color { ColorAnimation { duration: Theme.fadeMs } }

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: Theme.text
        font { family: Theme.font; pixelSize: Theme.fontSize; weight: 500; }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
