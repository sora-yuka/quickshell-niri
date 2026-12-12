import QtQuick
import qs.config

Rectangle {
    id: root

    property bool checked: false
    signal toggled()

    implicitWidth: Theme.switchWidth
    implicitHeight: Theme.switchHeight
    radius: height / 2
    color: checked ? Theme.accent : Theme.surface
    border { color: Theme.border; width: 1; }
    Behavior on color { ColorAnimation { duration: Theme.fadeMs } }

    Rectangle {
        readonly property int inset: 3
        width: parent.height - inset * 2
        height: width
        radius: width / 2
        y: inset
        x: root.checked ? parent.width - width - inset : inset
        color: root.checked ? Theme.background : Theme.text
        Behavior on x { NumberAnimation { duration: Theme.fadeMs; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: Theme.fadeMs } }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
