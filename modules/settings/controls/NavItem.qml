import QtQuick
import QtQuick.Layouts
import qs.config

// Sidebar entry: icon + label; the current one is filled and gets an accent
// bar on its left edge.
Rectangle {
    id: root

    property string label
    property string glyph
    property bool current: false
    signal clicked()

    Layout.fillWidth: true
    implicitHeight: Theme.controlHeight + 6
    radius: Theme.controlRadius
    color: current ? Theme.surface : mouse.containsMouse ? Theme.snowGhost : "transparent"
    Behavior on color { ColorAnimation { duration: Theme.fadeMs } }

    Rectangle {
        anchors { left: parent.left; leftMargin: 4; verticalCenter: parent.verticalCenter; }
        width: 3
        height: root.current ? parent.height - 18 : 0
        radius: width / 2
        color: Theme.text
        Behavior on height { NumberAnimation { duration: Theme.fadeMs; easing.type: Easing.OutCubic } }
    }

    Row {
        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter; }
        spacing: 12

        Text {
            width: 18
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            text: root.glyph
            color: root.current ? Theme.text : Theme.textDim
            font { family: Theme.iconFont; pixelSize: Theme.fontSize; }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: root.current ? Theme.text : Theme.textDim
            font { family: Theme.font; pixelSize: Theme.fontSize; weight: root.current ? 600 : 500; }
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
