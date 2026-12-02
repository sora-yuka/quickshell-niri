import QtQuick
import qs.config

Item {
    id: root

    property string glyph
    property string badge: ""
    property int iconSize: 16
    property bool filled: false

    signal clicked()

    implicitWidth: filled ? 36 : 30
    implicitHeight: implicitWidth
    opacity: enabled ? 1 : 0.35

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Theme.highlight
        opacity: root.filled ? 1 : (mouse.containsMouse && root.enabled ? 1 : 0)
        Behavior on opacity { NumberAnimation { duration: Theme.fadeMs } }
    }

    Text {
        anchors.centerIn: parent
        text: root.glyph
        color: Theme.text
        font { family: Theme.iconFont; pixelSize: root.iconSize }
    }

    Text {
        anchors.centerIn: parent
        visible: root.badge !== ""
        text: root.badge
        color: Theme.text
        font { family: Theme.font; pixelSize: Math.round(root.iconSize * 0.45); weight: 700 }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
